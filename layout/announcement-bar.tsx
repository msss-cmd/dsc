'use client'

import { useState, useEffect } from 'react'
import { X, Edit } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { createClientComponentClient } from '@/lib/supabase/client'
import Link from 'next/link'

interface Announcement {
  id: string
  message: string
  link_text: string | null
  link_href: string | null
  is_active: boolean
}

export function AnnouncementBar() {
  const [isVisible, setIsVisible] = useState(true)
  const [announcement, setAnnouncement] = useState<Announcement | null>(null)
  const [isAdmin, setIsAdmin] = useState(false)
  const supabase = createClientComponentClient()

  useEffect(() => {
    async function fetchAnnouncement() {
      // Fetch active announcement
      const { data } = await supabase
        .from('announcement_bar')
        .select('*')
        .eq('is_active', true)
        .single()

      if (data) {
        setAnnouncement(data)
      }

      // Check if user is admin
      const { data: { user } } = await supabase.auth.getUser()
      if (user?.email === 'murbati91@gmail.com') {
        setIsAdmin(true)
      }
    }

    fetchAnnouncement()
  }, [])

  if (!isVisible || !announcement) return null

  return (
    <div className="bg-primary text-primary-foreground text-center py-2 px-4 text-sm relative">
      <div className="container flex items-center justify-center gap-2">
        <span>{announcement.message}</span>
        {announcement.link_text && announcement.link_href && (
          <>
            <span className="hidden sm:inline">•</span>
            <a
              href={announcement.link_href}
              className="underline hover:no-underline font-medium"
            >
              {announcement.link_text}
            </a>
          </>
        )}
      </div>
      <div className="absolute right-2 top-1/2 -translate-y-1/2 flex items-center gap-1">
        {isAdmin && (
          <Link href="/admin/announcement">
            <Button
              variant="ghost"
              size="icon"
              className="h-6 w-6 text-primary-foreground hover:bg-primary-foreground/20"
            >
              <Edit className="h-3 w-3" />
              <span className="sr-only">Edit announcement</span>
            </Button>
          </Link>
        )}
        <Button
          variant="ghost"
          size="icon"
          className="h-6 w-6 text-primary-foreground hover:bg-primary-foreground/20"
          onClick={() => setIsVisible(false)}
        >
          <X className="h-3 w-3" />
          <span className="sr-only">Close announcement</span>
        </Button>
      </div>
    </div>
  )
}