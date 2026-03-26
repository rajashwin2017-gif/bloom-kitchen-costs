import { NavLink as RouterNavLink, useLocation } from 'react-router-dom';
import {
  LayoutDashboard, Package, ChefHat, UtensilsCrossed,
  Warehouse, ChevronLeft, Menu
} from 'lucide-react';
import { useState } from 'react';

const navItems = [
  { path: '/', label: 'Dashboard', icon: LayoutDashboard },
  { path: '/ingredients', label: 'Ingredients', icon: Package },
  { path: '/recipes', label: 'Recipes', icon: ChefHat },
  { path: '/menu-items', label: 'Menu Items', icon: UtensilsCrossed },
  { path: '/stock', label: 'Stock', icon: Warehouse },
];

export function AppLayout({ children }: { children: React.ReactNode }) {
  const [collapsed, setCollapsed] = useState(false);
  const location = useLocation();

  return (
    <div className="flex min-h-screen w-full">
      <aside
        className={`fixed inset-y-0 left-0 z-30 flex flex-col transition-all duration-300 ease-out ${collapsed ? 'w-[68px]' : 'w-[240px]'}`}
        style={{ background: 'hsl(var(--sidebar-bg))' }}
      >
        <div className="flex h-16 items-center justify-between px-5">
          {!collapsed && (
            <span className="text-[15px] font-semibold tracking-tight" style={{ color: 'hsl(var(--sidebar-fg))' }}>
              CostChef
            </span>
          )}
          <button
            onClick={() => setCollapsed(!collapsed)}
            className="rounded-lg p-1.5 transition-colors duration-150 hover:bg-white/5"
            style={{ color: 'hsl(var(--sidebar-muted))' }}
          >
            {collapsed ? <Menu className="h-4 w-4" /> : <ChevronLeft className="h-4 w-4" />}
          </button>
        </div>

        <nav className="flex-1 space-y-0.5 px-3 py-2">
          {navItems.map(({ path, label, icon: Icon }) => {
            const active = path === '/' ? location.pathname === '/' : location.pathname.startsWith(path);
            return (
              <RouterNavLink
                key={path}
                to={path}
                className={`sidebar-link ${active ? 'active' : ''}`}
                title={collapsed ? label : undefined}
              >
                <Icon className="h-[18px] w-[18px] shrink-0" />
                {!collapsed && <span>{label}</span>}
              </RouterNavLink>
            );
          })}
        </nav>

        <div className="px-4 py-5">
          {!collapsed && (
            <div className="rounded-xl px-3 py-2 text-[11px] font-medium" style={{ background: 'hsl(var(--sidebar-hover))', color: 'hsl(var(--sidebar-muted))' }}>
              v1.0
            </div>
          )}
        </div>
      </aside>

      <main className={`flex-1 transition-all duration-300 ease-out ${collapsed ? 'ml-[68px]' : 'ml-[240px]'}`}>
        <div className="mx-auto max-w-5xl px-8 py-10">
          {children}
        </div>
      </main>
    </div>
  );
}
