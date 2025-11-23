'use client'

import { useEffect } from 'react'
import { useLanguage } from '@/contexts/language-context'

export function DirectionProvider({ children }: { children: React.ReactNode }) {
  const { language } = useLanguage()

  useEffect(() => {
    // Update document direction and language
    document.documentElement.lang = language
    document.documentElement.dir = language === 'ar' ? 'rtl' : 'ltr'
    
    // Update body classes for RTL styling
    if (language === 'ar') {
      document.body.classList.add('rtl')
    } else {
      document.body.classList.remove('rtl')
    }
  }, [language])

  return <>{children}</>
}
