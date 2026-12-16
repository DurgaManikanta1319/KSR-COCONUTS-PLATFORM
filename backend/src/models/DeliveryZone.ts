import mongoose, { Schema, Model } from 'mongoose';

export interface IDeliveryZone {
  key: string;
  name: { en: string; te: string };
  distance: string;
  baseFee: number;
  freeQty: number;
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
    timeRange: { type: String, required: true },
    truckTime: { type: String, required: true },
    isActive: { type: Boolean, default: true },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

export const DeliveryZone: Model<IDeliveryZone> =
  mongoose.models.DeliveryZone || mongoose.model<IDeliveryZone>('DeliveryZone', DeliveryZoneSchema);
