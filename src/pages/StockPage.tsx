import { useState, useMemo } from 'react';
import { useAppState } from '@/context/AppContext';
import { formatCurrency, getIngredientCost } from '@/lib/costEngine';
import { resolveMenuItemToIngredients, getAlertLevel, getAlertColor, getStockPercentage, AlertLevel } from '@/lib/stockHelpers';
import { Plus, Minus, RotateCcw, AlertTriangle, Search, ShoppingCart, Package, TrendingDown, X, ChevronDown, Check } from 'lucide-react';

export default function StockPage() {
  const { ingredients, recipes, menuItems, stockAdjustments, adjustStock, sellMenuItem } = useAppState();
  const [search, setSearch] = useState('');
  const [filterLevel, setFilterLevel] = useState<AlertLevel | 'all'>('all');
  const [adjustingId, setAdjustingId] = useState<string | null>(null);
  const [adjustQty, setAdjustQty] = useState('');
  const [adjustType, setAdjustType] = useState<'add' | 'deduct' | 'manual'>('add');
  const [adjustReason, setAdjustReason] = useState('');

  // Sale state
  const [showSale, setShowSale] = useState(false);
  const [sellItemId, setSellItemId] = useState('');
  const [sellQty, setSellQty] = useState('1');
  const [showDeductionPreview, setShowDeductionPreview] = useState(false);

  // Summary metrics
  const summary = useMemo(() => {
    let totalValue = 0;
    let criticalCount = 0;
    let warningCount = 0;
    let totalWastage = 0;

    for (const ing of ingredients) {
      const costs = getIngredientCost(ing);
      totalValue += costs.costPerUsableUnit * ing.stock;
      totalWastage += costs.wastageLoss;
      const level = getAlertLevel(ing.stock, ing.lowStockThreshold);
      if (level === 'critical') criticalCount++;
      if (level === 'warning') warningCount++;
    }

    return { totalValue, criticalCount, warningCount, totalWastage };
  }, [ingredients]);

  // Filtered & sorted ingredients
  const filteredIngredients = useMemo(() => {
    let list = [...ingredients];
    if (search) {
      const q = search.toLowerCase();
      list = list.filter(i => i.name.toLowerCase().includes(q));
    }
    if (filterLevel !== 'all') {
      list = list.filter(i => getAlertLevel(i.stock, i.lowStockThreshold) === filterLevel);
    }
    list.sort((a, b) => {
      const aLevel = getAlertLevel(a.stock, a.lowStockThreshold);
      const bLevel = getAlertLevel(b.stock, b.lowStockThreshold);
      const order: Record<AlertLevel, number> = { critical: 0, warning: 1, healthy: 2 };
      if (order[aLevel] !== order[bLevel]) return order[aLevel] - order[bLevel];
      const aRatio = a.lowStockThreshold > 0 ? a.stock / a.lowStockThreshold : 999;
      const bRatio = b.lowStockThreshold > 0 ? b.stock / b.lowStockThreshold : 999;
      return aRatio - bRatio;
    });
    return list;
  }, [ingredients, search, filterLevel]);

  // Deduction preview
  const deductionPreview = useMemo(() => {
    if (!sellItemId) return [];
    const item = menuItems.find(m => m.id === sellItemId);
    if (!item) return [];
    return resolveMenuItemToIngredients(item, ingredients, recipes, parseInt(sellQty) || 1);
  }, [sellItemId, sellQty, menuItems, ingredients, recipes]);

  const handleAdjust = (ingredientId: string) => {
    if (!adjustQty) return;
    adjustStock(ingredientId, parseFloat(adjustQty), adjustType, adjustReason || `${adjustType} stock`);
    setAdjustingId(null);
    setAdjustQty('');
    setAdjustReason('');
  };

  const handleQuickAdjust = (ingredientId: string, delta: number) => {
    const type = delta > 0 ? 'add' : 'deduct';
    adjustStock(ingredientId, Math.abs(delta), type, `Quick ${type}`);
  };

  const handleSell = () => {
    if (!sellItemId) return;
    sellMenuItem(sellItemId, parseInt(sellQty) || 1);
    setSellQty('1');
    setShowDeductionPreview(false);
    setShowSale(false);
    setSellItemId('');
  };

  const criticalItems = ingredients.filter(i => getAlertLevel(i.stock, i.lowStockThreshold) === 'critical');

  return (
    <div className="animate-fade-in space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-tight">Stock</h1>
          <p className="text-xs sm:text-sm text-muted-foreground mt-0.5">{ingredients.length} ingredients tracked</p>
        </div>
        <button onClick={() => setShowSale(!showSale)} className="btn-primary text-xs sm:text-sm">
          <ShoppingCart className="h-4 w-4" /> <span className="hidden sm:inline">Record</span> Sale
        </button>
      </div>

      {/* Summary Cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        <SummaryCard
          label="Total Stock Value"
          value={formatCurrency(summary.totalValue)}
          icon={<Package className="h-4 w-4" />}
        />
        <SummaryCard
          label="Critical Items"
          value={String(summary.criticalCount)}
          icon={<AlertTriangle className="h-4 w-4" />}
          alert={summary.criticalCount > 0 ? 'critical' : undefined}
        />
        <SummaryCard
          label="Warning Items"
          value={String(summary.warningCount)}
          icon={<AlertTriangle className="h-4 w-4" />}
          alert={summary.warningCount > 0 ? 'warning' : undefined}
        />
        <SummaryCard
          label="Wastage Cost"
          value={formatCurrency(summary.totalWastage)}
          icon={<TrendingDown className="h-4 w-4" />}
        />
      </div>

      {/* Critical Alert Banner */}
      {criticalItems.length > 0 && (
        <div className="rounded-2xl border px-5 py-4" style={{ borderColor: 'hsl(var(--loss) / 0.3)', background: 'hsl(var(--loss) / 0.04)' }}>
          <div className="flex items-center gap-2 mb-2">
            <AlertTriangle className="h-4 w-4" style={{ color: 'hsl(var(--loss))' }} />
            <span className="text-sm font-semibold" style={{ color: 'hsl(var(--loss))' }}>
              {criticalItems.length} critical item{criticalItems.length > 1 ? 's' : ''} — immediate restocking needed
            </span>
          </div>
          <div className="flex flex-wrap gap-1.5">
            {criticalItems.map(i => (
              <span key={i.id} className="badge-danger">{i.name}: {i.stock} {i.unit}</span>
            ))}
          </div>
        </div>
      )}

      {/* Record Sale Panel */}
      {showSale && (
        <div className="stat-card animate-slide-up">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-sm font-semibold">Record Sale</h3>
            <button onClick={() => { setShowSale(false); setShowDeductionPreview(false); }} className="text-muted-foreground hover:text-foreground"><X className="h-4 w-4" /></button>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div>
              <label className="form-label">Menu Item</label>
              <select value={sellItemId} onChange={e => { setSellItemId(e.target.value); setShowDeductionPreview(false); }} className="form-input">
                <option value="">Select…</option>
                {menuItems.map(m => <option key={m.id} value={m.id}>{m.name}</option>)}
              </select>
            </div>
            <div>
              <label className="form-label">Quantity</label>
              <input type="number" min="1" value={sellQty} onChange={e => setSellQty(e.target.value)} className="form-input" />
            </div>
            <div className="flex items-end gap-2">
              {sellItemId && !showDeductionPreview && (
                <button onClick={() => setShowDeductionPreview(true)} className="btn-secondary flex-1">
                  Preview Deductions
                </button>
              )}
              {showDeductionPreview && (
                <button onClick={handleSell} className="btn-primary flex-1">
                  <Check className="h-4 w-4" /> Confirm Sale
                </button>
              )}
            </div>
          </div>

          {/* Deduction Preview */}
          {showDeductionPreview && deductionPreview.length > 0 && (
            <div className="mt-4 rounded-xl border p-4" style={{ background: 'hsl(var(--muted) / 0.3)' }}>
              <p className="text-xs font-semibold text-muted-foreground mb-3">
                Selling {sellQty}x {menuItems.find(m => m.id === sellItemId)?.name} will deduct:
              </p>
              <div className="space-y-1.5">
                {deductionPreview.map(d => {
                  const ing = ingredients.find(i => i.id === d.ingredientId);
                  const willGoLow = ing && (ing.stock - d.quantity) <= ing.lowStockThreshold;
                  const willGoNegative = ing && (ing.stock - d.quantity) < 0;
                  return (
                    <div key={d.ingredientId} className="flex justify-between text-sm">
                      <span className={willGoNegative ? 'font-semibold' : ''} style={willGoNegative ? { color: 'hsl(var(--loss))' } : undefined}>
                        {d.ingredientName}
                        {willGoNegative && <span className="ml-1.5 text-[10px] badge-danger">Insufficient</span>}
                        {!willGoNegative && willGoLow && <span className="ml-1.5 text-[10px] badge-warning">Will go low</span>}
                      </span>
                      <span className="financial-number font-medium" style={willGoNegative ? { color: 'hsl(var(--loss))' } : undefined}>
                        -{d.quantity.toFixed(3)} {d.unit}
                      </span>
                    </div>
                  );
                })}
              </div>
            </div>
          )}
        </div>
      )}

      {/* Search & Filter */}
      <div className="flex flex-col sm:flex-row gap-3">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
          <input
            value={search}
            onChange={e => setSearch(e.target.value)}
            className="form-input pl-9"
            placeholder="Search ingredients…"
          />
        </div>
        <div className="flex gap-1.5">
          {(['all', 'critical', 'warning', 'healthy'] as const).map(level => (
            <button
              key={level}
              onClick={() => setFilterLevel(level)}
              className={`rounded-xl border px-3 py-2 text-xs font-medium transition-all duration-150 ${
                filterLevel === level ? 'bg-primary text-primary-foreground border-primary' : 'hover:bg-muted'
              }`}
            >
              {level === 'all' ? 'All' : level.charAt(0).toUpperCase() + level.slice(1)}
              {level === 'critical' && summary.criticalCount > 0 && ` (${summary.criticalCount})`}
              {level === 'warning' && summary.warningCount > 0 && ` (${summary.warningCount})`}
            </button>
          ))}
        </div>
      </div>

      {/* Ingredient Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
        {filteredIngredients.map(ing => {
          const level = getAlertLevel(ing.stock, ing.lowStockThreshold);
          const color = getAlertColor(level);
          const pct = getStockPercentage(ing.stock, ing.lowStockThreshold);
          const costs = getIngredientCost(ing);
          const isAdjusting = adjustingId === ing.id;

          return (
            <div key={ing.id} className={`stat-card transition-all duration-200 ${level === 'critical' ? 'ring-1 ring-[hsl(var(--loss)/0.2)]' : ''}`}>
              {/* Card Header */}
              <div className="flex items-start justify-between mb-3">
                <div>
                  <h3 className="font-medium text-sm">{ing.name}</h3>
                  <p className="text-[11px] text-muted-foreground mt-0.5">
                    {formatCurrency(costs.costPerUsableUnit)}/{ing.unit}
                  </p>
                </div>
                <span className={`text-[10px] font-medium px-2 py-0.5 rounded-full ${
                  level === 'critical' ? 'badge-danger' : level === 'warning' ? 'badge-warning' : 'badge-success'
                }`}>
                  {level === 'critical' ? 'Critical' : level === 'warning' ? 'Warning' : 'Healthy'}
                </span>
              </div>

              {/* Quantity */}
              <div className="mb-3">
                <span className="financial-number text-2xl font-bold" style={{ color: level !== 'healthy' ? color : undefined }}>
                  {Number.isInteger(ing.stock) ? ing.stock : parseFloat(ing.stock.toFixed(2))}
                </span>
                <span className="text-sm text-muted-foreground ml-1">{ing.unit}</span>
                {ing.lowStockThreshold > 0 && (
                  <span className="text-[10px] text-muted-foreground ml-2">
                    min: {ing.lowStockThreshold}
                  </span>
                )}
              </div>

              {/* Level Bar */}
              <div className="h-1.5 rounded-full bg-muted overflow-hidden mb-3">
                <div className="h-full rounded-full transition-all duration-500" style={{ width: `${pct}%`, background: color }} />
              </div>

              {/* Quick Actions */}
              {!isAdjusting ? (
                <div className="flex items-center gap-1.5">
                  <div className="flex gap-1 flex-1">
                    {[-5, -1, 1, 5].map(delta => (
                      <button
                        key={delta}
                        onClick={() => handleQuickAdjust(ing.id, delta)}
                        className={`flex-1 rounded-lg border px-1.5 py-1.5 text-xs font-medium transition-all duration-100 hover:scale-[1.02] active:scale-95 ${
                          delta > 0
                            ? 'hover:bg-[hsl(var(--profit)/0.08)] hover:border-[hsl(var(--profit)/0.3)]'
                            : 'hover:bg-[hsl(var(--loss)/0.08)] hover:border-[hsl(var(--loss)/0.3)]'
                        }`}
                        style={{ color: delta > 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}
                      >
                        {delta > 0 ? `+${delta}` : delta}
                      </button>
                    ))}
                  </div>
                  <button
                    onClick={() => { setAdjustingId(ing.id); setAdjustType('add'); setAdjustQty(''); setAdjustReason(''); }}
                    className="rounded-lg border px-2.5 py-1.5 text-xs text-muted-foreground hover:text-foreground hover:bg-muted transition-colors"
                  >
                    More
                  </button>
                </div>
              ) : (
                <div className="space-y-2.5 animate-fade-in">
                  <div className="flex gap-1">
                    {(['add', 'deduct', 'manual'] as const).map(t => (
                      <button
                        key={t}
                        onClick={() => setAdjustType(t)}
                        className={`flex-1 rounded-lg border px-2 py-1.5 text-[11px] font-medium transition-all ${
                          adjustType === t ? 'bg-primary text-primary-foreground border-primary' : 'hover:bg-muted'
                        }`}
                      >
                        {t === 'add' && <Plus className="h-3 w-3 inline mr-0.5" />}
                        {t === 'deduct' && <Minus className="h-3 w-3 inline mr-0.5" />}
                        {t === 'manual' && <RotateCcw className="h-3 w-3 inline mr-0.5" />}
                        {t.charAt(0).toUpperCase() + t.slice(1)}
                      </button>
                    ))}
                  </div>
                  <input
                    type="number"
                    step="any"
                    value={adjustQty}
                    onChange={e => setAdjustQty(e.target.value)}
                    className="form-input text-sm py-1.5"
                    placeholder={adjustType === 'manual' ? 'Set to…' : 'Quantity…'}
                    autoFocus
                  />
                  <input
                    value={adjustReason}
                    onChange={e => setAdjustReason(e.target.value)}
                    className="form-input text-sm py-1.5"
                    placeholder="Reason (optional)"
                  />
                  <div className="flex gap-1.5">
                    <button onClick={() => setAdjustingId(null)} className="btn-secondary flex-1 text-xs py-1.5">Cancel</button>
                    <button onClick={() => handleAdjust(ing.id)} className="btn-primary flex-1 text-xs py-1.5">Apply</button>
                  </div>
                </div>
              )}
            </div>
          );
        })}
      </div>

      {filteredIngredients.length === 0 && (
        <div className="text-center py-12 text-muted-foreground text-sm">
          No ingredients match your search.
        </div>
      )}

      {/* Activity Log */}
      {stockAdjustments.length > 0 && (
        <div className="stat-card">
          <div className="flex items-center justify-between mb-4">
            <h3 className="text-sm font-semibold">Recent Activity</h3>
            <span className="text-[10px] text-muted-foreground">{stockAdjustments.length} total</span>
          </div>
          <div className="space-y-1">
            {stockAdjustments.slice(-8).reverse().map(adj => {
              const ing = ingredients.find(i => i.id === adj.ingredientId);
              const isAdd = adj.type === 'add';
              const isDeduct = adj.type === 'deduct';
              return (
                <div key={adj.id} className="flex items-center justify-between py-2 border-b border-border/50 last:border-0">
                  <div className="flex items-center gap-3 min-w-0 flex-1">
                    <div
                      className="w-1.5 h-1.5 rounded-full flex-shrink-0"
                      style={{ background: isAdd ? 'hsl(var(--profit))' : isDeduct ? 'hsl(var(--loss))' : 'hsl(var(--muted-foreground))' }}
                    />
                    <div className="min-w-0">
                      <span className="text-sm font-medium">{ing?.name ?? 'Unknown'}</span>
                      <p className="text-[10px] text-muted-foreground truncate">{adj.reason}</p>
                    </div>
                  </div>
                  <div className="text-right flex-shrink-0 ml-3">
                    <span
                      className="text-sm font-medium financial-number"
                      style={{ color: isAdd ? 'hsl(var(--profit))' : isDeduct ? 'hsl(var(--loss))' : undefined }}
                    >
                      {isAdd ? '+' : isDeduct ? '-' : '='}{adj.quantity.toFixed(2)}
                    </span>
                    <p className="text-[10px] text-muted-foreground">
                      {new Date(adj.date).toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' })}
                    </p>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
}

function SummaryCard({ label, value, icon, alert }: {
  label: string;
  value: string;
  icon: React.ReactNode;
  alert?: 'critical' | 'warning';
}) {
  const alertColor = alert === 'critical' ? 'hsl(var(--loss))' : alert === 'warning' ? 'hsl(var(--warning))' : undefined;
  return (
    <div
      className={`stat-card ${alert === 'critical' ? 'ring-1 ring-[hsl(var(--loss)/0.15)]' : alert === 'warning' ? 'ring-1 ring-[hsl(var(--warning)/0.15)]' : ''}`}
    >
      <div className="flex items-center gap-1.5 mb-2">
        <span className="text-muted-foreground" style={alertColor ? { color: alertColor } : undefined}>{icon}</span>
        <span className="text-[11px] text-muted-foreground">{label}</span>
      </div>
      <p className="financial-number text-xl font-bold" style={alertColor ? { color: alertColor } : undefined}>
        {value}
      </p>
    </div>
  );
}
