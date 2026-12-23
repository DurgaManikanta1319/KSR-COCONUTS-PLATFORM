import { SignJWT, importPKCS8 } from 'jose';
import { FcmDeviceToken } from '@/models/FcmDeviceToken';

export interface FcmSendResult {
  configured: boolean;
  topicSent: boolean;
  tokensSent: number;
  tokensFailed: number;
  error?: string;
}

function getFcmConfig(): {
  projectId: string;
  clientEmail: string;
  privateKey: string;
} | null {
  const projectId = process.env.FIREBASE_PROJECT_ID?.trim() || '';
  const clientEmail = process.env.FIREBASE_CLIENT_EMAIL?.trim() || '';
  const rawKey = process.env.FIREBASE_PRIVATE_KEY?.trim() || '';
  if (!projectId || !clientEmail || !rawKey) return null;
  return {
    projectId,
    clientEmail,
    privateKey: rawKey.replace(/\\n/g, '\n'),
  };
}

async function getGoogleAccessToken(config: {
  clientEmail: string;
  privateKey: string;
}): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const key = await importPKCS8(config.privateKey, 'RS256');
  const assertion = await new SignJWT({
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
  })
    .setProtectedHeader({ alg: 'RS256', typ: 'JWT' })
    .setIssuer(config.clientEmail)
    .setSubject(config.clientEmail)
    .setAudience('https://oauth2.googleapis.com/token')
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(key);

  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!res.ok) {
    throw new Error(`OAuth token error (${res.status})`);
  }
  const data = (await res.json()) as { access_token: string };
  return data.access_token;
}

async function postFcmMessage(
  projectId: string,
  accessToken: string,
  message: Record<string, unknown>
): Promise<{ ok: boolean; unregistered: boolean }> {
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${encodeURIComponent(projectId)}/messages:send`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ message }),
    }
  );
  if (res.ok) return { ok: true, unregistered: false };
  const text = await res.text();
  const unregistered = res.status === 404 || text.includes('UNREGISTERED');
  return { ok: false, unregistered };
}

/**
 * Sends an instant FCM push notification so Android delivers it even when the app is closed.
 * No-ops gracefully when Firebase env vars are not configured yet.
 */
export async function sendFcmPushNotification(input: {
  title: string;
  body: string;
  type: string;
  target: string;
}): Promise<FcmSendResult> {
  if (input.target === 'website') {
    return { configured: true, topicSent: false, tokensSent: 0, tokensFailed: 0 };
  }

  const config = getFcmConfig();
  if (!config) {
    return {
      configured: false,
      topicSent: false,
      tokensSent: 0,
      tokensFailed: 0,
    };
  }

  try {
    const accessToken = await getGoogleAccessToken(config);
    const androidPayload = {
      priority: 'HIGH',
      notification: {
        channel_id: 'ksr_farm_alerts',
        sound: 'default',
      },
    };
    const notification = { title: input.title, body: input.body };
    const data = { type: input.type, target: input.target };

    const topicRes = await postFcmMessage(config.projectId, accessToken, {
      topic: 'ksr_all',
      notification,
      data,
      android: androidPayload,
    });

    const tokens = await FcmDeviceToken.find({ platform: 'android' })
      .select('token')
      .limit(500)
      .lean();

    let tokensSent = 0;
    let tokensFailed = 0;
    const staleTokens: string[] = [];

    for (const row of tokens) {
      const r = await postFcmMessage(config.projectId, accessToken, {
        token: row.token,
        notification,
        data,
        android: androidPayload,
      });
      if (r.ok) {
        tokensSent++;
      } else {
        tokensFailed++;
        if (r.unregistered) staleTokens.push(row.token);
      }
    }

    if (staleTokens.length > 0) {
      await FcmDeviceToken.deleteMany({ token: { $in: staleTokens } });
    }

    return {
      configured: true,
      topicSent: topicRes.ok,
      tokensSent,
      tokensFailed,
    };
  } catch (err) {
    return {
      configured: true,
      topicSent: false,
      tokensSent: 0,
      tokensFailed: 0,
      error: err instanceof Error ? err.message : 'FCM send failed',
    };
  }
}
