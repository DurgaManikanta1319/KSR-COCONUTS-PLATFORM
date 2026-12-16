'use client';

import React, { useEffect, useState, useCallback } from 'react';
import { ShieldCheck, UserPlus, Trash2, Activity, KeyRound } from 'lucide-react';
import { apiFetch } from '@/lib/api-client';

interface AdminUserDoc {
  _id: string;
  name: string;
  email: string;
  role: 'admin' | 'manager' | 'viewer';
  permissions: string[];
  isActive: boolean;
  lastLoginAt?: string;
}

interface AuditLogDoc {
  _id: string;
  actorEmail: string;
  action: string;
  resource: string;
  summary: string;
  createdAt: string;
}

interface LoginHistoryDoc {
  _id: string;
  email: string;
  success: boolean;
  ip: string;
  reason: string;
  createdAt: string;
}

export default function AdminSecurityPage() {
  const [users, setUsers] = useState<AdminUserDoc[]>([]);
  const [auditLogs, setAuditLogs] = useState<AuditLogDoc[]>([]);
  const [loginHistory, setLoginHistory] = useState<LoginHistoryDoc[]>([]);
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [role, setRole] = useState<'admin' | 'manager' | 'viewer'>('manager');
  const [permissionsText, setPermissionsText] = useState('overview, orders, products, inquiries');
  const [msg, setMsg] = useState('');
  const [error, setError] = useState('');

  const load = useCallback(async (signal?: AbortSignal) => {
    try {
      const data = await apiFetch<{
        users: AdminUserDoc[];
        auditLogs: AuditLogDoc[];
        loginHistory: LoginHistoryDoc[];
      }>('/api/admin/security', { signal });
      setUsers(data.users || []);
      setAuditLogs(data.auditLogs || []);
      setLoginHistory(data.loginHistory || []);
      setError('');
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') return;
      setError(err instanceof Error ? err.message : 'Failed to load security data');
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    void Promise.resolve().then(() => load(controller.signal));
    return () => controller.abort();
  }, [load]);

  const handleCreateUser = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setMsg('');
    const permissions = permissionsText.split(',').map((s) => s.trim()).filter(Boolean);
    try {
      const data = await apiFetch<{ item: AdminUserDoc }>('/api/admin/security', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name, email, password, role, permissions }),
      });
      setUsers((prev) => [data.item, ...prev]);
      setName('');
      setEmail('');
      setPassword('');
      setMsg(`Admin user ${data.item.email} created.`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create user');
    }
  };

  const toggleUserActive = async (u: AdminUserDoc) => {
    try {
      const data = await apiFetch<{ item: AdminUserDoc }>(`/api/admin/security/${u._id}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ isActive: !u.isActive }),
      });
      setUsers((prev) => prev.map((x) => (x._id === u._id ? data.item : x)));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update user');
    }
  };

  const deleteUser = async (id: string) => {
    if (!confirm('Remove this admin user?')) return;
    try {
      await apiFetch(`/api/admin/security/${id}`, { method: 'DELETE' });
      setUsers((prev) => prev.filter((x) => x._id !== id));
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Delete failed');
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-white flex items-center gap-2">
          <ShieldCheck className="w-6 h-6 text-emerald-400" />
          Admin Security &amp; RBAC
        </h1>
        <p className="text-sm text-neutral-400 mt-1">
          Manage role-based admin accounts, permissions, activity audit logs, and login history.
        </p>
      </div>

      {error && <div className="p-3.5 rounded-xl bg-red-500/10 border border-red-500/30 text-red-300 text-sm">{error}</div>}
      {msg && <div className="p-3.5 rounded-xl bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-sm">{msg}</div>}

      <form onSubmit={handleCreateUser} className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/20 space-y-3">
        <h2 className="text-sm font-bold text-white flex items-center gap-2">
          <UserPlus className="w-4 h-4 text-emerald-400" /> Add Admin / Staff Account
        </h2>
        <div className="grid grid-cols-1 md:grid-cols-4 gap-3">
          <input required value={name} onChange={(e) => setName(e.target.value)} placeholder="Full Name" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
          <input required type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="Email" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
          <input required type="password" minLength={6} value={password} onChange={(e) => setPassword(e.target.value)} placeholder="Password (min 6 chars)" className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
          <select value={role} onChange={(e) => setRole(e.target.value as 'admin' | 'manager' | 'viewer')} className="px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white">
            <option value="manager">Manager</option>
            <option value="viewer">Viewer</option>
            <option value="admin">Admin</option>
          </select>
        </div>
        <div className="flex flex-col sm:flex-row gap-3">
          <input value={permissionsText} onChange={(e) => setPermissionsText(e.target.value)} placeholder="Permissions (comma separated)" className="flex-1 px-3 py-2 rounded-xl bg-black/30 border border-white/10 text-sm text-white" />
          <button type="submit" className="px-4 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-sm font-semibold cursor-pointer">
            Create User
          </button>
        </div>
      </form>

      {/* Users List */}
      <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
        <h2 className="text-sm font-bold text-white">Role-Based Accounts</h2>
        {users.length === 0 ? (
          <p className="text-xs text-neutral-400">Only the primary .env admin account is active. Add staff accounts above.</p>
        ) : (
          <div className="space-y-2">
            {users.map((u) => (
              <div key={u._id} className="p-3 rounded-xl bg-black/25 border border-white/5 flex items-center justify-between text-xs">
                <div>
                  <span className="font-semibold text-white">{u.name}</span>
                  <span className="text-neutral-400 ml-2">{u.email}</span>
                  <span className="ml-2 uppercase px-2 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300">{u.role}</span>
                  <div className="text-neutral-500 mt-0.5">Permissions: {(u.permissions || []).join(', ')}</div>
                </div>
                <div className="flex items-center gap-2">
                  <button onClick={() => void toggleUserActive(u)} className={`px-2 py-1 rounded-lg cursor-pointer ${u.isActive ? 'bg-emerald-500/15 text-emerald-300' : 'bg-red-500/15 text-red-300'}`}>
                    {u.isActive ? 'Active' : 'Disabled'}
                  </button>
                  <button onClick={() => void deleteUser(u._id)} className="p-1.5 text-red-400 hover:bg-red-500/10 rounded-lg cursor-pointer">
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Audit & Login History */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
          <h2 className="text-sm font-bold text-white flex items-center gap-2">
            <Activity className="w-4 h-4 text-emerald-400" /> Admin Activity Logs
          </h2>
          <div className="space-y-2 max-h-72 overflow-y-auto">
            {auditLogs.map((log) => (
              <div key={log._id} className="p-2.5 rounded-xl bg-black/25 border border-white/5 text-xs">
                <div className="flex justify-between">
                  <span className="text-white font-medium">{log.summary}</span>
                  <span className="text-neutral-500">{new Date(log.createdAt).toLocaleTimeString()}</span>
                </div>
                <div className="text-[11px] text-neutral-400">{log.actorEmail} • {log.resource}</div>
              </div>
            ))}
          </div>
        </div>

        <div className="p-5 rounded-2xl bg-[#0b1911] border border-emerald-500/15 space-y-3">
          <h2 className="text-sm font-bold text-white flex items-center gap-2">
            <KeyRound className="w-4 h-4 text-emerald-400" /> Login History
          </h2>
          <div className="space-y-2 max-h-72 overflow-y-auto">
            {loginHistory.map((h) => (
              <div key={h._id} className="p-2.5 rounded-xl bg-black/25 border border-white/5 text-xs flex justify-between items-center">
                <div>
                  <span className="text-white font-medium">{h.email}</span>
                  <div className="text-[11px] text-neutral-400">{h.ip} • {h.reason}</div>
                </div>
                <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${h.success ? 'bg-emerald-500/15 text-emerald-300' : 'bg-red-500/15 text-red-300'}`}>
                  {h.success ? 'SUCCESS' : 'FAILED'}
                </span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
