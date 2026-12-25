import mongoose, { Schema, Model } from 'mongoose';

export const MESSAGE_CATEGORIES = [
  'festival_greetings',
  'customer_greetings',
  'orders',
  'delivery',
  'payments',
  'products',
  'offers',
  'account_security',
  'service_updates',
  'feedback_support',
  'app_announcements',
  'daily_greetings',
  'critical_admin_alerts',
  'customer_reminders',
  'scheduled_greetings_offers',
] as const;

export type MessageCategory = (typeof MESSAGE_CATEGORIES)[number];
export type ScheduleMode = 'immediate' | 'daily_time' | 'scheduled_datetime';

export interface IMessageTemplate {
  key: string;
  category: MessageCategory;
  trigger: string;
  title: string;
  message: string;
  notificationType: 'promo' | 'price_drop' | 'order' | 'general' | 'festival';
  target: 'all' | 'website' | 'app';
  isCustom: boolean;
  isActive: boolean;
  autoSend: boolean;
  scheduleMode: ScheduleMode;
  scheduleTime: string; // HH:MM (IST) for daily_time
  scheduledAt?: Date | null; // ISO date for scheduled_datetime
  lastSentAt?: Date | null;
  createdAt?: Date;
  updatedAt?: Date;
}

const MessageTemplateSchema = new Schema<IMessageTemplate>(
  {
    key: { type: String, required: true, unique: true, trim: true },
    category: { type: String, enum: MESSAGE_CATEGORIES, required: true },
    trigger: { type: String, required: true, trim: true },
    title: { type: String, required: true, trim: true },
    message: { type: String, required: true, trim: true },
    notificationType: {
      type: String,
      enum: ['promo', 'price_drop', 'order', 'general', 'festival'],
      default: 'general',
    },
    target: { type: String, enum: ['all', 'website', 'app'], default: 'all' },
    isCustom: { type: Boolean, default: false },
    isActive: { type: Boolean, default: true },
    autoSend: { type: Boolean, default: false },
    scheduleMode: {
      type: String,
      enum: ['immediate', 'daily_time', 'scheduled_datetime'],
      default: 'immediate',
    },
    scheduleTime: { type: String, default: '06:00' },
    scheduledAt: { type: Date, default: null },
    lastSentAt: { type: Date, default: null },
  },
  { timestamps: true }
);

MessageTemplateSchema.index({ category: 1, trigger: 1 });
MessageTemplateSchema.index({ autoSend: 1, isActive: 1 });

export const MessageTemplate: Model<IMessageTemplate> =
  mongoose.models.MessageTemplate ||
  mongoose.model<IMessageTemplate>('MessageTemplate', MessageTemplateSchema);
