# DsCard - Empowering Sellers, Enhancing Marketplaces

> An innovative e-commerce platform where anyone can sell, trade, and grow their business with ease.

[![Live](https://img.shields.io/badge/Live-dscard.bahrain--ai.com-blue)](http://dscard.bahrain-ai.com)
[![Vercel](https://img.shields.io/badge/Deployed%20on-Vercel-black)](https://vercel.com)
[![Next.js](https://img.shields.io/badge/Next.js-14-black)](https://nextjs.org)
[![Supabase](https://img.shields.io/badge/Database-Supabase-green)](https://supabase.com)

## 🌐 Live Platform

**Visit:** [http://dscard.bahrain-ai.com](http://dscard.bahrain-ai.com)

---

## 🚀 About DsCard

DsCard is Bahrain's fastest-growing e-commerce marketplace, founded by two passionate entrepreneurs who believe in empowering individuals to become their own merchants. Our mission is to create a dynamic and inclusive marketplace where anyone can sell, trade, and grow their business with ease.

### Why DsCard?

- **10,000+ Active Sellers** - Join a thriving community of merchants
- **50,000+ Products Listed** - Discover amazing deals across all categories
- **100,000+ Happy Customers** - Trusted by buyers across Bahrain
- **Verified Sellers** - KYC verification system for trust and security
- **Instant Listing** - Products go live immediately after creation

---

## ✨ Key Features

### For Sellers
- 🏪 **Easy Product Listing** - Create listings in seconds with our intuitive interface
- 📊 **Seller Dashboard** - Track views, favorites, and sales performance
- ✅ **KYC Verification** - Build trust with verified seller badges
- 💼 **Bulk Upload** - Manage multiple products efficiently
- 📈 **Analytics** - Monitor your business growth with detailed insights

### For Buyers
- 🔍 **Smart Search** - Find exactly what you need with advanced filters
- 🏷️ **Categories** - Browse through 12+ product categories
- ❤️ **Wishlist** - Save your favorite items for later
- 💬 **Reviews & Ratings** - Make informed decisions
- 🛒 **Secure Checkout** - Safe and easy payment processing

### Platform Features
- 🌍 **Multi-language Support** - Arabic, English, and Chinese
- 📱 **Mobile Responsive** - Seamless experience on all devices
- 🌙 **Dark Mode** - Eye-friendly browsing experience
- 🔐 **Secure Authentication** - Powered by Supabase Auth
- ⚡ **Real-time Updates** - Live product availability and notifications
- 🎨 **Modern UI/UX** - Built with shadcn/ui components

---

## 🛠️ Tech Stack

### Frontend
- **Framework:** [Next.js 14](https://nextjs.org) (App Router)
- **Language:** TypeScript
- **Styling:** Tailwind CSS
- **UI Components:** shadcn/ui, Radix UI
- **State Management:** Zustand, React Query
- **Forms:** React Hook Form + Zod validation

### Backend
- **Database:** [Supabase](https://supabase.com) (PostgreSQL)
- **Authentication:** Supabase Auth
- **Storage:** Supabase Storage
- **Real-time:** Supabase Subscriptions
- **API:** Next.js API Routes (Edge Runtime)

### Infrastructure
- **Hosting:** [Vercel](https://vercel.com)
- **CDN:** Cloudflare
- **Analytics:** Vercel Analytics
- **Monitoring:** Vercel Logs

---

## 🏗️ Project Structure

```
dscard/
├── app/                    # Next.js 14 App Router
│   ├── (main)/            # Main layout group
│   ├── admin/             # Admin dashboard
│   ├── api/               # API routes
│   └── auth/              # Authentication pages
├── components/            # React components
│   ├── ui/               # shadcn/ui components
│   ├── home/             # Homepage components
│   ├── sell/             # Seller components
│   └── profile/          # User profile components
├── lib/                   # Utilities and helpers
│   ├── services/         # Supabase services
│   ├── hooks/            # Custom React hooks
│   └── supabase/         # Supabase client setup
├── public/               # Static assets
└── supabase/             # Database migrations
```

---

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- pnpm (recommended) or npm
- Supabase account
- Vercel account (for deployment)

### Installation

```bash
# Clone the repository
git clone https://github.com/murbati91/dscard.git
cd dscard

# Install dependencies
pnpm install

# Set up environment variables
cp .env.example .env.local
# Edit .env.local with your Supabase credentials

# Run development server
pnpm dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

### Environment Variables

```env
# Supabase
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key

# Optional
NEXT_PUBLIC_SITE_URL=http://localhost:3000
```

---

## 📦 Available Scripts

```bash
# Development
pnpm dev          # Start development server
pnpm build        # Build for production
pnpm start        # Start production server
pnpm lint         # Run ESLint
pnpm type-check   # TypeScript type checking
```

---

## 🗄️ Database Schema

DsCard uses Supabase (PostgreSQL) with the following main tables:

- **profiles** - User profiles and seller information
- **listings** - Product listings with status, pricing, and metadata
- **orders** - Order management and tracking
- **reviews** - Product reviews and ratings
- **wishlists** - User saved items
- **categories** - Product categorization
- **messages** - Buyer-seller communication

All tables are protected with Row Level Security (RLS) policies.

---

## 🔐 Authentication Flow

1. User registers via email or Google OAuth
2. Profile automatically created in `profiles` table
3. Email verification sent via Supabase Auth
4. KYC verification required for selling
5. Protected routes secured via middleware

---

## 📱 Product Categories

- 🏠 Real Estate
- 🚗 Auto & Parts
- 📦 Products & Commodities
- 🛋️ Furniture & Decor
- 💻 Tech & Gadgets
- ⚽ Sports & Fitness
- 👕 Fashion & Apparel
- 💄 Beauty & Personal Care
- 🎮 Toys & Hobbies
- 🍴 Kitchen & Dining
- 📚 Books & Stationery

---

## 🚀 Deployment

### Deploy to Vercel (Recommended)

[![Deploy with Vercel](https://vercel.com/button)](https://vercel.com/new/clone?repository-url=https://github.com/murbati91/dscard)

```bash
# Install Vercel CLI
pnpm add -g vercel

# Deploy
vercel --prod
```

### Environment Setup on Vercel

1. Add environment variables in Vercel dashboard
2. Connect your Supabase project
3. Configure custom domain (optional)
4. Enable Vercel Analytics

---

## 🤝 Contributing

This is a private project. For questions or collaboration inquiries, please contact the repository owner.

---

## 📄 License

**Private - All Rights Reserved**

Copyright © 2025 DsCard. This project and its contents are proprietary and confidential.

---

## 👥 Team

Built with ❤️ by passionate entrepreneurs dedicated to empowering sellers in Bahrain.

---

## 📞 Support

For support, email: [support@dscard.com](mailto:support@dscard.com)

---

## 🔗 Links

- **Live Platform:** [http://dscard.bahrain-ai.com](http://dscard.bahrain-ai.com)
- **Vercel Dashboard:** [dscard-web.vercel.app](https://dscard-web.vercel.app)

---

**Made in Bahrain 🇧🇭 | Powered by Next.js & Supabase**
