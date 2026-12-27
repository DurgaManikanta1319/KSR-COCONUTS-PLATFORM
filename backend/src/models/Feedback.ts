import mongoose, { Schema, Model } from 'mongoose';

export type FeedbackCategory =
  | 'Bug Report'
  | 'Feature Request'
  | 'General Suggestion';

export interface IFeedback {
  category: FeedbackCategory;
  subject: string;
  message: string;
  screenshotDataUrl: string;
  customerName: string;
  phone: string;
  appVersion: string;
  status: 'new' | 'reviewing' | 'resolved';
  createdAt?: Date;
}

const FeedbackSchema = new Schema<IFeedback>(
  {
    category: {
      type: String,
      enum: ['Bug Report', 'Feature Request', 'General Suggestion'],
      required: true,
    },
    subject: { type: String, required: true, trim: true, maxlength: 160 },
    message: { type: String, required: true, trim: true, maxlength: 3000 },
    screenshotDataUrl: { type: String, default: '' },
    customerName: { type: String, default: 'App User', trim: true },
    phone: { type: String, default: '', trim: true },
    appVersion: { type: String, default: '1.0.4' },
    status: {
      type: String,
      enum: ['new', 'reviewing', 'resolved'],
      default: 'new',
    },
  },
  { timestamps: true }
);

FeedbackSchema.index({ createdAt: -1 });
FeedbackSchema.index({ status: 1 });

export const Feedback: Model<IFeedback> =
  mongoose.models.Feedback || mongoose.model<IFeedback>('Feedback', FeedbackSchema);
