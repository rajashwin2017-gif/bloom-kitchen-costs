import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Users, Package, ChefHat, UtensilsCrossed, RefreshCw, ShieldAlert, LogOut } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { supabase } from '@/integrations/supabase/client';
import { useAuth } from '@/hooks/useAuth';

interface UserRow {
  user_id: string;
  email: string;
  is_admin: boolean;
  signed_up_at: string;
  ingredient_count: number;
  recipe_count: number;
  menu_item_count: number;
  stock_adj_count: number;
}

function StatCard({ icon, label, value }: { icon: React.ReactNode; label: string; value: string | number }) {
  return (
    <div className="rounded-xl border bg-card p-5">
      <div className="mb-3 flex h-9 w-9 items-center justify-center rounded-lg bg-muted">
        {icon}
      </div>
      <div className="text-2xl font-semibold tracking-tight">{value}</div>
      <div className="mt-0.5 text-sm text-muted-foreground">{label}</div>
    </div>
  );
}

function Spinner() {
  return (
    <div className="flex h-[60vh] items-center justify-center">
      <RefreshCw className="h-6 w-6 animate-spin text-muted-foreground" />
    </div>
  );
}

export default function AdminPage() {
  const { user, isAdmin, loading: authLoading, signOut } = useAuth();
  const navigate = useNavigate();

  const [rows, setRows]           = useState<UserRow[]>([]);
  const [dataLoading, setDataLoading] = useState(false);
  const [error, setError]         = useState('');
  const [lastRefreshed, setLastRefreshed] = useState<Date | null>(null);

  const loadData = async () => {
    setDataLoading(true);
    setError('');
    const { data, error: rpcErr } = await supabase.rpc('get_admin_user_stats' as never);
    if (rpcErr) {
      setError(rpcErr.message);
    } else {
      setRows((data as UserRow[]) ?? []);
      setLastRefreshed(new Date());
    }
    setDataLoading(false);
  };

  useEffect(() => {
    if (isAdmin) loadData();
  }, [isAdmin]);

  const handleSignOut = async () => {
    await signOut();
    navigate('/login');
  };

  if (authLoading) return <Spinner />;

  if (!user) {
    return (
      <div className="flex h-[60vh] flex-col items-center justify-center gap-4 text-center">
        <ShieldAlert className="h-10 w-10 text-muted-foreground" />
        <div>
          <p className="font-medium">You need to sign in</p>
          <p className="mt-1 text-sm text-muted-foreground">Admin panel requires authentication.</p>
        </div>
        <Button onClick={() => navigate('/login')}>Sign in</Button>
      </div>
    );
  }

  if (!isAdmin) {
    return (
      <div className="flex h-[60vh] flex-col items-center justify-center gap-4 text-center">
        <ShieldAlert className="h-10 w-10 text-muted-foreground" />
        <div>
          <p className="font-medium">Access denied</p>
          <p className="mt-1 text-sm text-muted-foreground">
            Your account (<span className="font-mono text-xs">{user.email}</span>) is not marked as admin.
          </p>
          <p className="mt-1 text-xs text-muted-foreground">
            In Supabase → Table Editor → profiles → find your row → set <span className="font-mono">is_admin = true</span>.
          </p>
        </div>
        <Button variant="outline" onClick={handleSignOut}>Sign out</Button>
      </div>
    );
  }

  const totalIngredients  = rows.reduce((s, r) => s + r.ingredient_count,  0);
  const totalRecipes      = rows.reduce((s, r) => s + r.recipe_count,      0);
  const totalMenuItems    = rows.reduce((s, r) => s + r.menu_item_count,    0);

  return (
    <div className="animate-fade-in space-y-8">

      {/* Header */}
      <div className="flex items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl font-semibold tracking-tight">Admin Panel</h1>
          <p className="mt-1 text-sm text-muted-foreground">
            Signed in as <span className="font-mono text-xs">{user.email}</span>
            {lastRefreshed && (
              <span> · Refreshed {lastRefreshed.toLocaleTimeString()}</span>
            )}
          </p>
        </div>
        <div className="flex shrink-0 gap-2">
          <Button variant="outline" size="sm" onClick={loadData} disabled={dataLoading}>
            <RefreshCw className={`mr-1.5 h-3.5 w-3.5 ${dataLoading ? 'animate-spin' : ''}`} />
            Refresh
          </Button>
          <Button variant="outline" size="sm" onClick={handleSignOut}>
            <LogOut className="mr-1.5 h-3.5 w-3.5" />
            Sign out
          </Button>
        </div>
      </div>

      {/* Summary stats */}
      <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
        <StatCard
          icon={<Users className="h-4 w-4 text-muted-foreground" />}
          label="Total users"
          value={rows.length}
        />
        <StatCard
          icon={<Package className="h-4 w-4 text-muted-foreground" />}
          label="Ingredients"
          value={totalIngredients}
        />
        <StatCard
          icon={<ChefHat className="h-4 w-4 text-muted-foreground" />}
          label="Recipes"
          value={totalRecipes}
        />
        <StatCard
          icon={<UtensilsCrossed className="h-4 w-4 text-muted-foreground" />}
          label="Menu items"
          value={totalMenuItems}
        />
      </div>

      {/* Error */}
      {error && (
        <div className="rounded-lg border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm text-destructive">
          {error}
        </div>
      )}

      {/* Users table */}
      <div>
        <h2 className="mb-3 text-sm font-medium text-muted-foreground">
          {rows.length} {rows.length === 1 ? 'user' : 'users'} signed up
        </h2>

        {dataLoading ? (
          <div className="flex h-32 items-center justify-center">
            <RefreshCw className="h-5 w-5 animate-spin text-muted-foreground" />
          </div>
        ) : rows.length === 0 ? (
          <div className="rounded-xl border bg-card px-6 py-12 text-center">
            <Users className="mx-auto mb-3 h-8 w-8 text-muted-foreground/40" />
            <p className="text-sm font-medium">No users yet</p>
            <p className="mt-1 text-xs text-muted-foreground">
              Users will appear here after they sign up through the app.
            </p>
          </div>
        ) : (
          <div className="overflow-hidden rounded-xl border">
            <table className="w-full text-sm">
              <thead>
                <tr className="border-b bg-muted/40">
                  <th className="px-4 py-3 text-left font-medium text-muted-foreground">User</th>
                  <th className="px-4 py-3 text-left font-medium text-muted-foreground">Signed up</th>
                  <th className="px-4 py-3 text-right font-medium text-muted-foreground">Ingredients</th>
                  <th className="px-4 py-3 text-right font-medium text-muted-foreground">Recipes</th>
                  <th className="px-4 py-3 text-right font-medium text-muted-foreground">Menu items</th>
                  <th className="px-4 py-3 text-right font-medium text-muted-foreground">Stock adj.</th>
                  <th className="px-4 py-3 text-right font-medium text-muted-foreground">Role</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((row, i) => (
                  <tr
                    key={row.user_id}
                    className={`border-b last:border-b-0 transition-colors hover:bg-muted/20 ${i % 2 === 0 ? '' : 'bg-muted/10'}`}
                  >
                    <td className="px-4 py-3">
                      <span className="font-medium">{row.email ?? '—'}</span>
                      <span className="ml-2 font-mono text-[10px] text-muted-foreground/60">
                        {row.user_id.slice(0, 8)}…
                      </span>
                    </td>
                    <td className="px-4 py-3 text-muted-foreground">
                      {new Date(row.signed_up_at).toLocaleDateString('en-GB', {
                        day: 'numeric', month: 'short', year: 'numeric',
                      })}
                    </td>
                    <td className="px-4 py-3 text-right tabular-nums">{row.ingredient_count}</td>
                    <td className="px-4 py-3 text-right tabular-nums">{row.recipe_count}</td>
                    <td className="px-4 py-3 text-right tabular-nums">{row.menu_item_count}</td>
                    <td className="px-4 py-3 text-right tabular-nums">{row.stock_adj_count}</td>
                    <td className="px-4 py-3 text-right">
                      {row.is_admin
                        ? <Badge variant="secondary" className="text-xs">Admin</Badge>
                        : <span className="text-xs text-muted-foreground">User</span>
                      }
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* How-to note */}
      <div className="rounded-xl border bg-muted/30 px-5 py-4 text-sm text-muted-foreground">
        <p className="font-medium text-foreground">Making someone an admin</p>
        <p className="mt-1">
          Go to Supabase dashboard → Table Editor → <span className="font-mono text-xs">profiles</span> → find the user row → set <span className="font-mono text-xs">is_admin = true</span>. They will need to sign out and back in for the change to take effect.
        </p>
      </div>

    </div>
  );
}
