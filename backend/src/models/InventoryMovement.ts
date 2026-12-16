import mongoose, { Schema, Model } from 'mongoose';

export type InventoryMovementType = 'in' | 'out' | 'damaged' | 'adjustment';

export interface IInventoryMovement {
  productId: string;
  productName: string;
  type: InventoryMovementType;
  quantity: number;
  previousQty: number;
  newQty: number;
  reason: string;
  performedBy: string;
  createdAt?: Date;
}

const InventoryMovementSchema = new Schema<IInventoryMovement>(
  {
    productId: { type: String, required: true, index: true },
    productName: { type: String, required: true },
    type: {
      type: String,
      enum: ['in', 'out', 'damaged', 'adjustment'],
      required: true,
    },
    quantity: { type: Number, required: true, min: 0 },
    previousQty: { type: Number, required: true },
    newQty: { type: Number, required: true },
    reason: { type: String, default: '' },
    performedBy: { type: String, default: 'admin' },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

InventoryMovementSchema.index({ createdAt: -1 });

export const InventoryMovement: Model<IInventoryMovement> =
  mongoose.models.InventoryMovement ||
  mongoose.model<IInventoryMovement>('InventoryMovement', InventoryMovementSchema);
