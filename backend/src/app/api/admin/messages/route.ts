import { NextRequest, NextResponse } from 'next/server';
import { requireAdminAndDb } from '@/lib/admin-api';
import { sendFcmPushNotification } from '@/lib/fcm';
import { notifyResourceChanged, recordAuditLog } from '@/lib/site-sync';
import {
  MESSAGE_CATEGORIES,
  MessageTemplate,
  type MessageCategory,
} from '@/models/MessageTemplate';
import { PushNotification } from '@/models/PushNotification';
import {
  ensurePredefinedMessages,
  renderTemplateText,
  runAutoNotificationDispatcher,
} from '@/messaging/auto-dispatcher';
import { CATEGORY_LABELS } from '@/messaging/predefined-templates';

export async function GET(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    await ensurePredefinedMessages();
    await runAutoNotificationDispatcher();

    const category = req.nextUrl.searchParams.get('category');
    const q = (req.nextUrl.searchParams.get('q') || '').trim();

    const filter: Record<string, unknown> = {};
    if (category && category !== 'all') {
      filter.category = category;
    }
    if (q) {
      filter.$or = [
        { trigger: { $regex: q, $options: 'i' } },
        { title: { $regex: q, $options: 'i' } },
        { message: { $regex: q, $options: 'i' } },
      ];
    }

    const items = await MessageTemplate.find(filter)
      .sort({ isCustom: -1, category: 1, createdAt: 1 })
      .lean();

    return NextResponse.json({
      items,
      categories: MESSAGE_CATEGORIES.map((id) => ({
        id,
        label: CATEGORY_LABELS[id],
      })),
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to load messages';
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

function safePushType(raw: unknown): 'promo' | 'price_drop' | 'order' | 'general' | 'festival' {
  const val = String(raw || 'general');
  const enumVals = (PushNotification.schema.path('type') as { enumValues?: string[] } | undefined)?.enumValues;
  if (enumVals && enumVals.includes(val)) {
    return val as 'promo' | 'price_drop' | 'order' | 'general' | 'festival';
  }
  if (val === 'festival') return 'promo';
  return ['promo', 'price_drop', 'order', 'general'].includes(val)
    ? (val as 'promo' | 'price_drop' | 'order' | 'general')
    : 'general';
}

export async function POST(req: NextRequest) {
  const auth = await requireAdminAndDb();
  if (!auth.ok) return auth.response;

  try {
    const body = await req.json();

    if (body.action === 'seed') {
      const inserted = await ensurePredefinedMessages();
      return NextResponse.json({ ok: true, inserted });
    }

    if (body.action === 'push') {
      const templateId = String(body.templateId || '').trim();
      const variables =
        body.variables && typeof body.variables === 'object'
          ? (body.variables as Record<string, string>)
          : {};
      const tpl = templateId ? await MessageTemplate.findById(templateId) : null;

      const rawTitle = String(body.title || tpl?.title || 'KSR Coconuts Alert').trim();
      const rawMessage = String(body.message || tpl?.message || '').trim();
      if (!rawMessage) {
        return NextResponse.json({ error: 'Message text is required' }, { status: 400 });
      }

      const title = renderTemplateText(rawTitle, variables);
      const message = renderTemplateText(rawMessage, variables);
      const scheduledAt = body.scheduledAt ? new Date(String(body.scheduledAt)) : null;
      const isFuture = scheduledAt && !Number.isNaN(scheduledAt.getTime()) && scheduledAt > new Date();

      const created = await PushNotification.create({
        title,
        message,
        target: body.target || tpl?.target || 'all',
        type: safePushType(body.type || tpl?.notificationType || 'general'),
        category: tpl?.category || String(body.category || ''),
        trigger: tpl?.trigger || String(body.trigger || ''),
        status: isFuture ? 'scheduled' : 'sent',
        scheduledAt: isFuture ? scheduledAt : null,
        sentBy: auth.session.email,
      });

      if (tpl && !isFuture) {
        tpl.lastSentAt = new Date();
        await tpl.save();
      }

      if (!isFuture) {
        void sendFcmPushNotification({
          title,
          body: message,
          type: created.type === 'festival' ? 'promo' : created.type,
          target: created.target,
        }).catch(() => {});
        notifyResourceChanged('notifications', 'create');
      }
      recordAuditLog({
        actorEmail: auth.session.email,
        actorRole: auth.session.role,
        action: 'create',
        resource: 'notifications',
        resourceId: String(created._id),
        summary: isFuture
          ? `Scheduled notification "${title}" for ${scheduledAt?.toISOString()}`
          : `Pushed notification "${title}"`,
      });

      return NextResponse.json({ item: created }, { status: 201 });
    }

    // Create custom message template
    const category = String(body.category || 'app_announcements') as MessageCategory;
    if (!MESSAGE_CATEGORIES.includes(category)) {
      return NextResponse.json({ error: 'Invalid message category' }, { status: 400 });
    }

    const trigger = String(body.trigger || '').trim();
    const title = String(body.title || '').trim();
    const message = String(body.message || '').trim();
    if (!trigger || !title || !message) {
      return NextResponse.json(
        { error: 'Trigger, title, and message are required' },
        { status: 400 }
      );
    }

    const key =
      String(body.key || '').trim() ||
      `custom_${Date.now()}_${Math.random().toString(36).slice(2, 6)}`;

    const created = await MessageTemplate.create({
      key,
      category,
      trigger,
      title,
      message,
      notificationType: body.notificationType || 'general',
      target: body.target || 'all',
      isCustom: true,
      isActive: body.isActive !== false,
      autoSend: Boolean(body.autoSend),
      scheduleMode: body.scheduleMode || 'immediate',
      scheduleTime: String(body.scheduleTime || '06:00'),
      scheduledAt: body.scheduledAt ? new Date(String(body.scheduledAt)) : null,
    });

    recordAuditLog({
      actorEmail: auth.session.email,
      actorRole: auth.session.role,
      action: 'create',
      resource: 'messages',
      resourceId: String(created._id),
      summary: `Created custom message template "${trigger}"`,
    });

    return NextResponse.json({ item: created }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Failed to process message request';
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
