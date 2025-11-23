'use client'

import { BadgeCheck } from 'lucide-react'
import {
  Tooltip,
  TooltipContent,
  TooltipProvider,
  TooltipTrigger,
} from '@/components/ui/tooltip'
import { cn } from '@/lib/utils'

interface VerifiedBadgeProps {
  /**
   * Whether the user is verified
   */
  verified?: boolean
  /**
   * Size of the badge icon
   * @default 'sm' (16px)
   */
  size?: 'xs' | 'sm' | 'md' | 'lg'
  /**
   * Additional CSS classes
   */
  className?: string
  /**
   * Whether to show tooltip
   * @default true
   */
  showTooltip?: boolean
}

const sizeMap = {
  xs: 'h-3 w-3',
  sm: 'h-4 w-4',
  md: 'h-5 w-5',
  lg: 'h-6 w-6',
}

/**
 * VerifiedBadge Component
 *
 * Displays a blue checkmark icon for verified sellers
 *
 * @example
 * ```tsx
 * <VerifiedBadge verified={true} size="sm" />
 * ```
 */
export function VerifiedBadge({
  verified = false,
  size = 'sm',
  showTooltip = true,
  className,
}: VerifiedBadgeProps) {
  // Don't render anything if not verified
  if (!verified) {
    return null
  }

  const icon = (
    <BadgeCheck
      className={cn(
        'text-primary fill-primary/20',
        sizeMap[size],
        className
      )}
      aria-label="Verified Seller"
    />
  )

  // If tooltip is disabled, just return the icon
  if (!showTooltip) {
    return icon
  }

  return (
    <TooltipProvider>
      <Tooltip>
        <TooltipTrigger asChild>
          <span className="inline-flex items-center cursor-help">
            {icon}
          </span>
        </TooltipTrigger>
        <TooltipContent>
          <p>Verified Seller</p>
        </TooltipContent>
      </Tooltip>
    </TooltipProvider>
  )
}
