import { AuditLog, type IAuditLog } from '@/models/AuditLog';

export interface SyncEvent {
  type: 'site_updated' | 'admin_updated';
  resource: string;
  action: string;
  version: number;
  timestamp: string;
}

type SyncListener = (event: SyncEvent) => void;

interface SyncHubState {
  version: number;
  siteDataCache: { payload: unknown; expiresAt: number; version: number } | null;
  listeners: Set<SyncListener>;
}

declare global {
  var _ksrSyncHub: SyncHubState | undefined;
}

const hub: SyncHubState = globalThis._ksrSyncHub ?? {
  version: Date.now(),
  siteDataCache: null,
  listeners: new Set<SyncListener>(),
};

globalThis._ksrSyncHub = hub;

const PUBLIC_SITE_RESOURCES = new Set([
  'products',
  'delivery',
  'gallery',
  'reviews',
  'faqs',
  'festivals',
  'settings',
  'seed',
  'coupons',
  'notifications',
]);

export function getSyncVersion(): number {
  return hub.version;
}

export function getCachedSiteData(): { payload: unknown; version: number } | null {
  if (!hub.siteDataCache) return null;
  if (Date.now() > hub.siteDataCache.expiresAt) {
    hub.siteDataCache = null;
    return null;
  }
  return { payload: hub.siteDataCache.payload, version: hub.siteDataCache.version };
}

export function setCachedSiteData(payload: unknown, ttlMs = 30_000): number {
  hub.siteDataCache = {
    payload,
    version: hub.version,
    expiresAt: Date.now() + ttlMs,
  };
  return hub.version;
}

export function notifyResourceChanged(resource: string, action: string): number {
  hub.version = Date.now();
  const isPublic = PUBLIC_SITE_RESOURCES.has(resource);
  if (isPublic) {
    hub.siteDataCache = null;
  }

  const event: SyncEvent = {
    type: isPublic ? 'site_updated' : 'admin_updated',
    resource,
    action,
    version: hub.version,
    timestamp: new Date().toISOString(),
  };

  for (const listener of hub.listeners) {
    try {
      listener(event);
    } catch {
      // Ignore broken listener; stream cleanup removes closed subscribers
    }
  }

  return hub.version;
}

export function subscribeToSyncEvents(listener: SyncListener): () => void {
  hub.listeners.add(listener);
  return () => {
    hub.listeners.delete(listener);
  };
}

export function recordAuditLog(entry: Omit<IAuditLog, 'createdAt'>): void {
  // Fire-and-forget so mutation latency is unaffected
  void AuditLog.create(entry).catch(() => {
    // Non-fatal if audit log write fails
  });
}
