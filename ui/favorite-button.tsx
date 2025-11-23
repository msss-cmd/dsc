'use client'

import { Button } from '@/components/ui/button'
import { Heart } from 'lucide-react'

export function FavoriteButton({ productId }: { productId: string }) {
  const handleFavorite = (e: React.MouseEvent) => {
    e.preventDefault()
    // TODO: Implement favorite functionality
    console.log('Favorited:', productId)
  }

  return (
    <Button
      size="icon"
      variant="secondary"
      className="absolute right-2 top-2 opacity-0 transition-opacity group-hover:opacity-100"
      onClick={handleFavorite}
    >
      <Heart className="h-4 w-4" />
    </Button>
  )
}
