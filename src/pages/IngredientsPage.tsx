import { useState } from 'react';
import { useAppState } from '@/context/AppContext';
import { getIngredientCost, formatCurrency, formatPercentage, exportToCSV } from '@/lib/costEngine';
import { Plus, Trash2, Download, Edit2, X, Check } from 'lucide-react';
import { Ingredient, Unit } from '@/types/restaurant';

const UNITS: Unit[] = ['kg', 'g', 'litre', 'ml', 'piece'];

export default function IngredientsPage() {
  const { ingredients, addIngredient, updateIngredient, deleteIngredient } = useAppState();
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState({ name: '', unit: 'kg' as Unit, purchaseQuantity: '', purchasePrice: '', usableQuantity: '', stock: '', lowStockThreshold: '' });

  const resetForm = () => {
    setForm({ name: '', unit: 'kg', purchaseQuantity: '', purchasePrice: '', usableQuantity: '', stock: '', lowStockThreshold: '' });
    setShowForm(false);
    setEditingId(null);
  };

  const handleSubmit = () => {
    const data = {
      name: form.name,
      unit: form.unit,
      purchaseQuantity: parseFloat(form.purchaseQuantity) || 0,
      purchasePrice: parseFloat(form.purchasePrice) || 0,
      usableQuantity: parseFloat(form.usableQuantity) || 0,
      stock: parseFloat(form.stock) || 0,
      lowStockThreshold: parseFloat(form.lowStockThreshold) || 0,
    };
    if (editingId) {
      updateIngredient(editingId, data);
    } else {
      addIngredient(data);
    }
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

  return (
    <div className="animate-fade-in space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight">Ingredients</h1>
          <p className="text-sm text-muted-foreground mt-1">{ingredients.length} ingredients tracked</p>
        </div>
        <div className="flex gap-2">
          <button onClick={handleExport} className="inline-flex items-center gap-2 rounded-lg border px-3 py-2 text-sm hover:bg-muted transition-colors">
            <Download className="h-4 w-4" /> Export
          </button>
          <button onClick={() => { resetForm(); setShowForm(true); }} className="inline-flex items-center gap-2 rounded-lg bg-primary px-3 py-2 text-sm text-primary-foreground hover:opacity-90 transition-opacity">
            <Plus className="h-4 w-4" /> Add Ingredient
          </button>
        </div>
      </div>

      {/* Add/Edit Form */}
      {showForm && (
        <div className="stat-card animate-fade-in">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-sm font-semibold">{editingId ? 'Edit Ingredient' : 'New Ingredient'}</h3>
            <button onClick={resetForm} className="text-muted-foreground hover:text-foreground"><X className="h-4 w-4" /></button>
          </div>
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
            <div className="col-span-2">
              <label className="text-xs font-medium text-muted-foreground">Name</label>
              <input value={form.name} onChange={e => setForm({ ...form, name: e.target.value })} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" placeholder="e.g. Onion" />
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Unit</label>
              <select value={form.unit} onChange={e => setForm({ ...form, unit: e.target.value as Unit })} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm">
                {UNITS.map(u => <option key={u} value={u}>{u}</option>)}
              </select>
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Purchase Qty</label>
              <input type="number" step="any" value={form.purchaseQuantity} onChange={e => setForm({ ...form, purchaseQuantity: e.target.value })} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Purchase Price ($)</label>
              <input type="number" step="any" value={form.purchasePrice} onChange={e => setForm({ ...form, purchasePrice: e.target.value })} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Usable Qty</label>
              <input type="number" step="any" value={form.usableQuantity} onChange={e => setForm({ ...form, usableQuantity: e.target.value })} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Stock</label>
              <input type="number" step="any" value={form.stock} onChange={e => setForm({ ...form, stock: e.target.value })} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
            </div>
            <div>
              <label className="text-xs font-medium text-muted-foreground">Low Stock Alert</label>
              <input type="number" step="any" value={form.lowStockThreshold} onChange={e => setForm({ ...form, lowStockThreshold: e.target.value })} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
            </div>
          </div>
          <div className="mt-4 flex justify-end">
            <button onClick={handleSubmit} className="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2 text-sm text-primary-foreground hover:opacity-90">
              <Check className="h-4 w-4" /> {editingId ? 'Update' : 'Save'}
            </button>
          </div>
        </div>
      )}

      {/* Table */}
      <div className="stat-card overflow-x-auto">
        <table className="data-table">
          <thead>
            <tr>
              <th>Name</th>
              <th>Unit</th>
              <th className="text-right">Purchase Qty</th>
              <th className="text-right">Price</th>
              <th className="text-right">Usable Qty</th>
              <th className="text-right">Wastage</th>
              <th className="text-right">Cost/Usable Unit</th>
              <th className="text-right">Stock</th>
              <th></th>
            </tr>
          </thead>
          <tbody>
            {ingredients.map(ing => {
              const c = getIngredientCost(ing);
              const lowStock = ing.stock <= ing.lowStockThreshold;
              return (
                <tr key={ing.id}>
                  <td className="font-medium">{ing.name}</td>
                  <td className="text-muted-foreground">{ing.unit}</td>
                  <td className="text-right financial-number">{ing.purchaseQuantity}</td>
                  <td className="text-right financial-number">{formatCurrency(ing.purchasePrice)}</td>
                  <td className="text-right financial-number">{ing.usableQuantity}</td>
                  <td className="text-right">
                    <span className={c.wastagePercentage > 15 ? 'badge-warning' : c.wastagePercentage > 0 ? 'badge-success' : ''}>
                      {formatPercentage(c.wastagePercentage)}
                    </span>
                  </td>
                  <td className="text-right financial-number font-medium">{formatCurrency(c.costPerUsableUnit)}</td>
                  <td className="text-right">
                    <span className={lowStock ? 'badge-danger' : ''}>{ing.stock} {ing.unit}</span>
                  </td>
                  <td className="text-right">
                    <div className="flex gap-1 justify-end">
                      <button onClick={() => startEdit(ing)} className="p-1.5 rounded hover:bg-muted"><Edit2 className="h-3.5 w-3.5 text-muted-foreground" /></button>
                      <button onClick={() => deleteIngredient(ing.id)} className="p-1.5 rounded hover:bg-destructive/10"><Trash2 className="h-3.5 w-3.5 text-destructive" /></button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}
