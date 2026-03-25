import { useState } from 'react';
import { useAppState } from '@/context/AppContext';
import { formatCurrency } from '@/lib/costEngine';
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

  return (
    <div className="animate-fade-in space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">Stock Management</h1>
        <p className="text-sm text-muted-foreground mt-1">Track and adjust ingredient stock levels</p>
      </div>

      {lowStockItems.length > 0 && (
        <div className="rounded-xl border-2 border-wastage/30 p-4" style={{ background: 'hsl(var(--warning) / 0.05)' }}>
          <div className="flex items-center gap-2 mb-2">
            <AlertTriangle className="h-4 w-4 text-wastage" />
            <span className="text-sm font-semibold">Low Stock Alerts</span>
          </div>
          <div className="flex flex-wrap gap-2">
            {lowStockItems.map(i => (
              <span key={i.id} className="badge-danger">{i.name}: {i.stock} {i.unit}</span>
            ))}
          </div>
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        {/* Stock Adjustment */}
        <div className="stat-card">
          <h3 className="text-sm font-semibold mb-4">Stock Adjustment</h3>
          <div className="space-y-3">
            <div>
              <label className="text-xs font-medium text-muted-foreground">Ingredient</label>
              <select value={selectedIng} onChange={e => setSelectedIng(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm">
                <option value="">Select...</option>
                {ingredients.map(i => <option key={i.id} value={i.id}>{i.name} ({i.stock} {i.unit})</option>)}
              </select>
            </div>
            <div className="flex gap-2">
              {(['add', 'deduct', 'manual'] as const).map(t => (
                <button key={t} onClick={() => setAdjustType(t)}
                  className={`flex-1 rounded-lg border px-3 py-2 text-xs font-medium transition-colors ${adjustType === t ? 'bg-primary text-primary-foreground' : 'hover:bg-muted'}`}>
                  {t === 'add' && <Plus className="h-3 w-3 inline mr-1" />}
                  {t === 'deduct' && <Minus className="h-3 w-3 inline mr-1" />}
                  {t === 'manual' && <RotateCcw className="h-3 w-3 inline mr-1" />}
                  {t.charAt(0).toUpperCase() + t.slice(1)}
                </button>
              ))}
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">{adjustType === 'manual' ? 'Set to' : 'Quantity'}</label>
              <input type="number" step="any" value={qty} onChange={e => setQty(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Reason</label>
              <input value={reason} onChange={e => setReason(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" placeholder="Optional" />
            </div>
            <button onClick={handleAdjust} className="w-full rounded-lg bg-primary px-4 py-2 text-sm text-primary-foreground hover:opacity-90">Apply</button>
          </div>
        </div>

        {/* Sell Item */}
        <div className="stat-card">
          <h3 className="text-sm font-semibold mb-4">Record Sale</h3>
          <p className="text-xs text-muted-foreground mb-3">Automatically deducts ingredient stock</p>
          <div className="space-y-3">
            <div>
              <label className="text-xs font-medium text-muted-foreground">Menu Item</label>
              <select value={sellItemId} onChange={e => setSellItemId(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm">
                <option value="">Select...</option>
                {menuItems.map(m => <option key={m.id} value={m.id}>{m.name}</option>)}
              </select>
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Quantity</label>
              <input type="number" value={sellQty} onChange={e => setSellQty(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
            </div>
            <button onClick={handleSell} className="w-full rounded-lg bg-primary px-4 py-2 text-sm text-primary-foreground hover:opacity-90">Record Sale</button>
          </div>
        </div>
      </div>

      {/* Current Stock Levels */}
      <div className="stat-card overflow-x-auto">
        <h3 className="text-sm font-semibold mb-4">Current Stock Levels</h3>
        <table className="data-table">
          <thead>
            <tr>
              <th>Ingredient</th>
              <th className="text-right">Stock</th>
              <th className="text-right">Low Threshold</th>
              <th className="text-right">Status</th>
            </tr>
          </thead>
          <tbody>
            {ingredients.map(i => {
              const low = i.stock <= i.lowStockThreshold;
              return (
                <tr key={i.id}>
                  <td className="font-medium">{i.name}</td>
                  <td className="text-right financial-number">{i.stock} {i.unit}</td>
                  <td className="text-right financial-number text-muted-foreground">{i.lowStockThreshold} {i.unit}</td>
                  <td className="text-right">
                    <span className={low ? 'badge-danger' : 'badge-success'}>{low ? 'Low' : 'OK'}</span>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      {/* Recent Adjustments */}
      {stockAdjustments.length > 0 && (
        <div className="stat-card">
          <h3 className="text-sm font-semibold mb-4">Recent Adjustments</h3>
          <div className="space-y-2">
            {stockAdjustments.slice(-10).reverse().map(adj => {
              const ing = ingredients.find(i => i.id === adj.ingredientId);
              return (
                <div key={adj.id} className="flex items-center justify-between text-sm border-b pb-2 last:border-0">
                  <div>
                    <span className="font-medium">{ing?.name ?? 'Unknown'}</span>
                    <span className="text-muted-foreground ml-2">— {adj.reason}</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span className={`font-medium financial-number ${adj.type === 'add' ? 'text-profit' : adj.type === 'deduct' ? 'text-loss' : ''}`}>
                      {adj.type === 'add' ? '+' : adj.type === 'deduct' ? '-' : '='}{adj.quantity}
                    </span>
                    <span className="text-xs text-muted-foreground">{new Date(adj.date).toLocaleTimeString()}</span>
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
