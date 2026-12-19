import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';

admin.initializeApp();
const db = admin.firestore();

function assertAuth(request: { auth?: { uid: string; token: admin.auth.DecodedIdToken } }) {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Authentication required.');
  }
  return request.auth;
}

function assertAdmin(request: { auth?: { uid: string; token: admin.auth.DecodedIdToken } }) {
  const auth = assertAuth(request);
  if (auth.token.admin !== true) {
    throw new HttpsError('permission-denied', 'Administrator role required.');
  }
  return auth;
}

export const createUserProfile = onCall(async (request) => {
  const auth = assertAuth(request);
  const { username, freeFireUid, referralCode } = request.data as {
    username: string;
    freeFireUid?: string;
    referralCode?: string;
  };
  if (!username || username.trim().length < 2) {
    throw new HttpsError('invalid-argument', 'Valid username is required.');
  }

  const tnId = `TN${Math.floor(10000 + Math.random() * 89999)}`;
  const userRef = db.collection('users').doc(auth.uid);
  const walletRef = db.collection('wallet_balances').doc(auth.uid);

  await db.runTransaction(async (tx) => {
    const existing = await tx.get(userRef);
    if (existing.exists) return;

    tx.set(userRef, {
      uid: auth.uid,
      tnId,
      username: username.trim(),
      email: auth.token.email ?? '',
      freeFireUid: freeFireUid?.trim() || null,
      emailVerified: auth.token.email_verified ?? false,
      isBanned: false,
      tournamentsJoined: 0,
      totalWins: 0,
      totalEarnings: 0,
      createdContestsCount: 0,
      referralCode: `${username.trim().toUpperCase().slice(0, 5)}${tnId.slice(2, 5)}`,
      referredBy: referralCode?.trim() || null,
      favoriteTournamentIds: [],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    tx.set(walletRef, {
      userId: auth.uid,
      available: 0,
      pending: 0,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { ok: true, tnId };
});

export const registerForTournament = onCall(async (request) => {
  const auth = assertAuth(request);
  const {
    tournamentId,
    playerName,
    freeFireUid,
    teamName,
    teamLeader,
    teammateUids,
    contactPhone,
  } = request.data as {
    tournamentId: string;
    playerName: string;
    freeFireUid: string;
    teamName?: string;
    teamLeader?: string;
    teammateUids?: string[];
    contactPhone?: string;
  };

  if (!tournamentId || !playerName || !freeFireUid) {
    throw new HttpsError('invalid-argument', 'Missing required registration fields.');
  }

  const tRef = db.collection('tournaments').doc(tournamentId);
  const walletRef = db.collection('wallet_balances').doc(auth.uid);
  const userRef = db.collection('users').doc(auth.uid);
  const regId = `${tournamentId}_${auth.uid}`;
  const regRef = db.collection('registrations').doc(regId);

  await db.runTransaction(async (tx) => {
    const [tSnap, wSnap, regSnap, uSnap] = await Promise.all([
      tx.get(tRef),
      tx.get(walletRef),
      tx.get(regRef),
      tx.get(userRef),
    ]);

    if (!tSnap.exists) throw new HttpsError('not-found', 'Tournament not found.');
    if (uSnap.data()?.isBanned) throw new HttpsError('permission-denied', 'Account suspended.');
    if (regSnap.exists && regSnap.data()?.status !== 'cancelled') {
      throw new HttpsError('already-exists', 'Already registered for this tournament.');
    }

    const t = tSnap.data()!;
    if (t.approvalStatus !== 'APPROVED') {
      throw new HttpsError('failed-precondition', 'Contest is not approved.');
    }
    if ((t.joinedCount ?? 0) >= (t.maxParticipants ?? 0)) {
      throw new HttpsError('resource-exhausted', 'Tournament slots are full.');
    }

    const entryFee = Number(t.entryFee ?? 0);
    const available = Number(wSnap.data()?.available ?? 0);
    if (available < entryFee) {
      throw new HttpsError('failed-precondition', 'Insufficient wallet balance.');
    }

    let txDocId: string | null = null;
    if (entryFee > 0) {
      tx.update(walletRef, {
        available: admin.firestore.FieldValue.increment(-entryFee),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      const txRef = db.collection('transactions').doc();
      txDocId = txRef.id;
      tx.set(txRef, {
        userId: auth.uid,
        type: 'entryFee',
        amount: entryFee,
        status: 'completed',
        description: `Entry: ${t.title}`,
        referenceId: tournamentId,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    tx.update(tRef, { joinedCount: admin.firestore.FieldValue.increment(1) });
    tx.update(userRef, { tournamentsJoined: admin.firestore.FieldValue.increment(1) });

    tx.set(regRef, {
      tournamentId,
      tournamentTitle: t.title,
      userId: auth.uid,
      playerName: playerName.trim(),
      freeFireUid: freeFireUid.trim(),
      teamName: teamName?.trim() || null,
      teamLeader: teamLeader?.trim() || null,
      teammateUids: teammateUids ?? [],
      contactPhone: contactPhone?.trim() || null,
      amountPaid: entryFee,
      transactionId: txDocId,
      status: 'confirmed',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { registrationId: regId };
});

export const submitUserContest = onCall(async (request) => {
  const auth = assertAuth(request);
  const data = request.data as Record<string, unknown>;
  const userSnap = await db.collection('users').doc(auth.uid).get();
  if (userSnap.data()?.isBanned) {
    throw new HttpsError('permission-denied', 'Suspended users cannot create contests.');
  }

  const ref = db.collection('tournaments').doc();
  await ref.set({
    ...data,
    startTime: admin.firestore.Timestamp.fromDate(new Date(String(data.startTime))),
    registrationCloseTime: admin.firestore.Timestamp.fromDate(
      new Date(String(data.registrationCloseTime)),
    ),
    joinedCount: 0,
    status: 'upcoming',
    approvalStatus: 'PENDING_APPROVAL',
    isUserContest: true,
    isFeatured: false,
    organizerId: auth.uid,
    organizerName: userSnap.data()?.username ?? 'Player',
    roomReleased: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await db.collection('users').doc(auth.uid).update({
    createdContestsCount: admin.firestore.FieldValue.increment(1),
  });

  return { tournamentId: ref.id };
});

export const submitDepositRequest = onCall(async (request) => {
  const auth = assertAuth(request);
  const { amount, provider, referenceCode, proofImageUrl } = request.data as {
    amount: number;
    provider: string;
    referenceCode: string;
    proofImageUrl?: string;
  };
  if (!amount || amount < 20 || !referenceCode) {
    throw new HttpsError('invalid-argument', 'Valid amount and reference code required.');
  }
  const userSnap = await db.collection('users').doc(auth.uid).get();
  const reqRef = db.collection('payment_requests').doc();

  await db.runTransaction(async (tx) => {
    tx.set(reqRef, {
      userId: auth.uid,
      username: userSnap.data()?.username ?? 'Player',
      amount,
      provider,
      referenceCode: referenceCode.trim(),
      proofImageUrl: proofImageUrl || null,
      status: 'pending',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    tx.set(
      db.collection('wallet_balances').doc(auth.uid),
      {
        pending: admin.firestore.FieldValue.increment(amount),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  });

  return { requestId: reqRef.id };
});

export const adminReviewPayment = onCall(async (request) => {
  assertAdmin(request);
  const { requestId, approve, note } = request.data as {
    requestId: string;
    approve: boolean;
    note?: string;
  };

  const reqRef = db.collection('payment_requests').doc(requestId);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(reqRef);
    if (!snap.exists) throw new HttpsError('not-found', 'Payment request not found.');
    const d = snap.data()!;
    if (d.status !== 'pending') {
      throw new HttpsError('failed-precondition', 'Already processed.');
    }

    const walletRef = db.collection('wallet_balances').doc(d.userId);
    tx.update(reqRef, {
      status: approve ? 'approved' : 'rejected',
      adminNote: note || null,
    });
    tx.update(walletRef, {
      pending: admin.firestore.FieldValue.increment(-Number(d.amount)),
      available: approve
        ? admin.firestore.FieldValue.increment(Number(d.amount))
        : admin.firestore.FieldValue.increment(0),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    tx.set(db.collection('transactions').doc(), {
      userId: d.userId,
      type: 'deposit',
      amount: Number(d.amount),
      status: approve ? 'completed' : 'rejected',
      description: approve
        ? `Deposit Approved (${d.referenceCode})`
        : `Deposit Rejected: ${note ?? 'Invalid proof'}`,
      referenceId: d.referenceCode,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { ok: true };
});

export const adminReviewContest = onCall(async (request) => {
  const auth = assertAdmin(request);
  const { tournamentId, approve } = request.data as {
    tournamentId: string;
    approve: boolean;
  };
  const ref = db.collection('tournaments').doc(tournamentId);
  const snap = await ref.get();
  if (!snap.exists) throw new HttpsError('not-found', 'Contest not found.');
  if (snap.data()?.organizerId === auth.uid) {
    throw new HttpsError('permission-denied', 'Cannot approve your own contest.');
  }
  await ref.update({
    approvalStatus: approve ? 'APPROVED' : 'REJECTED',
  });
  return { ok: true };
});

export const adminReleaseRoom = onCall(async (request) => {
  assertAdmin(request);
  const { tournamentId, roomId, roomPassword } = request.data as {
    tournamentId: string;
    roomId: string;
    roomPassword: string;
  };
  await db.collection('tournaments').doc(tournamentId).update({
    roomId: roomId.trim(),
    roomPassword: roomPassword.trim(),
    roomReleased: true,
  });
  return { ok: true };
});

export const adminToggleUserBan = onCall(async (request) => {
  assertAdmin(request);
  const { userId, ban, reason } = request.data as {
    userId: string;
    ban: boolean;
    reason?: string;
  };
  await db.collection('users').doc(userId).update({
    isBanned: ban,
    banReason: ban ? reason ?? 'Suspended by admin' : null,
  });
  return { ok: true };
});
