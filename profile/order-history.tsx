'use client'

import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Package, Truck, CheckCircle, Clock } from 'lucide-react'

// Mock data - replace with API call
const orders = [
  {
    id: 'ORD-001',
    date: '2024-01-20',
    total: 303.000,
    status: 'delivered',
    items: [
      {
        title: 'Dyson V15 Detect Cordless Vacuum',
        quantity: 1,
        price: 303.000
      }
    ]
  },
  {
    id: 'ORD-002',
    date: '2024-01-18',
    total: 85.000,
    status: 'in-transit',
    items: [
      {
        title: 'Nike Air Jordan 1 Retro High',
        quantity: 1,
        price: 85.000
      }
    ]
  },
  {
    id: 'ORD-003',
    date: '2024-01-15',
    total: 177.000,
    status: 'processing',
    items: [
      {
        title: 'Apple AirPods Pro 2nd Gen',
        quantity: 1,
        price: 89.000
      },
      {
        title: 'Anker PowerCore 20000mAh',
        quantity: 2,
        price: 44.000
      }
    ]
  }
]

const statusConfig = {
  delivered: { label: 'Delivered', icon: CheckCircle, color: 'text-green-600' },
  'in-transit': { label: 'In Transit', icon: Truck, color: 'text-blue-600' },
  processing: { label: 'Processing', icon: Clock, color: 'text-yellow-600' }
}

export function OrderHistory() {
  return (
    <div className="space-y-4">
      <Card>
        <CardHeader>
          <CardTitle>Order History</CardTitle>
          <CardDescription>Track your recent purchases</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {orders.map((order) => {
              const status = statusConfig[order.status as keyof typeof statusConfig]
              const StatusIcon = status.icon
              
              return (
                <div key={order.id} className="rounded-lg border p-4">
                  <div className="flex items-start justify-between mb-3">
                    <div>
                      <p className="font-medium">Order #{order.id}</p>
                      <p className="text-sm text-muted-foreground">
                        Placed on {order.date}
                      </p>
                    </div>
                    <div className="flex items-center gap-2">
                      <StatusIcon className={`h-4 w-4 ${status.color}`} />
                      <Badge variant="outline">{status.label}</Badge>
                    </div>
                  </div>
                  
                  <div className="space-y-2">
                    {order.items.map((item, idx) => (
                      <div key={idx} className="flex justify-between text-sm">
                        <span className="text-muted-foreground">
                          {item.title} {item.quantity > 1 && `x${item.quantity}`}
                        </span>
                        <span>{item.price.toFixed(3)} BHD</span>
                      </div>
                    ))}
                  </div>
                  
                  <div className="mt-3 pt-3 border-t flex items-center justify-between">
                    <span className="font-medium">Total: {order.total.toFixed(3)} BHD</span>
                    <Button size="sm" variant="outline">View Details</Button>
                  </div>
                </div>
              )
            })}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
