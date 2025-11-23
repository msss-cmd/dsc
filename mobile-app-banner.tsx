'use client'

import { useState, useEffect } from 'react'
import { X, Smartphone, Download, Laptop } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'

export function MobileAppBanner() {
  const [isVisible, setIsVisible] = useState(false)
  const [isMobile, setIsMobile] = useState(false)

  useEffect(() => {
    // Check if user is on mobile
    const checkMobile = () => {
      const userAgent = navigator.userAgent || navigator.vendor
      const isMobileDevice = /android|webos|iphone|ipad|ipod|blackberry|iemobile|opera mini/i.test(
        userAgent.toLowerCase()
      )
      setIsMobile(isMobileDevice)

      // Check if banner was dismissed
      const dismissed = localStorage.getItem('dscard_app_banner_dismissed')
      if (isMobileDevice && !dismissed) {
        setIsVisible(true)
      }
    }

    checkMobile()
  }, [])

  const handleDismiss = () => {
    setIsVisible(false)
    localStorage.setItem('dscard_app_banner_dismissed', 'true')
  }

  const handleDownloadAPK = () => {
    // Replace with your actual APK download URL
    window.location.href = '/downloads/dscard.apk'
  }

  const handleContinueWeb = () => {
    handleDismiss()
  }

  if (!isVisible) return null

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center p-4 sm:items-center">
      {/* Backdrop */}
      <div
        className="fixed inset-0 bg-black/50 backdrop-blur-sm"
        onClick={handleDismiss}
      />

      {/* Banner Card */}
      <Card className="relative z-50 w-full max-w-md animate-in slide-in-from-bottom-4 sm:slide-in-from-bottom-0">
        <button
          onClick={handleDismiss}
          className="absolute right-4 top-4 rounded-sm opacity-70 ring-offset-background transition-opacity hover:opacity-100 focus:outline-none focus:ring-2 focus:ring-ring focus:ring-offset-2"
        >
          <X className="h-4 w-4" />
          <span className="sr-only">Close</span>
        </button>

        <CardHeader>
          <div className="flex items-center gap-2">
            <Smartphone className="h-6 w-6 text-primary" />
            <CardTitle>Get the Dscard App</CardTitle>
          </div>
          <CardDescription>
            For the best experience, download our mobile app or continue on your device
          </CardDescription>
        </CardHeader>

        <CardContent className="space-y-3">
          <Button
            onClick={handleDownloadAPK}
            className="w-full"
            size="lg"
          >
            <Download className="mr-2 h-5 w-5" />
            Download Android App (APK)
          </Button>

          <Button
            onClick={handleContinueWeb}
            variant="outline"
            className="w-full"
            size="lg"
          >
            <Laptop className="mr-2 h-5 w-5" />
            Continue on {isMobile ? 'Mobile' : 'Desktop'} Web
          </Button>

          <p className="text-xs text-center text-muted-foreground">
            Available for Android devices. iOS app coming soon!
          </p>
        </CardContent>
      </Card>
    </div>
  )
}
