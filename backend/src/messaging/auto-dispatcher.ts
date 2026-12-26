import { MessageTemplate } from '@/models/MessageTemplate';
import { PushNotification } from '@/models/PushNotification';
import { sendFcmPushNotification } from '@/lib/fcm';
import { notifyResourceChanged } from '@/lib/site-sync';
import { startBackgroundNotificationCron } from '@/lib/cron-scheduler';
import { PREDEFINED_MESSAGES } from './predefined-templates';

let lastDispatchMs = 0;
let dispatchInFlight: Promise<number> | null = null;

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

/**
 * Replaces `{placeholder}` tokens in a template string with supplied values.
 */
export function renderTemplateText(
  template: string,
  variables: Record<string, string> = {}
): string {
  return template.replace(/\{([a-zA-Z0-9_]+)\}/g, (match, key) => {
    const val = variables[key];
    return val !== undefined && val.trim() !== '' ? val : match;
  });
}

/**
 * Ensures all predefined KSR Coconuts message templates exist in MongoDB.
 */
export async function ensurePredefinedMessages(): Promise<number> {
  const existingKeys = new Set(
    (await MessageTemplate.find().select('key').lean()).map((d) => d.key)
  );
  const missing = PREDEFINED_MESSAGES.filter((m) => !existingKeys.has(m.key));
  if (missing.length === 0) return 0;

  await MessageTemplate.insertMany(
    missing.map((m) => ({
      ...m,
      isCustom: false,
      isActive: true,
      autoSend: m.autoSend ?? false,
      scheduleMode: m.scheduleMode ?? 'immediate',
      scheduleTime: m.scheduleTime ?? '06:00',
    })),
    { ordered: false }
  ).catch(() => {});

  return missing.length;
}

function getIstParts(date: Date): { dateKey: string; hhmm: string } {
  const istMs = date.getTime() + 5.5 * 60 * 60 * 1000;
  const ist = new Date(istMs);
  const yyyy = ist.getUTCFullYear();
  const mm = String(ist.getUTCMonth() + 1).padStart(2, '0');
  const dd = String(ist.getUTCDate()).padStart(2, '0');
  const hh = String(ist.getUTCHours()).padStart(2, '0');
  const min = String(ist.getUTCMinutes()).padStart(2, '0');
  return { dateKey: `${yyyy}-${mm}-${dd}`, hhmm: `${hh}:${min}` };
}

/**
 * Dispatches any scheduled PushNotifications or auto-timed MessageTemplates
 * whose scheduled time has arrived. Throttled to run at most once every 25s.
 */
export async function runAutoNotificationDispatcher(force = false): Promise<number> {
  startBackgroundNotificationCron();
  if (dispatchInFlight) return dispatchInFlight;

  const nowMs = Date.now();
  if (!force && nowMs - lastDispatchMs < 25_000) return 0;
  lastDispatchMs = nowMs;

  dispatchInFlight = _runDispatcherInternal(nowMs).finally(() => {
    dispatchInFlight = null;
  });
  return dispatchInFlight;
}

async function _runDispatcherInternal(nowMs: number): Promise<number> {
  const now = new Date(nowMs);
  let dispatched = 0;

  try {
    // 1. Atomically claim and promote scheduled PushNotifications whose time has arrived
    while (true) {
      const notif = await PushNotification.findOneAndUpdate(
        { status: 'scheduled', scheduledAt: { $lte: now } },
        { $set: { status: 'sent' } },
        { new: true }
      );
      if (!notif) break;

      void sendFcmPushNotification({
        title: notif.title,
        body: notif.message,
        type: notif.type === 'festival' ? 'promo' : notif.type,
        target: notif.target,
      }).catch(() => {});
      dispatched++;
    }

    // 2. Check MessageTemplates with autoSend enabled using atomic MongoDB claims
    const autoTemplates = await MessageTemplate.find({
      isActive: true,
      autoSend: true,
    }).lean();

    const istNow = getIstParts(now);
    const istOffsetMs = 5.5 * 60 * 60 * 1000;
    const istDate = new Date(nowMs + istOffsetMs);
    const startOfIstDayUtc = new Date(
      Date.UTC(istDate.getUTCFullYear(), istDate.getUTCMonth(), istDate.getUTCDate()) - istOffsetMs
    );

    for (const tpl of autoTemplates) {
      if (tpl.scheduleMode === 'scheduled_datetime' && tpl.scheduledAt) {
        if (tpl.scheduledAt <= now) {
          const claimed = await MessageTemplate.findOneAndUpdate(
            {
              _id: tpl._id,
              isActive: true,
              autoSend: true,
              scheduleMode: 'scheduled_datetime',
              scheduledAt: { $lte: now },
            },
            { $set: { lastSentAt: now, autoSend: false } },
            { new: true }
          );
          if (!claimed) continue;

          await PushNotification.create({
            title: claimed.title,
            message: claimed.message,
            target: claimed.target,
            type: safePushType(claimed.notificationType),
            category: claimed.category,
            trigger: claimed.trigger,
            status: 'sent',
            sentBy: 'auto-scheduler',
          });
          void sendFcmPushNotification({
            title: claimed.title,
            body: claimed.message,
            type: safePushType(claimed.notificationType) === 'festival' ? 'promo' : safePushType(claimed.notificationType),
            target: claimed.target,
          }).catch(() => {});
          dispatched++;
        }
      } else if (tpl.scheduleMode === 'daily_time' && tpl.scheduleTime) {
        const lastIst = tpl.lastSentAt ? getIstParts(tpl.lastSentAt).dateKey : '';
        if (lastIst !== istNow.dateKey && istNow.hhmm >= tpl.scheduleTime) {
          const claimed = await MessageTemplate.findOneAndUpdate(
            {
              _id: tpl._id,
              isActive: true,
              autoSend: true,
              scheduleMode: 'daily_time',
              $or: [
                { lastSentAt: null },
                { lastSentAt: { $exists: false } },
                { lastSentAt: { $lt: startOfIstDayUtc } },
              ],
            },
            { $set: { lastSentAt: now } },
            { new: true }
          );
          if (!claimed) continue;

          await PushNotification.create({
            title: claimed.title,
            message: claimed.message,
            target: claimed.target,
            type: safePushType(claimed.notificationType),
            category: claimed.category,
            trigger: claimed.trigger,
            status: 'sent',
            sentBy: 'auto-daily',
          });
          void sendFcmPushNotification({
            title: claimed.title,
            body: claimed.message,
            type: safePushType(claimed.notificationType) === 'festival' ? 'promo' : safePushType(claimed.notificationType),
            target: claimed.target,
          }).catch(() => {});
          dispatched++;
        }
      }
    }

    if (dispatched > 0) {
      notifyResourceChanged('notifications', 'create');
    }
  } catch {
    // Non-fatal background check
  }

  return dispatched;
}
