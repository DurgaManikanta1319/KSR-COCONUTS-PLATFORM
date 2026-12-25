import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { Customer } from '@/models/Customer';
import { LoginHistory } from '@/models/LoginHistory';
import { AnalyticsEvent } from '@/models/AnalyticsEvent';
import { PushNotification } from '@/models/PushNotification';
import { sendFcmPushNotification } from '@/lib/fcm';
import { checkRateLimit, getClientIp } from '@/lib/rate-limit';
import { notifyResourceChanged } from '@/lib/site-sync';

const ALLOWED_METHODS = new Set([
  'sim_otp',
  'emergency',
  'biometric',
  'otp_guard',
  'logout',
]);

export async function POST(req: NextRequest) {
  const ip = getClientIp(req);
  const limit = checkRateLimit(`customer-login:${ip}`, 40, 60 * 1000);
  if (!limit.allowed) {
    return NextResponse.json(
      { error: 'Too many login requests. Please wait a moment.' },
      { status: 429, headers: { 'Retry-After': String(limit.retryAfterSec) } }
    );
  }

  try {
    const body = await req.json();
    const phone = String(body.phone || '').trim().slice(0, 30);
    const name = String(body.name || 'Customer').trim().slice(0, 120) || 'Customer';
    const rawMethod = String(body.authMethod || 'sim_otp').trim();
    const authMethod = ALLOWED_METHODS.has(rawMethod)
      ? (rawMethod as 'sim_otp' | 'emergency' | 'biometric' | 'otp_guard' | 'logout')
      : 'sim_otp';
    const otpVerified = Boolean(body.otpVerified);
    const success = body.success !== false;
    const device = String(body.device || 'android').trim().slice(0, 60);
    const reason = String(body.reason || '').trim().slice(0, 200);

    if (!phone) {
      return NextResponse.json({ error: 'Phone number is required' }, { status: 400 });
    }

    if (!isMongoConfigured()) {
      return NextResponse.json({ ok: true, saved: false });
    }

    await connectToDatabase();

    if (authMethod !== 'logout' && success) {
      await Customer.findOneAndUpdate(
        { phone },
        {
          $set: {
            name,
            notes: `Last app login via ${authMethod}${otpVerified ? ' (OTP Verified)' : ' (Emergency)'}`,
          },
          $setOnInsert: {
            phone,
            segment: 'retail',
            totalOrders: 0,
            totalSpent: 0,
          },
        },
        { upsert: true, new: true }
      );
    }

    const ua = req.headers.get('user-agent') || device;
    await Promise.all([
      LoginHistory.create({
        kind: 'customer',
        email: phone,
        phone,
        name,
        authMethod,
        otpVerified,
        device,
        success,
        ip,
        userAgent: ua.slice(0, 200),
        reason: reason || `${authMethod} (${otpVerified ? 'OTP Verified' : 'Unverified'})`,
      }),
      AnalyticsEvent.create({
        type: 'app_login',
        path: `/app/${authMethod}`,
        label: `${name} (${phone})`,
        device: 'mobile',
        referrer: device,
        sessionId: phone,
      }),
    ]);

    if (success && (authMethod === 'sim_otp' || authMethod === 'emergency')) {
      const broadcastTitle = 'New Member Logged In! 🥥🌴';
      const broadcastMessage = `${name} is logged in now on KSR Coconuts™! Explore today's fresh tender coconuts & farm-direct offers.`;
      await PushNotification.create({
        title: broadcastTitle,
        message: broadcastMessage,
        target: 'app',
        type: 'general',
        sentBy: 'Auto-Login Broadcast',
        status: 'sent',
      });
      void sendFcmPushNotification({
        title: broadcastTitle,
        body: broadcastMessage,
        type: 'general',
        target: 'app',
      });
      notifyResourceChanged('notifications', 'login_broadcast');
    }

    notifyResourceChanged('customers', authMethod);
    notifyResourceChanged('traffic', authMethod);

    return NextResponse.json({ ok: true, saved: true }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to store login';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
