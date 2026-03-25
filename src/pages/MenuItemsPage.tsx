import { useState } from 'react';
import { useAppState } from '@/context/AppContext';
import { getMenuItemCost, formatCurrency, formatPercentage, exportToCSV } from '@/lib/costEngine';
import { Plus, Trash2, Download, X, Check, ChevronDown } from 'lucide-react';
import { MenuItem, RecipeComponent } from '@/types/restaurant';

export default function MenuItemsPage() {
  const { ingredients, recipes, menuItems, addMenuItem, updateMenuItem, deleteMenuItem } = useAppState();
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [expandedId, setExpandedId] = useState<string | null>(null);

  const [name, setName] = useState('');
  const [sellingPrice, setSellingPrice] = useState('');
  const [category, setCategory] = useState('');
  const [components, setComponents] = useState<RecipeComponent[]>([]);

  const resetForm = () => {
    setName(''); setSellingPrice(''); setCategory(''); setComponents([]);
    setShowForm(false); setEditingId(null);
  };

  const startEdit = (item: MenuItem) => {
    setEditingId(item.id); setName(item.name); setSellingPrice(String(item.sellingPrice));
    setCategory(item.category); setComponents([...item.components]); setShowForm(true);
  };

  const addComponent = (type: 'ingredient' | 'recipe', id: string) => {
    if (components.find(c => c.id === id && c.type === type)) return;
    setComponents([...components, { type, id, quantity: 0 }]);
  };

  const updateComponent = (idx: number, qty: number) => {
    const updated = [...components];
    updated[idx] = { ...updated[idx], quantity: qty };
    setComponents(updated);
  };

  const removeComponent = (idx: number) => setComponents(components.filter((_, i) => i !== idx));

  const handleSubmit = () => {
    const data = { name, sellingPrice: parseFloat(sellingPrice) || 0, category, components };
    if (editingId) updateMenuItem(editingId, data);
    else addMenuItem(data);
    resetForm();
  };

  const getComponentName = (comp: RecipeComponent) => {
    if (comp.type === 'ingredient') return ingredients.find(i => i.id === comp.id)?.name ?? 'Unknown';
    return recipes.find(r => r.id === comp.id)?.name ?? 'Unknown';
  };

  const getComponentUnit = (comp: RecipeComponent) => {
    if (comp.type === 'ingredient') return ingredients.find(i => i.id === comp.id)?.unit ?? '';
    return recipes.find(r => r.id === comp.id)?.yieldUnit ?? '';
  };

  // Live cost for form
  const liveCost = showForm ? (() => {
    const temp: MenuItem = { id: 'temp', name, components, sellingPrice: parseFloat(sellingPrice) || 0, category };
    return getMenuItemCost(temp, ingredients, recipes);
  })() : null;

  const liveProfit = liveCost ? (parseFloat(sellingPrice) || 0) - liveCost.totalCost : 0;
  const liveMargin = liveCost && (parseFloat(sellingPrice) || 0) > 0 ? (liveProfit / (parseFloat(sellingPrice) || 1)) * 100 : 0;

  const handleExport = () => {
    const data = menuItems.map(m => {
      const c = getMenuItemCost(m, ingredients, recipes);
      const profit = m.sellingPrice - c.totalCost;
      return { Name: m.name, Category: m.category, Cost: c.totalCost.toFixed(2), SellingPrice: m.sellingPrice.toFixed(2), Profit: profit.toFixed(2), Margin: ((profit / m.sellingPrice) * 100).toFixed(1) + '%' };
    });
    exportToCSV(data, 'menu-items');
  };

  return (
    <div className="animate-fade-in space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight">Menu Items</h1>
          <p className="text-sm text-muted-foreground mt-1">{menuItems.length} items on menu</p>
        </div>
        <div className="flex gap-2">
          <button onClick={handleExport} className="inline-flex items-center gap-2 rounded-lg border px-3 py-2 text-sm hover:bg-muted transition-colors">
            <Download className="h-4 w-4" /> Export
          </button>
          <button onClick={() => { resetForm(); setShowForm(true); }} className="inline-flex items-center gap-2 rounded-lg bg-primary px-3 py-2 text-sm text-primary-foreground hover:opacity-90">
            <Plus className="h-4 w-4" /> New Item
          </button>
        </div>
      </div>

      {showForm && (
        <div className="grid grid-cols-1 lg:grid-cols-5 gap-4 animate-fade-in">
          <div className="lg:col-span-3 stat-card">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-sm font-semibold">{editingId ? 'Edit Menu Item' : 'New Menu Item'}</h3>
              <button onClick={resetForm} className="text-muted-foreground hover:text-foreground"><X className="h-4 w-4" /></button>
            </div>
            <div className="grid grid-cols-3 gap-4 mb-4">
              <div>
                <label className="text-xs font-medium text-muted-foreground">Name</label>
                <input value={name} onChange={e => setName(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="text-xs font-medium text-muted-foreground">Selling Price ($)</label>
                <input type="number" step="any" value={sellingPrice} onChange={e => setSellingPrice(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="text-xs font-medium text-muted-foreground">Category</label>
                <input value={category} onChange={e => setCategory(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" placeholder="e.g. Burgers" />
              </div>
            </div>

            <label className="text-xs font-medium text-muted-foreground mb-2 block">Add Components</label>
            <div className="flex flex-wrap gap-2 mb-3">
              {ingredients.map(i => (
                <button key={i.id} onClick={() => addComponent('ingredient', i.id)} className="rounded-full border px-2.5 py-1 text-xs hover:bg-muted transition-colors">{i.name}</button>
              ))}
              {recipes.map(r => (
                <button key={r.id} onClick={() => addComponent('recipe', r.id)} className="rounded-full border border-sidebar-primary/30 px-2.5 py-1 text-xs hover:bg-muted transition-colors text-sidebar-primary">📋 {r.name}</button>
              ))}
            </div>

            {components.length > 0 && (
              <div className="space-y-2">
                {components.map((comp, idx) => (
                  <div key={idx} className="flex items-center gap-3 rounded-lg border px-3 py-2">
                    <span className="text-sm flex-1">{getComponentName(comp)}</span>
                    <input type="number" step="any" value={comp.quantity || ''} onChange={e => updateComponent(idx, parseFloat(e.target.value) || 0)}
                      className="w-24 rounded-lg border bg-background px-2 py-1 text-sm text-right" placeholder="Qty" />
                    <span className="text-xs text-muted-foreground w-12">{getComponentUnit(comp)}</span>
                    <button onClick={() => removeComponent(idx)} className="text-muted-foreground hover:text-destructive"><X className="h-3.5 w-3.5" /></button>
                  </div>
                ))}
              </div>
            )}

            <div className="mt-4 flex justify-end">
              <button onClick={handleSubmit} className="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2 text-sm text-primary-foreground hover:opacity-90">
                <Check className="h-4 w-4" /> {editingId ? 'Update' : 'Save'}
              </button>
            </div>
          </div>

          {/* Live cost panel */}
          <div className="lg:col-span-2 cost-panel">
            <h3 className="text-sm font-semibold mb-4">Live Cost Breakdown</h3>
            {liveCost && (
              <div className="space-y-3">
                {liveCost.componentCosts.map((c, i) => (
                  <div key={i} className="flex justify-between text-sm">
                    <span className="text-muted-foreground">{c.name}</span>
                    <span className="financial-number">{formatCurrency(c.cost)}</span>
                  </div>
                ))}
                <div className="border-t pt-3 space-y-2">
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Total Cost</span>
                    <span className="financial-number font-semibold">{formatCurrency(liveCost.totalCost)}</span>
                  </div>
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Wastage Loss</span>
                    <span className="financial-number text-wastage">{formatCurrency(liveCost.wastageLoss)}</span>
                  </div>
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Selling Price</span>
                    <span className="financial-number">{formatCurrency(parseFloat(sellingPrice) || 0)}</span>
                  </div>
                  <div className="border-t pt-2">
                    <div className="flex justify-between text-sm font-semibold">
                      <span>Profit</span>
                      <span className="financial-number" style={{ color: liveProfit >= 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}>{formatCurrency(liveProfit)}</span>
                    </div>
                    <div className="flex justify-between text-sm mt-1">
                      <span className="text-muted-foreground">Margin</span>
                      <span className={liveMargin >= 50 ? 'badge-success' : liveMargin >= 30 ? 'badge-warning' : 'badge-danger'}>{formatPercentage(liveMargin)}</span>
                    </div>
                  </div>
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Items list */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {menuItems.map(item => {
          const cost = getMenuItemCost(item, ingredients, recipes);
          const profit = item.sellingPrice - cost.totalCost;
          const margin = (profit / item.sellingPrice) * 100;
          return (
            <div key={item.id} className="stat-card">
              <div className="flex justify-between items-start mb-3">
                <div>
                  <h3 className="font-medium text-sm">{item.name}</h3>
                  <span className="badge-success mt-1">{item.category}</span>
                </div>
                <div className="text-right">
                  <div className="financial-number text-lg font-bold">{formatCurrency(item.sellingPrice)}</div>
                </div>
              </div>
              <div className="space-y-1 text-sm">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Cost</span>
                  <span className="financial-number">{formatCurrency(cost.totalCost)}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Profit</span>
                  <span className="financial-number" style={{ color: profit >= 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}>{formatCurrency(profit)}</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-muted-foreground">Margin</span>
                  <span className={margin >= 50 ? 'badge-success' : margin >= 30 ? 'badge-warning' : 'badge-danger'}>{formatPercentage(margin)}</span>
                </div>
              </div>
              <div className="flex gap-2 mt-4 pt-3 border-t">
                <button onClick={() => startEdit(item)} className="flex-1 text-xs border rounded px-2 py-1.5 hover:bg-muted text-center">Edit</button>
                <button onClick={() => deleteMenuItem(item.id)} className="text-xs border border-destructive/30 text-destructive rounded px-2 py-1.5 hover:bg-destructive/10">Delete</button>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}
