'use client'

import { useState, useEffect } from 'react'
import { Card, CardContent } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { ShoppingCart, Heart, Package } from 'lucide-react'
import Link from 'next/link'
import { createClientComponentClient } from '@/lib/supabase/client'
import { VerifiedBadge } from '@/components/ui/verified-badge'

interface Product {
  id: string
  title: string
  price: number
  thumbnail: string | null
  images: string[] | null
  location: string | null
  condition: string
  category: string | null
  status: string
  seller?: {
    id: string
    full_name: string | null
    avatar_url: string | null
    kyc_verified: boolean
  }
}

// Raw Supabase response type where seller comes as an array
interface RawProduct {
  id: string
  title: string
  price: number
  thumbnail: string | null
  images: string[] | null
  location: string | null
  condition: string
  category: string | null
  status: string
  seller: {
    id: string
    full_name: string | null
    avatar_url: string | null
    kyc_verified: boolean
  }[]
}

export function FeaturedProducts() {
  const [products, setProducts] = useState<Product[]>([])
  const [loading, setLoading] = useState(true)
  const supabase = createClientComponentClient()

  useEffect(() => {
    async function fetchFeaturedProducts() {
      // Fetch latest active listings with seller info
      const { data, error } = await supabase
        .from('listings')
        .select('id, title, price, thumbnail, images, location, condition, category, status, seller:profiles!user_id(id, full_name, avatar_url, kyc_verified)')
        .eq('status', 'ACTIVE')
        .order('created_at', { ascending: false })
        .limit(4)

      if (error) {
        console.error('Error fetching featured products:', error)
      } else if (data) {
        // Transform data to handle seller as single object
        const rawData = data as unknown as RawProduct[]
        const transformedData: Product[] = rawData.map(product => ({
          ...product,
          seller: Array.isArray(product.seller) && product.seller.length > 0
            ? product.seller[0]
            : undefined
        }))
        setProducts(transformedData)
      }

      setLoading(false)
    }

    fetchFeaturedProducts()
  }, [supabase])

  if (!loading && products.length === 0) {
    return null // Don't show section if no products
  }

  return (
    <section className="py-12">
      <div className="container">
        <div className="mb-6 flex items-center justify-between">
          <div>
            <h2 className="text-2xl font-bold tracking-tight">Featured Products</h2>
            <p className="text-sm text-muted-foreground">
              Handpicked items from verified sellers
            </p>
          </div>
          <Link href="/browse" className="text-sm text-primary hover:underline">
            View all →
          </Link>
        </div>

        {loading ? (
          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4">
            {[1, 2, 3, 4].map((i) => (
              <Card key={i} className="overflow-hidden animate-pulse">
                <div className="aspect-square bg-gray-200" />
                <CardContent className="p-4 space-y-2">
                  <div className="h-4 bg-gray-200 rounded" />
                  <div className="h-4 bg-gray-200 rounded w-2/3" />
                </CardContent>
              </Card>
            ))}
          </div>
        ) : (
          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4">
            {products.map((product) => (
              <FeaturedCard key={product.id} product={product} />
            ))}
          </div>
        )}
      </div>
    </section>
  )
}

function FeaturedCard({ product }: { product: Product }) {
  return (
    <Card className="group overflow-hidden">
      <Link href={`/product/${product.id}`}>
        <div className="relative aspect-square overflow-hidden bg-gray-100">
          {(product.thumbnail || (product.images && product.images[0])) ? (
            <img
              src={product.thumbnail || (product.images && product.images[0]) || ''}
              alt={product.title}
              className="object-cover w-full h-full"
            />
          ) : (
            <div className="absolute inset-0 flex items-center justify-center bg-gray-200">
              <Package className="h-16 w-16 text-gray-400" />
            </div>
          )}
          <div className="absolute inset-x-0 bottom-0 flex translate-y-full gap-2 bg-background/95 p-3 backdrop-blur transition-transform group-hover:translate-y-0">
            <Button size="sm" variant="outline" className="flex-1">
              <Heart className="mr-2 h-4 w-4" />
              Save
            </Button>
            <Button size="sm" className="flex-1">
              <ShoppingCart className="mr-2 h-4 w-4" />
              Add
            </Button>
          </div>
        </div>
      </Link>

      <CardContent className="p-4">
        {product.category && (
          <Badge variant="outline" className="mb-2 text-xs">
            {product.category}
          </Badge>
        )}
        <Link href={`/product/${product.id}`}>
          <h3 className="line-clamp-2 text-sm font-medium hover:underline">
            {product.title}
          </h3>
        </Link>

        <div className="mt-2 flex items-baseline gap-2">
          <p className="text-lg font-bold">{product.price.toFixed(3)} BHD</p>
        </div>

        <div className="mt-2 flex items-center gap-2 text-xs text-muted-foreground">
          {product.location && <span>{product.location}</span>}
          {product.location && <span>•</span>}
          <Badge variant="secondary" className="text-xs">
            {product.condition}
          </Badge>
        </div>

        {product.seller && (
          <div className="mt-2 flex items-center gap-1 text-xs text-muted-foreground">
            <span>{product.seller.full_name || 'Seller'}</span>
            <VerifiedBadge verified={product.seller.kyc_verified} size="xs" />
          </div>
        )}
      </CardContent>
    </Card>
  )
}