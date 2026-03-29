import { useState } from 'react';
import { useAppState } from '@/context/AppContext';
import { getIngredientCost, formatCurrency, formatPercentage, exportToCSV } from '@/lib/costEngine';
import { Plus, Trash2, Download, X, Check, Edit2 } from 'lucide-react';
import { Ingredient, Unit } from '@/types/restaurant';

const UNITS: Unit[] = ['kg', 'g', 'litre', 'ml', 'piece'];

export default function IngredientsPage() {
  const { ingredients, addIngredient, updateIngredient, deleteIngredient } = useAppState();
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [expandedId, setExpandedId] = useState<string | null>(null);
  const [form, setForm] = useState({ name: '', unit: 'kg' as Unit, purchaseQuantity: '', purchasePrice: '', usableQuantity: '', stock: '', lowStockThreshold: '' });

  const resetForm = () => {
    setForm({ name: '', unit: 'kg', purchaseQuantity: '', purchasePrice: '', usableQuantity: '', stock: '', lowStockThreshold: '' });
    setShowForm(false);
    setEditingId(null);
  };

  const handleSubmit = () => {
    const data = {
      name: form.name, unit: form.unit,
      purchaseQuantity: parseFloat(form.purchaseQuantity) || 0,
      purchasePrice: parseFloat(form.purchasePrice) || 0,
      usableQuantity: parseFloat(form.usableQuantity) || 0,
      stock: parseFloat(form.stock) || 0,
      lowStockThreshold: parseFloat(form.lowStockThreshold) || 0,
    };
    if (editingId) updateIngredient(editingId, data);
    else addIngredient(data);
    resetForm();
  };

  const startEdit = (ing: Ingredient) => {
    setEditingId(ing.id);
    setForm({
      name: ing.name, unit: ing.unit,
      purchaseQuantity: String(ing.purchaseQuantity), purchasePrice: String(ing.purchasePrice),
      usableQuantity: String(ing.usableQuantity), stock: String(ing.stock), lowStockThreshold: String(ing.lowStockThreshold),
    });
    setShowForm(true);
  };

  const handleExport = () => {
    const data = ingredients.map(i => {
      const c = getIngredientCost(i);
      return { Name: i.name, Unit: i.unit, PurchaseQty: i.purchaseQuantity, PurchasePrice: i.purchasePrice, UsableQty: i.usableQuantity, WastagePercent: c.wastagePercentage.toFixed(1), CostPerUsableUnit: c.costPerUsableUnit.toFixed(3), Stock: i.stock };
    });
    exportToCSV(data, 'ingredients');
  };

  // Sort: high wastage and low stock first
  const sortedIngredients = [...ingredients].sort((a, b) => {
    const aLow = a.stock <= a.lowStockThreshold ? 1 : 0;
    const bLow = b.stock <= b.lowStockThreshold ? 1 : 0;
    if (aLow !== bLow) return bLow - aLow;
    const aWaste = ((a.purchaseQuantity - a.usableQuantity) / a.purchaseQuantity) * 100;
    const bWaste = ((b.purchaseQuantity - b.usableQuantity) / b.purchaseQuantity) * 100;
    return bWaste - aWaste;
  });

  return (
    <div className="animate-fade-in space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-semibold tracking-tight">Ingredients</h1>
          <p className="text-sm text-muted-foreground mt-1">{ingredients.length} tracked</p>
        </div>
        <div className="flex gap-2">
          <button onClick={handleExport} className="btn-secondary">
            <Download className="h-4 w-4" /> Export
          </button>
          <button onClick={() => { resetForm(); setShowForm(true); }} className="btn-primary">
            <Plus className="h-4 w-4" /> Add
          </button>
        </div>
      </div>

      {showForm && (
        <div className="stat-card animate-slide-up">
          <div className="flex justify-between items-center mb-5">
            <h3 className="text-sm font-semibold">{editingId ? 'Edit Ingredient' : 'New Ingredient'}</h3>
            <button onClick={resetForm} className="text-muted-foreground hover:text-foreground transition-colors"><X className="h-4 w-4" /></button>
          </div>
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
            <div className="col-span-2">
              <label className="form-label">Name</label>
              <input value={form.name} onChange={e => setForm({ ...form, name: e.target.value })} className="form-input" placeholder="e.g. Onion" />
            </div>
            <div>
              <label className="form-label">Unit</label>
              <select value={form.unit} onChange={e => setForm({ ...form, unit: e.target.value as Unit })} className="form-input">
                {UNITS.map(u => <option key={u} value={u}>{u}</option>)}
              </select>
            </div>
            <div>
              <label className="form-label">Purchase Qty</label>
              <input type="number" step="any" value={form.purchaseQuantity} onChange={e => setForm({ ...form, purchaseQuantity: e.target.value })} className="form-input" />
            </div>
            <div>
              <label className="form-label">Purchase Price</label>
              <input type="number" step="any" value={form.purchasePrice} onChange={e => setForm({ ...form, purchasePrice: e.target.value })} className="form-input" />
            </div>
            <div>
              <label className="form-label">Usable Qty</label>
              <input type="number" step="any" value={form.usableQuantity} onChange={e => setForm({ ...form, usableQuantity: e.target.value })} className="form-input" />
            </div>
            <div>
              <label className="form-label">Stock</label>
              <input type="number" step="any" value={form.stock} onChange={e => setForm({ ...form, stock: e.target.value })} className="form-input" />
            </div>
            <div>
              <label className="form-label">Low Stock Alert</label>
              <input type="number" step="any" value={form.lowStockThreshold} onChange={e => setForm({ ...form, lowStockThreshold: e.target.value })} className="form-input" />
            </div>
          </div>

          {/* Live wastage preview */}
          {parseFloat(form.purchaseQuantity) > 0 && parseFloat(form.usableQuantity) > 0 && (
            <div className="mt-5 pt-4 border-t flex items-center gap-6">
              {(() => {
                const pq = parseFloat(form.purchaseQuantity) || 1;
                const uq = parseFloat(form.usableQuantity) || 0;
                const pp = parseFloat(form.purchasePrice) || 0;
                const wastePct = ((pq - uq) / pq) * 100;
                const costPerUnit = pp / uq;
                return (
                  <>
                    <div>
                      <p className="text-[11px] text-muted-foreground">Wastage</p>
                      <p className={`text-sm font-semibold ${wastePct > 15 ? 'text-[hsl(var(--warning))]' : ''}`}>{formatPercentage(wastePct)}</p>
                    </div>
                    <div>
                      <p className="text-[11px] text-muted-foreground">Cost / Usable Unit</p>
                      <p className="text-sm font-semibold financial-number">{formatCurrency(costPerUnit)}</p>
                    </div>
                    {wastePct > 15 && (
                      <p className="text-[10px]" style={{ color: 'hsl(var(--warning))' }}>
                        ⚠ High wastage — consider supplier alternatives
                      </p>
                    )}
                  </>
                );
              })()}
            </div>
          )}

          <div className="mt-5 flex justify-end">
            <button onClick={handleSubmit} className="btn-primary">
              <Check className="h-4 w-4" /> {editingId ? 'Update' : 'Save'}
            </button>
          </div>
        </div>
      )}

      {/* Card List */}
      <div className="space-y-3">
        {sortedIngredients.map(ing => {
          const c = getIngredientCost(ing);
          const lowStock = ing.stock <= ing.lowStockThreshold;
          const highWaste = c.wastagePercentage > 15;
          const expanded = expandedId === ing.id;
          return (
            <div key={ing.id} className={`stat-card cursor-pointer ${lowStock ? 'ring-1 ring-[hsl(var(--loss)/0.15)]' : ''}`} onClick={() => setExpandedId(expanded ? null : ing.id)}>
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3 min-w-0">
                  <div>
                    <div className="flex items-center gap-2">
                      <p className="text-sm font-medium">{ing.name}</p>
                      {lowStock && <span className="badge-danger text-[10px]">Low stock</span>}
                      {highWaste && <span className="badge-warning text-[10px]">High waste</span>}
                    </div>
                    <p className="text-xs text-muted-foreground">
                      {ing.unit} · {lowStock ? <span className="text-[hsl(var(--loss))]">{ing.stock} left</span> : `${ing.stock} in stock`}
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-4">
                  <div className="text-right">
                    <p className="financial-number text-sm font-semibold">{formatCurrency(c.costPerUsableUnit)}</p>
                    <p className="text-[11px] text-muted-foreground">per {ing.unit}</p>
                  </div>
                  {c.wastagePercentage > 0 && (
                    <span className={highWaste ? 'badge-warning' : 'badge-success'}>
                      {formatPercentage(c.wastagePercentage)}
                    </span>
                  )}
                </div>
              </div>

              {expanded && (
                <div className="mt-4 pt-4 border-t animate-fade-in" onClick={e => e.stopPropagation()}>
                  <div className="grid grid-cols-2 sm:grid-cols-4 gap-4 text-sm">
                    <div>
                      <p className="text-xs text-muted-foreground">Purchase Qty</p>
                      <p className="font-medium financial-number">{ing.purchaseQuantity} {ing.unit}</p>
                    </div>
                    <div>
                      <p className="text-xs text-muted-foreground">Usable Qty</p>
                      <p className="font-medium financial-number">{ing.usableQuantity} {ing.unit}</p>
                    </div>
                    <div>
                      <p className="text-xs text-muted-foreground">Wastage</p>
                      <p className={`font-medium financial-number ${highWaste ? 'text-[hsl(var(--warning))]' : ''}`}>{formatPercentage(c.wastagePercentage)}</p>
                    </div>
                    <div>
                      <p className="text-xs text-muted-foreground">Cost / Usable Unit</p>
                      <p className="font-semibold financial-number text-lg">{formatCurrency(c.costPerUsableUnit)}</p>
                    </div>
                  </div>
                  {highWaste && (
                    <p className="text-[11px] mt-3" style={{ color: 'hsl(var(--warning))' }}>
                      ⚠ {formatPercentage(c.wastagePercentage)} wastage — this increases cost by {formatCurrency(c.wastageLoss)} per purchase
                    </p>
                  )}
                  <div className="flex gap-2 mt-4 justify-end">
                    <button onClick={() => startEdit(ing)} className="btn-secondary text-xs px-3 py-1.5"><Edit2 className="h-3 w-3" /> Edit</button>
                    <button onClick={() => deleteIngredient(ing.id)} className="inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-medium transition-colors duration-150 hover:bg-destructive/5" style={{ borderColor: 'hsl(var(--destructive) / 0.2)', color: 'hsl(var(--destructive))' }}>
                      <Trash2 className="h-3 w-3" /> Delete
                    </button>
                  </div>
                </div>
              )}
            </div>
          );
        })}
      </div>
    </div>
  );
}
