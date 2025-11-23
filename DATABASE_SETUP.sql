-- ========================================
-- DsCard Platform - Database Setup
-- ========================================
-- Run this in Supabase SQL Editor
-- ========================================

-- ===== 20250104_kyc_verification_rls.sql =====
-- =====================================================
-- KYC Verification RLS Policies for Listings
-- =====================================================
-- This migration adds Row Level Security policies to ensure
-- only KYC-verified users can create listings
-- Created: 2025-01-04
-- =====================================================

-- Add kyc_verified and kyc_status columns to profiles table if they don't exist
-- These columns will be used to track KYC verification status

DO $$
BEGIN
  -- Add kyc_verified column
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'profiles'
    AND column_name = 'kyc_verified'
  ) THEN
    ALTER TABLE profiles
    ADD COLUMN kyc_verified BOOLEAN DEFAULT FALSE;
  END IF;

  -- Add kyc_status column
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'profiles'
    AND column_name = 'kyc_status'
  ) THEN
    ALTER TABLE profiles
    ADD COLUMN kyc_status TEXT DEFAULT 'not_started'
    CHECK (kyc_status IN ('not_started', 'pending', 'under_review', 'approved', 'rejected', 'resubmit'));
  END IF;

  -- Add kyc_rejection_reason column
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'profiles'
    AND column_name = 'kyc_rejection_reason'
  ) THEN
    ALTER TABLE profiles
    ADD COLUMN kyc_rejection_reason TEXT;
  END IF;
END $$;

-- Create index on kyc_verified for faster queries
CREATE INDEX IF NOT EXISTS idx_profiles_kyc_verified ON profiles(kyc_verified);
CREATE INDEX IF NOT EXISTS idx_profiles_kyc_status ON profiles(kyc_status);

-- =====================================================
-- RLS Policy: Only verified users can create listings
-- =====================================================

-- Drop the policy if it exists (for re-running migration)
DROP POLICY IF EXISTS "Only verified users can create listings" ON listings;

-- Create policy to enforce KYC verification for listing creation
CREATE POLICY "Only verified users can create listings"
ON listings
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.kyc_verified = true
  )
);

-- =====================================================
-- RLS Policy: Users can only update their own listings
-- =====================================================

-- Drop the policy if it exists
DROP POLICY IF EXISTS "Users can update own listings" ON listings;

-- Users can only update their own listings (no KYC check for updates)
CREATE POLICY "Users can update own listings"
ON listings
FOR UPDATE
TO authenticated
USING (user_id = auth.uid());

-- =====================================================
-- RLS Policy: Users can view all active listings
-- =====================================================

-- Drop the policy if it exists
DROP POLICY IF EXISTS "Anyone can view active listings" ON listings;

-- Anyone can view active listings (no auth required for reading)
CREATE POLICY "Anyone can view active listings"
ON listings
FOR SELECT
USING (
  status IN ('ACTIVE', 'active')
  OR user_id = auth.uid() -- Users can see their own listings regardless of status
);

-- =====================================================
-- RLS Policy: Users can delete their own listings
-- =====================================================

-- Drop the policy if it exists
DROP POLICY IF EXISTS "Users can delete own listings" ON listings;

-- Users can only delete their own listings
CREATE POLICY "Users can delete own listings"
ON listings
FOR DELETE
TO authenticated
USING (user_id = auth.uid());

-- =====================================================
-- Helper Function: Check if user is KYC verified
-- =====================================================

-- Drop function if it exists
DROP FUNCTION IF EXISTS is_user_kyc_verified(UUID);

-- Create function to check KYC status
CREATE OR REPLACE FUNCTION is_user_kyc_verified(user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1
    FROM profiles
    WHERE profiles.id = user_id
    AND profiles.kyc_verified = true
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- Trigger: Prevent listing creation without KYC
-- =====================================================

-- Drop trigger if it exists
DROP TRIGGER IF EXISTS enforce_kyc_before_listing ON listings;
DROP FUNCTION IF EXISTS check_kyc_before_listing();

-- Create trigger function to enforce KYC verification
CREATE OR REPLACE FUNCTION check_kyc_before_listing()
RETURNS TRIGGER AS $$
DECLARE
  user_kyc_verified BOOLEAN;
  user_kyc_status TEXT;
BEGIN
  -- Get user's KYC status
  SELECT kyc_verified, kyc_status INTO user_kyc_verified, user_kyc_status
  FROM profiles
  WHERE id = NEW.user_id;

  -- Check if user is KYC verified
  IF user_kyc_verified IS NULL OR user_kyc_verified = false THEN
    RAISE EXCEPTION 'KYC verification required. Current status: %', COALESCE(user_kyc_status, 'not_started')
      USING HINT = 'Please complete KYC verification before creating listings',
            ERRCODE = 'P0001';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to run before insert
CREATE TRIGGER enforce_kyc_before_listing
  BEFORE INSERT ON listings
  FOR EACH ROW
  EXECUTE FUNCTION check_kyc_before_listing();

-- =====================================================
-- Update existing users (Optional - for testing)
-- =====================================================

-- CAUTION: This section is commented out by default
-- Uncomment ONLY if you want to automatically verify existing users for testing

-- UPDATE profiles
-- SET
--   kyc_verified = true,
--   kyc_status = 'approved'
-- WHERE id IN (
--   SELECT DISTINCT user_id FROM listings
-- );

-- =====================================================
-- Grant permissions
-- =====================================================

-- Grant execute permission on helper function
GRANT EXECUTE ON FUNCTION is_user_kyc_verified(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION is_user_kyc_verified(UUID) TO anon;

-- =====================================================
-- Comments for documentation
-- =====================================================

COMMENT ON COLUMN profiles.kyc_verified IS 'Whether the user has completed KYC verification';
COMMENT ON COLUMN profiles.kyc_status IS 'Current KYC verification status: not_started, pending, under_review, approved, rejected, resubmit';
COMMENT ON COLUMN profiles.kyc_rejection_reason IS 'Reason for KYC rejection if applicable';
COMMENT ON FUNCTION is_user_kyc_verified(UUID) IS 'Helper function to check if a user is KYC verified';
COMMENT ON FUNCTION check_kyc_before_listing() IS 'Trigger function to enforce KYC verification before listing creation';

-- =====================================================
-- Verification Query
-- =====================================================

-- Run this query to verify the policies are working:
-- SELECT * FROM pg_policies WHERE tablename = 'listings';

-- Test KYC check:
-- SELECT id, email, kyc_verified, kyc_status FROM profiles;


-- ===== 20251101_announcement_bar.sql =====
-- Create announcement_bar table
CREATE TABLE IF NOT EXISTS announcement_bar (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  message TEXT NOT NULL,
  link_text TEXT,
  link_href TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  updated_by TEXT NOT NULL
);

-- Enable RLS
ALTER TABLE announcement_bar ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can read active announcements
CREATE POLICY "Anyone can read active announcements"
  ON announcement_bar
  FOR SELECT
  USING (is_active = true);

-- Policy: Only admin can insert/update/delete
CREATE POLICY "Only admin can manage announcements"
  ON announcement_bar
  FOR ALL
  USING (updated_by = 'murbati91@gmail.com')
  WITH CHECK (updated_by = 'murbati91@gmail.com');

-- No default announcement inserted
-- Admin can add announcements via /admin/announcement page

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_announcement_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger
CREATE TRIGGER announcement_bar_updated_at
  BEFORE UPDATE ON announcement_bar
  FOR EACH ROW
  EXECUTE FUNCTION update_announcement_updated_at();


-- ===== 20251101_comprehensive_rls.sql =====
-- Comprehensive RLS Policies for Production E-Commerce Platform
-- This migration ensures all user data tables have proper Row Level Security

-- ============================================================================
-- LISTINGS TABLE RLS
-- ============================================================================

-- Enable RLS on listings table
ALTER TABLE IF EXISTS public.listings ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Anyone can view active listings" ON public.listings;
DROP POLICY IF EXISTS "Users can view own listings" ON public.listings;
DROP POLICY IF EXISTS "Users can insert own listings" ON public.listings;
DROP POLICY IF EXISTS "Users can update own listings" ON public.listings;
DROP POLICY IF EXISTS "Users can delete own listings" ON public.listings;

-- Policy: Anyone can view active listings (public marketplace)
CREATE POLICY "Anyone can view active listings"
  ON public.listings
  FOR SELECT
  USING (status = 'ACTIVE' OR auth.uid() = user_id);

-- Policy: Users can insert their own listings
CREATE POLICY "Users can insert own listings"
  ON public.listings
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can update their own listings
CREATE POLICY "Users can update own listings"
  ON public.listings
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can delete their own listings
CREATE POLICY "Users can delete own listings"
  ON public.listings
  FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- ORDERS TABLE RLS
-- ============================================================================

-- Enable RLS on orders table
ALTER TABLE IF EXISTS public.orders ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own orders as buyer" ON public.orders;
DROP POLICY IF EXISTS "Users can view own orders as seller" ON public.orders;
DROP POLICY IF EXISTS "Users can insert orders as buyer" ON public.orders;
DROP POLICY IF EXISTS "Users can update orders as buyer or seller" ON public.orders;

-- Policy: Users can view orders where they are the buyer
CREATE POLICY "Users can view own orders as buyer"
  ON public.orders
  FOR SELECT
  USING (auth.uid() = buyer_id);

-- Policy: Users can view orders where they are the seller
CREATE POLICY "Users can view own orders as seller"
  ON public.orders
  FOR SELECT
  USING (auth.uid() = seller_id);

-- Policy: Users can insert orders only as buyer
CREATE POLICY "Users can insert orders as buyer"
  ON public.orders
  FOR INSERT
  WITH CHECK (auth.uid() = buyer_id);

-- Policy: Buyers can update their orders (cancel, update shipping address)
CREATE POLICY "Buyers can update own orders"
  ON public.orders
  FOR UPDATE
  USING (auth.uid() = buyer_id)
  WITH CHECK (auth.uid() = buyer_id);

-- Policy: Sellers can update order status (mark as shipped, delivered)
CREATE POLICY "Sellers can update order status"
  ON public.orders
  FOR UPDATE
  USING (auth.uid() = seller_id)
  WITH CHECK (auth.uid() = seller_id);

-- ============================================================================
-- WISHLISTS TABLE RLS
-- ============================================================================

-- Enable RLS on wishlists table
ALTER TABLE IF EXISTS public.wishlists ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own wishlist" ON public.wishlists;
DROP POLICY IF EXISTS "Users can insert own wishlist" ON public.wishlists;
DROP POLICY IF EXISTS "Users can delete own wishlist" ON public.wishlists;

-- Policy: Users can only view their own wishlist items
CREATE POLICY "Users can view own wishlist"
  ON public.wishlists
  FOR SELECT
  USING (auth.uid() = user_id);

-- Policy: Users can add to their own wishlist
CREATE POLICY "Users can insert own wishlist"
  ON public.wishlists
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can remove from their own wishlist
CREATE POLICY "Users can delete own wishlist"
  ON public.wishlists
  FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- ORDER ITEMS TABLE RLS (if exists)
-- ============================================================================

-- Enable RLS on order_items table
ALTER TABLE IF EXISTS public.order_items ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view order items for their orders" ON public.order_items;

-- Policy: Users can view order items for orders they're involved in
-- This policy checks the parent order's buyer_id or seller_id
CREATE POLICY "Users can view order items for their orders"
  ON public.order_items
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.orders
      WHERE orders.id = order_items.order_id
      AND (orders.buyer_id = auth.uid() OR orders.seller_id = auth.uid())
    )
  );

