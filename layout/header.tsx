'use client'

import Link from 'next/link'
import { usePathname, useRouter } from 'next/navigation'
import { createClientComponentClient } from '@/lib/supabase/client'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Logo } from '@/components/ui/logo'
import { ThemeToggle } from '@/components/theme-toggle'
import { LanguageSwitcher } from '@/components/language-switcher'
import { useLanguage } from '@/contexts/language-context'
import { Badge } from '@/components/ui/badge'
import { CurrencySelector } from '@/components/ui/currency-selector'
import {
  Search,
  ShoppingCart,
  Heart,
  User,
  Bell,
  Menu,
  X,
  ChevronDown,
  Package,
  Settings,
  LogOut,
  History,
  HelpCircle,
  Plus,
  Globe,
  LayoutDashboard
} from 'lucide-react'
import { useState, useEffect } from 'react'
import { cn } from '@/lib/utils'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
  DropdownMenuSeparator,
  DropdownMenuLabel,
} from '@/components/ui/dropdown-menu'

// Category configuration with icons
const categories = [
  { key: 'realEstate', href: '/category/real-estate', icon: '🏠' },
  { key: 'autoParts', href: '/category/auto-parts', icon: '🚗' },
  { key: 'products', href: '/category/products-commodities', icon: '📦' },
  { key: 'furniture', href: '/category/furniture-decor', icon: '🛋️' },
  { key: 'tech', href: '/category/tech-gadgets', icon: '💻' },
  { key: 'sports', href: '/category/sports-fitness', icon: '⚽' },
  { key: 'fashion', href: '/category/fashion-apparel', icon: '👕' },
  { key: 'beauty', href: '/category/beauty-personal-care', icon: '💄' },
  { key: 'toys', href: '/category/toys-hobbies', icon: '🎮' },
  { key: 'kitchen', href: '/category/kitchen-dining', icon: '🍴' },
  { key: 'books', href: '/category/books-stationery', icon: '📚' },
]

