import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { FcmDeviceToken } from '@/models/FcmDeviceToken';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`fcm-token:${ip}`, 30, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json({ error: 'Rate limited' }, { status: 429 });
  }

  try {
    const body = await req.json();
    const token = String(body.token || '').trim();
    const phone = String(body.phone || '').trim().slice(0, 30);
    const platform =
      body.platform === 'ios' || body.platform === 'web' ? body.platform : 'android';

    if (!token || token.length < 20) {
      return NextResponse.json({ error: 'Valid FCM token is required' }, { status: 400 });
    }

    if (!isMongoConfigured()) {
      return NextResponse.json({ ok: true, saved: false });
    }

    await connectToDatabase();
    await FcmDeviceToken.findOneAndUpdate(
      { token },
      {
        $set: {
          phone,
          platform,
          lastSeenAt: new Date(),
        },
      },
      { upsert: true }
    );

    return NextResponse.json({ ok: true, saved: true }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to save FCM token';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
