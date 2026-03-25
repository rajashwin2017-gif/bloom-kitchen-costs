import { NavLink as RouterNavLink, useLocation } from 'react-router-dom';
import {
  LayoutDashboard, Package, ChefHat, UtensilsCrossed,
  Warehouse, GraduationCap, ChevronLeft, Menu
} from 'lucide-react';
import { useState } from 'react';

const navItems = [
  { path: '/', label: 'Dashboard', icon: LayoutDashboard },
  { path: '/ingredients', label: 'Ingredients', icon: Package },
  { path: '/recipes', label: 'Recipes', icon: ChefHat },
  { path: '/menu-items', label: 'Menu Items', icon: UtensilsCrossed },
  { path: '/stock', label: 'Stock', icon: Warehouse },
  { path: '/training', label: 'Training', icon: GraduationCap },
];

export function AppLayout({ children }: { children: React.ReactNode }) {
  const [collapsed, setCollapsed] = useState(false);
  const location = useLocation();

  return (
    <div className="flex min-h-screen w-full">
      {/* Sidebar */}
      <aside
        className={`fixed inset-y-0 left-0 z-30 flex flex-col transition-all duration-200 ${collapsed ? 'w-16' : 'w-60'}`}
        style={{ background: 'hsl(var(--sidebar-bg))' }}
      >
        <div className="flex h-14 items-center justify-between px-4">
          {!collapsed && (
            <span className="text-sm font-bold tracking-tight" style={{ color: 'hsl(var(--sidebar-fg))' }}>
              CostChef
            </span>
          )}
          <button
            onClick={() => setCollapsed(!collapsed)}
            className="rounded-md p-1.5 transition-colors hover:bg-foreground/10"
            style={{ color: 'hsl(var(--sidebar-muted))' }}
          >
            {collapsed ? <Menu className="h-4 w-4" /> : <ChevronLeft className="h-4 w-4" />}
          </button>
        </div>

        <nav className="flex-1 space-y-1 px-2 py-4">
          {navItems.map(({ path, label, icon: Icon }) => {
            const active = path === '/' ? location.pathname === '/' : location.pathname.startsWith(path);
            return (
              <RouterNavLink
                key={path}
                to={path}
                className={`sidebar-link ${active ? 'active' : ''}`}
                title={collapsed ? label : undefined}
              >
                <Icon className="h-4 w-4 shrink-0" />
                {!collapsed && <span>{label}</span>}
              </RouterNavLink>
            );
          })}
        </nav>

        <div className="px-4 py-4">
          {!collapsed && (
            <div className="rounded-lg px-3 py-2 text-xs" style={{ background: 'hsl(var(--sidebar-hover))', color: 'hsl(var(--sidebar-muted))' }}>
              CostChef v1.0
            </div>
          )}
        </div>
      </aside>

      {/* Main content */}
      <main className={`flex-1 transition-all duration-200 ${collapsed ? 'ml-16' : 'ml-60'}`}>
        <div className="mx-auto max-w-6xl px-6 py-8">
          {children}
        </div>
      </main>
    </div>
  );
}
