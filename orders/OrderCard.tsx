/**
 * OrderCard Component
 * Summary card for order display in list views
 */

'use client'

import React from 'react'
import Link from 'next/link'
import Image from 'next/image'
import type { OrderWithRelations } from '@/types/orders'
import { OrderStatusBadge } from './OrderStatusBadge'
import { formatCurrency, formatOrderNumber } from '@/types/orders'

interface OrderCardProps {
  order: OrderWithRelations
  userRole: 'buyer' | 'seller'
}

export function OrderCard({ order, userRole }: OrderCardProps) {
  const otherParty = userRole === 'buyer' ? order.seller : order.buyer
  const itemCount = order.order_items?.length || 0
  const firstItem = order.order_items?.[0]
  const firstImage = firstItem?.listing?.thumbnail || firstItem?.listing?.images?.[0] || ''

  return (
    <Link
      href={`/orders/${order.id}`}
      className="block bg-white border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow"
    >
      <div className="flex gap-4">
        {/* Order Image */}
        <div className="flex-shrink-0">
          {firstImage ? (
            <Image
              src={firstImage}
              alt={firstItem?.product_snapshot?.title || 'Order item'}
              width={80}
              height={80}
              className="w-20 h-20 object-cover rounded"
            />
          ) : (
            <div className="w-20 h-20 bg-gray-200 rounded flex items-center justify-center">
              <span className="text-gray-400 text-2xl">📦</span>
            </div>
          )}
        </div>

        {/* Order Details */}
        <div className="flex-1 min-w-0">
          <div className="flex justify-between items-start mb-2">
            <div>
              <h3 className="text-sm font-semibold text-gray-900">
                {formatOrderNumber(order.order_number)}
              </h3>
              <p className="text-xs text-gray-500 mt-0.5">
                {userRole === 'buyer' ? 'Seller' : 'Buyer'}: {otherParty?.full_name || 'Unknown'}
              </p>
            </div>
            <OrderStatusBadge status={order.status} />
          </div>

          {/* Items info */}
          <div className="text-sm text-gray-700 mb-2">
            {itemCount === 1 ? (
              <p>{firstItem?.product_snapshot?.title}</p>
            ) : (
              <p>
                {firstItem?.product_snapshot?.title}
                {itemCount > 1 && ` +${itemCount - 1} more items`}
              </p>
            )}
          </div>

          {/* Footer */}
          <div className="flex justify-between items-center text-xs text-gray-500">
            <span>{new Date(order.created_at).toLocaleDateString()}</span>
            <span className="text-base font-semibold text-gray-900">
              {formatCurrency(order.total_amount, order.currency)}
            </span>
          </div>
        </div>
      </div>
    </Link>
  )
}

export default OrderCard