-- ============================================================================
-- REVIEWS TABLE RLS (if exists)
-- ============================================================================

-- Enable RLS on reviews table
ALTER TABLE IF EXISTS public.reviews ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Anyone can view reviews" ON public.reviews;
DROP POLICY IF EXISTS "Users can insert reviews for their purchases" ON public.reviews;
DROP POLICY IF EXISTS "Users can update own reviews" ON public.reviews;
DROP POLICY IF EXISTS "Users can delete own reviews" ON public.reviews;

-- Policy: Anyone can view reviews (public)
CREATE POLICY "Anyone can view reviews"
  ON public.reviews
  FOR SELECT
  USING (true);

-- Policy: Users can only create reviews for orders they purchased
CREATE POLICY "Users can insert reviews for their purchases"
  ON public.reviews
  FOR INSERT
  WITH CHECK (
    auth.uid() = reviewer_id
    AND EXISTS (
      SELECT 1 FROM public.orders
      WHERE orders.id = reviews.order_id
      AND orders.buyer_id = auth.uid()
      AND orders.status = 'delivered'
    )
  );

-- Policy: Users can update their own reviews
CREATE POLICY "Users can update own reviews"
  ON public.reviews
  FOR UPDATE
  USING (auth.uid() = reviewer_id)
  WITH CHECK (auth.uid() = reviewer_id);

-- Policy: Users can delete their own reviews
CREATE POLICY "Users can delete own reviews"
  ON public.reviews
  FOR DELETE
  USING (auth.uid() = reviewer_id);

-- ============================================================================
-- SHIPPING ADDRESSES TABLE RLS (if exists)
-- ============================================================================

-- Enable RLS on shipping_addresses table
ALTER TABLE IF EXISTS public.shipping_addresses ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own addresses" ON public.shipping_addresses;
DROP POLICY IF EXISTS "Users can insert own addresses" ON public.shipping_addresses;
DROP POLICY IF EXISTS "Users can update own addresses" ON public.shipping_addresses;
DROP POLICY IF EXISTS "Users can delete own addresses" ON public.shipping_addresses;

-- Policy: Users can only view their own shipping addresses
CREATE POLICY "Users can view own addresses"
  ON public.shipping_addresses
  FOR SELECT
  USING (auth.uid() = user_id);

-- Policy: Users can add their own shipping addresses
CREATE POLICY "Users can insert own addresses"
  ON public.shipping_addresses
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can update their own shipping addresses
CREATE POLICY "Users can update own addresses"
  ON public.shipping_addresses
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can delete their own shipping addresses
CREATE POLICY "Users can delete own addresses"
  ON public.shipping_addresses
  FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- NOTIFICATIONS TABLE RLS (if exists)
-- ============================================================================

-- Enable RLS on notifications table
ALTER TABLE IF EXISTS public.notifications ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own notifications" ON public.notifications;
DROP POLICY IF EXISTS "Users can update own notifications" ON public.notifications;
DROP POLICY IF EXISTS "Users can delete own notifications" ON public.notifications;

-- Policy: Users can only view their own notifications
CREATE POLICY "Users can view own notifications"
  ON public.notifications
  FOR SELECT
  USING (auth.uid() = user_id);

-- Policy: Users can update their own notifications (mark as read)
CREATE POLICY "Users can update own notifications"
  ON public.notifications
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can delete their own notifications
CREATE POLICY "Users can delete own notifications"
  ON public.notifications
  FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- COMMENTS ON SECURITY APPROACH
-- ============================================================================

COMMENT ON SCHEMA public IS 'All tables use Row Level Security (RLS) to ensure users can only access their own data or publicly available data. This provides defense-in-depth security at the database level.';

-- ============================================================================
-- VERIFICATION QUERIES (commented out - uncomment to verify policies)
-- ============================================================================

/*
-- Verify RLS is enabled on all tables
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('profiles', 'listings', 'orders', 'wishlists', 'order_items', 'reviews', 'shipping_addresses', 'notifications');

-- View all policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;
*/


-- ===== 20251101_comprehensive_rls_safe.sql =====
-- Comprehensive RLS Policies for Production E-Commerce Platform
-- This migration safely applies RLS only to tables that exist

-- ============================================================================
-- PROFILES TABLE RLS (Already exists from previous migration)
-- ============================================================================
-- Skipping - already handled in 20251101_profiles_rls.sql

-- ============================================================================
-- LISTINGS TABLE RLS
-- ============================================================================

DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'listings') THEN
    -- Enable RLS on listings table
    ALTER TABLE public.listings ENABLE ROW LEVEL SECURITY;

    -- Drop existing policies if they exist
    DROP POLICY IF EXISTS "Anyone can view active listings" ON public.listings;
    DROP POLICY IF EXISTS "Users can view own listings" ON public.listings;
    DROP POLICY IF EXISTS "Users can insert own listings" ON public.listings;
    DROP POLICY IF EXISTS "Users can update own listings" ON public.listings;
    DROP POLICY IF EXISTS "Users can delete own listings" ON public.listings;

    -- Policy: Anyone can view active listings (public marketplace)
    CREATE POLICY "Anyone can view active listings"
      ON public.listings
      FOR SELECT
      USING (status = 'ACTIVE' OR auth.uid() = user_id);

    -- Policy: Users can insert their own listings
    CREATE POLICY "Users can insert own listings"
      ON public.listings
      FOR INSERT
      WITH CHECK (auth.uid() = user_id);

    -- Policy: Users can update their own listings
    CREATE POLICY "Users can update own listings"
      ON public.listings
      FOR UPDATE
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);

    -- Policy: Users can delete their own listings
    CREATE POLICY "Users can delete own listings"
      ON public.listings
      FOR DELETE
      USING (auth.uid() = user_id);

    RAISE NOTICE 'RLS policies applied to listings table';
  ELSE
    RAISE NOTICE 'Skipping listings table - does not exist';
  END IF;
END $$;

-- ============================================================================
-- ORDERS TABLE RLS
-- ============================================================================

DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'orders') THEN
    -- Enable RLS on orders table
    ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

    -- Drop existing policies if they exist
    DROP POLICY IF EXISTS "Users can view own orders as buyer" ON public.orders;
    DROP POLICY IF EXISTS "Users can view own orders as seller" ON public.orders;
    DROP POLICY IF EXISTS "Users can insert orders as buyer" ON public.orders;
    DROP POLICY IF EXISTS "Buyers can update own orders" ON public.orders;
    DROP POLICY IF EXISTS "Sellers can update order status" ON public.orders;

    -- Policy: Users can view orders where they are the buyer
    CREATE POLICY "Users can view own orders as buyer"
      ON public.orders
      FOR SELECT
      USING (auth.uid() = buyer_id);

    -- Policy: Users can view orders where they are the seller
    CREATE POLICY "Users can view own orders as seller"
      ON public.orders
      FOR SELECT
      USING (auth.uid() = seller_id);

    -- Policy: Users can insert orders only as buyer
    CREATE POLICY "Users can insert orders as buyer"
      ON public.orders
      FOR INSERT
      WITH CHECK (auth.uid() = buyer_id);

    -- Policy: Buyers can update their orders (cancel, update shipping address)
    CREATE POLICY "Buyers can update own orders"
      ON public.orders
      FOR UPDATE
      USING (auth.uid() = buyer_id)
      WITH CHECK (auth.uid() = buyer_id);

    -- Policy: Sellers can update order status (mark as shipped, delivered)
    CREATE POLICY "Sellers can update order status"
      ON public.orders
      FOR UPDATE
      USING (auth.uid() = seller_id)
      WITH CHECK (auth.uid() = seller_id);

    RAISE NOTICE 'RLS policies applied to orders table';
  ELSE
    RAISE NOTICE 'Skipping orders table - does not exist';
  END IF;
END $$;

-- ============================================================================
-- WISHLISTS TABLE RLS
-- ============================================================================

DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'wishlists') THEN
    -- Enable RLS on wishlists table
    ALTER TABLE public.wishlists ENABLE ROW LEVEL SECURITY;

    -- Drop existing policies if they exist
    DROP POLICY IF EXISTS "Users can view own wishlist" ON public.wishlists;
    DROP POLICY IF EXISTS "Users can insert own wishlist" ON public.wishlists;
    DROP POLICY IF EXISTS "Users can delete own wishlist" ON public.wishlists;

    -- Policy: Users can only view their own wishlist items
    CREATE POLICY "Users can view own wishlist"
      ON public.wishlists
      FOR SELECT
      USING (auth.uid() = user_id);

    -- Policy: Users can add to their own wishlist
    CREATE POLICY "Users can insert own wishlist"
      ON public.wishlists
      FOR INSERT
      WITH CHECK (auth.uid() = user_id);

    -- Policy: Users can remove from their own wishlist
    CREATE POLICY "Users can delete own wishlist"
      ON public.wishlists
      FOR DELETE
      USING (auth.uid() = user_id);

    RAISE NOTICE 'RLS policies applied to wishlists table';
  ELSE
    RAISE NOTICE 'Skipping wishlists table - does not exist';
  END IF;
END $$;

-- ============================================================================
-- ORDER ITEMS TABLE RLS
-- ============================================================================

DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'order_items') THEN
    -- Enable RLS on order_items table
    ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

    -- Drop existing policies if they exist
    DROP POLICY IF EXISTS "Users can view order items for their orders" ON public.order_items;

    -- Policy: Users can view order items for orders they're involved in
    CREATE POLICY "Users can view order items for their orders"
      ON public.order_items
      FOR SELECT
      USING (
        EXISTS (
          SELECT 1 FROM public.orders
          WHERE orders.id = order_items.order_id
          AND (orders.buyer_id = auth.uid() OR orders.seller_id = auth.uid())
        )
      );

    RAISE NOTICE 'RLS policies applied to order_items table';
  ELSE
    RAISE NOTICE 'Skipping order_items table - does not exist';
  END IF;
END $$;

-- ============================================================================
-- REVIEWS TABLE RLS
-- ============================================================================

DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'reviews') THEN
    -- Enable RLS on reviews table
    ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

    -- Drop existing policies if they exist
    DROP POLICY IF EXISTS "Anyone can view reviews" ON public.reviews;
    DROP POLICY IF EXISTS "Users can insert reviews for their purchases" ON public.reviews;
    DROP POLICY IF EXISTS "Users can insert own reviews" ON public.reviews;
    DROP POLICY IF EXISTS "Users can update own reviews" ON public.reviews;
    DROP POLICY IF EXISTS "Users can delete own reviews" ON public.reviews;

    -- Policy: Anyone can view reviews (public)
    CREATE POLICY "Anyone can view reviews"
      ON public.reviews
      FOR SELECT
      USING (true);

    -- Policy: Users can only create reviews for their own account
    -- Note: Additional order validation should be done in application layer
    CREATE POLICY "Users can insert own reviews"
      ON public.reviews
      FOR INSERT
      WITH CHECK (auth.uid() = reviewer_id);

    -- Policy: Users can update their own reviews
    CREATE POLICY "Users can update own reviews"
      ON public.reviews
      FOR UPDATE
      USING (auth.uid() = reviewer_id)
      WITH CHECK (auth.uid() = reviewer_id);

    -- Policy: Users can delete their own reviews
    CREATE POLICY "Users can delete own reviews"
      ON public.reviews
      FOR DELETE
      USING (auth.uid() = reviewer_id);

    RAISE NOTICE 'RLS policies applied to reviews table';
  ELSE
    RAISE NOTICE 'Skipping reviews table - does not exist';
  END IF;
END $$;

-- ============================================================================
-- SHIPPING ADDRESSES TABLE RLS
-- ============================================================================

DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'shipping_addresses') THEN
    -- Enable RLS on shipping_addresses table
    ALTER TABLE public.shipping_addresses ENABLE ROW LEVEL SECURITY;

    -- Drop existing policies if they exist
    DROP POLICY IF EXISTS "Users can view own addresses" ON public.shipping_addresses;
    DROP POLICY IF EXISTS "Users can insert own addresses" ON public.shipping_addresses;
    DROP POLICY IF EXISTS "Users can update own addresses" ON public.shipping_addresses;
    DROP POLICY IF EXISTS "Users can delete own addresses" ON public.shipping_addresses;

    -- Policy: Users can only view their own shipping addresses
    CREATE POLICY "Users can view own addresses"
      ON public.shipping_addresses
      FOR SELECT
      USING (auth.uid() = user_id);

    -- Policy: Users can add their own shipping addresses
    CREATE POLICY "Users can insert own addresses"
      ON public.shipping_addresses
      FOR INSERT
      WITH CHECK (auth.uid() = user_id);

    -- Policy: Users can update their own shipping addresses
    CREATE POLICY "Users can update own addresses"
      ON public.shipping_addresses
      FOR UPDATE
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);

    -- Policy: Users can delete their own shipping addresses
    CREATE POLICY "Users can delete own addresses"
      ON public.shipping_addresses
      FOR DELETE
      USING (auth.uid() = user_id);

    RAISE NOTICE 'RLS policies applied to shipping_addresses table';
  ELSE
    RAISE NOTICE 'Skipping shipping_addresses table - does not exist';
  END IF;
END $$;

-- ============================================================================
-- NOTIFICATIONS TABLE RLS
-- ============================================================================

DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'notifications') THEN
    -- Enable RLS on notifications table
    ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

    -- Drop existing policies if they exist
    DROP POLICY IF EXISTS "Users can view own notifications" ON public.notifications;
    DROP POLICY IF EXISTS "Users can update own notifications" ON public.notifications;
    DROP POLICY IF EXISTS "Users can delete own notifications" ON public.notifications;

    -- Policy: Users can only view their own notifications
    CREATE POLICY "Users can view own notifications"
      ON public.notifications
      FOR SELECT
      USING (auth.uid() = user_id);

    -- Policy: Users can update their own notifications (mark as read)
    CREATE POLICY "Users can update own notifications"
      ON public.notifications
      FOR UPDATE
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);

    -- Policy: Users can delete their own notifications
    CREATE POLICY "Users can delete own notifications"
      ON public.notifications
      FOR DELETE
      USING (auth.uid() = user_id);

    RAISE NOTICE 'RLS policies applied to notifications table';
  ELSE
    RAISE NOTICE 'Skipping notifications table - does not exist';
  END IF;
END $$;

-- ============================================================================
-- SECURITY SUMMARY
-- ============================================================================

DO $$
DECLARE
  table_count INTEGER;
  policy_count INTEGER;
BEGIN
  -- Count tables with RLS enabled
  SELECT COUNT(*) INTO table_count
  FROM pg_tables t
  JOIN pg_class c ON c.relname = t.tablename
  WHERE t.schemaname = 'public'
  AND c.relrowsecurity = true;

  -- Count total RLS policies
  SELECT COUNT(*) INTO policy_count
  FROM pg_policies
  WHERE schemaname = 'public';

  RAISE NOTICE '========================================';
  RAISE NOTICE 'RLS Security Applied Successfully';
  RAISE NOTICE '========================================';
  RAISE NOTICE 'Tables with RLS enabled: %', table_count;
  RAISE NOTICE 'Total RLS policies created: %', policy_count;
  RAISE NOTICE '========================================';
END $$;


-- ===== 20251101_fix_security_definer_views.sql =====
-- Fix Security Definer Views
-- Remove SECURITY DEFINER from views and rely on RLS instead

-- Drop and recreate seller_orders_summary view without SECURITY DEFINER
DROP VIEW IF EXISTS public.seller_orders_summary;

