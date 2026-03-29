import { useState } from 'react';
import { useAppState } from '@/context/AppContext';
import { formatCurrency, getIngredientCost, formatPercentage } from '@/lib/costEngine';
import { Plus, Minus, RotateCcw, AlertTriangle } from 'lucide-react';

export default function StockPage() {
  const { ingredients, stockAdjustments, adjustStock, menuItems, sellMenuItem } = useAppState();
  const [selectedIng, setSelectedIng] = useState('');
  const [qty, setQty] = useState('');
  const [adjustType, setAdjustType] = useState<'add' | 'deduct' | 'manual'>('add');
  const [reason, setReason] = useState('');
  const [sellItemId, setSellItemId] = useState('');
  const [sellQty, setSellQty] = useState('1');

  const handleAdjust = () => {
    if (!selectedIng || !qty) return;
    adjustStock(selectedIng, parseFloat(qty), adjustType, reason || `${adjustType} stock`);
    setQty(''); setReason('');
  };

  const handleSell = () => {
    if (!sellItemId) return;
    sellMenuItem(sellItemId, parseInt(sellQty) || 1);
    setSellQty('1');
  };

  const lowStockItems = ingredients.filter(i => i.stock <= i.lowStockThreshold);

  // Sort: low stock first, then by stock ratio
  const sortedIngredients = [...ingredients].sort((a, b) => {
    const aLow = a.stock <= a.lowStockThreshold ? 1 : 0;
    const bLow = b.stock <= b.lowStockThreshold ? 1 : 0;
    if (aLow !== bLow) return bLow - aLow;
    const aRatio = a.lowStockThreshold > 0 ? a.stock / a.lowStockThreshold : 999;
    const bRatio = b.lowStockThreshold > 0 ? b.stock / b.lowStockThreshold : 999;
    return aRatio - bRatio;
  });

  return (
    <div className="animate-fade-in space-y-8">
      <div>
        <h1 className="text-3xl font-semibold tracking-tight">Stock</h1>
        <p className="text-sm text-muted-foreground mt-1">Ingredient levels & adjustments</p>
      </div>

      {lowStockItems.length > 0 && (
        <div className="rounded-2xl border p-5" style={{ borderColor: 'hsl(var(--warning) / 0.3)', background: 'hsl(var(--warning) / 0.04)' }}>
          <div className="flex items-center gap-2 mb-3">
            <AlertTriangle className="h-4 w-4" style={{ color: 'hsl(var(--warning))' }} />
            <span className="text-sm font-semibold">{lowStockItems.length} item{lowStockItems.length > 1 ? 's' : ''} need restocking</span>
          </div>
          <div className="flex flex-wrap gap-2">
            {lowStockItems.map(i => {
              const c = getIngredientCost(i);
              return (
                <span key={i.id} className="badge-danger">
                  {i.name}: {i.stock} {i.unit}
                  <span className="ml-1 opacity-70">({formatCurrency(c.costPerUsableUnit)}/{i.unit})</span>
                </span>
              );
            })}
          </div>
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
        <div className="stat-card">
          <h3 className="text-sm font-semibold mb-5">Adjust Stock</h3>
          <div className="space-y-4">
            <div>
              <label className="form-label">Ingredient</label>
              <select value={selectedIng} onChange={e => setSelectedIng(e.target.value)} className="form-input">
                <option value="">Select…</option>
                {ingredients.map(i => {
                  const low = i.stock <= i.lowStockThreshold;
                  return <option key={i.id} value={i.id}>{i.name} ({i.stock} {i.unit}){low ? ' ⚠' : ''}</option>;
                })}
              </select>
            </div>
            <div className="flex gap-2">
              {(['add', 'deduct', 'manual'] as const).map(t => (
                <button key={t} onClick={() => setAdjustType(t)}
                  className={`flex-1 rounded-xl border px-3 py-2.5 text-xs font-medium transition-all duration-150 ${adjustType === t ? 'bg-primary text-primary-foreground border-primary' : 'hover:bg-muted'}`}>
                  {t === 'add' && <Plus className="h-3 w-3 inline mr-1" />}
                  {t === 'deduct' && <Minus className="h-3 w-3 inline mr-1" />}
                  {t === 'manual' && <RotateCcw className="h-3 w-3 inline mr-1" />}
                  {t.charAt(0).toUpperCase() + t.slice(1)}
                </button>
              ))}
            </div>
            <div>
              <label className="form-label">{adjustType === 'manual' ? 'Set to' : 'Quantity'}</label>
              <input type="number" step="any" value={qty} onChange={e => setQty(e.target.value)} className="form-input" />
            </div>
            <div>
              <label className="form-label">Reason</label>
              <input value={reason} onChange={e => setReason(e.target.value)} className="form-input" placeholder="Optional" />
            </div>
            <button onClick={handleAdjust} className="btn-primary w-full">Apply</button>
          </div>
        </div>

        <div className="stat-card">
          <h3 className="text-sm font-semibold mb-5">Record Sale</h3>
          <p className="text-xs text-muted-foreground mb-4">Automatically deducts stock</p>
          <div className="space-y-4">
            <div>
              <label className="form-label">Menu Item</label>
              <select value={sellItemId} onChange={e => setSellItemId(e.target.value)} className="form-input">
                <option value="">Select…</option>
                {menuItems.map(m => <option key={m.id} value={m.id}>{m.name}</option>)}
              </select>
            </div>
            <div>
              <label className="form-label">Quantity</label>
              <input type="number" value={sellQty} onChange={e => setSellQty(e.target.value)} className="form-input" />
            </div>
            <button onClick={handleSell} className="btn-primary w-full">Record Sale</button>
          </div>
        </div>
      </div>

      {/* Stock Levels — sorted by urgency */}
      <div className="stat-card">
        <h3 className="text-sm font-semibold mb-5">Current Levels</h3>
        <div className="space-y-3">
          {sortedIngredients.map(i => {
            const low = i.stock <= i.lowStockThreshold;
            const pct = i.lowStockThreshold > 0 ? Math.min(100, (i.stock / (i.lowStockThreshold * 3)) * 100) : 100;
            const c = getIngredientCost(i);
            return (
              <div key={i.id} className="flex items-center gap-4">
                <span className={`text-sm font-medium w-28 truncate ${low ? 'text-[hsl(var(--loss))]' : ''}`}>{i.name}</span>
                <div className="flex-1 h-1.5 rounded-full bg-muted overflow-hidden">
                  <div
                    className="h-full rounded-full transition-all duration-300"
                    style={{
                      width: `${pct}%`,
                      background: low ? 'hsl(var(--loss))' : 'hsl(var(--profit))',
                    }}
                  />
                </div>
                <span className={`text-xs font-medium financial-number w-20 text-right ${low ? 'text-[hsl(var(--loss))]' : ''}`}>
                  {i.stock} {i.unit}
                </span>
                <span className="text-[10px] text-muted-foreground w-16 text-right financial-number">
                  {formatCurrency(c.costPerUsableUnit)}/{i.unit}
                </span>
                <span className={`text-xs w-8 text-center ${low ? 'badge-danger' : 'badge-success'}`}>{low ? 'Low' : 'OK'}</span>
              </div>
            );
          })}
        </div>
      </div>

      {stockAdjustments.length > 0 && (
        <div className="stat-card">
          <h3 className="text-sm font-semibold mb-4">Recent Activity</h3>
          <div className="space-y-2">
            {stockAdjustments.slice(-5).reverse().map(adj => {
              const ing = ingredients.find(i => i.id === adj.ingredientId);
              return (
                <div key={adj.id} className="flex items-center justify-between text-sm py-1.5">
                  <div className="flex items-center gap-2 min-w-0">
                    <span className="font-medium truncate">{ing?.name ?? 'Unknown'}</span>
                    <span className="text-muted-foreground text-xs truncate">— {adj.reason}</span>
                  </div>
                  <span className={`font-medium financial-number ${adj.type === 'add' ? 'text-[hsl(var(--profit))]' : adj.type === 'deduct' ? 'text-[hsl(var(--loss))]' : ''}`}>
                    {adj.type === 'add' ? '+' : adj.type === 'deduct' ? '-' : '='}{adj.quantity}
                  </span>
                </div>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
}
