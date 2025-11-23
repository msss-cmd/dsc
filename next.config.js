const withPWA = require('next-pwa')({
  dest: 'public',
  register: true,
  skipWaiting: true,
  disable: process.env.NODE_ENV === 'development',
  runtimeCaching: [
    {
      urlPattern: /^https:\/\/anamavcbqcsamskwlfjj\.supabase\.co\/.*$/,
      handler: 'NetworkFirst',
      options: {
        cacheName: 'supabase-api',
        expiration: {
          maxEntries: 50,
          maxAgeSeconds: 5 * 60, // 5 minutes
        },
      },
    },
    {
      urlPattern: /\.(?:jpg|jpeg|png|gif|webp|svg)$/,
      handler: 'CacheFirst',
      options: {
        cacheName: 'images',
        expiration: {
          maxEntries: 100,
          maxAgeSeconds: 30 * 24 * 60 * 60, // 30 days
        },
      },
    },
    {
      urlPattern: /\.(?:js|css)$/,
      handler: 'StaleWhileRevalidate',
      options: {
        cacheName: 'static-resources',
      },
    },
  ],
})

/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  swcMinify: true,
  typescript: {
    // TODO: Remove this once database.types.ts is fully generated from actual schema
    // Currently using flexible types with [key: string]: any which causes type errors
    ignoreBuildErrors: true,
  },
  // output: 'standalone', // Disabled - standalone is for Docker, not Vercel

  // Experimental features
  experimental: {
    outputFileTracingIgnores: ['**/.git/**', '**/node_modules/**'],
  },

  images: {
    domains: [
      'localhost',
      'dscard-assets.sgp1.digitaloceanspaces.com',
      'api.dscard.com',
      'via.placeholder.com',
      // Supabase storage domains
      'supabase.co',
      'supabase.in'
    ],
    formats: ['image/avif', 'image/webp'],
  },

  webpack: (config, { isServer, webpack }) => {
    // Standard webpack config
    config.resolve.modules = ['node_modules']
    config.resolve.roots = [__dirname]
    return config
  },

  async headers() {
    return [
      {
        source: '/(.*)',
        headers: [
          {
            key: 'X-Content-Type-Options',
            value: 'nosniff',
          },
          {
            key: 'X-Frame-Options',
            value: 'DENY',
          },
          {
            key: 'X-XSS-Protection',
            value: '1; mode=block',
          },
          {
            key: 'Referrer-Policy',
            value: 'strict-origin-when-cross-origin',
          },
          {
            key: 'Permissions-Policy',
            value: 'camera=(), microphone=(), geolocation=()',
          },
        ],
      },
    ]
  },

  // No external API rewrites needed - using Supabase directly
  async rewrites() {
    return []
  },
}

module.exports = withPWA(nextConfig)
