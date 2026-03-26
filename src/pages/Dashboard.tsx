import { useAppState } from '@/context/AppContext';
import { getMenuItemCost, getIngredientCost, formatCurrency, formatPercentage } from '@/lib/costEngine';
import { TrendingUp, AlertTriangle, ArrowUpRight } from 'lucide-react';

export default function Dashboard() {
  const { ingredients, recipes, menuItems } = useAppState();

  const menuCosts = menuItems.map(item => {
    const cost = getMenuItemCost(item, ingredients, recipes);
    const profit = item.sellingPrice - cost.totalCost;
    const margin = item.sellingPrice > 0 ? (profit / item.sellingPrice) * 100 : 0;
    return { ...item, cost: cost.totalCost, wastageLoss: cost.wastageLoss, profit, margin };
  });

  const totalRevenue = menuCosts.reduce((s, m) => s + m.sellingPrice, 0);
  const totalCost = menuCosts.reduce((s, m) => s + m.cost, 0);
  const totalProfit = totalRevenue - totalCost;
  const avgMargin = menuCosts.length ? menuCosts.reduce((s, m) => s + m.margin, 0) / menuCosts.length : 0;
  const totalWastage = menuCosts.reduce((s, m) => s + m.wastageLoss, 0);
  const lowStockItems = ingredients.filter(i => i.stock <= i.lowStockThreshold);

  // Most expensive item
  const topCostItem = menuCosts.length ? menuCosts.reduce((a, b) => a.cost > b.cost ? a : b) : null;

  return (
    <div className="animate-fade-in space-y-10">
      <div>
        <h1 className="text-3xl font-semibold tracking-tight">Dashboard</h1>
        <p className="text-muted-foreground text-sm mt-1">Financial overview</p>
      </div>

      {/* Key Metrics */}
      <div className="grid grid-cols-1 sm:grid-cols-3 gap-5">
        <MetricCard
          label="Total Profit"
          value={formatCurrency(totalProfit)}
          sub={`${formatPercentage(avgMargin)} avg margin`}
          color="profit"
        />
        <MetricCard
          label="Wastage Loss"
          value={formatCurrency(totalWastage)}
          sub="From ingredient wastage"
          color="wastage"
        />
        <MetricCard
          label="Low Stock"
          value={String(lowStockItems.length)}
          sub={lowStockItems.length > 0 ? 'Items need attention' : 'All levels healthy'}
          color={lowStockItems.length > 0 ? 'loss' : 'profit'}
        />
      </div>

      {/* Two Column: Top Items + Alerts */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
        {/* Performance */}
        <div className="stat-card">
          <div className="flex items-center justify-between mb-5">
            <h2 className="text-sm font-semibold">Menu Performance</h2>
          </div>
          <div className="space-y-3">
            {menuCosts.map(m => (
              <div key={m.id} className="flex items-center justify-between py-2">
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-medium truncate">{m.name}</p>
                  <p className="text-xs text-muted-foreground">{formatCurrency(m.cost)} cost</p>
                </div>
                <div className="text-right ml-4">
                  <p className="financial-number text-sm font-semibold" style={{ color: m.profit >= 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}>
                    {formatCurrency(m.profit)}
                  </p>
                  <span className={`text-[11px] ${m.margin >= 50 ? 'text-[hsl(var(--profit))]' : m.margin >= 30 ? 'text-[hsl(var(--warning))]' : 'text-[hsl(var(--loss))]'}`}>
                    {formatPercentage(m.margin)}
                  </span>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Alerts & Insights */}
        <div className="space-y-5">
          {topCostItem && (
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-3">
                <ArrowUpRight className="h-4 w-4 text-muted-foreground" />
                <h2 className="text-sm font-semibold">Most Expensive Item</h2>
              </div>
              <p className="text-2xl font-bold financial-number">{formatCurrency(topCostItem.cost)}</p>
              <p className="text-sm text-muted-foreground mt-1">{topCostItem.name}</p>
            </div>
          )}

          {lowStockItems.length > 0 && (
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-3">
                <AlertTriangle className="h-4 w-4" style={{ color: 'hsl(var(--warning))' }} />
                <h2 className="text-sm font-semibold">Low Stock</h2>
              </div>
              <div className="space-y-2">
                {lowStockItems.map(i => (
                  <div key={i.id} className="flex justify-between items-center text-sm">
                    <span>{i.name}</span>
                    <span className="badge-danger">{i.stock} {i.unit}</span>
                  </div>
                ))}
              </div>
            </div>
          )}

          {ingredients.filter(i => ((i.purchaseQuantity - i.usableQuantity) / i.purchaseQuantity) * 100 > 15).length > 0 && (
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-3">
                <TrendingUp className="h-4 w-4" style={{ color: 'hsl(var(--warning))' }} />
                <h2 className="text-sm font-semibold">High Wastage</h2>
              </div>
              <div className="space-y-2">
                {ingredients.filter(i => ((i.purchaseQuantity - i.usableQuantity) / i.purchaseQuantity) * 100 > 15).map(i => {
                  const w = ((i.purchaseQuantity - i.usableQuantity) / i.purchaseQuantity) * 100;
                  return (
                    <div key={i.id} className="flex justify-between items-center text-sm">
                      <span>{i.name}</span>
                      <span className="badge-warning">{formatPercentage(w)}</span>
                    </div>
                  );
                })}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

function MetricCard({ label, value, sub, color }: {
  label: string; value: string; sub: string;
  color: 'profit' | 'loss' | 'wastage';
}) {
  const colorMap = { profit: 'var(--profit)', loss: 'var(--loss)', wastage: 'var(--wastage)' };
  return (
    <div className="stat-card">
      <p className="text-xs font-medium text-muted-foreground mb-3">{label}</p>
      <p className="financial-number text-3xl font-bold tracking-tight" style={{ color: `hsl(${colorMap[color]})` }}>
        {value}
      </p>
      <p className="text-xs text-muted-foreground mt-2">{sub}</p>
    </div>
  );
}