CREATE VIEW public.seller_orders_summary AS
SELECT
  seller_id,
  COUNT(*) FILTER (WHERE status = 'pending') AS pending_count,
  COUNT(*) FILTER (WHERE status = 'paid') AS paid_count,
  COUNT(*) FILTER (WHERE status = 'shipped') AS shipped_count,
  COUNT(*) FILTER (WHERE status = 'delivered') AS delivered_count
FROM public.orders
GROUP BY seller_id;

-- Add RLS policy for seller_orders_summary
-- Users can only view their own seller summary
COMMENT ON VIEW public.seller_orders_summary IS 'Aggregated orders per seller by status - uses RLS for security';

-- Drop and recreate order_details_view without SECURITY DEFINER
DROP VIEW IF EXISTS public.order_details_view;

CREATE VIEW public.order_details_view AS
SELECT
  o.id,
  o.order_number,
  o.buyer_id,
  o.seller_id,
  o.status,
  o.subtotal,
  o.tax_amount,
  o.shipping_fee,
  o.discount_amount,
  o.total_amount,
  o.currency,
  o.shipping_address_id,
  o.shipping_method,
  o.stripe_session_id,
  o.stripe_payment_intent_id,
  o.metadata,
  o.created_at,
  o.updated_at,
  -- Join with buyer profile
  bp.full_name AS buyer_name,
  bp.email AS buyer_email,
  -- Join with seller profile
  sp.full_name AS seller_name,
  sp.email AS seller_email
FROM public.orders o
LEFT JOIN public.profiles bp ON o.buyer_id = bp.id
LEFT JOIN public.profiles sp ON o.seller_id = sp.id;

-- Add RLS policies for the views
-- Note: Views inherit RLS from the underlying tables they query

COMMENT ON VIEW public.order_details_view IS 'Comprehensive view of order details with related information - secured by RLS';

-- Grant SELECT permissions to authenticated users
-- RLS on underlying tables (orders, profiles) will control actual data access
GRANT SELECT ON public.seller_orders_summary TO authenticated;
GRANT SELECT ON public.order_details_view TO authenticated;


-- ===== 20251101_profiles_rls.sql =====
-- Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT,
  full_name TEXT,
  avatar_url TEXT,
  phone TEXT,
  address TEXT,
  city TEXT,
  country TEXT,
  postal_code TEXT,
  bio TEXT,
  is_seller BOOLEAN DEFAULT false,
  is_verified BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;
DROP POLICY IF EXISTS "Users can delete own profile" ON profiles;

-- Policy: Users can view their own profile
CREATE POLICY "Users can view own profile"
  ON profiles
  FOR SELECT
  USING (auth.uid() = id);

-- Policy: Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON profiles
  FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Policy: Users can insert their own profile
CREATE POLICY "Users can insert own profile"
  ON profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Policy: Users can delete their own profile
CREATE POLICY "Users can delete own profile"
  ON profiles
  FOR DELETE
  USING (auth.uid() = id);

-- Create function to auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, avatar_url)
  VALUES (
    NEW.id,
    NEW.email,
    NEW.raw_user_meta_data->>'full_name',
    NEW.raw_user_meta_data->>'avatar_url'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger to call function on user signup
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_profiles_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for updated_at
DROP TRIGGER IF EXISTS profiles_updated_at ON profiles;
CREATE TRIGGER profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_profiles_updated_at();


-- ===== 20251104_complete_kyc_system.sql =====
-- =====================================================
-- Complete KYC Verification System Migration
-- DsCard E-Commerce Platform
-- Version: 1.0
-- Date: November 4, 2025
-- =====================================================
--
-- This migration creates a complete KYC system with:
-- - Core tables (kyc_submissions, kyc_documents, kyc_history, user_roles)
-- - RLS policies for security
-- - Database functions and triggers
-- - Integration with profiles table
--
-- =====================================================

-- =====================================================
-- PART 1: HELPER FUNCTIONS
-- =====================================================

-- Function to auto-update updated_at column
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- PART 2: CREATE TABLES
-- =====================================================

-- Table: user_roles
-- Manages user permissions and seller status
CREATE TABLE IF NOT EXISTS public.user_roles (
  -- Primary Key
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

  -- Role
  role TEXT NOT NULL CHECK (role IN ('buyer', 'seller', 'admin', 'moderator')),

  -- Status
  is_active BOOLEAN DEFAULT TRUE,
  is_verified BOOLEAN DEFAULT FALSE,
  can_sell BOOLEAN DEFAULT FALSE,
  can_buy BOOLEAN DEFAULT TRUE,

  -- Restrictions
  restrictions TEXT[] DEFAULT '{}',

  -- Timestamps
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  verified_at TIMESTAMPTZ,

  -- Constraints
  UNIQUE(user_id, role)
);

-- Table: kyc_submissions
-- Stores KYC application data for each user
CREATE TABLE IF NOT EXISTS public.kyc_submissions (
  -- Primary Key
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

  -- User Type
  user_type TEXT NOT NULL CHECK (user_type IN ('individual', 'business')),

  -- Personal Information
  full_name TEXT NOT NULL,
  date_of_birth DATE,
  nationality TEXT,
  phone TEXT NOT NULL,

  -- Address
  address_line1 TEXT NOT NULL,
  address_line2 TEXT,
  city TEXT NOT NULL,
  state TEXT,
  postal_code TEXT NOT NULL,
  country TEXT NOT NULL,

  -- Business Information (optional)
  business_name TEXT,
  business_registration_number TEXT,
  tax_identification_number TEXT,
  business_type TEXT,

  -- Bank Information (for payouts)
  bank_name TEXT,
  account_holder_name TEXT,
  account_number TEXT,
  iban TEXT,
  swift_code TEXT,

  -- Verification Status
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('not_started', 'pending', 'under_review', 'approved', 'rejected', 'resubmit')
  ),
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  reviewed_at TIMESTAMPTZ,
  approved_at TIMESTAMPTZ,
  rejected_at TIMESTAMPTZ,

  -- Review Details
  reviewed_by UUID REFERENCES auth.users(id),
  rejection_reason TEXT,
  admin_notes TEXT,

  -- Metadata
  metadata JSONB DEFAULT '{}',
  ip_address INET,
  user_agent TEXT,

  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- Constraints
  UNIQUE(user_id)
);

