import { connectToDatabase, isMongoConfigured } from '@/lib/mongodb';
import { runAutoNotificationDispatcher } from '@/messaging/auto-dispatcher';

const globalForCron = globalThis as unknown as {
  __ksrNotificationCronTimer?: ReturnType<typeof setInterval>;
};

/**
 * Starts a lightweight 60-second background interval in Node.js server mode
 * so scheduled and daily_time notifications dispatch automatically when their
 * target time is reached without waiting for user traffic.
 */
export function startBackgroundNotificationCron(): void {
  if (globalForCron.__ksrNotificationCronTimer) return;
  if (typeof setInterval === 'undefined') return;

  globalForCron.__ksrNotificationCronTimer = setInterval(() => {
    if (!isMongoConfigured()) return;
    void connectToDatabase()
      .then(() => runAutoNotificationDispatcher(true))
      .catch(() => {});
  }, 60_000);

  // Do not keep Node process alive solely for this background interval.
  if (typeof globalForCron.__ksrNotificationCronTimer.unref === 'function') {
    globalForCron.__ksrNotificationCronTimer.unref();
  }
}
