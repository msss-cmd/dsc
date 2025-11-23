'use client'

import { useState, useEffect } from 'react'
import { Card, CardContent } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Heart, Package } from 'lucide-react'
import Link from 'next/link'
import { useLanguage } from '@/contexts/language-context'
import { createClientComponentClient } from '@/lib/supabase/client'

interface Product {
  id: string
  title: string
  price: number
  image_url: string | null
  location: string | null
  condition: string
}

export function WatchList() {
  const { t } = useLanguage()
  const [products, setProducts] = useState<Product[]>([])
  const [loading, setLoading] = useState(true)
  const supabase = createClientComponentClient()

  useEffect(() => {
    async function fetchWatchlist() {
      const { data: { user } } = await supabase.auth.getUser()

      if (!user) {
        setLoading(false)
        return
      }

      // Fetch user's wishlist
      const { data: wishlistData } = await supabase
        .from('wishlists')
        .select('listing_id')
        .eq('user_id', user.id)

      if (wishlistData && wishlistData.length > 0) {
        const listingIds = wishlistData.map(w => w.listing_id)

        const { data } = await supabase
          .from('listings')
          .select('id, title, price, image_url, location, condition, status')
          .in('id', listingIds)
          .eq('status', 'ACTIVE')
          .limit(4)

        if (data) {
          setProducts(data)
        }
      }

      setLoading(false)
    }

    fetchWatchlist()
  }, [])

  if (!loading && products.length === 0) {
    return null // Don't show section if no products in wishlist
  }

  return (
    <section className="bg-secondary/30 py-12">
      <div className="container">
        <div className="mb-6 flex items-center justify-between">
          <h2 className="text-2xl font-bold tracking-tight">{t('home.watchList.title')}</h2>
          <Link href="/wishlist" className="text-sm text-primary hover:underline">
            {t('home.watchList.viewList')} →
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
              <WatchListCard key={product.id} product={product} />
            ))}
          </div>
        )}
      </div>
    </section>
  )
}

function WatchListCard({ product }: { product: Product }) {
  const { t } = useLanguage()

  return (
    <Card className="group overflow-hidden">
      <Link href={`/product/${product.id}`}>
        <div className="relative aspect-square overflow-hidden bg-gray-100">
          {product.image_url ? (
            <img
              src={product.image_url}
              alt={product.title}
              className="object-cover w-full h-full"
            />
          ) : (
            <div className="absolute inset-0 flex items-center justify-center bg-gray-200">
              <Package className="h-16 w-16 text-gray-400" />
            </div>
          )}
          <div className="absolute right-2 top-2 rounded-full bg-primary p-2 text-primary-foreground">
            <Heart className="h-4 w-4 fill-current" />
          </div>
        </div>
      </Link>

      <CardContent className="p-4">
        <Link href={`/product/${product.id}`}>
          <h3 className="line-clamp-2 text-sm font-medium hover:underline">
            {product.title}
          </h3>
        </Link>
        <p className="mt-2 text-lg font-bold">{product.price.toFixed(3)} {t('common.currency')}</p>
        <div className="mt-2 flex items-center gap-2 text-xs text-muted-foreground">
          {product.location && <span>{product.location}</span>}
          {product.location && <span>•</span>}
          <Badge variant="secondary" className="text-xs">
            {product.condition}
          </Badge>
        </div>
      </CardContent>
    </Card>
  )
}