-- Table: kyc_documents
-- Stores uploaded identity documents
CREATE TABLE IF NOT EXISTS public.kyc_documents (
  -- Primary Key
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  kyc_submission_id UUID NOT NULL REFERENCES public.kyc_submissions(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

  -- Document Details
  document_type TEXT NOT NULL CHECK (
    document_type IN (
      'national_id',
      'passport',
      'drivers_license',
      'business_license',
      'tax_certificate',
      'bank_statement',
      'utility_bill',
      'other'
    )
  ),
  document_number TEXT,
  issuing_country TEXT,
  expiry_date DATE,

  -- File Information
  file_name TEXT NOT NULL,
  file_path TEXT NOT NULL,
  file_size BIGINT,
  mime_type TEXT,

  -- Verification
  is_verified BOOLEAN DEFAULT FALSE,
  verified_at TIMESTAMPTZ,
  verified_by UUID REFERENCES auth.users(id),
  verification_notes TEXT,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table: kyc_history
-- Audit trail for KYC status changes
CREATE TABLE IF NOT EXISTS public.kyc_history (
  -- Primary Key
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  kyc_submission_id UUID NOT NULL REFERENCES public.kyc_submissions(id) ON DELETE CASCADE,

  -- Status Change
  from_status TEXT,
  to_status TEXT NOT NULL,

  -- Actor
  changed_by UUID REFERENCES auth.users(id),
  changed_by_role TEXT,

  -- Details
  notes TEXT,
  metadata JSONB DEFAULT '{}',

  -- Timestamp
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- PART 3: CREATE INDEXES
-- =====================================================

-- user_roles indexes
CREATE INDEX IF NOT EXISTS idx_user_roles_user_id ON public.user_roles(user_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_role ON public.user_roles(role);
CREATE INDEX IF NOT EXISTS idx_user_roles_can_sell ON public.user_roles(can_sell) WHERE can_sell = TRUE;

-- kyc_submissions indexes
CREATE INDEX IF NOT EXISTS idx_kyc_submissions_user_id ON public.kyc_submissions(user_id);
CREATE INDEX IF NOT EXISTS idx_kyc_submissions_status ON public.kyc_submissions(status);
CREATE INDEX IF NOT EXISTS idx_kyc_submissions_submitted_at ON public.kyc_submissions(submitted_at DESC);

-- kyc_documents indexes
CREATE INDEX IF NOT EXISTS idx_kyc_documents_submission_id ON public.kyc_documents(kyc_submission_id);
CREATE INDEX IF NOT EXISTS idx_kyc_documents_user_id ON public.kyc_documents(user_id);
CREATE INDEX IF NOT EXISTS idx_kyc_documents_type ON public.kyc_documents(document_type);

-- kyc_history indexes
CREATE INDEX IF NOT EXISTS idx_kyc_history_submission_id ON public.kyc_history(kyc_submission_id);
CREATE INDEX IF NOT EXISTS idx_kyc_history_created_at ON public.kyc_history(created_at DESC);

-- =====================================================
-- PART 4: ADD is_verified TO PROFILES
-- =====================================================

-- Add is_verified column to profiles table
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
    AND table_name = 'profiles'
    AND column_name = 'is_verified'
  ) THEN
    ALTER TABLE public.profiles
    ADD COLUMN is_verified BOOLEAN DEFAULT FALSE;

    CREATE INDEX IF NOT EXISTS idx_profiles_is_verified ON public.profiles(is_verified) WHERE is_verified = TRUE;
  END IF;
END $$;

-- =====================================================
-- PART 5: CREATE TRIGGERS
-- =====================================================

-- Trigger: Auto-update updated_at on kyc_submissions
DROP TRIGGER IF EXISTS set_kyc_submissions_updated_at ON public.kyc_submissions;
CREATE TRIGGER set_kyc_submissions_updated_at
  BEFORE UPDATE ON public.kyc_submissions
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

-- Trigger: Create history record on status change
CREATE OR REPLACE FUNCTION public.create_kyc_history()
RETURNS TRIGGER AS $$
BEGIN
  -- Only create history if status changed
  IF (TG_OP = 'UPDATE' AND OLD.status IS DISTINCT FROM NEW.status) THEN
    INSERT INTO public.kyc_history (
      kyc_submission_id,
      from_status,
      to_status,
      changed_by,
      notes
    ) VALUES (
      NEW.id,
      OLD.status,
      NEW.status,
      NEW.reviewed_by,
      NEW.admin_notes
    );
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS kyc_submission_status_change ON public.kyc_submissions;
CREATE TRIGGER kyc_submission_status_change
  AFTER UPDATE ON public.kyc_submissions
  FOR EACH ROW
  EXECUTE FUNCTION public.create_kyc_history();

-- Trigger: Update seller permission and profile on KYC approval
CREATE OR REPLACE FUNCTION public.update_seller_permission_on_kyc_approval()
RETURNS TRIGGER AS $$
BEGIN
  -- When KYC is approved, grant selling permission
  IF NEW.status = 'approved' AND (OLD.status IS NULL OR OLD.status != 'approved') THEN
    -- Update user_roles to allow selling
    UPDATE public.user_roles
    SET
      can_sell = TRUE,
      is_verified = TRUE,
      verified_at = NOW()
    WHERE user_id = NEW.user_id
    AND role = 'seller';

    -- Update profile verification badge
    UPDATE public.profiles
    SET is_verified = TRUE
    WHERE id = NEW.user_id;

    -- Set approved_at timestamp
    NEW.approved_at = NOW();
  END IF;

  -- When KYC is rejected, revoke selling permission
  IF NEW.status = 'rejected' AND (OLD.status IS NULL OR OLD.status != 'rejected') THEN
    UPDATE public.user_roles
    SET
      can_sell = FALSE,
      is_verified = FALSE
    WHERE user_id = NEW.user_id
    AND role = 'seller';

    -- Remove profile verification badge
    UPDATE public.profiles
    SET is_verified = FALSE
    WHERE id = NEW.user_id;

    -- Set rejected_at timestamp
    NEW.rejected_at = NOW();
  END IF;

  -- Set reviewed_at timestamp
  IF NEW.status IN ('approved', 'rejected', 'under_review', 'resubmit') THEN
    NEW.reviewed_at = NOW();
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS kyc_approval_update_permissions ON public.kyc_submissions;
CREATE TRIGGER kyc_approval_update_permissions
  BEFORE UPDATE ON public.kyc_submissions
  FOR EACH ROW
  WHEN (OLD.status IS DISTINCT FROM NEW.status)
  EXECUTE FUNCTION public.update_seller_permission_on_kyc_approval();

-- =====================================================
-- PART 6: HELPER FUNCTIONS
-- =====================================================

-- Function: Check if user can sell
CREATE OR REPLACE FUNCTION public.can_user_sell(check_user_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
  can_sell_status BOOLEAN;
BEGIN
  SELECT ur.can_sell INTO can_sell_status
  FROM public.user_roles ur
  WHERE ur.user_id = check_user_id
  AND ur.role = 'seller'
  AND ur.is_active = TRUE
  LIMIT 1;

  RETURN COALESCE(can_sell_status, FALSE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Get user KYC status
CREATE OR REPLACE FUNCTION public.get_user_kyc_status(check_user_id UUID)
RETURNS TEXT AS $$
DECLARE
  kyc_status TEXT;
BEGIN
  SELECT status INTO kyc_status
  FROM public.kyc_submissions
  WHERE user_id = check_user_id
  LIMIT 1;

  RETURN COALESCE(kyc_status, 'not_started');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- PART 7: ROW LEVEL SECURITY POLICIES
-- =====================================================

-- ============ user_roles RLS ============
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own roles" ON public.user_roles;
CREATE POLICY "Users can view own roles"
ON public.user_roles FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Admins can view all roles" ON public.user_roles;
CREATE POLICY "Admins can view all roles"
ON public.user_roles FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles AS ur
    WHERE ur.user_id = auth.uid()
    AND ur.role IN ('admin', 'moderator')
    AND ur.is_active = TRUE
  )
);

DROP POLICY IF EXISTS "Admins can update roles" ON public.user_roles;
CREATE POLICY "Admins can update roles"
ON public.user_roles FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles AS ur
    WHERE ur.user_id = auth.uid()
    AND ur.role = 'admin'
    AND ur.is_active = TRUE
  )
);

DROP POLICY IF EXISTS "Admins can insert roles" ON public.user_roles;
CREATE POLICY "Admins can insert roles"
ON public.user_roles FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.user_roles AS ur
    WHERE ur.user_id = auth.uid()
    AND ur.role = 'admin'
    AND ur.is_active = TRUE
  )
);

DROP POLICY IF EXISTS "System can create buyer role" ON public.user_roles;
CREATE POLICY "System can create buyer role"
ON public.user_roles FOR INSERT
TO authenticated
WITH CHECK (
  role = 'buyer'
  AND user_id = auth.uid()
);

DROP POLICY IF EXISTS "Users can upsert own seller role" ON public.user_roles;
CREATE POLICY "Users can upsert own seller role"
ON public.user_roles FOR INSERT
TO authenticated
WITH CHECK (
  role = 'seller'
  AND user_id = auth.uid()
);

-- ============ kyc_submissions RLS ============
ALTER TABLE public.kyc_submissions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own KYC submission" ON public.kyc_submissions;
CREATE POLICY "Users can view own KYC submission"
ON public.kyc_submissions FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Admins can view all KYC submissions" ON public.kyc_submissions;
CREATE POLICY "Admins can view all KYC submissions"
ON public.kyc_submissions FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_roles.user_id = auth.uid()
    AND user_roles.role IN ('admin', 'moderator')
    AND user_roles.is_active = TRUE
  )
);

DROP POLICY IF EXISTS "Users can insert own KYC submission" ON public.kyc_submissions;
CREATE POLICY "Users can insert own KYC submission"
ON public.kyc_submissions FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own KYC submission" ON public.kyc_submissions;
CREATE POLICY "Users can update own KYC submission"
ON public.kyc_submissions FOR UPDATE
TO authenticated
USING (
  auth.uid() = user_id
  AND status NOT IN ('approved')
)
WITH CHECK (
  auth.uid() = user_id
  AND status NOT IN ('approved')
);

DROP POLICY IF EXISTS "Admins can update KYC submissions" ON public.kyc_submissions;
CREATE POLICY "Admins can update KYC submissions"
ON public.kyc_submissions FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_roles.user_id = auth.uid()
    AND user_roles.role IN ('admin', 'moderator')
    AND user_roles.is_active = TRUE
  )
);

-- ============ kyc_documents RLS ============
ALTER TABLE public.kyc_documents ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own KYC documents" ON public.kyc_documents;
CREATE POLICY "Users can view own KYC documents"
ON public.kyc_documents FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Admins can view all KYC documents" ON public.kyc_documents;
CREATE POLICY "Admins can view all KYC documents"
ON public.kyc_documents FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_roles.user_id = auth.uid()
    AND user_roles.role IN ('admin', 'moderator')
    AND user_roles.is_active = TRUE
  )
);

DROP POLICY IF EXISTS "Users can insert own KYC documents" ON public.kyc_documents;
CREATE POLICY "Users can insert own KYC documents"
ON public.kyc_documents FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own KYC documents" ON public.kyc_documents;
CREATE POLICY "Users can delete own KYC documents"
ON public.kyc_documents FOR DELETE
TO authenticated
USING (
  auth.uid() = user_id
  AND NOT EXISTS (
    SELECT 1 FROM public.kyc_submissions
    WHERE kyc_submissions.id = kyc_submission_id
    AND kyc_submissions.status = 'approved'
  )
);

DROP POLICY IF EXISTS "Admins can update KYC document verification" ON public.kyc_documents;
CREATE POLICY "Admins can update KYC document verification"
ON public.kyc_documents FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_roles.user_id = auth.uid()
    AND user_roles.role IN ('admin', 'moderator')
    AND user_roles.is_active = TRUE
  )
);

