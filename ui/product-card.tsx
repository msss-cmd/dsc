'use client'

import { useState } from 'react'
import Image from 'next/image'
import Link from 'next/link'
import { Card, CardContent } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Heart, ShoppingCart, Clock, MapPin } from 'lucide-react'
import { cn } from '@/lib/utils'
import { VerifiedBadge } from '@/components/ui/verified-badge'

interface ProductCardProps {
  id: string
  title: string
  price: number
  location: string
  condition: 'new' | 'excellent' | 'good' | 'fair'
  image: string
  isAuction?: boolean
  currentBid?: number
  endTime?: Date
  isFavorite?: boolean
  onToggleFavorite?: () => void
  onAddToCart?: () => void
  seller?: {
    name: string
    verified?: boolean
  }
}

export function ProductCard({
  id,
  title,
  price,
  location,
  condition,
  image,
  isAuction = false,
  currentBid,
  endTime,
  isFavorite = false,
  onToggleFavorite,
  onAddToCart,
  seller
}: ProductCardProps) {
  const [imageError, setImageError] = useState(false)
  const [isHovered, setIsHovered] = useState(false)

  const conditionColors = {
    new: 'bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200',
    excellent: 'bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-200',
    good: 'bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-200',
    fair: 'bg-orange-100 text-orange-800 dark:bg-orange-900 dark:text-orange-200'
  }

  const formatPrice = (value: number) => {
    return new Intl.NumberFormat('en-BH', {
      style: 'currency',
      currency: 'BHD',
      minimumFractionDigits: 3,
      maximumFractionDigits: 3
    }).format(value)
  }

  const getTimeRemaining = () => {
    if (!endTime) return ''
    const now = new Date()
    const end = new Date(endTime)
    const diff = end.getTime() - now.getTime()
    
    if (diff <= 0) return 'Ended'
    
    const days = Math.floor(diff / (1000 * 60 * 60 * 24))
    const hours = Math.floor((diff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))
    
    if (days > 0) return `${days}d ${hours}h left`
    return `${hours}h left`
  }

  return (
    <Card 
      className="group relative overflow-hidden transition-all duration-300 hover:shadow-lg dark:bg-gray-800/50"
      onMouseEnter={() => setIsHovered(true)}
      onMouseLeave={() => setIsHovered(false)}
    >
      <Link href={`/product/${id}`}>
        <div className="relative aspect-square overflow-hidden bg-gray-100 dark:bg-gray-900">
          {!imageError ? (
            <Image
              src={image}
              alt={title}
              fill
              className={cn(
                "object-cover transition-transform duration-300",
                isHovered && "scale-110"
              )}
              onError={() => setImageError(true)}
            />
          ) : (
            <div className="flex h-full items-center justify-center">
              <span className="text-muted-foreground">No image</span>
            </div>
          )}
          
          {/* Overlay on hover */}
          <div className={cn(
            "absolute inset-0 bg-black/50 flex items-center justify-center gap-2 transition-opacity duration-300",
            isHovered ? "opacity-100" : "opacity-0"
          )}>
            <Button
              size="icon"
              variant="secondary"
              className="h-10 w-10"
              onClick={(e) => {
                e.preventDefault()
                onToggleFavorite?.()
              }}
            >
              <Heart className={cn("h-5 w-5", isFavorite && "fill-red-500 text-red-500")} />
            </Button>
            {!isAuction && (
              <Button
                size="icon"
                variant="secondary"
                className="h-10 w-10"
                onClick={(e) => {
                  e.preventDefault()
                  onAddToCart?.()
                }}
              >
                <ShoppingCart className="h-5 w-5" />
              </Button>
            )}
          </div>

          {/* Badges */}
          <div className="absolute top-2 left-2 flex flex-col gap-2">
            <Badge className={conditionColors[condition]} variant="secondary">
              {condition}
            </Badge>
            {isAuction && (
              <Badge variant="destructive" className="flex items-center gap-1">
                <Clock className="h-3 w-3" />
                {getTimeRemaining()}
              </Badge>
            )}
          </div>
        </div>
      </Link>

      <CardContent className="p-4">
        <Link href={`/product/${id}`}>
          <h3 className="font-semibold text-lg line-clamp-2 hover:text-primary transition-colors">
            {title}
          </h3>
        </Link>
        
        <div className="mt-2 flex items-center gap-1 text-sm text-muted-foreground">
          <MapPin className="h-3 w-3" />
          <span>{location}</span>
        </div>

        {seller && (
          <div className="mt-1 flex items-center gap-1 text-xs text-muted-foreground">
            <span>{seller.name}</span>
            <VerifiedBadge verified={seller.verified} size="xs" />
          </div>
        )}

        <div className="mt-3 flex items-end justify-between">
          <div>
            {isAuction ? (
              <>
                <p className="text-sm text-muted-foreground">Current bid</p>
                <p className="text-xl font-bold text-primary">
                  {formatPrice(currentBid || price)}
                </p>
              </>
            ) : (
              <p className="text-xl font-bold">{formatPrice(price)}</p>
            )}
          </div>
          
          {isAuction && (
            <Button size="sm" variant="default">
              Place Bid
            </Button>
          )}
        </div>
      </CardContent>
    </Card>
  )
}
