import mongoose, { Schema, Model } from 'mongoose';

export interface IAdminUser {
  email: string;
  name: string;
  role: 'admin' | 'manager' | 'viewer';
  permissions: string[];
  passwordHash: string;
  isActive: boolean;
  lastLoginAt?: Date;
}

const AdminUserSchema = new Schema<IAdminUser>(
  {
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    name: { type: String, required: true, trim: true },
    role: { type: String, enum: ['admin', 'manager', 'viewer'], default: 'manager' },
    permissions: { type: [String], default: ['overview', 'orders', 'products', 'inquiries'] },
    passwordHash: { type: String, default: '' },
    isActive: { type: Boolean, default: true },
    lastLoginAt: { type: Date },
  },
  { timestamps: true }
);

export const AdminUser: Model<IAdminUser> =
  mongoose.models.AdminUser || mongoose.model<IAdminUser>('AdminUser', AdminUserSchema);
