import mongoose, { Schema, Model } from 'mongoose';

export interface IPushNotification {
  title: string;
  message: string;
  target: 'all' | 'website' | 'app';
  type: 'promo' | 'price_drop' | 'order' | 'general';
  sentBy: string;
  createdAt?: Date;
}

const PushNotificationSchema = new Schema<IPushNotification>(
  {
    title: { type: String, required: true, trim: true },
    message: { type: String, required: true, trim: true },
    target: { type: String, enum: ['all', 'website', 'app'], default: 'all' },
    type: {
      type: String,
      enum: ['promo', 'price_drop', 'order', 'general'],
      default: 'promo',
    },
    sentBy: { type: String, default: 'admin' },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

PushNotificationSchema.index({ createdAt: -1 });

export const PushNotification: Model<IPushNotification> =
  mongoose.models.PushNotification ||
  mongoose.model<IPushNotification>('PushNotification', PushNotificationSchema);
