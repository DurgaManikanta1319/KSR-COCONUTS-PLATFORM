import mongoose, { Schema, Model } from 'mongoose';

export interface IPriceHistory {
  productId: string;
  productName: string;
  oldPrice: string;
  newPrice: string;
  oldRetailPrice: number;
  newRetailPrice: number;
  oldWholesalePrice: number;
  newWholesalePrice: number;
  reason: string;
  changedBy: string;
  createdAt?: Date;
}

const PriceHistorySchema = new Schema<IPriceHistory>(
  {
    productId: { type: String, required: true, index: true },
    productName: { type: String, required: true },
    oldPrice: { type: String, default: '' },
    newPrice: { type: String, required: true },
    oldRetailPrice: { type: Number, default: 0 },
    newRetailPrice: { type: Number, default: 0 },
    oldWholesalePrice: { type: Number, default: 0 },
    newWholesalePrice: { type: Number, default: 0 },
    reason: { type: String, default: 'Manual price update' },
    changedBy: { type: String, default: 'admin' },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

PriceHistorySchema.index({ createdAt: -1 });

export const PriceHistory: Model<IPriceHistory> =
  mongoose.models.PriceHistory || mongoose.model<IPriceHistory>('PriceHistory', PriceHistorySchema);
