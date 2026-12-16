import mongoose, { Schema, Model } from 'mongoose';

export type InquiryStatus = 'new' | 'contacted' | 'closed';

export interface IInquiry {
  section: string;
  productName: string;
  customerName: string;
  phone: string;
  email: string;
  quantity: string;
  message: string;
  status: InquiryStatus;
  notes: string;
}

const InquirySchema = new Schema<IInquiry>(
  {
    section: { type: String, default: 'contact' },
    productName: { type: String, default: '' },
    customerName: { type: String, required: true },
    phone: { type: String, required: true },
    email: { type: String, default: '' },
    quantity: { type: String, default: '' },
    message: { type: String, default: '' },
    status: {
      type: String,
      enum: ['new', 'contacted', 'closed'],
      default: 'new',
    },
    notes: { type: String, default: '' },
  },
  { timestamps: true }
);

export const Inquiry: Model<IInquiry> =
  mongoose.models.Inquiry || mongoose.model<IInquiry>('Inquiry', InquirySchema);
