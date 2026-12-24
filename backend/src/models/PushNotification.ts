import mongoose, { Schema, Model } from 'mongoose';

export interface IPushNotification {
  title: string;
  message: string;
  target: 'all' | 'website' | 'app';
  type: 'promo' | 'price_drop' | 'order' | 'general' | 'festival';
  category?: string;
  trigger?: string;
  status: 'sent' | 'scheduled' | 'cancelled';
  scheduledAt?: Date | null;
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
      enum: ['promo', 'price_drop', 'order', 'general', 'festival'],
      default: 'promo',
    },
    category: { type: String, default: '' },
    trigger: { type: String, default: '' },
    status: {
      type: String,
      enum: ['sent', 'scheduled', 'cancelled'],
      default: 'sent',
    },
    scheduledAt: { type: Date, default: null },
    sentBy: { type: String, default: 'admin' },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

PushNotificationSchema.index({ createdAt: -1 });
PushNotificationSchema.index({ status: 1, scheduledAt: 1 });

const existingModel = mongoose.models.PushNotification as Model<IPushNotification> | undefined;
if (existingModel && !existingModel.schema.path('status')) {
  delete mongoose.models.PushNotification;
}

export const PushNotification: Model<IPushNotification> =
  mongoose.models.PushNotification ||
  mongoose.model<IPushNotification>('PushNotification', PushNotificationSchema);
