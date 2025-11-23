'use client'

import { Header } from '@/components/layout/header'
import { Footer } from '@/components/layout/footer'
import { AnnouncementBar } from '@/components/layout/announcement-bar'
import { LanguageProvider } from '@/contexts/language-context'

export function ClientLayout({ children }: { children: React.ReactNode }) {
  return (
    <LanguageProvider>
      <AnnouncementBar />
      <Header />
      {children}
      <Footer />
    </LanguageProvider>
  )
}