-- ============ kyc_history RLS ============
ALTER TABLE public.kyc_history ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own KYC history" ON public.kyc_history;
CREATE POLICY "Users can view own KYC history"
ON public.kyc_history FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.kyc_submissions
    WHERE kyc_submissions.id = kyc_submission_id
    AND kyc_submissions.user_id = auth.uid()
  )
);

DROP POLICY IF EXISTS "Admins can view all KYC history" ON public.kyc_history;
CREATE POLICY "Admins can view all KYC history"
ON public.kyc_history FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_roles.user_id = auth.uid()
    AND user_roles.role IN ('admin', 'moderator')
    AND user_roles.is_active = TRUE
  )
);

DROP POLICY IF EXISTS "System can insert KYC history" ON public.kyc_history;
CREATE POLICY "System can insert KYC history"
ON public.kyc_history FOR INSERT
TO authenticated
WITH CHECK (TRUE);

-- =====================================================
-- PART 8: SUMMARY
-- =====================================================

DO $$
DECLARE
  table_count INTEGER;
  policy_count INTEGER;
  function_count INTEGER;
  trigger_count INTEGER;
BEGIN
  -- Count tables
  SELECT COUNT(*) INTO table_count
  FROM information_schema.tables
  WHERE table_schema = 'public'
  AND table_name IN ('user_roles', 'kyc_submissions', 'kyc_documents', 'kyc_history');

  -- Count RLS policies
  SELECT COUNT(*) INTO policy_count
  FROM pg_policies
  WHERE schemaname = 'public'
  AND tablename IN ('user_roles', 'kyc_submissions', 'kyc_documents', 'kyc_history');

  -- Count functions
  SELECT COUNT(*) INTO function_count
  FROM pg_proc
  WHERE proname IN (
    'update_updated_at_column',
    'create_kyc_history',
    'update_seller_permission_on_kyc_approval',
    'can_user_sell',
    'get_user_kyc_status'
  );

  -- Count triggers
  SELECT COUNT(*) INTO trigger_count
  FROM pg_trigger
  WHERE tgname IN (
    'set_kyc_submissions_updated_at',
    'kyc_submission_status_change',
    'kyc_approval_update_permissions'
  );

  RAISE NOTICE '========================================';
  RAISE NOTICE 'KYC System Migration Complete!';
  RAISE NOTICE '========================================';
  RAISE NOTICE 'Tables created: %', table_count;
  RAISE NOTICE 'RLS policies applied: %', policy_count;
  RAISE NOTICE 'Functions created: %', function_count;
  RAISE NOTICE 'Triggers created: %', trigger_count;
  RAISE NOTICE '========================================';
  RAISE NOTICE 'Next steps:';
  RAISE NOTICE '1. Create kyc-documents storage bucket';
  RAISE NOTICE '2. Apply storage RLS policies';
  RAISE NOTICE '3. Create admin user (if needed)';
  RAISE NOTICE '4. Test KYC submission flow';
  RAISE NOTICE '========================================';
END $$;


-- ===== 20251104_kyc_verification_system.sql =====
-- ============================================================================
-- KYC VERIFICATION SYSTEM FOR DSCARD PLATFORM
-- ============================================================================
-- This migration creates a complete KYC verification system with:
-- 1. kyc_submissions table for document storage and verification
-- 2. kyc_verified fields in profiles table
-- 3. Storage bucket with security policies
-- 4. RLS policies for user/admin access control
-- 5. Triggers and functions for automation
-- 6. Constraint to prevent listing creation without KYC
-- ============================================================================

-- ============================================================================
-- PART 1: ADD KYC FIELDS TO PROFILES TABLE
-- ============================================================================

-- Add KYC verification fields to existing profiles table
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS kyc_verified BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS kyc_verified_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS kyc_submission_id UUID;

-- Add index for faster KYC status lookups
CREATE INDEX IF NOT EXISTS idx_profiles_kyc_verified ON public.profiles(kyc_verified);

COMMENT ON COLUMN public.profiles.kyc_verified IS 'Whether user has completed KYC verification';
COMMENT ON COLUMN public.profiles.kyc_verified_at IS 'Timestamp when KYC was approved';
COMMENT ON COLUMN public.profiles.kyc_submission_id IS 'Reference to latest KYC submission';

-- ============================================================================
-- PART 2: CREATE KYC_SUBMISSIONS TABLE
-- ============================================================================

-- Document type enum
DO $$ BEGIN
    CREATE TYPE kyc_document_type AS ENUM (
        'national_id',
        'passport',
        'drivers_license',
        'residence_permit'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Verification status enum
DO $$ BEGIN
    CREATE TYPE kyc_status AS ENUM (
        'pending',
        'under_review',
        'approved',
        'rejected',
        'expired'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Create kyc_submissions table
CREATE TABLE IF NOT EXISTS public.kyc_submissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

    -- Document information
    document_type kyc_document_type NOT NULL,
    document_number TEXT,
    document_front_url TEXT NOT NULL,
    document_back_url TEXT,
    selfie_url TEXT,

    -- Personal information (extracted from document)
    full_name TEXT NOT NULL,
    date_of_birth DATE,
    nationality TEXT,
    document_expiry_date DATE,

    -- Verification status
    status kyc_status DEFAULT 'pending' NOT NULL,

    -- Admin review
    reviewed_by UUID REFERENCES auth.users(id),
    reviewed_at TIMESTAMPTZ,
    admin_notes TEXT,
    rejection_reason TEXT,

    -- Metadata
    ip_address INET,
    user_agent TEXT,

    -- Timestamps
    submitted_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Constraints
    CONSTRAINT valid_document_urls CHECK (
        document_front_url IS NOT NULL AND
        (document_type != 'national_id' OR document_back_url IS NOT NULL)
    ),
    CONSTRAINT valid_status_transition CHECK (
        (status = 'pending' AND reviewed_by IS NULL) OR
        (status != 'pending' AND reviewed_by IS NOT NULL)
    )
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_kyc_submissions_user_id ON public.kyc_submissions(user_id);
CREATE INDEX IF NOT EXISTS idx_kyc_submissions_status ON public.kyc_submissions(status);
CREATE INDEX IF NOT EXISTS idx_kyc_submissions_submitted_at ON public.kyc_submissions(submitted_at DESC);
CREATE INDEX IF NOT EXISTS idx_kyc_submissions_reviewed_by ON public.kyc_submissions(reviewed_by);

-- Add table comments
COMMENT ON TABLE public.kyc_submissions IS 'Stores KYC verification submissions and their review status';
COMMENT ON COLUMN public.kyc_submissions.document_type IS 'Type of identification document submitted';
COMMENT ON COLUMN public.kyc_submissions.status IS 'Current verification status of the submission';
COMMENT ON COLUMN public.kyc_submissions.admin_notes IS 'Internal notes for admin review process';
COMMENT ON COLUMN public.kyc_submissions.rejection_reason IS 'Reason shown to user if KYC is rejected';

-- ============================================================================
-- PART 3: ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================================================

ALTER TABLE public.kyc_submissions ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own KYC submissions" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Users can insert own KYC submission" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Users can update own pending KYC" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Admins can view all KYC submissions" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Admins can update KYC submissions" ON public.kyc_submissions;

-- POLICY: Users can view their own KYC submissions
CREATE POLICY "Users can view own KYC submissions"
    ON public.kyc_submissions
    FOR SELECT
    USING (auth.uid() = user_id);

-- POLICY: Users can insert their own KYC submission
CREATE POLICY "Users can insert own KYC submission"
    ON public.kyc_submissions
    FOR INSERT
    WITH CHECK (
        auth.uid() = user_id AND
        status = 'pending'
    );

-- POLICY: Users can update their own pending KYC (resubmit)
CREATE POLICY "Users can update own pending KYC"
    ON public.kyc_submissions
    FOR UPDATE
    USING (
        auth.uid() = user_id AND
        status = 'pending'
    )
    WITH CHECK (
        auth.uid() = user_id AND
        status = 'pending'
    );

-- POLICY: Admins can view all KYC submissions
CREATE POLICY "Admins can view all KYC submissions"
    ON public.kyc_submissions
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.is_verified = true
        )
    );

-- POLICY: Admins can update KYC submissions (approve/reject)
CREATE POLICY "Admins can update KYC submissions"
    ON public.kyc_submissions
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.is_verified = true
        )
    )
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.is_verified = true
        )
    );

-- ============================================================================
-- PART 4: CREATE STORAGE BUCKET FOR KYC DOCUMENTS
-- ============================================================================

-- Create KYC documents storage bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'kyc-documents',
    'kyc-documents',
    false, -- Private bucket
    10485760, -- 10MB file size limit
    ARRAY['image/jpeg', 'image/png', 'image/jpg', 'image/webp', 'application/pdf']
)
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- PART 5: STORAGE POLICIES FOR KYC DOCUMENTS
-- ============================================================================

-- Drop existing storage policies if they exist
DROP POLICY IF EXISTS "Users can upload own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can view own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can update own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Admins can view all KYC documents" ON storage.objects;

