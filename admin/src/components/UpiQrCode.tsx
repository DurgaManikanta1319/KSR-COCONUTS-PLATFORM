'use client';

import React, { useEffect, useState } from 'react';
import QRCode from 'qrcode';

export function buildUpiUri(params: {
  upiId: string;
  payeeName: string;
  amount: number;
  note: string;
}): string {
  const query = new URLSearchParams({
    pa: params.upiId.trim(),
    pn: params.payeeName.trim() || 'KSR COCONUTS',
    am: Number(params.amount || 0).toFixed(2),
    cu: 'INR',
    tn: params.note.slice(0, 60),
  });
  return `upi://pay?${query.toString()}`;
}

export function UpiQrCode({
  upiUri,
  size = 190,
  className = '',
}: {
  upiUri: string;
  size?: number;
  className?: string;
}) {
  const [dataUrl, setDataUrl] = useState<string>('');

  useEffect(() => {
    let active = true;
    QRCode.toDataURL(upiUri, {
      width: size,
      margin: 2,
      color: {
        dark: '#072214',
        light: '#ffffff',
      },
    })
      .then((url) => {
        if (active) setDataUrl(url);
      })
      .catch(() => {
        if (active) setDataUrl('');
      });
    return () => {
      active = false;
    };
  }, [upiUri, size]);

  if (!dataUrl) {
    return (
      <div
        style={{ width: size, height: size }}
        className={`rounded-2xl bg-white/10 animate-pulse ${className}`}
      />
    );
  }

  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src={dataUrl}
      alt="Scan UPI QR Code"
      width={size}
      height={size}
      className={`rounded-2xl bg-white p-2 shadow-lg border border-emerald-500/20 ${className}`}
    />
  );
}
