/**
 * OrderStatusBadge Component
 * Displays order status with appropriate colors and icons
 */

import React from 'react'
import type { OrderStatus } from '@/types/orders'
import {
  OrderStatusLabels,
  OrderStatusColors,
} from '@/types/orders'

interface OrderStatusBadgeProps {
  status: OrderStatus
  className?: string
}

const statusIcons: Record<OrderStatus, string> = {
  pending: '⏳',
  paid: '✓',
  processing: '⚙️',
  shipped: '🚚',
  delivered: '📦',
  completed: '✓',
  cancelled: '✕',
  refunded: '↩️',
}

export function OrderStatusBadge({ status, className = '' }: OrderStatusBadgeProps) {
  const label = OrderStatusLabels[status]
  const colorClasses = OrderStatusColors[status]
  const icon = statusIcons[status]

  return (
    <span
      className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-sm font-medium ${colorClasses} ${className}`}
    >
      <span className="text-base" aria-hidden="true">
        {icon}
      </span>
      <span>{label}</span>
    </span>
  )
}

export default OrderStatusBadge
