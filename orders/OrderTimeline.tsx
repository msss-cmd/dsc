/**
 * OrderTimeline Component
 * Visual timeline showing order progress and status history
 */

'use client'

import React from 'react'
import type { Order, OrderStatus, OrderStatusHistory } from '@/types/orders'
import { OrderStatusLabels } from '@/types/orders'

interface OrderTimelineProps {
  order: Order
  statusHistory?: OrderStatusHistory[]
}

// Define the standard order flow for visual timeline
const ORDER_FLOW: OrderStatus[] = [
  'pending',
  'paid',
  'processing',
  'shipped',
  'delivered',
  'completed',
]

export function OrderTimeline({ order, statusHistory }: OrderTimelineProps) {
  const currentStatusIndex = ORDER_FLOW.indexOf(order.status)
  const isCancelled = order.status === 'cancelled'
  const isRefunded = order.status === 'refunded'

  // If order is cancelled or refunded, show different timeline
  if (isCancelled || isRefunded) {
    return (
      <div className="bg-red-50 border border-red-200 rounded-lg p-4">
        <div className="flex items-center gap-2 text-red-800">
          <span className="text-2xl">✕</span>
          <div>
            <h3 className="font-semibold">Order {isCancelled ? 'Cancelled' : 'Refunded'}</h3>
            {order.cancellation_reason && (
              <p className="text-sm mt-1">Reason: {order.cancellation_reason}</p>
            )}
            {order.refund_reason && <p className="text-sm mt-1">Reason: {order.refund_reason}</p>}
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className="bg-gray-50 rounded-lg p-6">
      <h3 className="text-lg font-semibold mb-6">Order Progress</h3>

      <div className="space-y-4">
        {ORDER_FLOW.map((status, index) => {
          const isCompleted = index <= currentStatusIndex
          const isCurrent = index === currentStatusIndex
          const isUpcoming = index > currentStatusIndex

          // Get timestamp for this status
          let timestamp: string | null = null
          if (status === 'pending') timestamp = order.created_at
          if (status === 'paid') timestamp = order.paid_at || null
          if (status === 'shipped') timestamp = order.shipped_at || null
          if (status === 'delivered') timestamp = order.delivered_at || null
          if (status === 'completed') timestamp = order.completed_at || null

          return (
            <div key={status} className="flex gap-4 relative">
              {/* Connector line */}
              {index < ORDER_FLOW.length - 1 && (
                <div
                  className={`absolute left-[15px] top-8 w-0.5 h-full ${
                    isCompleted ? 'bg-green-500' : 'bg-gray-300'
                  }`}
                />
              )}

              {/* Status indicator */}
              <div className="relative z-10 flex-shrink-0">
                {isCompleted ? (
                  <div
                    className={`w-8 h-8 rounded-full flex items-center justify-center ${
                      isCurrent ? 'bg-blue-500' : 'bg-green-500'
                    } text-white`}
                  >
                    {isCurrent ? '⋯' : '✓'}
                  </div>
                ) : (
                  <div className="w-8 h-8 rounded-full border-2 border-gray-300 bg-white" />
                )}
              </div>

              {/* Status info */}
              <div className="flex-1 pb-8">
                <h4
                  className={`font-medium ${
                    isCompleted ? 'text-gray-900' : 'text-gray-400'
                  }`}
                >
                  {OrderStatusLabels[status]}
                </h4>
                {timestamp && (
                  <p className="text-sm text-gray-500 mt-1">
                    {new Date(timestamp).toLocaleString()}
                  </p>
                )}
                {isCurrent && (
                  <p className="text-sm text-blue-600 mt-1 font-medium">Current status</p>
                )}
              </div>
            </div>
          )
        })}
      </div>

      {/* Tracking Information */}
      {order.tracking_number && (
        <div className="mt-6 pt-6 border-t border-gray-200">
          <h4 className="font-medium text-gray-900 mb-2">Tracking Information</h4>
          <div className="bg-white rounded-lg p-4">
            <div className="flex justify-between items-center">
              <div>
                <p className="text-sm text-gray-600">Tracking Number</p>
                <p className="font-mono font-semibold">{order.tracking_number}</p>
              </div>
              {order.carrier && (
                <div className="text-right">
                  <p className="text-sm text-gray-600">Carrier</p>
                  <p className="font-medium">{order.carrier}</p>
                </div>
              )}
            </div>
          </div>
        </div>
      )}

      {/* Status History */}
      {statusHistory && statusHistory.length > 0 && (
        <div className="mt-6 pt-6 border-t border-gray-200">
          <h4 className="font-medium text-gray-900 mb-3">Status History</h4>
          <div className="space-y-2">
            {statusHistory.map((history) => (
              <div key={history.id} className="text-sm flex justify-between">
                <span className="text-gray-600">
                  {history.from_status ? `${history.from_status} → ` : ''}
                  <span className="font-medium">{history.to_status}</span>
                </span>
                <span className="text-gray-500">
                  {new Date(history.created_at).toLocaleString()}
                </span>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  )
}

export default OrderTimeline
