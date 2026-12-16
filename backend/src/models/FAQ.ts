import mongoose, { Schema, Model } from 'mongoose';

export interface IFAQ {
  question: { en: string; te: string };
  answer: { en: string; te: string };
  isActive: boolean;
  sortOrder: number;
}

const FAQSchema = new Schema<IFAQ>(
  {
    question: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    answer: {
      en: { type: String, required: true },
      te: { type: String, default: '' },
    },
    isActive: { type: Boolean, default: true },
    sortOrder: { type: Number, default: 0 },
  },
  { timestamps: true }
);

FAQSchema.index({ isActive: 1, sortOrder: 1, createdAt: 1 });

export const FAQ: Model<IFAQ> =
  mongoose.models.FAQ || mongoose.model<IFAQ>('FAQ', FAQSchema);
