'use client'

import { useEffect, useState } from 'react'
import { Button } from '@/components/ui/button'
import { Bell, X } from 'lucide-react'
import { useNotifications } from '@/hooks/use-notifications'

export function NotificationPermission() {
  const { permission, isSupported, requestPermission } = useNotifications()
  const [showPrompt, setShowPrompt] = useState(false)

  useEffect(() => {
    // Show prompt if notifications are supported but not granted
    const shouldShow = isSupported && permission === 'default'
    // Don't show immediately, wait 5 seconds
    if (shouldShow) {
      const timer = setTimeout(() => setShowPrompt(true), 5000)
      return () => clearTimeout(timer)
    }
  }, [isSupported, permission])

  const handleEnable = async () => {
    const granted = await requestPermission()
    if (granted) {
      setShowPrompt(false)
    }
  }

  if (!showPrompt || !isSupported) return null

  return (
    <div className="fixed bottom-20 left-4 right-4 z-50 md:left-auto md:right-4 md:w-96">
      <div className="rounded-lg border bg-card p-4 shadow-lg">
        <div className="flex items-start justify-between">
          <div className="flex-1">
            <div className="flex items-center gap-2">
              <Bell className="h-5 w-5 text-primary" />
              <h3 className="font-semibold">Enable Notifications</h3>
            </div>
            <p className="text-sm text-muted-foreground mt-2">
              Get notified about orders, messages, and important updates
            </p>
          </div>
          <Button
            variant="ghost"
            size="icon"
            className="h-8 w-8"
            onClick={() => setShowPrompt(false)}
          >
            <X className="h-4 w-4" />
          </Button>
        </div>
        <div className="mt-4 flex gap-2">
          <Button onClick={handleEnable} className="flex-1" size="sm">
            Enable
          </Button>
          <Button
            onClick={() => setShowPrompt(false)}
            variant="outline"
            className="flex-1"
            size="sm"
          >
            Later
          </Button>
        </div>
      </div>
    </div>
  )
}
