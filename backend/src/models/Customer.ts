import mongoose, { Schema, Model } from 'mongoose';

export interface ICustomer {
  name: string;
  phone: string;
  email: string;
  address: string;
  pinCode: string;
  segment: 'retail' | 'wholesale' | 'vip';
  totalOrders: number;
  totalSpent: number;
  coinsBalance: number;
  referralCode: string;
  referredBy: string;
  notes: string;
  createdAt?: Date;
}

const CustomerSchema = new Schema<ICustomer>(
  {
    name: { type: String, required: true, trim: true },
    phone: { type: String, required: true, unique: true, trim: true },
    email: { type: String, default: '', trim: true },
    address: { type: String, default: '' },
    pinCode: { type: String, default: '' },
    segment: {
      type: String,
      enum: ['retail', 'wholesale', 'vip'],
      default: 'retail',
    },
    totalOrders: { type: Number, default: 0, min: 0 },
    totalSpent: { type: Number, default: 0, min: 0 },
    coinsBalance: { type: Number, default: 0, min: 0 },
    referralCode: { type: String, default: '', trim: true, uppercase: true },
    referredBy: { type: String, default: '', trim: true, uppercase: true },
    notes: { type: String, default: '' },
  },
  { timestamps: true }
);

CustomerSchema.index({ createdAt: -1 });
CustomerSchema.index({ segment: 1 });

export const Customer: Model<ICustomer> =
  mongoose.models.Customer || mongoose.model<ICustomer>('Customer', CustomerSchema);
