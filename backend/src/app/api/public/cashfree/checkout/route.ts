import { NextRequest, NextResponse } from 'next/server';

export const dynamic = 'force-dynamic';

/**
 * Lightweight hosted Cashfree JS v3 Checkout bridge used by the Flutter mobile
 * app (opens Cashfree Sandbox or Production checkout in the system browser).
 */
export async function GET(req: NextRequest) {
  const sessionId = req.nextUrl.searchParams.get('sessionId') || '';
  const env = (req.nextUrl.searchParams.get('env') || 'SANDBOX').toUpperCase();
  const orderId = req.nextUrl.searchParams.get('orderId') || '';
  const status = req.nextUrl.searchParams.get('status') || '';

  const mode = env === 'PRODUCTION' ? 'production' : 'sandbox';

  const html = `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>KSR Coconuts — Cashfree Checkout</title>
  <script src="https://sdk.cashfree.com/js/v3/cashfree.js"></script>
  <style>
    body { margin:0; font-family: system-ui, sans-serif; background:#07110b; color:#fff; display:flex; align-items:center; justify-content:center; min-height:100vh; padding:20px; }
    .card { max-width:380px; width:100%; background:#0c1f14; border:1px solid rgba(16,185,129,.35); border-radius:20px; padding:24px; text-align:center; }
    .btn { margin-top:16px; width:100%; padding:12px 16px; border:none; border-radius:12px; background:#10b981; color:#052010; font-weight:800; font-size:15px; cursor:pointer; }
    .muted { color:#9ca3af; font-size:13px; margin-top:8px; }
  </style>
</head>
<body>
  <div class="card">
    <h2>🥥 KSR Coconuts™ Checkout</h2>
    ${
      status === 'return'
        ? `<p>Payment step finished for Order <strong>${orderId.replace(/</g, '&lt;')}</strong>.</p>
           <p class="muted">Return to the KSR Coconuts app and tap <strong>Verify Cashfree Payment</strong> to confirm your order.</p>`
        : `<p class="muted">Launching Cashfree (${mode.toUpperCase()}) secure checkout...</p>
           <button id="payBtn" class="btn">Open Cashfree Checkout</button>`
    }
  </div>
  ${
    status !== 'return' && sessionId
      ? `<script>
          (function () {
            var sessionId = ${JSON.stringify(sessionId)};
            var mode = ${JSON.stringify(mode)};
            function launch() {
              if (!window.Cashfree) return;
              var cashfree = window.Cashfree({ mode: mode });
              cashfree.checkout({ paymentSessionId: sessionId, redirectTarget: '_self' });
            }
            document.getElementById('payBtn').addEventListener('click', launch);
            setTimeout(launch, 350);
          })();
        </script>`
      : ''
  }
</body>
</html>`;

  return new NextResponse(html, {
    headers: { 'Content-Type': 'text/html; charset=utf-8' },
  });
}
