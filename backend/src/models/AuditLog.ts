import mongoose, { Schema, Model } from 'mongoose';

export interface IAuditLog {
  actorEmail: string;
  actorRole: string;
  action: 'create' | 'update' | 'delete' | 'seed' | 'settings_update';
  resource: string;
  resourceId: string;
  summary: string;
  createdAt?: Date;
}

const AuditLogSchema = new Schema<IAuditLog>(
  {
    actorEmail: { type: String, required: true, trim: true },
    actorRole: { type: String, default: 'admin' },
    action: {
      type: String,
      enum: ['create', 'update', 'delete', 'seed', 'settings_update'],
      required: true,
    },
    resource: { type: String, required: true, index: true },
    resourceId: { type: String, default: '' },
    summary: { type: String, default: '' },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

AuditLogSchema.index({ createdAt: -1 });
AuditLogSchema.index({ createdAt: 1 }, { expireAfterSeconds: 60 * 60 * 24 * 90 });

export const AuditLog: Model<IAuditLog> =
  mongoose.models.AuditLog || mongoose.model<IAuditLog>('AuditLog', AuditLogSchema);