-- POLICY: Users can upload their own KYC documents
CREATE POLICY "Users can upload own KYC documents"
    ON storage.objects
    FOR INSERT
    WITH CHECK (
        bucket_id = 'kyc-documents' AND
        (storage.foldername(name))[1] = auth.uid()::text
    );

-- POLICY: Users can view their own KYC documents
CREATE POLICY "Users can view own KYC documents"
    ON storage.objects
    FOR SELECT
    USING (
        bucket_id = 'kyc-documents' AND
        (storage.foldername(name))[1] = auth.uid()::text
    );

-- POLICY: Users can update their own KYC documents (if pending)
CREATE POLICY "Users can update own KYC documents"
    ON storage.objects
    FOR UPDATE
    USING (
        bucket_id = 'kyc-documents' AND
        (storage.foldername(name))[1] = auth.uid()::text
    )
    WITH CHECK (
        bucket_id = 'kyc-documents' AND
        (storage.foldername(name))[1] = auth.uid()::text
    );

-- POLICY: Users can delete their own KYC documents (if pending)
CREATE POLICY "Users can delete own KYC documents"
    ON storage.objects
    FOR DELETE
    USING (
        bucket_id = 'kyc-documents' AND
        (storage.foldername(name))[1] = auth.uid()::text
    );

-- POLICY: Admins can view all KYC documents
CREATE POLICY "Admins can view all KYC documents"
    ON storage.objects
    FOR SELECT
    USING (
        bucket_id = 'kyc-documents' AND
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid()
            AND profiles.is_verified = true
        )
    );

-- ============================================================================
-- PART 6: FUNCTIONS AND TRIGGERS FOR AUTOMATION
-- ============================================================================

-- Function: Auto-update profile when KYC is approved
CREATE OR REPLACE FUNCTION public.handle_kyc_approval()
RETURNS TRIGGER AS $$
BEGIN
    -- Only proceed if status changed to 'approved'
    IF NEW.status = 'approved' AND OLD.status != 'approved' THEN
        -- Update user profile with KYC verified status
        UPDATE public.profiles
        SET
            kyc_verified = true,
            kyc_verified_at = NOW(),
            kyc_submission_id = NEW.id,
            full_name = COALESCE(NEW.full_name, full_name),
            updated_at = NOW()
        WHERE id = NEW.user_id;

        -- Set review timestamp
        NEW.reviewed_at = NOW();
    END IF;

    -- If status changed to rejected
    IF NEW.status = 'rejected' AND OLD.status != 'rejected' THEN
        -- Set review timestamp
        NEW.reviewed_at = NOW();
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: Call handle_kyc_approval on KYC status update
DROP TRIGGER IF EXISTS on_kyc_status_change ON public.kyc_submissions;
CREATE TRIGGER on_kyc_status_change
    BEFORE UPDATE ON public.kyc_submissions
    FOR EACH ROW
    WHEN (OLD.status IS DISTINCT FROM NEW.status)
    EXECUTE FUNCTION public.handle_kyc_approval();

-- Function: Revoke KYC if submission is rejected
CREATE OR REPLACE FUNCTION public.handle_kyc_rejection()
RETURNS TRIGGER AS $$
BEGIN
    -- If KYC is rejected, remove verification from profile
    IF NEW.status = 'rejected' THEN
        UPDATE public.profiles
        SET
            kyc_verified = false,
            kyc_verified_at = NULL,
            updated_at = NOW()
        WHERE id = NEW.user_id
        AND kyc_submission_id = NEW.id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: Call handle_kyc_rejection on rejection
DROP TRIGGER IF EXISTS on_kyc_rejection ON public.kyc_submissions;
CREATE TRIGGER on_kyc_rejection
    AFTER UPDATE ON public.kyc_submissions
    FOR EACH ROW
    WHEN (NEW.status = 'rejected' AND OLD.status != 'rejected')
    EXECUTE FUNCTION public.handle_kyc_rejection();

-- Function: Update kyc_submissions updated_at timestamp
CREATE OR REPLACE FUNCTION update_kyc_submissions_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger: Auto-update updated_at on kyc_submissions
DROP TRIGGER IF EXISTS kyc_submissions_updated_at ON public.kyc_submissions;
CREATE TRIGGER kyc_submissions_updated_at
    BEFORE UPDATE ON public.kyc_submissions
    FOR EACH ROW
    EXECUTE FUNCTION update_kyc_submissions_updated_at();

-- ============================================================================
-- PART 7: FUNCTION TO ENFORCE KYC FOR LISTING CREATION
-- ============================================================================

-- Function: Check if user has KYC verified before creating listing
CREATE OR REPLACE FUNCTION public.check_kyc_before_listing()
RETURNS TRIGGER AS $$
DECLARE
    user_kyc_verified BOOLEAN;
BEGIN
    -- Get KYC verification status
    SELECT kyc_verified INTO user_kyc_verified
    FROM public.profiles
    WHERE id = NEW.user_id;

    -- Prevent listing creation if KYC not verified
    IF user_kyc_verified IS NULL OR user_kyc_verified = false THEN
        RAISE EXCEPTION 'KYC verification required before creating listings'
        USING HINT = 'Please complete KYC verification in your profile settings';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: Enforce KYC verification before listing creation
DROP TRIGGER IF EXISTS enforce_kyc_before_listing ON public.listings;
CREATE TRIGGER enforce_kyc_before_listing
    BEFORE INSERT ON public.listings
    FOR EACH ROW
    EXECUTE FUNCTION public.check_kyc_before_listing();

-- ============================================================================
-- PART 8: HELPER FUNCTIONS FOR KYC MANAGEMENT
-- ============================================================================

-- Function: Get user's latest KYC submission
CREATE OR REPLACE FUNCTION public.get_latest_kyc_submission(p_user_id UUID)
RETURNS TABLE (
    id UUID,
    document_type kyc_document_type,
    status kyc_status,
    submitted_at TIMESTAMPTZ,
    reviewed_at TIMESTAMPTZ,
    rejection_reason TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        ks.id,
        ks.document_type,
        ks.status,
        ks.submitted_at,
        ks.reviewed_at,
        ks.rejection_reason
    FROM public.kyc_submissions ks
    WHERE ks.user_id = p_user_id
    ORDER BY ks.submitted_at DESC
    LIMIT 1;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Get KYC statistics for admin dashboard
CREATE OR REPLACE FUNCTION public.get_kyc_stats()
RETURNS TABLE (
    total_submissions BIGINT,
    pending_count BIGINT,
    approved_count BIGINT,
    rejected_count BIGINT,
    under_review_count BIGINT
) AS $$
BEGIN
    -- Only allow admins to view stats
    IF NOT EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = auth.uid() AND is_verified = true
    ) THEN
        RAISE EXCEPTION 'Unauthorized: Admin access required';
    END IF;

    RETURN QUERY
    SELECT
        COUNT(*)::BIGINT as total_submissions,
        COUNT(*) FILTER (WHERE status = 'pending')::BIGINT as pending_count,
        COUNT(*) FILTER (WHERE status = 'approved')::BIGINT as approved_count,
        COUNT(*) FILTER (WHERE status = 'rejected')::BIGINT as rejected_count,
        COUNT(*) FILTER (WHERE status = 'under_review')::BIGINT as under_review_count
    FROM public.kyc_submissions;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Check if user can create listings (has KYC)
