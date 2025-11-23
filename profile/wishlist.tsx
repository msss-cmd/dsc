'use client'

import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Heart, ShoppingCart, Trash2 } from 'lucide-react'

// Mock data - replace with API call
const wishlistItems = [
  {
    id: '1',
    title: 'MacBook Pro 16" M3 Max',
    price: 1299.000,
    image: '/api/placeholder/150/150',
    location: 'Manama',
    condition: 'NEW',
    seller: 'TechStore',
    inStock: true
  },
  {
    id: '2',
    title: 'Herman Miller Aeron Chair',
    price: 450.000,
    image: '/api/placeholder/150/150',
    location: 'Riffa',
    condition: 'EXCELLENT',
    seller: 'OfficeHub',
    inStock: true
  },
  {
    id: '3',
    title: 'Sony A7 IV Mirrorless Camera',
    price: 899.000,
    image: '/api/placeholder/150/150',
    location: 'Muharraq',
    condition: 'NEW',
    seller: 'CameraWorld',
    inStock: false
  }
]

export function Wishlist() {
  return (
    <div className="space-y-4">
      <Card>
        <CardHeader>
          <CardTitle>My Wishlist</CardTitle>
          <CardDescription>Items you've saved for later</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-2">
            {wishlistItems.map((item) => (
              <div key={item.id} className="rounded-lg border p-4">
                <div className="flex gap-4">
                  <div className="h-24 w-24 rounded-md bg-gray-100 flex-shrink-0" />
                  
                  <div className="flex-1 space-y-2">
                    <h3 className="font-medium line-clamp-2">{item.title}</h3>
                    <p className="text-lg font-bold">{item.price.toFixed(3)} BHD</p>
                    
                    <div className="flex items-center gap-2 text-xs">
                      <Badge variant="secondary">{item.condition}</Badge>
                      <span className="text-muted-foreground">
                        {item.location} • {item.seller}
                      </span>
                    </div>
                    
                    <div className="flex gap-2 pt-2">
                      <Button 
                        size="sm" 
                        className="flex-1"
                        disabled={!item.inStock}
                      >
                        <ShoppingCart className="mr-2 h-3 w-3" />
                        {item.inStock ? 'Add to Cart' : 'Out of Stock'}
                      </Button>
                      <Button size="sm" variant="outline">
                        <Trash2 className="h-3 w-3" />
                      </Button>
                    </div>
                  </div>
                </div>
              </div>
            ))}
          </div>
          
          {wishlistItems.length === 0 && (
            <div className="text-center py-8">
              <Heart className="mx-auto h-12 w-12 text-muted-foreground" />
              <p className="mt-2 text-muted-foreground">Your wishlist is empty</p>
              <Button className="mt-4">Browse Products</Button>
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
