'use client'

import Link from 'next/link'
import { Card, CardContent } from '@/components/ui/card'
import { useLanguage } from '@/contexts/language-context'
import {
  Home,
  Car,
  ShoppingBag,
  Smartphone,
  Heart,
  Sofa,
  Dumbbell,
  Shirt,
  Gamepad2,
  UtensilsCrossed,
  BookOpen
} from 'lucide-react'

const categories = [
  { key: 'realEstate', icon: Home, href: '/category/real-estate', color: 'text-blue-500' },
  { key: 'autoParts', icon: Car, href: '/category/auto-parts', color: 'text-green-500' },
  { key: 'products', icon: ShoppingBag, href: '/category/products-commodities', color: 'text-purple-500' },
  { key: 'furniture', icon: Sofa, href: '/category/furniture-decor', color: 'text-yellow-500' },
  { key: 'tech', icon: Smartphone, href: '/category/tech-gadgets', color: 'text-orange-500' },
  { key: 'sports', icon: Dumbbell, href: '/category/sports-fitness', color: 'text-red-500' },
  { key: 'fashion', icon: Shirt, href: '/category/fashion-apparel', color: 'text-indigo-500' },
  { key: 'beauty', icon: Heart, href: '/category/beauty-personal-care', color: 'text-pink-500' },
  { key: 'toys', icon: Gamepad2, href: '/category/toys-hobbies', color: 'text-cyan-500' },
  { key: 'kitchen', icon: UtensilsCrossed, href: '/category/kitchen-dining', color: 'text-amber-500' },
  { key: 'books', icon: BookOpen, href: '/category/books-stationery', color: 'text-teal-500' },
]

export function Categories() {
  const { t } = useLanguage()
  return (
    <section className="py-12">
      <div className="container">
        <h2 className="mb-8 text-3xl font-bold tracking-tight">{t('home.categories.title')}</h2>
        <div className="grid grid-cols-2 gap-4 sm:grid-cols-4 lg:grid-cols-8">
          {categories.map((category) => {
            const Icon = category.icon
            return (
              <Link key={category.key} href={category.href}>
                <Card className="group cursor-pointer transition-all hover:shadow-lg">
                  <CardContent className="flex flex-col items-center justify-center p-6">
                    <Icon className={`mb-3 h-8 w-8 ${category.color} transition-transform group-hover:scale-110`} />
                    <span className="text-center text-sm font-medium">{t(`categories.${category.key}`)}</span>
                  </CardContent>
                </Card>
              </Link>
            )
          })}
        </div>
      </div>
    </section>
  )
}