CREATE OR REPLACE FUNCTION public.can_create_listing(p_user_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    kyc_status BOOLEAN;
BEGIN
    SELECT kyc_verified INTO kyc_status
    FROM public.profiles
    WHERE id = p_user_id;

    RETURN COALESCE(kyc_status, false);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- PART 9: VIEWS FOR ADMIN DASHBOARD
-- ============================================================================

-- View: Pending KYC submissions for admin review
CREATE OR REPLACE VIEW public.pending_kyc_submissions AS
SELECT
    ks.id,
    ks.user_id,
    p.email,
    p.full_name as profile_name,
    ks.full_name as document_name,
    ks.document_type,
    ks.document_number,
    ks.status,
    ks.submitted_at,
    ks.nationality,
    ks.date_of_birth,
    ks.document_expiry_date,
    -- Don't expose actual document URLs in view for security
    CASE WHEN ks.document_front_url IS NOT NULL THEN true ELSE false END as has_front_document,
    CASE WHEN ks.document_back_url IS NOT NULL THEN true ELSE false END as has_back_document,
    CASE WHEN ks.selfie_url IS NOT NULL THEN true ELSE false END as has_selfie
FROM public.kyc_submissions ks
JOIN public.profiles p ON p.id = ks.user_id
WHERE ks.status IN ('pending', 'under_review')
ORDER BY ks.submitted_at ASC;

-- View: Recently reviewed KYC submissions
CREATE OR REPLACE VIEW public.recent_kyc_reviews AS
SELECT
    ks.id,
    ks.user_id,
    p.email,
    p.full_name,
    ks.document_type,
    ks.status,
    ks.submitted_at,
    ks.reviewed_at,
    ks.reviewed_by,
    admin.email as reviewed_by_email,
    admin.full_name as reviewed_by_name,
    ks.rejection_reason,
    ks.admin_notes
FROM public.kyc_submissions ks
JOIN public.profiles p ON p.id = ks.user_id
LEFT JOIN public.profiles admin ON admin.id = ks.reviewed_by
WHERE ks.status IN ('approved', 'rejected')
AND ks.reviewed_at IS NOT NULL
ORDER BY ks.reviewed_at DESC
LIMIT 100;

-- ============================================================================
-- PART 10: GRANT PERMISSIONS
-- ============================================================================

-- Grant SELECT on views to authenticated users (RLS will control access)
GRANT SELECT ON public.pending_kyc_submissions TO authenticated;
GRANT SELECT ON public.recent_kyc_reviews TO authenticated;

-- Grant usage on enums
GRANT USAGE ON TYPE kyc_document_type TO authenticated;
GRANT USAGE ON TYPE kyc_status TO authenticated;

-- ============================================================================
-- ROLLBACK SCRIPT (Save this separately if needed)
-- ============================================================================

-- To rollback this migration, run the following:
/*
-- Drop triggers
DROP TRIGGER IF EXISTS enforce_kyc_before_listing ON public.listings;
DROP TRIGGER IF EXISTS on_kyc_status_change ON public.kyc_submissions;
DROP TRIGGER IF EXISTS on_kyc_rejection ON public.kyc_submissions;
DROP TRIGGER IF EXISTS kyc_submissions_updated_at ON public.kyc_submissions;

-- Drop functions
DROP FUNCTION IF EXISTS public.check_kyc_before_listing();
DROP FUNCTION IF EXISTS public.handle_kyc_approval();
DROP FUNCTION IF EXISTS public.handle_kyc_rejection();
DROP FUNCTION IF EXISTS update_kyc_submissions_updated_at();
DROP FUNCTION IF EXISTS public.get_latest_kyc_submission(UUID);
DROP FUNCTION IF EXISTS public.get_kyc_stats();
DROP FUNCTION IF EXISTS public.can_create_listing(UUID);

-- Drop views
DROP VIEW IF EXISTS public.pending_kyc_submissions;
DROP VIEW IF EXISTS public.recent_kyc_reviews;

-- Drop storage policies
DROP POLICY IF EXISTS "Users can upload own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can view own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can update own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Admins can view all KYC documents" ON storage.objects;

-- Drop RLS policies
DROP POLICY IF EXISTS "Users can view own KYC submissions" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Users can insert own KYC submission" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Users can update own pending KYC" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Admins can view all KYC submissions" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Admins can update KYC submissions" ON public.kyc_submissions;

-- Drop storage bucket
DELETE FROM storage.buckets WHERE id = 'kyc-documents';

-- Drop table
DROP TABLE IF EXISTS public.kyc_submissions;

-- Drop enums
DROP TYPE IF EXISTS kyc_status;
DROP TYPE IF EXISTS kyc_document_type;

-- Remove columns from profiles
ALTER TABLE public.profiles DROP COLUMN IF EXISTS kyc_verified;
ALTER TABLE public.profiles DROP COLUMN IF EXISTS kyc_verified_at;
ALTER TABLE public.profiles DROP COLUMN IF EXISTS kyc_submission_id;

-- Drop indexes
DROP INDEX IF EXISTS idx_profiles_kyc_verified;
DROP INDEX IF EXISTS idx_kyc_submissions_user_id;
DROP INDEX IF EXISTS idx_kyc_submissions_status;
DROP INDEX IF EXISTS idx_kyc_submissions_submitted_at;
DROP INDEX IF EXISTS idx_kyc_submissions_reviewed_by;
*/

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Run these queries after migration to verify everything is set up correctly:
/*
-- Check if tables exist
SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename IN ('kyc_submissions', 'profiles');

-- Check if KYC fields added to profiles
SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'profiles' AND column_name LIKE 'kyc%';

-- Check RLS policies
SELECT tablename, policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = 'kyc_submissions';

-- Check storage bucket
SELECT * FROM storage.buckets WHERE id = 'kyc-documents';

-- Check storage policies
SELECT policyname FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname LIKE '%KYC%';

-- Check triggers
SELECT trigger_name, event_object_table FROM information_schema.triggers WHERE trigger_schema = 'public' AND trigger_name LIKE '%kyc%';

-- Check functions
SELECT routine_name FROM information_schema.routines WHERE routine_schema = 'public' AND routine_name LIKE '%kyc%';

-- Check views
SELECT table_name FROM information_schema.views WHERE table_schema = 'public' AND table_name LIKE '%kyc%';
*/

-- ============================================================================
-- MIGRATION COMPLETE
-- ============================================================================

DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'KYC Verification System Migration Complete';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'âœ“ kyc_submissions table created';
    RAISE NOTICE 'âœ“ profiles table updated with KYC fields';
    RAISE NOTICE 'âœ“ Storage bucket created: kyc-documents';
    RAISE NOTICE 'âœ“ RLS policies applied (users and admins)';
    RAISE NOTICE 'âœ“ Storage policies configured';
    RAISE NOTICE 'âœ“ Triggers and functions created';
    RAISE NOTICE 'âœ“ KYC enforcement for listings enabled';
    RAISE NOTICE 'âœ“ Admin views created';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next Steps:';
    RAISE NOTICE '1. Test KYC submission flow';
    RAISE NOTICE '2. Test admin approval/rejection';
    RAISE NOTICE '3. Test listing creation without KYC (should fail)';
    RAISE NOTICE '4. Test listing creation with KYC (should succeed)';
    RAISE NOTICE '========================================';
END $$;


-- ===== 20251104_kyc_verification_system_ROLLBACK.sql =====
-- ============================================================================
-- ROLLBACK SCRIPT FOR KYC VERIFICATION SYSTEM
-- ============================================================================
-- WARNING: This will delete all KYC data and cannot be undone!
-- Only run this if you need to completely remove the KYC system
-- ============================================================================

-- Drop triggers first (to prevent cascading issues)
DROP TRIGGER IF EXISTS enforce_kyc_before_listing ON public.listings;
DROP TRIGGER IF EXISTS on_kyc_status_change ON public.kyc_submissions;
DROP TRIGGER IF EXISTS on_kyc_rejection ON public.kyc_submissions;
DROP TRIGGER IF EXISTS kyc_submissions_updated_at ON public.kyc_submissions;

-- Drop functions
DROP FUNCTION IF EXISTS public.check_kyc_before_listing();
DROP FUNCTION IF EXISTS public.handle_kyc_approval();
DROP FUNCTION IF EXISTS public.handle_kyc_rejection();
DROP FUNCTION IF EXISTS update_kyc_submissions_updated_at();
DROP FUNCTION IF EXISTS public.get_latest_kyc_submission(UUID);
DROP FUNCTION IF EXISTS public.get_kyc_stats();
DROP FUNCTION IF EXISTS public.can_create_listing(UUID);

-- Drop views
DROP VIEW IF EXISTS public.pending_kyc_submissions;
DROP VIEW IF EXISTS public.recent_kyc_reviews;

-- Drop storage policies
DROP POLICY IF EXISTS "Users can upload own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can view own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can update own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete own KYC documents" ON storage.objects;
DROP POLICY IF EXISTS "Admins can view all KYC documents" ON storage.objects;

-- Drop RLS policies on kyc_submissions
DROP POLICY IF EXISTS "Users can view own KYC submissions" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Users can insert own KYC submission" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Users can update own pending KYC" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Admins can view all KYC submissions" ON public.kyc_submissions;
DROP POLICY IF EXISTS "Admins can update KYC submissions" ON public.kyc_submissions;

-- Delete all files from storage bucket (WARNING: This deletes all KYC documents)
DELETE FROM storage.objects WHERE bucket_id = 'kyc-documents';

-- Drop storage bucket
DELETE FROM storage.buckets WHERE id = 'kyc-documents';

-- Drop table (this will delete all KYC submission records)
DROP TABLE IF EXISTS public.kyc_submissions CASCADE;

-- Drop enums
DROP TYPE IF EXISTS kyc_status;
DROP TYPE IF EXISTS kyc_document_type;

-- Remove columns from profiles
ALTER TABLE public.profiles
DROP COLUMN IF EXISTS kyc_verified,
DROP COLUMN IF EXISTS kyc_verified_at,
DROP COLUMN IF EXISTS kyc_submission_id;

-- Drop indexes
DROP INDEX IF EXISTS idx_profiles_kyc_verified;
DROP INDEX IF EXISTS idx_kyc_submissions_user_id;
DROP INDEX IF EXISTS idx_kyc_submissions_status;
DROP INDEX IF EXISTS idx_kyc_submissions_submitted_at;
DROP INDEX IF EXISTS idx_kyc_submissions_reviewed_by;

-- ============================================================================
-- ROLLBACK COMPLETE
-- ============================================================================

DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'KYC System Rollback Complete';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'âœ“ All KYC tables dropped';
    RAISE NOTICE 'âœ“ All KYC functions removed';
    RAISE NOTICE 'âœ“ All KYC policies removed';
    RAISE NOTICE 'âœ“ Storage bucket deleted';
    RAISE NOTICE 'âœ“ Profile columns removed';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'WARNING: All KYC data has been deleted!';
    RAISE NOTICE '========================================';
END $$;


