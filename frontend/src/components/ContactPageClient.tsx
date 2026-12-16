'use client';

import React, { useState } from 'react';
import { SubpageLayout } from '@/components/SubpageLayout';
import {
  Phone,
  Mail,
  MapPin,
  Clock,
  MessageCircle,
  Send,
  CheckCircle2,
  ExternalLink,
} from 'lucide-react';

export const ContactPageClient: React.FC = () => {
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    phone: '',
    subject: 'General Enquiry',
    message: '',
  });
  const [status, setStatus] = useState<'idle' | 'sending' | 'success'>('idle');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setStatus('sending');

    try {
      await fetch('/api/public/inquiries', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          section: 'contact',
          customerName: formData.name,
          phone: formData.phone,
          email: formData.email,
          message: `[${formData.subject}] ${formData.message}`,
        }),
      });
    } catch {
      // Best-effort non-blocking API log
    }

    setStatus('success');
    setFormData({
      name: '',
      email: '',
      phone: '',
      subject: 'General Enquiry',
      message: '',
    });
  };

  const whatsappUrl = `https://wa.me/919989152333?text=${encodeURIComponent(
    'Hello KSR Coconuts, I would like to connect with customer support.'
  )}`;

  return (
    <SubpageLayout>
      {/* Header */}
      <section className="bg-[#1B5E20] text-white py-14 sm:py-16 border-b border-[#C89B3C]/30">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white/10 border border-[#C89B3C]/40 text-[#E5C16C] text-xs font-bold uppercase tracking-wider mb-4">
            <MessageCircle className="w-3.5 h-3.5" />
            <span>Customer Support</span>
          </div>
          <h1 className="text-3xl sm:text-4xl md:text-5xl font-bold tracking-tight mb-3">
            Contact KSR Coconuts
          </h1>
          <p className="text-base sm:text-lg text-emerald-100/90 max-w-2xl">
            Reach out for retail orders, bulk wholesale quotes, delivery updates, or mobile app support. Our team in Ethakota responds promptly.
          </p>
        </div>
      </section>

      {/* Main Contact Grid */}
      <section className="py-12 sm:py-16">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
          {/* Left: Direct Business Contact Details */}
          <div className="lg:col-span-5 space-y-5">
            <div className="bg-card-bg border border-card-border rounded-2xl p-6 shadow-sm space-y-6">
              <h2 className="text-xl font-bold text-text-base">Direct Contact Information</h2>

              {/* Phone */}
              <a
                href="tel:+919989152333"
                className="flex items-start gap-4 group"
              >
                <div className="w-11 h-11 rounded-xl bg-cream border border-[#C89B3C]/30 flex items-center justify-center text-[#1B5E20] dark:text-[#E5C16C] flex-shrink-0">
                  <Phone className="w-5 h-5" />
                </div>
                <div>
                  <div className="text-xs font-bold uppercase tracking-wider text-neutral-500">
                    Business Phone
                  </div>
                  <div className="text-base font-bold text-text-base group-hover:text-primary transition-colors mt-0.5">
                    +91 99891 52333
                  </div>
                </div>
              </a>

              {/* WhatsApp */}
              <a
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="flex items-start gap-4 group"
              >
                <div className="w-11 h-11 rounded-xl bg-cream border border-[#C89B3C]/30 flex items-center justify-center text-[#1B5E20] dark:text-[#E5C16C] flex-shrink-0">
                  <MessageCircle className="w-5 h-5" />
                </div>
                <div>
                  <div className="text-xs font-bold uppercase tracking-wider text-neutral-500">
                    WhatsApp Support
                  </div>
                  <div className="text-base font-bold text-text-base group-hover:text-primary transition-colors mt-0.5 flex items-center gap-1.5">
                    <span>+91 99891 52333 (Chat on WhatsApp)</span>
                    <ExternalLink className="w-3.5 h-3.5" />
                  </div>
                </div>
              </a>

              {/* Official Email */}
              <a
                href="mailto:ksrcoconuts@gmail.com"
                className="flex items-start gap-4 group"
              >
                <div className="w-11 h-11 rounded-xl bg-cream border border-[#C89B3C]/30 flex items-center justify-center text-[#1B5E20] dark:text-[#E5C16C] flex-shrink-0">
                  <Mail className="w-5 h-5" />
                </div>
                <div>
                  <div className="text-xs font-bold uppercase tracking-wider text-neutral-500">
                    Official Email
                  </div>
                  <div className="text-base font-bold text-text-base group-hover:text-primary transition-colors mt-0.5">
                    ksrcoconuts@gmail.com
                  </div>
                </div>
              </a>

              {/* Business Address */}
              <div className="flex items-start gap-4">
                <div className="w-11 h-11 rounded-xl bg-cream border border-[#C89B3C]/30 flex items-center justify-center text-[#1B5E20] dark:text-[#E5C16C] flex-shrink-0">
                  <MapPin className="w-5 h-5" />
                </div>
                <div>
                  <div className="text-xs font-bold uppercase tracking-wider text-neutral-500">
                    Business Address
                  </div>
                  <p className="text-sm text-neutral-700 dark:text-neutral-300 leading-relaxed mt-0.5">
                    KSR Coconuts (Bondala Srinu), Ethakota, Ravulapalem Mandal, East Godavari District, Andhra Pradesh – 533238, India
                  </p>
                </div>
              </div>

              {/* Business Hours */}
              <div className="flex items-start gap-4">
                <div className="w-11 h-11 rounded-xl bg-cream border border-[#C89B3C]/30 flex items-center justify-center text-[#1B5E20] dark:text-[#E5C16C] flex-shrink-0">
                  <Clock className="w-5 h-5" />
                </div>
                <div>
                  <div className="text-xs font-bold uppercase tracking-wider text-neutral-500">
                    Business Hours
                  </div>
                  <p className="text-sm font-semibold text-text-base mt-0.5">
                    Monday – Sunday: 6:00 AM – 9:00 PM IST
                  </p>
                  <p className="text-xs text-neutral-500 mt-0.5">
                    Open all 7 days for fresh daily harvests & order support.
                  </p>
                </div>
              </div>
            </div>
          </div>

          {/* Right: Contact Form */}
          <div className="lg:col-span-7">
            <div className="bg-card-bg border border-card-border rounded-2xl p-6 sm:p-8 shadow-sm">
              <h2 className="text-xl sm:text-2xl font-bold text-text-base mb-2">
                Send Us a Message
              </h2>
              <p className="text-sm text-neutral-600 dark:text-neutral-400 mb-6">
                Fill out the form below and our support team will get back to you within 24 hours.
              </p>

              {status === 'success' && (
                <div className="mb-6 p-4 rounded-xl bg-emerald-50 dark:bg-emerald-950/40 border border-emerald-200 dark:border-emerald-800 text-emerald-800 dark:text-emerald-200 flex items-start gap-3 text-sm font-semibold">
                  <CheckCircle2 className="w-5 h-5 text-emerald-600 flex-shrink-0 mt-0.5" />
                  <span>
                    Thank you for contacting KSR Coconuts! Your inquiry has been received. For urgent assistance, call or WhatsApp +91 99891 52333.
                  </span>
                </div>
              )}

              <form onSubmit={handleSubmit} className="space-y-4">
                <div>
                  <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                    Full Name
                  </label>
                  <input
                    type="text"
                    required
                    placeholder="Enter your name"
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                    className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
                  />
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                  <div>
                    <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                      Email Address
                    </label>
                    <input
                      type="email"
                      required
                      placeholder="you@example.com"
                      value={formData.email}
                      onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                      className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                      Phone / WhatsApp Number
                    </label>
                    <input
                      type="tel"
                      required
                      placeholder="+91 98765 43210"
                      value={formData.phone}
                      onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                      className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                    Subject
                  </label>
                  <select
                    value={formData.subject}
                    onChange={(e) => setFormData({ ...formData, subject: e.target.value })}
                    className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20]"
                  >
                    <option value="General Enquiry">General Enquiry</option>
                    <option value="Order & Delivery Support">Order & Delivery Support</option>
                    <option value="Wholesale / Bulk Quote">Wholesale / Bulk Quote</option>
                    <option value="App & Account Support">App & Account Support</option>
                    <option value="Refund / Return Request">Refund / Return Request</option>
                  </select>
                </div>

                <div>
                  <label className="block text-xs font-bold uppercase tracking-wider text-neutral-600 dark:text-neutral-400 mb-1.5">
                    Message
                  </label>
                  <textarea
                    rows={4}
                    required
                    placeholder="How can we help you?"
                    value={formData.message}
                    onChange={(e) => setFormData({ ...formData, message: e.target.value })}
                    className="w-full bg-bg-base border border-card-border rounded-xl px-4 py-3 text-sm text-text-base focus:outline-none focus:border-[#1B5E20] resize-none"
                  />
                </div>

                <button
                  type="submit"
                  disabled={status === 'sending'}
                  className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-8 py-3.5 rounded-full bg-[#1B5E20] hover:bg-[#2E7D32] text-white font-bold text-sm shadow-sm transition-colors disabled:opacity-50 cursor-pointer"
                >
                  <Send className="w-4 h-4" />
                  <span>{status === 'sending' ? 'Sending...' : 'Submit Inquiry'}</span>
                </button>
              </form>
            </div>
          </div>
        </div>

        {/* Google Maps Location */}
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 mt-10">
          <div className="bg-card-bg border border-card-border rounded-2xl overflow-hidden shadow-sm">
            <div className="p-5 sm:p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-card-border">
              <div>
                <h2 className="text-lg font-bold text-text-base">Our Farm & Dispatch Location</h2>
                <p className="text-xs sm:text-sm text-neutral-600 dark:text-neutral-400">
                  Ethakota, East Godavari, Andhra Pradesh – 533238
                </p>
              </div>
              <a
                href="https://maps.app.goo.gl/kFFCFVPATfhbxrt36"
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-cream border border-[#C89B3C]/40 text-[#1B5E20] dark:text-[#E5C16C] text-xs font-bold hover:opacity-90 transition-opacity self-start sm:self-auto"
              >
                <MapPin className="w-3.5 h-3.5" />
                <span>Open in Google Maps</span>
              </a>
            </div>
            <div className="w-full h-80 sm:h-96">
              <iframe
                title="KSR Coconuts Ethakota Location Map"
                src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3821.0253522799508!2d81.8310044!3d16.7255868!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3a37c1246bac38ad%3A0x604ecb98554ca965!2sKSR%20COCONUTS%20(BONDALA%20SRINU)!5e0!3m2!1sen!2sin!4v1719409890212!5m2!1sen!2sin"
                className="w-full h-full border-0"
                allowFullScreen={false}
                loading="lazy"
              />
            </div>
          </div>
        </div>
      </section>
    </SubpageLayout>
  );
};
