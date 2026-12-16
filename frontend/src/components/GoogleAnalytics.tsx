'use client';

import { useEffect } from 'react';
import Script from 'next/script';
import { usePathname } from 'next/navigation';

const GA_MEASUREMENT_ID = process.env.NEXT_PUBLIC_GA_MEASUREMENT_ID || '';

declare global {
  interface Window {
    dataLayer?: unknown[];
    gtag?: (...args: unknown[]) => void;
  }
}

function getSessionId(): string {
  if (typeof window === 'undefined') return '';
  let id = sessionStorage.getItem('ksr_session_id');
  if (!id) {
    id = `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`;
    sessionStorage.setItem('ksr_session_id', id);
  }
  return id;
}

function getReferrerHost(): string {
  if (typeof document === 'undefined' || !document.referrer) return 'direct';
  try {
    const host = new URL(document.referrer).hostname;
    return host || 'direct';
  } catch {
    return 'direct';
  }
}

export function trackAnalyticsEvent(
  type: 'pageview' | 'product_view' | 'whatsapp_click' | 'upi_open' | 'inquiry_submit',
  label = ''
) {
  if (typeof window === 'undefined') return;

  if (GA_MEASUREMENT_ID && typeof window.gtag === 'function') {
    window.gtag('event', type, {
      event_category: 'engagement',
      event_label: label,
    });
  }

  fetch('/api/public/analytics', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    keepalive: true,
    body: JSON.stringify({
      type,
      path: window.location.pathname || '/',
      label,
      referrer: getReferrerHost(),
      sessionId: getSessionId(),
    }),
  }).catch(() => {});
}

export function GoogleAnalytics() {
  const pathname = usePathname();

  useEffect(() => {
    trackAnalyticsEvent('pageview', pathname || '/');
    if (GA_MEASUREMENT_ID && typeof window.gtag === 'function') {
      window.gtag('config', GA_MEASUREMENT_ID, {
        page_path: pathname || '/',
      });
    }
  }, [pathname]);

  if (!GA_MEASUREMENT_ID) {
    return null;
  }

  return (
    <>
      <Script
        src={`https://www.googletagmanager.com/gtag/js?id=${GA_MEASUREMENT_ID}`}
        strategy="afterInteractive"
      />
      <Script id="google-analytics-init" strategy="afterInteractive">
        {`
          window.dataLayer = window.dataLayer || [];
          function gtag(){dataLayer.push(arguments);}
          window.gtag = gtag;
          gtag('js', new Date());
          gtag('config', '${GA_MEASUREMENT_ID}', { page_path: window.location.pathname });
        `}
      </Script>
    </>
  );
}
