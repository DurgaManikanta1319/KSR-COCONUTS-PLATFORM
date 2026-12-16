import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  turbopack: {
    root: process.cwd(),
  },
  images: {
    remotePatterns: [
      {
        protocol: "https",
        hostname: "res.cloudinary.com",
      },
    ],
  },
  serverExternalPackages: ["lightningcss", "@tailwindcss/postcss"],
  async rewrites() {
    const apiUrl = process.env.NEXT_PUBLIC_API_URL || "http://localhost:4000";
    const adminUrl = process.env.NEXT_PUBLIC_ADMIN_URL || "http://localhost:3001";
    return [
      {
        source: "/admin",
        destination: `${adminUrl}/admin`,
      },
      {
        source: "/admin/:path*",
        destination: `${adminUrl}/admin/:path*`,
      },
      {
        source: "/admin-assets/_next/:path*",
        destination: `${adminUrl}/admin-assets/_next/:path*`,
      },
      {
        source: "/api/:path*",
        destination: `${apiUrl}/api/:path*`,
      },
    ];
  },
};

export default nextConfig;
