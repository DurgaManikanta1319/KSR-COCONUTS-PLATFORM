'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Clock,
  Edit3,
  Plus,
  RefreshCw,
  Search,
  Send,
  Sparkles,
  Trash2,
  X,
  Eye,
} from 'lucide-react';
import { apiFetch } from '@/lib/api-client';
import AndroidNotificationPreviewModal from '@/components/admin/AndroidNotificationPreviewModal';

interface MessageTemplateDoc {
  _id: string;
  key: string;
  category: string;
  trigger: string;
  title: string;
  message: string;
  notificationType: 'promo' | 'price_drop' | 'order' | 'general' | 'festival';
  target: 'all' | 'website' | 'app';
  isCustom: boolean;
  isActive: boolean;
  autoSend: boolean;
  scheduleMode: 'immediate' | 'daily_time' | 'scheduled_datetime';
  scheduleTime: string;
  scheduledAt?: string | null;
  lastSentAt?: string | null;
}

interface CategoryInfo {
  id: string;
  label: string;
}

function extractPlaceholders(text: string): string[] {
  const matches = text.match(/\{([a-zA-Z0-9_]+)\}/g) || [];
  return Array.from(new Set(matches.map((m) => m.slice(1, -1))));
}

export default function AdminMessagesPage() {
  const [items, setItems] = useState<MessageTemplateDoc[]>([]);
  const [categories, setCategories] = useState<CategoryInfo[]>([]);
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [statusMsg, setStatusMsg] = useState('');

  // Create / Edit modal state
  const [editorOpen, setEditorOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState({
    category: 'festival_greetings',
    trigger: '',
    title: '',
    message: '',
    notificationType: 'general' as MessageTemplateDoc['notificationType'],
    target: 'all' as MessageTemplateDoc['target'],
    autoSend: false,
    scheduleMode: 'immediate' as MessageTemplateDoc['scheduleMode'],
    scheduleTime: '06:00',
    scheduledAt: '',
  });

  // Push / Schedule modal state
  const [pushTarget, setPushTarget] = useState<MessageTemplateDoc | null>(null);
  const [pushVars, setPushVars] = useState<Record<string, string>>({});
  const [pushScheduleAt, setPushScheduleAt] = useState('');
  const [pushPreviewOpen, setPushPreviewOpen] = useState(false);

  const resolvePreviewText = (raw: string) => {
    let out = raw;
    for (const [k, v] of Object.entries(pushVars)) {
      if (v.trim()) {
        out = out.replace(new RegExp(`\\{${k}\\}`, 'g'), v.trim());
      }
    }
    return out;
  };
  const [pushing, setPushing] = useState(false);

  const loadMessages = useCallback(async () => {
    setLoading(true);
    try {
      const res = await apiFetch<{ items: MessageTemplateDoc[]; categories: CategoryInfo[] }>(
        '/api/admin/messages'
      );
      setItems(res.items || []);
      setCategories(res.categories || []);
      setError('');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load message library');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadMessages();
  }, [loadMessages]);

  const filtered = useMemo(() => {
    return items.filter((item) => {
      if (selectedCategory !== 'all' && item.category !== selectedCategory) return false;
      if (!search.trim()) return true;
      const q = search.toLowerCase();
      return (
        item.trigger.toLowerCase().includes(q) ||
        item.title.toLowerCase().includes(q) ||
        item.message.toLowerCase().includes(q)
      );
    });
  }, [items, selectedCategory, search]);

  const openCreate = () => {
    setEditingId(null);
    setForm({
      category: selectedCategory === 'all' ? 'app_announcements' : selectedCategory,
      trigger: '',
      title: '',
      message: '',
      notificationType: 'general',
      target: 'all',
      autoSend: false,
      scheduleMode: 'immediate',
      scheduleTime: '06:00',
      scheduledAt: '',
    });
    setEditorOpen(true);
  };

  const openEdit = (doc: MessageTemplateDoc) => {
    setEditingId(doc._id);
    setForm({
      category: doc.category,
      trigger: doc.trigger,
      title: doc.title,
      message: doc.message,
      notificationType: doc.notificationType,
      target: doc.target,
      autoSend: doc.autoSend,
      scheduleMode: doc.scheduleMode,
      scheduleTime: doc.scheduleTime || '06:00',
      scheduledAt: doc.scheduledAt ? doc.scheduledAt.slice(0, 16) : '',
    });
    setEditorOpen(true);
  };

  const saveTemplate = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      const payload = {
        ...form,
        scheduledAt: form.scheduledAt ? new Date(form.scheduledAt).toISOString() : null,
      };
      if (editingId) {
        await apiFetch(`/api/admin/messages/${editingId}`, {
          method: 'PATCH',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(payload),
        });
        setStatusMsg('Message template updated.');
      } else {
        await apiFetch('/api/admin/messages', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(payload),
        });
        setStatusMsg('Custom message template created.');
      }
      setEditorOpen(false);
      await loadMessages();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to save template');
    }
  };

  const toggleAutoSend = async (doc: MessageTemplateDoc) => {
    try {
      await apiFetch(`/api/admin/messages/${doc._id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ autoSend: !doc.autoSend }),
      });
      await loadMessages();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to toggle auto-send');
    }
  };

  const deleteTemplate = async (id: string) => {
    try {
      await apiFetch(`/api/admin/messages/${id}`, { method: 'DELETE' });
      setStatusMsg('Template deleted.');
      await loadMessages();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to delete');
    }
  };

  const openPushModal = (doc: MessageTemplateDoc) => {
    const keys = extractPlaceholders(`${doc.title} ${doc.message}`);
    const initial: Record<string, string> = {};
    for (const k of keys) initial[k] = '';
    setPushVars(initial);
    setPushScheduleAt('');
    setPushTarget(doc);
  };

  const sendPush = (e: React.FormEvent) => {
    e.preventDefault();
    if (!pushTarget) return;
    setPushPreviewOpen(true);
  };

  const confirmAndSendPush = async () => {
    if (!pushTarget) return;
    setPushing(true);
    try {
      await apiFetch('/api/admin/messages', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          action: 'push',
          templateId: pushTarget._id,
          variables: pushVars,
          scheduledAt: pushScheduleAt ? new Date(pushScheduleAt).toISOString() : null,
        }),
      });
      setStatusMsg(
        pushScheduleAt
          ? `Scheduled "${pushTarget.trigger}" notification.`
          : `Pushed "${pushTarget.trigger}" notification live!`
      );
      setPushPreviewOpen(false);
      setPushTarget(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to push notification');
    } finally {
      setPushing(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-white">Message Library &amp; Auto-Alerts</h1>
          <p className="text-sm text-neutral-400 mt-1">
            Predefined 11-category KSR Coconuts message templates, custom messages, and auto-timed push alerts.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <button
            type="button"
            onClick={async () => {
              try {
                const res = await apiFetch<{ dispatched: number }>('/api/cron/notifications', {
                  method: 'POST',
                });
                setStatusMsg(
                  `Auto-alert cron ran: ${res.dispatched} due notification(s) dispatched.`
                );
                void loadMessages();
              } catch (err) {
                setError(err instanceof Error ? err.message : 'Cron check failed');
              }
            }}
            className="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl bg-amber-500/15 hover:bg-amber-500/25 border border-amber-500/30 text-sm font-semibold text-amber-300 cursor-pointer"
          >
            <Clock className="w-4 h-4" />
            <span>Run Cron Now</span>
          </button>
          <button
            onClick={() => void loadMessages()}
            className="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl bg-white/5 hover:bg-white/10 text-sm text-neutral-200 cursor-pointer"
          >
            <RefreshCw className="w-4 h-4" />
            <span>Refresh</span>
          </button>
          <button
            onClick={openCreate}
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white cursor-pointer"
          >
            <Plus className="w-4 h-4" />
            <span>Add Custom Message</span>
          </button>
        </div>
      </div>

      {error && (
        <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">
          {error}
        </div>
      )}
      {statusMsg && (
        <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">
          {statusMsg}
        </div>
      )}

      {/* Search & Category Filters */}
      <div className="space-y-3">
        <div className="relative">
          <Search className="w-4 h-4 text-neutral-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search trigger, title, or message..."
            className="w-full pl-10 pr-4 py-2.5 rounded-xl bg-[#0b1911] border border-white/10 text-sm text-white"
          />
        </div>

        <div className="flex flex-wrap gap-2">
          <button
            onClick={() => setSelectedCategory('all')}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold cursor-pointer ${
              selectedCategory === 'all'
                ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/40'
                : 'bg-white/5 text-neutral-400 hover:text-white'
            }`}
          >
            All ({items.length})
          </button>
          {categories.map((cat) => (
            <button
              key={cat.id}
              onClick={() => setSelectedCategory(cat.id)}
              className={`px-3 py-1.5 rounded-xl text-xs font-semibold cursor-pointer ${
                selectedCategory === cat.id
                  ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/40'
                  : 'bg-white/5 text-neutral-400 hover:text-white'
              }`}
            >
              {cat.label}
            </button>
          ))}
        </div>
      </div>

      {/* Templates List */}
      {loading ? (
        <div className="text-sm text-neutral-400 py-8">Loading MongoDB message library...</div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {filtered.map((doc) => (
            <div
              key={doc._id}
              className="p-4 rounded-2xl bg-[#0b1911] border border-emerald-500/15 flex flex-col justify-between gap-3"
            >
              <div>
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <div className="flex items-center gap-2 flex-wrap">
                      <span className="text-sm font-bold text-white">{doc.trigger}</span>
                      {doc.isCustom && (
                        <span className="text-[10px] px-2 py-0.5 rounded-full bg-sky-500/15 text-sky-300 border border-sky-500/30">
                          CUSTOM
                        </span>
                      )}
                      {doc.autoSend && (
                        <span className="text-[10px] px-2 py-0.5 rounded-full bg-amber-500/15 text-amber-300 border border-amber-500/30 inline-flex items-center gap-1">
                          <Clock className="w-3 h-3" />
                          {doc.scheduleMode === 'daily_time'
                            ? `Daily ${doc.scheduleTime}`
                            : doc.scheduleMode === 'scheduled_datetime' && doc.scheduledAt
                              ? new Date(doc.scheduledAt).toLocaleString()
                              : 'Auto'}
                        </span>
                      )}
                    </div>
                    <div className="text-xs text-emerald-400 mt-0.5">{doc.title}</div>
                  </div>

                  <label className="inline-flex items-center gap-1.5 text-[11px] text-neutral-300 cursor-pointer">
                    <input
                      type="checkbox"
                      checked={doc.autoSend}
                      onChange={() => void toggleAutoSend(doc)}
                    />
                    <span>Auto</span>
                  </label>
                </div>

                <p className="text-xs text-neutral-300 mt-2.5 leading-relaxed">{doc.message}</p>
              </div>

              <div className="flex items-center justify-between pt-2 border-t border-white/5">
                <span className="text-[11px] text-neutral-500 uppercase">
                  {doc.category.replace('_', ' ')} • {doc.target}
                </span>
                <div className="flex items-center gap-1.5">
                  <button
                    onClick={() => openPushModal(doc)}
                    className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-xs font-semibold text-white cursor-pointer"
                  >
                    <Send className="w-3.5 h-3.5" />
                    <span>Push</span>
                  </button>
                  <button
                    onClick={() => openEdit(doc)}
                    className="p-1.5 rounded-lg text-neutral-300 hover:bg-white/10 cursor-pointer"
                    title="Edit"
                  >
                    <Edit3 className="w-3.5 h-3.5" />
                  </button>
                  <button
                    onClick={() => void deleteTemplate(doc._id)}
                    className="p-1.5 rounded-lg text-red-400 hover:bg-red-500/10 cursor-pointer"
                    title="Delete"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Create / Edit Template Modal */}
      {editorOpen && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <form
            onSubmit={saveTemplate}
            className="w-full max-w-lg rounded-2xl bg-[#0c1b12] border border-emerald-500/25 p-6 space-y-4 max-h-[90vh] overflow-y-auto"
          >
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-bold text-white">
                {editingId ? 'Edit Message Template' : 'Create Custom Message'}
              </h2>
              <button type="button" onClick={() => setEditorOpen(false)} className="text-neutral-400 hover:text-white">
                <X className="w-5 h-5" />
              </button>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Category</label>
                <select
                  value={form.category}
                  onChange={(e) => setForm({ ...form, category: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                >
                  {categories.map((c) => (
                    <option key={c.id} value={c.id}>
                      {c.label}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Trigger / Occasion *</label>
                <input
                  required
                  value={form.trigger}
                  onChange={(e) => setForm({ ...form, trigger: e.target.value })}
                  placeholder="e.g. Sankranti or Flash Sale"
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
            </div>

            <div>
              <label className="block text-xs text-neutral-400 mb-1">Notification Title *</label>
              <input
                required
                value={form.title}
                onChange={(e) => setForm({ ...form, title: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>

            <div>
              <label className="block text-xs text-neutral-400 mb-1">Message Body *</label>
              <textarea
                required
                rows={3}
                value={form.message}
                onChange={(e) => setForm({ ...form, message: e.target.value })}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Target</label>
                <select
                  value={form.target}
                  onChange={(e) => setForm({ ...form, target: e.target.value as MessageTemplateDoc['target'] })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                >
                  <option value="all">All (App + Web)</option>
                  <option value="app">Flutter App Only</option>
                  <option value="website">Website Only</option>
                </select>
              </div>
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Auto-Timing Mode</label>
                <select
                  value={form.scheduleMode}
                  onChange={(e) =>
                    setForm({ ...form, scheduleMode: e.target.value as MessageTemplateDoc['scheduleMode'] })
                  }
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                >
                  <option value="immediate">Manual / Immediate</option>
                  <option value="daily_time">Daily at Time (IST)</option>
                  <option value="scheduled_datetime">Specific Date &amp; Time</option>
                </select>
              </div>
            </div>

            {form.scheduleMode === 'daily_time' && (
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Daily Time (HH:MM IST)</label>
                <input
                  type="time"
                  value={form.scheduleTime}
                  onChange={(e) => setForm({ ...form, scheduleTime: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
            )}

            {form.scheduleMode === 'scheduled_datetime' && (
              <div>
                <label className="block text-xs text-neutral-400 mb-1">Scheduled Date &amp; Time</label>
                <input
                  type="datetime-local"
                  value={form.scheduledAt}
                  onChange={(e) => setForm({ ...form, scheduledAt: e.target.value })}
                  className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                />
              </div>
            )}

            <label className="inline-flex items-center gap-2 text-sm text-neutral-200 cursor-pointer">
              <input
                type="checkbox"
                checked={form.autoSend}
                onChange={(e) => setForm({ ...form, autoSend: e.target.checked })}
              />
              <span>Enable Auto-Timing Push</span>
            </label>

            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setEditorOpen(false)}
                className="px-4 py-2 rounded-xl bg-white/10 text-sm text-neutral-200"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white"
              >
                <Sparkles className="w-4 h-4" />
                <span>{editingId ? 'Save Changes' : 'Create Message'}</span>
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Push / Schedule Modal */}
      {pushTarget && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <form
            onSubmit={sendPush}
            className="w-full max-w-md rounded-2xl bg-[#0c1b12] border border-emerald-500/25 p-6 space-y-4"
          >
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-bold text-white">Push: {pushTarget.trigger}</h2>
              <button type="button" onClick={() => setPushTarget(null)} className="text-neutral-400 hover:text-white">
                <X className="w-5 h-5" />
              </button>
            </div>

            <p className="text-xs text-neutral-300 bg-black/30 p-3 rounded-xl border border-white/5">
              {pushTarget.message}
            </p>

            {Object.keys(pushVars).length > 0 && (
              <div className="space-y-2">
                <div className="text-xs font-semibold text-emerald-400">Fill Placeholders (optional)</div>
                {Object.keys(pushVars).map((k) => (
                  <input
                    key={k}
                    placeholder={`{${k}}`}
                    value={pushVars[k]}
                    onChange={(e) => setPushVars({ ...pushVars, [k]: e.target.value })}
                    className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
                  />
                ))}
              </div>
            )}

            <div>
              <label className="block text-xs text-neutral-400 mb-1">
                Schedule for Later (leave empty to push immediately)
              </label>
              <input
                type="datetime-local"
                value={pushScheduleAt}
                onChange={(e) => setPushScheduleAt(e.target.value)}
                className="w-full px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white"
              />
            </div>

            <div className="flex flex-wrap justify-end gap-2">
              <button
                type="button"
                onClick={() => setPushTarget(null)}
                className="px-4 py-2 rounded-xl bg-white/10 text-sm text-neutral-200"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={() => setPushPreviewOpen(true)}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-white/10 hover:bg-white/15 text-sm font-semibold text-white"
              >
                <Eye className="w-4 h-4" />
                <span>Preview</span>
              </button>
              <button
                type="submit"
                disabled={pushing}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-sm font-semibold text-white disabled:opacity-50"
              >
                <Send className="w-4 h-4" />
                <span>{pushScheduleAt ? 'Preview & Schedule' : 'Preview & Push'}</span>
              </button>
            </div>
          </form>
        </div>
      )}

      {pushTarget && (
        <AndroidNotificationPreviewModal
          open={pushPreviewOpen}
          title={resolvePreviewText(pushTarget.title)}
          message={resolvePreviewText(pushTarget.message)}
          confirmLabel={pushScheduleAt ? 'Confirm & Schedule' : 'Confirm & Push Now'}
          sending={pushing}
          onClose={() => setPushPreviewOpen(false)}
          onConfirm={confirmAndSendPush}
        />
      )}
    </div>
  );
}
