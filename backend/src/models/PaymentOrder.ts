import mongoose, { Schema, Model } from 'mongoose';

export type PaymentOrderStatus = 'pending_verification' | 'verified' | 'rejected';

export interface IPaymentOrder {
  orderRef: string;
  productSlug: string;
  productName: string;
  unitPrice: number;
  quantity: number;
  totalAmount: number;
  upiId: string;
  customerName: string;
  customerPhone: string;
  utrNumber: string;
  paymentGateway?: 'upi_manual' | 'cashfree' | 'whatsapp';
  gatewayOrderId?: string;
  paymentSessionId?: string;
  status: PaymentOrderStatus;
  notes: string;
}

const PaymentOrderSchema = new Schema<IPaymentOrder>(
  {
    orderRef: { type: String, required: true, unique: true, trim: true },
    productSlug: { type: String, default: '' },
    productName: { type: String, required: true },
    unitPrice: { type: Number, required: true, min: 0 },
    quantity: { type: Number, required: true, min: 1 },
    totalAmount: { type: Number, required: true, min: 0 },
    upiId: { type: String, required: true },
    customerName: { type: String, default: 'Walk-in Customer' },
    customerPhone: { type: String, default: '' },
    utrNumber: { type: String, default: '' },
    paymentGateway: {
      type: String,
      enum: ['upi_manual', 'cashfree', 'whatsapp'],
      default: 'upi_manual',
    },
    gatewayOrderId: { type: String, default: '' },
    paymentSessionId: { type: String, default: '' },
    status: {
      type: String,
      enum: ['pending_verification', 'verified', 'rejected'],
      default: 'pending_verification',
    },
    notes: { type: String, default: '' },
  },
  { timestamps: true }
);

PaymentOrderSchema.index({ status: 1, createdAt: -1 });
PaymentOrderSchema.index({ createdAt: -1 });
PaymentOrderSchema.index({ utrNumber: 1 });

export const PaymentOrder: Model<IPaymentOrder> =
  mongoose.models.PaymentOrder ||
  mongoose.model<IPaymentOrder>('PaymentOrder', PaymentOrderSchema);
