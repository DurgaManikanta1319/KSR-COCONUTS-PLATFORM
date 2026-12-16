import mongoose, { Schema, Model } from 'mongoose';

export type InquiryStatus = 'new' | 'contacted' | 'in_progress' | 'resolved' | 'closed';
export type InquiryType = 'retail' | 'wholesale' | 'complaint' | 'support';
export type InquiryPriority = 'low' | 'medium' | 'high';

export interface IInquiry {
  section: string;
  type: InquiryType;
  priority: InquiryPriority;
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
    type: {
      type: String,
      enum: ['retail', 'wholesale', 'complaint', 'support'],
      default: 'retail',
    },
    priority: {
      type: String,
      enum: ['low', 'medium', 'high'],
      default: 'medium',
    },
    productName: { type: String, default: '' },
    customerName: { type: String, required: true },
    phone: { type: String, required: true },
    email: { type: String, default: '' },
    quantity: { type: String, default: '' },
    message: { type: String, default: '' },
    status: {
      type: String,
      enum: ['new', 'contacted', 'in_progress', 'resolved', 'closed'],
      default: 'new',
    },
    notes: { type: String, default: '' },
  },
  { timestamps: true }
);

InquirySchema.index({ status: 1, createdAt: -1 });
InquirySchema.index({ createdAt: -1 });
InquirySchema.index({ section: 1 });

export const Inquiry: Model<IInquiry> =
  mongoose.models.Inquiry || mongoose.model<IInquiry>('Inquiry', InquirySchema);
