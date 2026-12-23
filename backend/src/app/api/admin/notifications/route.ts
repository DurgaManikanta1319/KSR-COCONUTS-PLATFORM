import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import { sendFcmPushNotification } from '@/lib/fcm';
import { PushNotification } from '@/models/PushNotification';

export async function GET() {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const items = await PushNotification.find().sort({ createdAt: -1 }).limit(50).lean();
    return NextResponse.json({ items });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load notifications';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const body = await req.json();
    const title = String(body.title || '').trim();
    const message = String(body.message || '').trim();
    if (!title || !message) {
      return NextResponse.json({ error: 'Title and message are required' }, { status: 400 });
    }

    const created = await PushNotification.create({
      title,
      message,
      target: body.target || 'all',
      type: body.type || 'promo',
      sentBy: auth.session.email,
    });

    const fcmResult = await sendFcmPushNotification({
      title,
      body: message,
      type: created.type,
      target: created.target,
    });

    notifyResourceChanged('notifications', 'create');
    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'create',
      resource: 'notifications',
      resourceId: String(created._id),
      summary: `Sent notification "${title}" to ${created.target}`,
    });

    return NextResponse.json({ item: created, fcm: fcmResult }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to send notification';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
