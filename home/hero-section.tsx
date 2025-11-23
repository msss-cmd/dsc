'use client'

import { Button } from '@/components/ui/button'
import Link from 'next/link'
import { useLanguage } from '@/contexts/language-context'
import dynamic from 'next/dynamic'

const ParticlesBackground = dynamic(() => import('@/components/ui/particles'), {
  ssr: false,
})

export function HeroSection() {
  const { t } = useLanguage()
  return (
    <section className="relative overflow-hidden bg-white dark:bg-background">
      {/* Particles Background */}
      <ParticlesBackground />

      {/* Background decoration */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -right-40 w-80 h-80 bg-primary/5 rounded-full blur-3xl" />
        <div className="absolute -bottom-40 -left-40 w-80 h-80 bg-accent/5 rounded-full blur-3xl" />
      </div>
      
      <div className="container relative py-24 sm:py-32">
        <div className="mx-auto max-w-2xl text-center">
          <h1 className="text-4xl font-bold tracking-tight sm:text-6xl">
            {t('home.hero.title')}
          </h1>
          <p className="mt-6 text-lg leading-8 text-muted-foreground">
            {t('home.hero.subtitle')}
          </p>
          <div className="mt-10 flex items-center justify-center gap-x-6">
            <Button size="lg" asChild className="bg-primary hover:bg-primary/90 text-white shadow-lg">
              <Link href="/register">{t('home.hero.startSelling')}</Link>
            </Button>
            <Button variant="outline" size="lg" asChild className="border-primary text-primary hover:bg-primary/10">
              <Link href="/browse">{t('home.hero.browseProducts')}</Link>
            </Button>
          </div>
        </div>

        {/* Stats */}
        <div className="mx-auto mt-16 max-w-4xl">
          <dl className="grid grid-cols-1 gap-8 sm:grid-cols-3">
            <div className="text-center bg-white rounded-2xl p-6 shadow-sm border border-gray-100">
              <dt className="text-base leading-7 text-muted-foreground">{t('home.stats.activeSellers')}</dt>
              <dd className="text-3xl font-bold tracking-tight text-primary">10,000+</dd>
            </div>
            <div className="text-center bg-white rounded-2xl p-6 shadow-sm border border-gray-100">
              <dt className="text-base leading-7 text-muted-foreground">{t('home.stats.productsListed')}</dt>
              <dd className="text-3xl font-bold tracking-tight text-accent">50,000+</dd>
            </div>
            <div className="text-center bg-white rounded-2xl p-6 shadow-sm border border-gray-100">
              <dt className="text-base leading-7 text-muted-foreground">{t('home.stats.happyCustomers')}</dt>
              <dd className="text-3xl font-bold tracking-tight text-primary">100,000+</dd>
            </div>
          </dl>
        </div>
      </div>
    </section>
  )
}