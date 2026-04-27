import { useAppState } from '@/context/AppContext';
import { getMenuItemCost, getIngredientCost, formatCurrency, formatPercentage } from '@/lib/costEngine';
import { TrendingUp, AlertTriangle, ArrowUpRight, TrendingDown, CircleDot } from 'lucide-react';

export default function Dashboard() {
  const { ingredients, recipes, menuItems } = useAppState();

  const menuCosts = menuItems.map(item => {
    const cost = getMenuItemCost(item, ingredients, recipes);
    const profit = item.sellingPrice - cost.totalCost;
    const margin = item.sellingPrice > 0 ? (profit / item.sellingPrice) * 100 : 0;
    return { ...item, cost: cost.totalCost, wastageLoss: cost.wastageLoss, profit, margin, componentCosts: cost.componentCosts };
  });

  const totalRevenue = menuCosts.reduce((s, m) => s + m.sellingPrice, 0);
  const totalCost = menuCosts.reduce((s, m) => s + m.cost, 0);
  const totalProfit = totalRevenue - totalCost;
  const avgMargin = menuCosts.length ? menuCosts.reduce((s, m) => s + m.margin, 0) / menuCosts.length : 0;
  const totalWastage = menuCosts.reduce((s, m) => s + m.wastageLoss, 0);
  const lowStockItems = ingredients.filter(i => i.stock <= i.lowStockThreshold);
  const topCostItem = menuCosts.length ? menuCosts.reduce((a, b) => a.cost > b.cost ? a : b) : null;

  // Find the single most expensive ingredient across all menu items
  const allComponentCosts = menuCosts.flatMap(m => m.componentCosts);
  const topCostDriver = allComponentCosts.length
    ? allComponentCosts.reduce((a, b) => a.cost > b.cost ? a : b)
    : null;

  // High wastage ingredients
  const highWastageIngredients = ingredients
    .map(i => ({ ...i, wastePct: ((i.purchaseQuantity - i.usableQuantity) / i.purchaseQuantity) * 100 }))
    .filter(i => i.wastePct > 15)
    .sort((a, b) => b.wastePct - a.wastePct);

  // Low margin items
  const lowMarginItems = menuCosts.filter(m => m.margin < 30 && m.margin > 0).sort((a, b) => a.margin - b.margin);

  return (
    <div className="animate-fade-in space-y-6 sm:space-y-10">
      <div>
        <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight">Dashboard</h1>
        <p className="text-muted-foreground text-sm mt-1">Profitability overview</p>
      </div>

      {/* Primary Decision Metrics */}
      <div className="grid grid-cols-1 sm:grid-cols-3 gap-5">
        <MetricCard
          label="Total Profit"
          value={formatCurrency(totalProfit)}
          signal={totalProfit > 0
            ? { text: `${formatPercentage(avgMargin)} avg margin`, tone: 'positive' }
            : { text: 'You are losing money', tone: 'negative' }}
        />
        <MetricCard
          label="Wastage Loss"
          value={formatCurrency(totalWastage)}
          signal={totalWastage > totalProfit * 0.15
            ? { text: 'Wastage is reducing your margin', tone: 'warning' }
            : { text: 'Wastage under control', tone: 'positive' }}
        />
        <MetricCard
          label="Low Stock"
          value={String(lowStockItems.length)}
          signal={lowStockItems.length > 0
            ? { text: `${lowStockItems.map(i => i.name).slice(0, 2).join(', ')} need attention`, tone: 'negative' }
            : { text: 'All levels healthy', tone: 'positive' }}
        />
      </div>

      {/* Active Signals — only show when there are issues */}
      {(lowMarginItems.length > 0 || highWastageIngredients.length > 0 || topCostDriver) && (
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          {lowMarginItems.length > 0 && (
            <InsightCard
              icon={<TrendingDown className="h-4 w-4" style={{ color: 'hsl(var(--loss))' }} />}
              title="Low Profit Items"
              items={lowMarginItems.slice(0, 3).map(m => ({
                label: m.name,
                value: formatPercentage(m.margin),
                tone: 'negative' as const,
              }))}
            />
          )}
          {highWastageIngredients.length > 0 && (
            <InsightCard
              icon={<TrendingUp className="h-4 w-4" style={{ color: 'hsl(var(--warning))' }} />}
              title="High Wastage"
              detail="Reducing margin"
              items={highWastageIngredients.slice(0, 3).map(i => ({
                label: i.name,
                value: formatPercentage(i.wastePct),
                tone: 'warning' as const,
              }))}
            />
          )}
          {topCostDriver && (
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-4">
                <CircleDot className="h-4 w-4 text-muted-foreground" />
                <h3 className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">Top Cost Driver</h3>
              </div>
              <p className="financial-number text-2xl font-bold">{formatCurrency(topCostDriver.cost)}</p>
              <p className="item-name mt-1">{topCostDriver.name}</p>
              <p className="text-[11px] text-muted-foreground mt-0.5">
                Highest single component cost across menu
              </p>
            </div>
          )}
        </div>
      )}

      {/* Menu Performance — decision view */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
        <div className="stat-card">
          <div className="flex items-center justify-between mb-5">
            <h2 className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">Menu Performance</h2>
            <span className="text-[10px] text-muted-foreground">{menuCosts.length} items</span>
          </div>
          <div className="space-y-0.5">
            {menuCosts.sort((a, b) => a.margin - b.margin).map(m => {
              const isLowMargin = m.margin < 30;
              const isHealthy = m.margin >= 50;
              const dotColor = isLowMargin
                ? 'hsl(var(--loss))'
                : isHealthy
                ? 'hsl(var(--profit))'
                : 'hsl(var(--warning))';
              const mostExpensive = m.componentCosts.length
                ? m.componentCosts.reduce((a, b) => a.cost > b.cost ? a : b)
                : null;
              return (
                <div key={m.id} className="item-row group">
                  <div className="flex items-center gap-3 flex-1 min-w-0">
                    <span className="item-dot" style={{ background: dotColor }} />
                    <div className="flex-1 min-w-0">
                      <p className="item-name truncate">{m.name}</p>
                      <p className="text-[11px] text-muted-foreground mt-0.5">
                        {formatCurrency(m.cost)} cost
                        {mostExpensive && <span className="ml-1.5 opacity-70">· driven by <span className="font-medium text-foreground/70">{mostExpensive.name}</span></span>}
                      </p>
                    </div>
                  </div>
                  <div className="text-right ml-4 flex items-center gap-3">
                    <div>
                      <p className="financial-number text-sm font-semibold" style={{ color: m.profit >= 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}>
                        {formatCurrency(m.profit)}
                      </p>
                      <span className={`text-[11px] ${isLowMargin ? 'text-[hsl(var(--loss))]' : isHealthy ? 'text-[hsl(var(--profit))]' : 'text-muted-foreground'}`}>
                        {formatPercentage(m.margin)}
                      </span>
                    </div>
                    {isLowMargin && (
                      <span className="badge-danger text-[10px]">Low</span>
                    )}
                  </div>
                </div>
              );
            })}
            {menuCosts.length === 0 && (
              <p className="text-sm text-muted-foreground py-6 text-center">No menu items yet</p>
            )}
          </div>
        </div>

        {/* Right column: Most expensive + low stock */}
        <div className="space-y-5">
          {topCostItem && (
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-3">
                <ArrowUpRight className="h-4 w-4 text-muted-foreground" />
                <h2 className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">Most Expensive Item</h2>
              </div>
              <p className="financial-number text-2xl font-bold">{formatCurrency(topCostItem.cost)}</p>
              <p className="item-name mt-1">{topCostItem.name}</p>
              {topCostItem.componentCosts.length > 0 && (
                <p className="text-[11px] text-muted-foreground mt-2">
                  Biggest driver: <span className="font-medium text-foreground/80">{topCostItem.componentCosts.reduce((a, b) => a.cost > b.cost ? a : b).name}</span>
                </p>
              )}
            </div>
          )}

          {lowStockItems.length > 0 && (
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-3">
                <AlertTriangle className="h-4 w-4" style={{ color: 'hsl(var(--warning))' }} />
                <h2 className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">Low Stock</h2>
              </div>
              <div className="space-y-0.5">
                {lowStockItems.map(i => (
                  <div key={i.id} className="item-row">
                    <div className="flex items-center gap-3 min-w-0">
                      <span className="item-dot" style={{ background: 'hsl(var(--loss))' }} />
                      <span className="item-name truncate">{i.name}</span>
                    </div>
                    <span className="badge-danger shrink-0">{i.stock} {i.unit}</span>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

/* ── Sub-components ── */

function MetricCard({ label, value, signal }: {
  label: string;
  value: string;
  signal: { text: string; tone: 'positive' | 'negative' | 'warning' };
}) {
  const toneColor = {
    positive: 'hsl(var(--profit))',
    negative: 'hsl(var(--loss))',
    warning: 'hsl(var(--warning))',
  }[signal.tone];

  return (
    <div className="stat-card">
      <p className="text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-3">{label}</p>
      <p className="financial-number text-3xl font-bold tracking-tight" style={{ color: toneColor }}>
        {value}
      </p>
      <p className="text-xs mt-2" style={{ color: toneColor, opacity: 0.85 }}>{signal.text}</p>
    </div>
  );
}

function InsightCard({ icon, title, detail, items }: {
  icon: React.ReactNode;
  title: string;
  detail?: string;
  items: { label: string; value: string; tone: 'positive' | 'negative' | 'warning' }[];
}) {
  return (
    <div className="stat-card">
      <div className="flex items-center gap-2 mb-4">
        {icon}
        <div>
          <h3 className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">{title}</h3>
          {detail && <p className="text-[10px] text-muted-foreground">{detail}</p>}
        </div>
      </div>
      <div className="space-y-0.5">
        {items.map((item, i) => {
          const dotColor = item.tone === 'negative' ? 'hsl(var(--loss))' : item.tone === 'warning' ? 'hsl(var(--warning))' : 'hsl(var(--profit))';
          return (
            <div key={i} className="item-row">
              <div className="flex items-center gap-3 min-w-0">
                <span className="item-dot" style={{ background: dotColor }} />
                <span className="item-name truncate">{item.label}</span>
              </div>
              <span className={item.tone === 'negative' ? 'badge-danger shrink-0' : item.tone === 'warning' ? 'badge-warning shrink-0' : 'badge-success shrink-0'}>
                {item.value}
              </span>
            </div>
          );
        })}
      </div>
    </div>
  );
}
