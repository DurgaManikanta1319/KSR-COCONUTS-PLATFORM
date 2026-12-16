import mongoose, { Schema, Model } from 'mongoose';

export interface ILoginHistory {
  email: string;
  success: boolean;
  ip: string;
  userAgent: string;
  reason: string;
  createdAt?: Date;
}

const LoginHistorySchema = new Schema<ILoginHistory>(
  {
    email: { type: String, required: true, trim: true },
    success: { type: Boolean, required: true },
    ip: { type: String, default: 'unknown' },
    userAgent: { type: String, default: '' },
    reason: { type: String, default: '' },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

LoginHistorySchema.index({ createdAt: -1 });
LoginHistorySchema.index({ createdAt: 1 }, { expireAfterSeconds: 60 * 60 * 24 * 90 });

export const LoginHistory: Model<ILoginHistory> =
  mongoose.models.LoginHistory ||
  mongoose.model<ILoginHistory>('LoginHistory', LoginHistorySchema);
