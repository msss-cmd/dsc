'use client'

import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { 
  Package, 
  Eye, 
  Heart, 
  Edit, 
  Trash,
  MoreVertical 
} from 'lucide-react'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu'

// Mock data - replace with API call
const listings = [
  {
    id: '1',
    title: 'iPhone 14 Pro Max - 256GB',
    price: 450.000,
    status: 'active',
    views: 234,
    favorites: 12,
    createdAt: '2024-01-15',
    image: '/api/placeholder/100/100',
    category: 'Tech & Gadgets'
  },
  {
    id: '2',
    title: 'Nike Air Jordan 1 Retro High',
    price: 85.000,
    status: 'sold',
    views: 567,
    favorites: 34,
    createdAt: '2024-01-10',
    image: '/api/placeholder/100/100',
    category: 'Fashion & Apparel'
  },
  {
    id: '3',
    title: 'Modern Office Desk - Adjustable Height',
    price: 120.000,
    status: 'active',
    views: 123,
    favorites: 8,
    createdAt: '2024-01-05',
    image: '/api/placeholder/100/100',
    category: 'Furniture & Decor'
  }
]

export function MyListings() {
  return (
    <div className="space-y-4">
      <Card>
        <CardHeader>
          <CardTitle>My Listings</CardTitle>
          <CardDescription>Manage your active and sold items</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {listings.map((listing) => (
              <div 
                key={listing.id} 
                className="flex items-center gap-4 rounded-lg border p-4"
              >
                <div className="h-20 w-20 rounded-md bg-gray-100" />
                
                <div className="flex-1 space-y-1">
                  <div className="flex items-start justify-between">
                    <div>
                      <h3 className="font-medium">{listing.title}</h3>
                      <p className="text-sm text-muted-foreground">{listing.category}</p>
                    </div>
                    <Badge 
                      variant={listing.status === 'active' ? 'default' : 'secondary'}
                    >
                      {listing.status}
                    </Badge>
                  </div>
                  
                  <div className="flex items-center gap-4 text-sm text-muted-foreground">
                    <span className="font-medium text-foreground">
                      {listing.price.toFixed(3)} BHD
                    </span>
                    <span className="flex items-center gap-1">
                      <Eye className="h-3 w-3" />
                      {listing.views}
                    </span>
                    <span className="flex items-center gap-1">
                      <Heart className="h-3 w-3" />
                      {listing.favorites}
                    </span>
                    <span>Listed on {listing.createdAt}</span>
                  </div>
                </div>
                
                <DropdownMenu>
                  <DropdownMenuTrigger asChild>
                    <Button variant="ghost" size="icon">
                      <MoreVertical className="h-4 w-4" />
                    </Button>
                  </DropdownMenuTrigger>
                  <DropdownMenuContent align="end">
                    <DropdownMenuItem>
                      <Edit className="mr-2 h-4 w-4" />
                      Edit
                    </DropdownMenuItem>
                    <DropdownMenuItem>
                      <Package className="mr-2 h-4 w-4" />
                      Mark as Sold
                    </DropdownMenuItem>
                    <DropdownMenuItem className="text-destructive">
                      <Trash className="mr-2 h-4 w-4" />
                      Delete
                    </DropdownMenuItem>
                  </DropdownMenuContent>
                </DropdownMenu>
              </div>
            ))}
          </div>
          
          <div className="mt-6 text-center">
            <Button>Create New Listing</Button>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
