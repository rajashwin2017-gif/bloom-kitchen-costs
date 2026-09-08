import { NavLink as RouterNavLink, useLocation, useNavigate } from 'react-router-dom';
import {
  LayoutDashboard, Package, ChefHat, UtensilsCrossed,
  Warehouse, ChevronLeft, Menu, ShieldCheck, LogOut, Trash2, MoreHorizontal, Shield, LifeBuoy
} from 'lucide-react';
import { useState } from 'react';
import { toast } from 'sonner';
import { useIsMobile } from '@/hooks/use-mobile';
import { useAuth } from '@/hooks/useAuth';
import { supabase } from '@/integrations/supabase/client';
import {
  AlertDialog, AlertDialogAction, AlertDialogCancel,
  AlertDialogContent, AlertDialogDescription, AlertDialogFooter,
  AlertDialogHeader, AlertDialogTitle,
} from '@/components/ui/alert-dialog';
import {
  DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';

const navItems = [
  { path: '/', label: 'Dashboard', icon: LayoutDashboard },
  { path: '/ingredients', label: 'Ingredients', icon: Package },
  { path: '/recipes', label: 'Recipes', icon: ChefHat },
  { path: '/menu-items', label: 'Menu', icon: UtensilsCrossed },
  { path: '/stock', label: 'Stock', icon: Warehouse },
];

export function AppLayout({ children }: { children: React.ReactNode }) {
  const [collapsed, setCollapsed] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const location = useLocation();
  const navigate = useNavigate();
  const isMobile = useIsMobile();
  const { user, isAdmin, signOut } = useAuth();

  const handleSignOut = async () => {
    await signOut();
    navigate('/login');
  };

  const handleDeleteAccount = async () => {
    try {
      const { error } = await supabase.rpc('delete_own_account' as never);
      if (error) throw error;
      await signOut();
      navigate('/login');
    } catch (err) {
      toast.error(err instanceof Error ? err.message : 'Failed to delete account');
    }
  };

  const deleteDialog = (
    <AlertDialog open={deleteOpen} onOpenChange={setDeleteOpen}>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>Delete your account?</AlertDialogTitle>
          <AlertDialogDescription>
            This permanently deletes your account and all data — ingredients, recipes, menu items, and stock history. This cannot be undone.
          </AlertDialogDescription>
        </AlertDialogHeader>
        <AlertDialogFooter>
          <AlertDialogCancel>Cancel</AlertDialogCancel>
          <AlertDialogAction
            onClick={handleDeleteAccount}
            className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
          >
            Yes, delete everything
          </AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );

  // Mobile: bottom tab bar
  if (isMobile) {
    return (
      <div className="flex min-h-screen w-full flex-col">
        <header className="sticky top-0 z-30 flex items-center justify-between border-b bg-background/95 px-4 py-3 backdrop-blur-lg">
          <span className="text-[15px] font-semibold tracking-tight">Zen Chef</span>
          {user && (
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <button
                  className="rounded-lg p-1.5 text-muted-foreground transition-colors hover:bg-muted hover:text-foreground"
                  aria-label="Account menu"
                >
                  <MoreHorizontal className="h-5 w-5" />
                </button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end">
                {isAdmin && (
                  <DropdownMenuItem onClick={() => navigate('/admin')}>
                    <ShieldCheck className="mr-2 h-4 w-4" />
                    Admin
                  </DropdownMenuItem>
                )}
                <DropdownMenuItem onClick={handleSignOut}>
                  <LogOut className="mr-2 h-4 w-4" />
                  Sign out
                </DropdownMenuItem>
                <DropdownMenuItem onClick={() => navigate('/privacy')}>
                  <Shield className="mr-2 h-4 w-4" />
                  Privacy policy
                </DropdownMenuItem>
                <DropdownMenuItem onClick={() => navigate('/support')}>
                  <LifeBuoy className="mr-2 h-4 w-4" />
                  Support
                </DropdownMenuItem>
                <DropdownMenuItem
                  className="text-destructive focus:text-destructive"
                  onClick={() => setDeleteOpen(true)}
                >
                  <Trash2 className="mr-2 h-4 w-4" />
                  Delete account
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          )}
        </header>

        <main className="flex-1 pb-20">
          <div className="px-4 py-6">
            {children}
          </div>
        </main>

        {deleteDialog}

        <nav
          className="fixed inset-x-0 bottom-0 z-40 flex items-stretch justify-around border-t bg-background/95 backdrop-blur-lg"
          style={{ paddingBottom: 'env(safe-area-inset-bottom)' }}
        >
          {navItems.map(({ path, label, icon: Icon }) => {
            const active = path === '/' ? location.pathname === '/' : location.pathname.startsWith(path);
            return (
              <RouterNavLink
                key={path}
                to={path}
                className="flex flex-1 flex-col items-center gap-0.5 py-2 transition-colors duration-150"
              >
                <Icon
                  className="h-5 w-5"
                  style={{ color: active ? 'hsl(var(--sidebar-active))' : 'hsl(var(--muted-foreground))' }}
                />
                <span
                  className="text-[10px] font-medium"
                  style={{ color: active ? 'hsl(var(--sidebar-active))' : 'hsl(var(--muted-foreground))' }}
                >
                  {label}
                </span>
              </RouterNavLink>
            );
          })}
        </nav>
      </div>
    );
  }

  // Desktop: sidebar
  return (
    <div className="flex min-h-screen w-full">
      <aside
        className={`fixed inset-y-0 left-0 z-30 flex flex-col transition-all duration-300 ease-out ${collapsed ? 'w-[68px]' : 'w-[240px]'}`}
        style={{ background: 'hsl(var(--sidebar-bg))' }}
      >
        <div className="flex h-16 items-center justify-between px-5">
          {!collapsed && (
            <span className="text-[15px] font-semibold tracking-tight" style={{ color: 'hsl(var(--sidebar-fg))' }}>
              Zen Chef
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

        {/* Admin + sign-out */}
        <div className="space-y-0.5 px-3 pb-2">
          {isAdmin && (
            <RouterNavLink
              to="/admin"
              className={`sidebar-link ${location.pathname === '/admin' ? 'active' : ''}`}
              title={collapsed ? 'Admin' : undefined}
            >
              <ShieldCheck className="h-[18px] w-[18px] shrink-0" />
              {!collapsed && <span>Admin</span>}
            </RouterNavLink>
          )}
          {user && (
            <>
              <button
                onClick={handleSignOut}
                className="sidebar-link w-full text-left"
                title={collapsed ? 'Sign out' : undefined}
              >
                <LogOut className="h-[18px] w-[18px] shrink-0" />
                {!collapsed && <span>Sign out</span>}
              </button>
              <button
                onClick={() => setDeleteOpen(true)}
                className="sidebar-link w-full text-left text-destructive hover:text-destructive"
                title={collapsed ? 'Delete account' : undefined}
              >
                <Trash2 className="h-[18px] w-[18px] shrink-0" />
                {!collapsed && <span>Delete account</span>}
              </button>
              {deleteDialog}
            </>
          )}
        </div>

        <div className="px-4 py-4">
          {!collapsed && (
            <div className="space-y-2">
              <a
                href="/privacy"
                className="block px-1 text-[11px] font-medium underline-offset-2 hover:underline"
                style={{ color: 'hsl(var(--sidebar-muted))' }}
              >
                Privacy policy
              </a>
              <a
                href="/support"
                className="block px-1 text-[11px] font-medium underline-offset-2 hover:underline"
                style={{ color: 'hsl(var(--sidebar-muted))' }}
              >
                Support
              </a>
              <div className="rounded-xl px-3 py-2 text-[11px] font-medium" style={{ background: 'hsl(var(--sidebar-hover))', color: 'hsl(var(--sidebar-muted))' }}>
                v1.0
              </div>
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
