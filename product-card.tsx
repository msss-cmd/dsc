import { Card, CardContent, CardFooter, CardHeader } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Heart, ShoppingCart } from 'lucide-react'
import Image from 'next/image'
import Link from 'next/link'

interface ProductCardProps {
  product: {
    id: string
    title: string
    price: number
    image: string
    location: string
    condition: string
    isOnSale?: boolean
  }
}

export function ProductCard({ product }: ProductCardProps) {
  return (
    <Card className="group relative overflow-hidden transition-all hover:shadow-lg">
      <Link href={`/products/${product.id}`}>
        <CardHeader className="p-0">
          <div className="relative aspect-square overflow-hidden">
            <Image
              src={product.image}
              alt={product.title}
              fill
              className="object-cover transition-transform group-hover:scale-105"
              sizes="(max-width: 768px) 100vw, (max-width: 1200px) 50vw, 33vw"
            />
            {product.isOnSale && (
              <Badge className="absolute left-2 top-2" variant="destructive">
                Sale
              </Badge>
            )}
          </div>
        </CardHeader>
        <CardContent className="p-4">
          <h3 className="font-semibold line-clamp-2">{product.title}</h3>
          <p className="text-2xl font-bold text-primary">
            {product.price.toFixed(3)} BHD
          </p>
          <div className="mt-2 flex items-center gap-2 text-sm text-muted-foreground">
            <span>{product.location}</span>
            <span>•</span>
            <Badge variant="secondary">{product.condition}</Badge>
          </div>
        </CardContent>
      </Link>
      <CardFooter className="absolute bottom-0 left-0 right-0 translate-y-0 md:translate-y-full bg-background/95 backdrop-blur transition-transform md:group-hover:translate-y-0">
        <div className="flex w-full gap-2">
          <Button size="sm" variant="outline" className="flex-1">
            <Heart className="mr-2 h-4 w-4" />
            Save
          </Button>
          <Button size="sm" className="flex-1">
            <ShoppingCart className="mr-2 h-4 w-4" />
            Add to Cart
          </Button>
        </div>
      </CardFooter>
    </Card>
  )
}