import mongoose, { Schema, Model } from 'mongoose';

export type OrderStatus =
  | 'pending'
  | 'confirmed'
  | 'processing'
  | 'dispatched'
  | 'completed'
  | 'cancelled';

export type OrderPaymentStatus = 'pending' | 'paid' | 'refunded' | 'partial_refund';
export type DeliveryAssignmentStatus =
  | 'unassigned'
  | 'assigned'
  | 'out_for_delivery'
  | 'delivered';

export interface IOrderItem {
  productSlug: string;
  productName: string;
  variant: string;
  quantity: number;
  unitPrice: number;
  total: number;
}

export interface IOrder {
  orderNumber: string;
  source: 'website' | 'app' | 'admin' | 'upi';
  customerName: string;
  customerPhone: string;
  customerEmail: string;
  deliveryAddress: string;
  pinCode: string;
  deliveryZone: string;
  assignedDriver: string;
  deliveryStatus: DeliveryAssignmentStatus;
  items: IOrderItem[];
  subtotal: number;
  discountAmount: number;
  deliveryCharge: number;
  totalAmount: number;
  paymentStatus: OrderPaymentStatus;
  paymentMethod: string;
  utrNumber: string;
  refundAmount: number;
  refundReason: string;
  status: OrderStatus;
  invoiceId: string;
  notes: string;
  createdAt?: Date;
}

const OrderItemSchema = new Schema<IOrderItem>(
  {
    productSlug: { type: String, default: '' },
    productName: { type: String, required: true },
    variant: { type: String, default: '' },
    quantity: { type: Number, required: true, min: 1 },
    unitPrice: { type: Number, required: true, min: 0 },
    total: { type: Number, required: true, min: 0 },
  },
  { _id: false }
);

const OrderSchema = new Schema<IOrder>(
  {
    orderNumber: { type: String, required: true, unique: true, trim: true },
    source: {
      type: String,
      enum: ['website', 'app', 'admin', 'upi'],
      default: 'admin',
    },
    customerName: { type: String, required: true, trim: true },
    customerPhone: { type: String, default: '', trim: true },
    customerEmail: { type: String, default: '', trim: true },
    deliveryAddress: { type: String, default: '' },
    pinCode: { type: String, default: '' },
    deliveryZone: { type: String, default: '' },
    assignedDriver: { type: String, default: '' },
    deliveryStatus: {
      type: String,
      enum: ['unassigned', 'assigned', 'out_for_delivery', 'delivered'],
      default: 'unassigned',
    },
    items: { type: [OrderItemSchema], default: [] },
    subtotal: { type: Number, default: 0, min: 0 },
    discountAmount: { type: Number, default: 0, min: 0 },
    deliveryCharge: { type: Number, default: 0, min: 0 },
    totalAmount: { type: Number, required: true, min: 0 },
    paymentStatus: {
      type: String,
      enum: ['pending', 'paid', 'refunded', 'partial_refund'],
      default: 'pending',
    },
    paymentMethod: { type: String, default: 'UPI / QR' },
    utrNumber: { type: String, default: '' },
    refundAmount: { type: Number, default: 0, min: 0 },
    refundReason: { type: String, default: '' },
    status: {
      type: String,
      enum: ['pending', 'confirmed', 'processing', 'dispatched', 'completed', 'cancelled'],
      default: 'pending',
    },
    invoiceId: { type: String, default: '' },
    notes: { type: String, default: '' },
  },
  { timestamps: true }
);

OrderSchema.index({ status: 1, createdAt: -1 });
OrderSchema.index({ createdAt: -1 });
OrderSchema.index({ customerPhone: 1 });

export const Order: Model<IOrder> =
  mongoose.models.Order || mongoose.model<IOrder>('Order', OrderSchema);
