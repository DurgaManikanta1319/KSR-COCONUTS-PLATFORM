import mongoose, { Schema, Model } from 'mongoose';

export interface IDeliveryZone {
  key: string;
  name: { en: string; te: string };
  distance: string;
  baseFee: number;
  freeQty: number;
  minOrderValue: number;
  pinCodes: string[];
  timeRange: string;
  truckTime: string;
  isActive: boolean;
  sortOrder: number;
}

const DeliveryZoneSchema = new Schema<IDeliveryZone>(
  {
    key: { type: String, required: true, unique: true, trim: true },
    name: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    distance: { type: String, required: true },
    baseFee: { type: Number, required: true, min: 0 },
    freeQty: { type: Number, required: true, min: 1 },
    minOrderValue: { type: Number, default: 0, min: 0 },
    pinCodes: { type: [String], default: [] },
    timeRange: { type: String, required: true },
    truckTime: { type: String, required: true },
    isActive: { type: Boolean, default: true },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

DeliveryZoneSchema.index({ isActive: 1, sortOrder: 1, createdAt: 1 });

export const DeliveryZone: Model<IDeliveryZone> =
  mongoose.models.DeliveryZone || mongoose.model<IDeliveryZone>('DeliveryZone', DeliveryZoneSchema);
