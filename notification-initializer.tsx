'use client'

import { useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { setupRealtimeNotifications } from '@/lib/notifications/supabase-notifications'

export function NotificationInitializer() {
  useEffect(() => {
    const supabase = createClient()
    let cleanup: (() => void) | undefined

    // Check if user is logged in and setup notifications
    const initNotifications = async () => {
      const { data: { user } } = await supabase.auth.getUser()

      if (user) {
        // Setup realtime notifications
        cleanup = setupRealtimeNotifications(user.id)
      }
    }

    initNotifications()

    // Listen for auth state changes
    const { data: { subscription } } = supabase.auth.onAuthStateChange((event, session) => {
      if (event === 'SIGNED_IN' && session?.user) {
        // Setup notifications when user signs in
        cleanup = setupRealtimeNotifications(session.user.id)
      } else if (event === 'SIGNED_OUT') {
        // Cleanup notifications when user signs out
        if (cleanup) {
          cleanup()
        }
      }
    })

    return () => {
      if (cleanup) {
        cleanup()
      }
      subscription.unsubscribe()
    }
  }, [])

  return null
}
