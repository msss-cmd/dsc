# ?? DsCard Platform - Setup Guide

## ?? Prerequisites

- Node.js 18+ and pnpm 8+
- Supabase account
- Vercel account
- Google OAuth credentials

---

## ?? 1. Supabase Setup

### Create New Supabase Project

1. Go to https://supabase.com
2. Create new project
3. Note down:
   - Project URL
   - Anon (public) key
   - Service role key

### Run Database Migrations
```sql
-- Run the SQL files in this order from supabase/ folder:
1. supabase/migrations/*.sql (in order)
2. STORAGE_SETUP_SUPABASE.sql
```

### Configure Storage Buckets

Create these buckets in Supabase Storage:
- `listings` - For product images
- `kyc-documents` - For KYC verification files
- `avatars` - For user profile pictures

Set public access for:
- `listings` bucket
- `avatars` bucket

---

## ?? 2. Google OAuth Setup

1. Go to https://console.cloud.google.com
2. Create new project or select existing
3. Enable Google+ API
4. Create OAuth 2.0 credentials
5. Add authorized redirect URIs:
```
   https://YOUR-SUPABASE-PROJECT.supabase.co/auth/v1/callback
   https://YOUR-DOMAIN.com/auth/callback
```

---

## ?? 3. Environment Variables

Create `.env.local`:
```env
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Database (from Supabase)
DATABASE_URL=postgresql://postgres:[PASSWORD]@db.your-project.supabase.co:5432/postgres
DIRECT_URL=postgresql://postgres:[PASSWORD]@db.your-project.supabase.co:5432/postgres

# App
NEXT_PUBLIC_APP_URL=http://localhost:3000
NODE_ENV=development
```

---

## ?? 4. Local Development
```bash
# Install dependencies
pnpm install

# Run development server
pnpm dev

# Open http://localhost:3000
```

---

## ?? 5. Vercel Deployment

### Install Vercel CLI
```bash
npm i -g vercel
```

### Deploy
```bash
# Login to Vercel
vercel login

# Link project
vercel link

# Add environment variables in Vercel dashboard:
# - NEXT_PUBLIC_SUPABASE_URL
# - NEXT_PUBLIC_SUPABASE_ANON_KEY  
# - SUPABASE_SERVICE_ROLE_KEY
# - DATABASE_URL
# - DIRECT_URL

# Deploy to production
vercel --prod
```

---

## ?? 6. Create Admin User

After first deployment:
```sql
-- Run in Supabase SQL Editor
UPDATE profiles 
SET role = 'admin' 
WHERE email = 'your-admin-email@example.com';
```

---

## ?? Project Structure
```
dscard-platform/
+-- app/                 # Next.js 14 App Router
+-- components/          # React components
+-- lib/                # Utilities & helpers
+-- supabase/           # Database migrations
+-- public/             # Static assets
+-- package.json
```

---

## ?? Common Issues

### OAuth not working
- Check redirect URIs in Google Console
- Verify Supabase Auth settings
- Check environment variables

### Database errors
- Run migrations in correct order
- Check DATABASE_URL format
- Verify Supabase connection

### Build fails
- Delete `.next` and `node_modules`
- Run `pnpm install` again
- Check Node.js version (18+)

---

## ?? Support

For issues, check:
- README.md
- Supabase docs: https://supabase.com/docs
- Next.js docs: https://nextjs.org/docs

---

**Last Updated:** November 22, 2025
**Version:** 1.0.0