export function Header() {
  const pathname = usePathname()
  const router = useRouter()
  const supabase = createClientComponentClient()
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false)
  const [searchQuery, setSearchQuery] = useState('')
  const [isScrolled, setIsScrolled] = useState(false)
  const { t } = useLanguage()

  // Real user state from Supabase
  const [user, setUser] = useState<any>(null)

  // Real counts from Supabase
  const [cartCount, setCartCount] = useState(0)
  const [notificationCount] = useState(0) // TODO: Implement notifications
  const [wishlistCount, setWishlistCount] = useState(0)

  // Fetch user and counts on mount
  useEffect(() => {
    async function loadUserData() {
      const { data: { user } } = await supabase.auth.getUser()
      setUser(user)

      if (user) {
        // Fetch cart count
        const { count: cartItemsCount } = await supabase
          .from('cart_items')
          .select('*', { count: 'exact', head: true })
          .eq('user_id', user.id)
        setCartCount(cartItemsCount || 0)

        // Fetch wishlist count
        const { count: wishlistItemsCount } = await supabase
          .from('favorites')
          .select('*', { count: 'exact', head: true })
          .eq('user_id', user.id)
        setWishlistCount(wishlistItemsCount || 0)
      }
    }
    loadUserData()

    // Listen for auth changes
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null)
      if (!session?.user) {
        setCartCount(0)
        setWishlistCount(0)
      }
    })

    return () => subscription.unsubscribe()
  }, [supabase])

  // Handle scroll effect
  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 0)
    }
    window.addEventListener('scroll', handleScroll)
    return () => window.removeEventListener('scroll', handleScroll)
  }, [])

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault()
    if (searchQuery.trim()) {
      router.push(`/search?q=${encodeURIComponent(searchQuery)}`)
    }
  }

  return (
    <header className={cn(
      "sticky top-0 z-50 w-full transition-all duration-200",
      isScrolled 
        ? "bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/90 shadow-sm" 
        : "bg-background"
    )}>
      {/* Main Header */}
      <div className="border-b">
        <div className="container flex h-16 items-center gap-4 px-4 md:px-6">
          {/* Logo */}
          <Link href="/" className="flex items-center space-x-2">
            <Logo size="md" />
          </Link>

          {/* Search Bar - Desktop */}
          <form onSubmit={handleSearch} className="hidden flex-1 md:flex md:max-w-2xl">
            <div className="relative w-full">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                type="search"
                placeholder={t('header.searchPlaceholder') || "Search for products..."}
                className="pl-10 pr-4 h-10"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
              />
              <Button 
                type="submit"
                size="sm" 
                className="absolute right-1 top-1/2 -translate-y-1/2 h-8 px-3"
                variant="default"
              >
                <Search className="h-3 w-3 md:mr-1" />
                <span className="hidden md:inline">Search</span>
              </Button>
            </div>
          </form>

          {/* Right Icons */}
          <div className="ml-auto flex items-center gap-2">
            {/* Sell Button */}
            <Link href="/sell" className="hidden md:block">
              <Button 
                variant="default" 
                size="sm" 
                className="bg-gradient-to-r from-primary to-primary/90 hover:from-primary/90 hover:to-primary/80 text-white font-medium shadow-sm"
              >
                <Plus className="mr-1 h-4 w-4" />
                {t('header.sellItem') || 'Sell Item'}
              </Button>
            </Link>
            
            {/* Favorites/Wishlist */}
            <Link href="/wishlist">
              <Button variant="ghost" size="icon" className="relative">
                <Heart className="h-5 w-5" />
                {wishlistCount > 0 && (
                  <Badge 
                    variant="destructive" 
                    className="absolute -right-1 -top-1 h-4 w-4 rounded-full p-0 flex items-center justify-center text-[10px] font-medium"
                  >
                    {wishlistCount}
                  </Badge>
                )}
                <span className="sr-only">Favorites</span>
              </Button>
            </Link>
            
            {/* Shopping Cart */}
            <Link href="/cart">
              <Button variant="ghost" size="icon" className="relative">
                <ShoppingCart className="h-11 w-11 text-primary" />
                {cartCount > 0 && (
                  <Badge
                    variant="destructive"
                    className="absolute -right-1 -top-1 h-5 w-5 rounded-full p-0 flex items-center justify-center text-[10px] font-medium"
                  >
                    {cartCount}
                  </Badge>
                )}
                <span className="sr-only">Shopping cart</span>
              </Button>
            </Link>
            
            {/* Notifications */}
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <Button variant="ghost" size="icon" className="relative">
                  <Bell className="h-5 w-5" />
                  {notificationCount > 0 && (
                  <Badge 
                  variant="destructive" 
                  className="absolute -right-1 -top-1 h-4 w-4 rounded-full p-0 flex items-center justify-center text-[10px] font-medium"
                  >
                  {notificationCount}
                  </Badge>
                  )}
                  <span className="sr-only">Notifications</span>
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-64">
                <DropdownMenuLabel>Notifications</DropdownMenuLabel>
                <DropdownMenuSeparator />
                {notificationCount === 0 ? (
                  <div className="px-4 py-6 text-center text-sm text-muted-foreground">
                    No new notifications
                  </div>
                ) : (
                  <>
                    <div className="px-4 py-6 text-center text-sm text-muted-foreground">
                      No new notifications
                    </div>
                  </>
                )}
              </DropdownMenuContent>
            </DropdownMenu>
            
            {/* User Menu */}
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <Button variant="ghost" size="icon">
                  <User className="h-5 w-5" />
                  <span className="sr-only">User menu</span>
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-56">
                {user ? (
                  <>
                    <DropdownMenuLabel>
                      <div className="flex flex-col space-y-1">
                        <p className="text-sm font-medium leading-none">
                          {user.user_metadata?.name || user.user_metadata?.full_name || user.email?.split('@')[0] || 'User'}
                        </p>
                        <p className="text-xs leading-none text-muted-foreground">
                          {user.email}
                        </p>
                      </div>
                    </DropdownMenuLabel>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem asChild>
                      <Link href="/dashboard" className="cursor-pointer">
                        <LayoutDashboard className="mr-2 h-4 w-4" />
                        <span>Dashboard</span>
                      </Link>
                    </DropdownMenuItem>
                    <DropdownMenuItem asChild>
                      <Link href="/my-listings" className="cursor-pointer">
                        <Package className="mr-2 h-4 w-4" />
                        <span>My Listings</span>
                      </Link>
                    </DropdownMenuItem>
                    <DropdownMenuItem asChild>
                      <Link href="/orders" className="cursor-pointer">
                        <History className="mr-2 h-4 w-4" />
                        <span>Order History</span>
                      </Link>
                    </DropdownMenuItem>
                    <DropdownMenuItem asChild>
                      <Link href="/settings" className="cursor-pointer">
                        <Settings className="mr-2 h-4 w-4" />
                        <span>Settings</span>
                      </Link>
                    </DropdownMenuItem>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem asChild>
                      <Link href="/help" className="cursor-pointer">
                        <HelpCircle className="mr-2 h-4 w-4" />
                        <span>Help & Support</span>
                      </Link>
                    </DropdownMenuItem>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem
                      className="text-destructive cursor-pointer"
                      onClick={async () => {
                        await supabase.auth.signOut()
                        setUser(null)
                        router.push('/')
                      }}
                    >
                      <LogOut className="mr-2 h-4 w-4" />
                      <span>Log out</span>
                    </DropdownMenuItem>
                  </>
                ) : (
                  <>
                    <DropdownMenuItem asChild>
                      <Link href="/login" className="cursor-pointer">
                        <span>Log in</span>
                      </Link>
                    </DropdownMenuItem>
                    <DropdownMenuItem asChild>
                      <Link href="/register" className="cursor-pointer">
                        <span>Create account</span>
                      </Link>
                    </DropdownMenuItem>
                  </>
                )}
              </DropdownMenuContent>
            </DropdownMenu>
            
            {/* Theme Toggle */}
            <ThemeToggle />
            
            {/* Currency Selector */}
            <div className="hidden md:block">
              <CurrencySelector />
            </div>
            
            {/* Language Selector */}
            <div className="hidden md:block">
              <LanguageSwitcher />
            </div>

            {/* Mobile menu button */}
            <Button
              variant="ghost"
              size="icon"
              className="md:hidden"
              onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            >
              {mobileMenuOpen ? (
                <X className="h-5 w-5" />
              ) : (
                <Menu className="h-5 w-5" />
              )}
            </Button>
          </div>
        </div>
      </div>

      {/* Categories Nav - Desktop */}
      <nav className="hidden border-b md:block bg-muted/30">
        <div className="container px-4 md:px-6">
          <ul className="flex items-center gap-6 py-3 text-sm overflow-x-auto scrollbar-hide">
            {categories.map((category) => (
              <li key={category.key}>
                <Link
                  href={category.href}
                  className={cn(
                    "flex items-center gap-1 transition-all hover:text-primary whitespace-nowrap",
                    pathname === category.href
                      ? "text-primary font-medium border-b-2 border-primary pb-3 -mb-[13px]"
                      : "text-muted-foreground hover:border-b-2 hover:border-primary/50 hover:pb-3 hover:-mb-[13px]"
                  )}
                >
                  <span className="text-base">{category.icon}</span>
                  <span>{t(`categories.${category.key}`)}</span>
                </Link>
              </li>
            ))}
            <li className="ml-auto">
              <Link
                href="/categories"
                className="flex items-center gap-1 text-muted-foreground transition-colors hover:text-primary"
              >
                <span>More Categories</span>
                <ChevronDown className="h-3 w-3" />
              </Link>
            </li>
          </ul>
        </div>
      </nav>

      {/* Mobile Menu */}
      {mobileMenuOpen && (
        <div className="md:hidden border-b bg-background">
          <div className="space-y-1 px-4 pb-3 pt-2">
            {/* Mobile Search */}
            <form onSubmit={handleSearch} className="relative mb-4">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                type="search"
                placeholder={t('header.searchPlaceholder') || "Search..."}
                className="pl-10 pr-4"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
              />
            </form>

            {/* Mobile Categories */}
            <div className="grid grid-cols-2 gap-2 pb-4">
              {categories.map((category) => (
                <Link
                  key={category.key}
                  href={category.href}
                  className={cn(
                    "flex items-center gap-2 rounded-md px-3 py-2 text-sm font-medium transition-colors",
                    pathname === category.href
                      ? "bg-primary text-primary-foreground"
                      : "text-foreground hover:bg-accent hover:text-accent-foreground"
                  )}
                  onClick={() => setMobileMenuOpen(false)}
                >
                  <span>{category.icon}</span>
                  <span>{t(`categories.${category.key}`)}</span>
                </Link>
              ))}
            </div>
            
            <div className="border-t pt-4">
              <Link href="/sell" className="block">
                <Button className="w-full bg-primary hover:bg-primary/90 text-white" size="sm">
                  <Plus className="mr-1 h-4 w-4" />
                  {t('header.sellItem') || 'Sell Item'}
                </Button>
              </Link>
            </div>
          </div>
        </div>
      )}
    </header>
  )
}