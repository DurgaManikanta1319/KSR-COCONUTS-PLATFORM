import mongoose, { Schema, Model } from 'mongoose';

export type AnalyticsEventType =
  | 'pageview'
  | 'product_view'
  | 'whatsapp_click'
  | 'upi_open'
  | 'inquiry_submit'
  | 'app_login'
  | 'app_order'
  | 'app_error';

export interface IAnalyticsEvent {
  type: AnalyticsEventType;
  path: string;
  label: string;
  device: 'mobile' | 'tablet' | 'desktop';
  referrer: string;
  sessionId: string;
  createdAt?: Date;
}

const AnalyticsEventSchema = new Schema<IAnalyticsEvent>(
  {
    type: {
      type: String,
      enum: [
        'pageview',
        'product_view',
        'whatsapp_click',
        'upi_open',
        'inquiry_submit',
        'app_login',
        'app_order',
        'app_error',
      ],
      default: 'pageview',
      index: true,
    },
    path: { type: String, default: '/' },
    label: { type: String, default: '' },
    device: {
      type: String,
      enum: ['mobile', 'tablet', 'desktop'],
      default: 'desktop',
    },
    referrer: { type: String, default: 'direct' },
    sessionId: { type: String, default: '', index: true },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

AnalyticsEventSchema.index({ createdAt: -1, type: 1 });
AnalyticsEventSchema.index({ createdAt: 1 }, { expireAfterSeconds: 60 * 60 * 24 * 180 });

export const AnalyticsEvent: Model<IAnalyticsEvent> =
  mongoose.models.AnalyticsEvent ||
  mongoose.model<IAnalyticsEvent>('AnalyticsEvent', AnalyticsEventSchema);
