import { useAppState } from '@/context/AppContext';
import { getMenuItemCost, getIngredientCost, formatCurrency, formatPercentage } from '@/lib/costEngine';
import { TrendingUp, TrendingDown, AlertTriangle, DollarSign, Package, ChefHat, Percent } from 'lucide-react';

export default function Dashboard() {
  const { ingredients, recipes, menuItems } = useAppState();

  // Compute aggregate stats
  const menuCosts = menuItems.map(item => {
    const cost = getMenuItemCost(item, ingredients, recipes);
    const profit = item.sellingPrice - cost.totalCost;
    const margin = (profit / item.sellingPrice) * 100;
    return { ...item, cost: cost.totalCost, wastageLoss: cost.wastageLoss, profit, margin };
  });

  const totalRevenue = menuCosts.reduce((s, m) => s + m.sellingPrice, 0);
  const totalCost = menuCosts.reduce((s, m) => s + m.cost, 0);
  const totalProfit = totalRevenue - totalCost;
  const avgMargin = menuCosts.length ? menuCosts.reduce((s, m) => s + m.margin, 0) / menuCosts.length : 0;
  const totalWastage = menuCosts.reduce((s, m) => s + m.wastageLoss, 0);

  const lowStockItems = ingredients.filter(i => i.stock <= i.lowStockThreshold);
  const highWastageItems = ingredients.filter(i => {
    const w = ((i.purchaseQuantity - i.usableQuantity) / i.purchaseQuantity) * 100;
    return w > 15;
  });

  return (
    <div className="animate-fade-in space-y-8">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Dashboard</h1>
        <p className="text-muted-foreground text-sm mt-1">Real-time cost & margin overview</p>
      </div>

      {/* Stat Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard icon={DollarSign} label="Total Revenue" value={formatCurrency(totalRevenue)} sub="Across all menu items" color="profit" />
        <StatCard icon={TrendingUp} label="Total Profit" value={formatCurrency(totalProfit)} sub={`${formatPercentage(avgMargin)} avg margin`} color="profit" />
        <StatCard icon={Percent} label="Wastage Loss" value={formatCurrency(totalWastage)} sub="From ingredient wastage" color="wastage" />
        <StatCard icon={Package} label="Low Stock" value={`${lowStockItems.length}`} sub="Items below threshold" color={lowStockItems.length > 0 ? 'loss' : 'profit'} />
      </div>

      {/* Menu Items Performance */}
      <div className="stat-card">
        <h2 className="text-sm font-semibold mb-4">Menu Item Performance</h2>
        <table className="data-table">
          <thead>
            <tr>
              <th>Item</th>
              <th>Category</th>
              <th className="text-right">Cost</th>
              <th className="text-right">Price</th>
              <th className="text-right">Profit</th>
              <th className="text-right">Margin</th>
            </tr>
          </thead>
          <tbody>
            {menuCosts.map(m => (
              <tr key={m.id}>
                <td className="font-medium">{m.name}</td>
                <td><span className="badge-success">{m.category}</span></td>
                <td className="text-right financial-number">{formatCurrency(m.cost)}</td>
                <td className="text-right financial-number">{formatCurrency(m.sellingPrice)}</td>
                <td className="text-right financial-number" style={{ color: m.profit > 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}>
                  {formatCurrency(m.profit)}
                </td>
                <td className="text-right">
                  <span className={m.margin >= 50 ? 'badge-success' : m.margin >= 30 ? 'badge-warning' : 'badge-danger'}>
                    {formatPercentage(m.margin)}
                  </span>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Alerts Row */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {/* Low Stock Alerts */}
        <div className="stat-card">
          <h2 className="text-sm font-semibold mb-3 flex items-center gap-2">
            <AlertTriangle className="h-4 w-4 text-wastage" />
            Low Stock Alerts
          </h2>
          {lowStockItems.length === 0 ? (
            <p className="text-sm text-muted-foreground">All stock levels are healthy</p>
          ) : (
            <div className="space-y-2">
              {lowStockItems.map(i => (
                <div key={i.id} className="flex justify-between items-center text-sm">
                  <span>{i.name}</span>
                  <span className="badge-danger">{i.stock} {i.unit} left</span>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* High Wastage */}
        <div className="stat-card">
          <h2 className="text-sm font-semibold mb-3 flex items-center gap-2">
            <TrendingDown className="h-4 w-4 text-loss" />
            High Wastage Ingredients
          </h2>
          {highWastageItems.length === 0 ? (
            <p className="text-sm text-muted-foreground">No high wastage items</p>
          ) : (
            <div className="space-y-2">
              {highWastageItems.map(i => {
                const w = ((i.purchaseQuantity - i.usableQuantity) / i.purchaseQuantity) * 100;
                return (
                  <div key={i.id} className="flex justify-between items-center text-sm">
                    <span>{i.name}</span>
                    <span className="badge-warning">{formatPercentage(w)} waste</span>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

function StatCard({ icon: Icon, label, value, sub, color }: {
  icon: React.ElementType; label: string; value: string; sub: string;
  color: 'profit' | 'loss' | 'wastage';
}) {
  const colorMap = { profit: 'var(--profit)', loss: 'var(--loss)', wastage: 'var(--wastage)' };
  return (
    <div className="stat-card">
      <div className="flex items-center gap-2 mb-3">
        <div className="rounded-lg p-2" style={{ background: `hsl(${colorMap[color]} / 0.1)` }}>
          <Icon className="h-4 w-4" style={{ color: `hsl(${colorMap[color]})` }} />
        </div>
        <span className="text-xs font-medium text-muted-foreground">{label}</span>
      </div>
      <div className="financial-number text-2xl font-bold">{value}</div>
      <p className="text-xs text-muted-foreground mt-1">{sub}</p>
    </div>
  );
}
