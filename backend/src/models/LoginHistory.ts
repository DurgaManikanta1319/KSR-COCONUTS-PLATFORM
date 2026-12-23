import mongoose, { Schema, Model } from 'mongoose';

export interface ILoginHistory {
  kind: 'admin' | 'customer';
  email: string;
  phone: string;
  name: string;
  authMethod: 'password' | 'sim_otp' | 'emergency' | 'biometric' | 'otp_guard' | 'logout';
  otpVerified: boolean;
  device: string;
  success: boolean;
  ip: string;
  userAgent: string;
  reason: string;
  createdAt?: Date;
}

const LoginHistorySchema = new Schema<ILoginHistory>(
  {
    kind: { type: String, enum: ['admin', 'customer'], default: 'admin', index: true },
    email: { type: String, required: true, trim: true },
    phone: { type: String, default: '', trim: true, index: true },
    name: { type: String, default: '', trim: true },
    authMethod: {
      type: String,
      enum: ['password', 'sim_otp', 'emergency', 'biometric', 'otp_guard', 'logout'],
      default: 'password',
    },
    otpVerified: { type: Boolean, default: false },
    device: { type: String, default: 'web' },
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
