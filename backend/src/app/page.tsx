export default function ApiStatusPage() {
  return (
    <main style={{ fontFamily: 'system-ui, sans-serif', padding: '2rem', maxWidth: 640 }}>
      <h1>KSR Coconuts API Server</h1>
      <p>Status: Running</p>
      <ul>
        <li><code>GET /api/public/site-data</code></li>
        <li><code>POST /api/public/inquiries</code></li>
        <li><code>POST /api/public/payments</code></li>
        <li><code>POST /api/admin/auth/login</code></li>
        <li><code>/api/admin/*</code> (authenticated)</li>
      </ul>
    </main>
  );
}
