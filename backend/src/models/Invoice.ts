import mongoose, { Schema, Model } from 'mongoose';

export type InvoiceBillType =
  | 'TAX INVOICE'
  | 'RETAIL BILL'
  | 'WHOLESALE ESTIMATE'
  | 'DELIVERY CHALLAN';

export type InvoiceStatus = 'paid' | 'pending' | 'partial' | 'cancelled';

export interface IInvoiceItem {
  name: string;
  description?: string;
  hsnCode: string;
  unit: string;
  quantity: number;
  rate: number;
  amount: number;
}

export interface IInvoice {
  invoiceNumber: string;
  billType: InvoiceBillType;
  status: InvoiceStatus;
  issueDate: string;
  dueDate: string;
  customer: {
    name: string;
    phone: string;
    email: string;
    address: string;
    gstin: string;
  };
  dispatch: {
    deliveryZone: string;
    vehicleNumber: string;
    driverContact: string;
  };
  items: IInvoiceItem[];
  subtotal: number;
  discountPercent: number;
  discountAmount: number;
  deliveryCharge: number;
  taxPercent: number;
  taxAmount: number;
  grandTotal: number;
  amountPaid: number;
  balanceDue: number;
  paymentMethod: string;
  upiId: string;
  notes: string;
  terms: string;
}

const InvoiceItemSchema = new Schema<IInvoiceItem>(
  {
    name: { type: String, required: true },
    description: { type: String, default: '' },
    hsnCode: { type: String, default: '0801' },
    unit: { type: String, default: 'pcs' },
    quantity: { type: Number, required: true, min: 0 },
    rate: { type: Number, required: true, min: 0 },
    amount: { type: Number, required: true, min: 0 },
  },
  { _id: false }
);

const InvoiceSchema = new Schema<IInvoice>(
  {
    invoiceNumber: { type: String, required: true, unique: true, trim: true },
    billType: {
      type: String,
      enum: ['TAX INVOICE', 'RETAIL BILL', 'WHOLESALE ESTIMATE', 'DELIVERY CHALLAN'],
      default: 'TAX INVOICE',
    },
    status: {
      type: String,
      enum: ['paid', 'pending', 'partial', 'cancelled'],
      default: 'pending',
    },
    issueDate: { type: String, required: true },
    dueDate: { type: String, default: '' },
    customer: {
      name: { type: String, required: true },
      phone: { type: String, default: '' },
      email: { type: String, default: '' },
      address: { type: String, default: '' },
      gstin: { type: String, default: '' },
    },
    dispatch: {
      deliveryZone: { type: String, default: '' },
      vehicleNumber: { type: String, default: '' },
      driverContact: { type: String, default: '' },
    },
    items: { type: [InvoiceItemSchema], default: [] },
    subtotal: { type: Number, default: 0 },
    discountPercent: { type: Number, default: 0 },
    discountAmount: { type: Number, default: 0 },
    deliveryCharge: { type: Number, default: 0 },
    taxPercent: { type: Number, default: 0 },
    taxAmount: { type: Number, default: 0 },
    grandTotal: { type: Number, default: 0 },
    amountPaid: { type: Number, default: 0 },
    balanceDue: { type: Number, default: 0 },
    paymentMethod: { type: String, default: 'UPI / QR' },
    upiId: { type: String, default: '9989152333@ybl' },
    notes: {
      type: String,
      default: 'Thank you for choosing KSR Coconuts™ — Fresh Farm Produce Direct From Ethakota!',
    },
    terms: {
      type: String,
      default:
        '1. Fresh agricultural produce; please inspect quality upon delivery.\n2. Goods once dispatched are subject to East Godavari jurisdiction.',
    },
  },
  { timestamps: true }
);

InvoiceSchema.index({ status: 1, createdAt: -1 });
InvoiceSchema.index({ createdAt: -1 });
InvoiceSchema.index({ 'customer.phone': 1 });

export const Invoice: Model<IInvoice> =
  mongoose.models.Invoice || mongoose.model<IInvoice>('Invoice', InvoiceSchema);
