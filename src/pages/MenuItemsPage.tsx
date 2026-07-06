import { useState } from 'react';
import { useAppState } from '@/context/AppContext';
import { getMenuItemCost, formatCurrency, formatPercentage, exportToCSV, getCompatibleUnits } from '@/lib/costEngine';
import { Plus, Trash2, Download, X, Check, ChevronDown } from 'lucide-react';
import { MenuItem, RecipeComponent, Unit } from '@/types/restaurant';

export default function MenuItemsPage() {
  const { ingredients, recipes, menuItems, addMenuItem, updateMenuItem, deleteMenuItem } = useAppState();
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [expandedId, setExpandedId] = useState<string | null>(null);

  const [name, setName] = useState('');
  const [sellingPrice, setSellingPrice] = useState('');
  const [category, setCategory] = useState('');
  const [components, setComponents] = useState<RecipeComponent[]>([]);
  const [search, setSearch] = useState('');

  const resetForm = () => {
    setName(''); setSellingPrice(''); setCategory(''); setComponents([]); setSearch('');
    setShowForm(false); setEditingId(null);
  };

  const startEdit = (item: MenuItem) => {
    setEditingId(item.id); setName(item.name); setSellingPrice(String(item.sellingPrice));
    setCategory(item.category); setComponents([...item.components]); setShowForm(true);
  };

  const addComponent = (type: 'ingredient' | 'recipe', id: string) => {
    if (components.find(c => c.id === id && c.type === type)) return;
    const baseUnit = type === 'ingredient'
      ? ingredients.find(i => i.id === id)?.unit
      : recipes.find(r => r.id === id)?.yieldUnit;
    setComponents([...components, { type, id, quantity: 0, usageUnit: baseUnit }]);
    setSearch('');
  };

  const updateComponent = (idx: number, qty: number) => {
    const updated = [...components];
    updated[idx] = { ...updated[idx], quantity: qty };
    setComponents(updated);
  };

  const updateComponentUnit = (idx: number, unit: string) => {
    const updated = [...components];
    updated[idx] = { ...updated[idx], usageUnit: unit as Unit };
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

  const liveCost = showForm ? (() => {
    const temp: MenuItem = { id: 'temp', name, components, sellingPrice: parseFloat(sellingPrice) || 0, category };
    return getMenuItemCost(temp, ingredients, recipes);
  })() : null;

  const liveProfit = liveCost ? (parseFloat(sellingPrice) || 0) - liveCost.totalCost : 0;
  const liveMargin = liveCost && (parseFloat(sellingPrice) || 0) > 0 ? (liveProfit / (parseFloat(sellingPrice) || 1)) * 100 : 0;

  const handleExport = () => {
    const rows: Record<string, string>[] = [];
    for (const m of menuItems) {
      if (m.components.length === 0) {
        rows.push({
          'Menu Item Name': m.name,
          'Selling Price': m.sellingPrice.toFixed(2),
          'Component Type': '',
          'Component Name': '',
          'Component Quantity': '',
          'Component Unit': '',
        });
      } else {
        for (const comp of m.components) {
          rows.push({
            'Menu Item Name': m.name,
            'Selling Price': m.sellingPrice.toFixed(2),
            'Component Type': comp.type === 'ingredient' ? 'Ingredient' : 'Recipe',
            'Component Name': getComponentName(comp),
            'Component Quantity': String(comp.quantity),
            'Component Unit': comp.usageUnit || getComponentUnit(comp),
          });
        }
      }
    }
    exportToCSV(rows, 'menu-items');
  };

  const filteredIngredients = ingredients.filter(i => i.name.toLowerCase().includes(search.toLowerCase()));
  const filteredRecipes = recipes.filter(r => r.name.toLowerCase().includes(search.toLowerCase()));

  return (
    <div className="animate-fade-in space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-semibold tracking-tight">Menu Items</h1>
          <p className="text-sm text-muted-foreground mt-1">{menuItems.length} items</p>
        </div>
        <div className="flex gap-2">
          <button onClick={handleExport} className="btn-secondary"><Download className="h-4 w-4" /> Export</button>
          <button onClick={() => { resetForm(); setShowForm(true); }} className="btn-primary"><Plus className="h-4 w-4" /> New Item</button>
        </div>
      </div>

      {showForm && (
        <div className="grid grid-cols-1 lg:grid-cols-5 gap-5 animate-slide-up">
          <div className="lg:col-span-3 stat-card">
            <div className="flex justify-between items-center mb-5">
              <h3 className="text-sm font-semibold">{editingId ? 'Edit Menu Item' : 'New Menu Item'}</h3>
              <button onClick={resetForm} className="text-muted-foreground hover:text-foreground transition-colors"><X className="h-4 w-4" /></button>
            </div>
            <div className="grid grid-cols-3 gap-4 mb-5">
              <div>
                <label className="form-label">Name</label>
                <input value={name} onChange={e => setName(e.target.value)} className="form-input" />
              </div>
              <div>
                <label className="form-label">Selling Price</label>
                <input type="number" step="any" value={sellingPrice} onChange={e => setSellingPrice(e.target.value)} className="form-input" />
              </div>
              <div>
                <label className="form-label">Category</label>
                <input value={category} onChange={e => setCategory(e.target.value)} className="form-input" placeholder="e.g. Burgers" />
              </div>
            </div>

            <div className="mb-4">
              <label className="form-label">Add Component</label>
              <input value={search} onChange={e => setSearch(e.target.value)} className="form-input" placeholder="Search ingredients or recipes…" />
              {search && (
                <div className="mt-2 flex flex-wrap gap-1.5">
                  {filteredIngredients.map(i => (
                    <button key={i.id} onClick={() => addComponent('ingredient', i.id)} className="chip">{i.name}</button>
                  ))}
                  {filteredRecipes.map(r => (
                    <button key={r.id} onClick={() => addComponent('recipe', r.id)} className="chip" style={{ borderColor: 'hsl(var(--sidebar-primary) / 0.3)', color: 'hsl(var(--sidebar-primary))' }}>📋 {r.name}</button>
                  ))}
                </div>
              )}
            </div>

            {components.length > 0 && (
              <div className="space-y-2">
                {components.map((comp, idx) => {
                  const baseUnit = getComponentUnit(comp);
                  const compatibleUnits = getCompatibleUnits(baseUnit);
                  return (
                    <div key={idx} className="flex items-center gap-3 rounded-xl border px-4 py-2.5 transition-colors duration-100 hover:bg-muted/30">
                      <span className="text-sm flex-1 font-medium">{getComponentName(comp)}</span>
                      <input type="number" step="any" value={comp.quantity || ''} onChange={e => updateComponent(idx, parseFloat(e.target.value) || 0)}
                        className="w-24 form-input text-right py-1.5" placeholder="Qty" />
                      {compatibleUnits.length > 1 ? (
                        <select value={comp.usageUnit || baseUnit} onChange={e => updateComponentUnit(idx, e.target.value)}
                          className="w-16 form-input py-1.5 text-xs">
                          {compatibleUnits.map(u => <option key={u} value={u}>{u}</option>)}
                        </select>
                      ) : (
                        <span className="text-xs text-muted-foreground w-16">{comp.usageUnit || baseUnit}</span>
                      )}
                      <button onClick={() => removeComponent(idx)} className="text-muted-foreground hover:text-destructive transition-colors"><X className="h-3.5 w-3.5" /></button>
                    </div>
                  );
                })}
              </div>
            )}

            <div className="mt-5 flex justify-end">
              <button onClick={handleSubmit} className="btn-primary"><Check className="h-4 w-4" /> {editingId ? 'Update' : 'Save'}</button>
            </div>
          </div>

          {/* Live Financial Panel — profit-first, detail on demand */}
          <div className="lg:col-span-2 cost-panel">
            <h3 className="text-sm font-semibold mb-5">Financials</h3>
            {liveCost && (
              <div className="space-y-5">
                {/* Primary: profit */}
                <div className="text-center py-4">
                  <p className="text-xs text-muted-foreground mb-1">Profit</p>
                  <p className="financial-number text-3xl font-bold" style={{ color: liveProfit >= 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}>
                    {formatCurrency(liveProfit)}
                  </p>
                  <div className="mt-2">
                    <span className={liveMargin >= 50 ? 'badge-success' : liveMargin >= 30 ? 'badge-warning' : 'badge-danger'}>
                      {formatPercentage(liveMargin)} margin
                    </span>
                  </div>
                </div>

                {/* Key numbers */}
                <div className="space-y-2 text-sm">
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Cost</span>
                    <span className="financial-number font-semibold">{formatCurrency(liveCost.totalCost)}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Selling Price</span>
                    <span className="financial-number">{formatCurrency(parseFloat(sellingPrice) || 0)}</span>
                  </div>
                </div>

                {/* Expandable breakdown */}
                {liveCost.componentCosts.length > 0 && (
                  <details className="group">
                    <summary className="text-xs text-muted-foreground cursor-pointer hover:text-foreground transition-colors select-none flex items-center gap-1">
                      <ChevronDown className="h-3 w-3 transition-transform duration-200 group-open:rotate-180" />
                      View cost breakdown
                    </summary>
                    <div className="mt-3 space-y-2">
                      {(() => {
                        const maxIdx = liveCost.componentCosts.reduce((maxI, c, i, arr) => c.cost > arr[maxI].cost ? i : maxI, 0);
                        return liveCost.componentCosts.map((c, i) => {
                          const pct = liveCost.totalCost > 0 ? (c.cost / liveCost.totalCost) * 100 : 0;
                          const isMax = i === maxIdx;
                          return (
                            <div key={i}>
                              <div className="flex justify-between items-center text-sm py-0.5">
                                <span className={isMax ? 'font-semibold text-foreground' : 'text-muted-foreground'}>
                                  {c.name}
                                  {isMax && <span className="ml-1.5 text-[10px] badge-warning">Top cost</span>}
                                </span>
                                <span className={`financial-number ${isMax ? 'font-semibold' : ''}`}>{formatCurrency(c.cost)}</span>
                              </div>
                              <div className="h-1 rounded-full bg-muted overflow-hidden">
                                <div className="h-full rounded-full transition-all duration-300" style={{
                                  width: `${pct}%`,
                                  background: isMax ? 'hsl(var(--warning))' : 'hsl(var(--primary) / 0.2)',
                                }} />
                              </div>
                            </div>
                          );
                        });
                      })()}
                      {liveCost.wastageLoss > 0 && (
                        <div className="pt-2 border-t text-xs text-muted-foreground flex justify-between">
                          <span>Wastage included</span>
                          <span className="financial-number" style={{ color: 'hsl(var(--warning))' }}>{formatCurrency(liveCost.wastageLoss)}</span>
                        </div>
                      )}
                    </div>
                  </details>
                )}
              </div>
            )}
          </div>
        </div>
      )}

      {/* Items list — cost, price, profit only; expand for detail */}
      <div className="space-y-2">
        {menuItems.map(item => {
          const cost = getMenuItemCost(item, ingredients, recipes);
          const profit = item.sellingPrice - cost.totalCost;
          const margin = item.sellingPrice > 0 ? (profit / item.sellingPrice) * 100 : 0;
          const isLowMargin = margin < 30 && margin > 0;
          const expanded = expandedId === item.id;
          return (
            <div key={item.id} className={`stat-card ${isLowMargin ? 'ring-1 ring-[hsl(var(--loss)/0.15)]' : ''}`}>
              <div className="flex items-center justify-between cursor-pointer" onClick={() => setExpandedId(expanded ? null : item.id)}>
                <div>
                  <p className="text-sm font-medium">{item.name}</p>
                  <p className="text-xs text-muted-foreground">{item.category}</p>
                </div>
                <div className="flex items-center gap-4">
                  <div className="text-right">
                    <p className="financial-number text-lg font-bold" style={{ color: profit >= 0 ? 'hsl(var(--profit))' : 'hsl(var(--loss))' }}>{formatCurrency(profit)}</p>
                    <p className="text-[11px] text-muted-foreground">profit · {formatPercentage(margin)}</p>
                  </div>
                  <ChevronDown className={`h-4 w-4 text-muted-foreground transition-transform duration-200 ${expanded ? 'rotate-180' : ''}`} />
                </div>
              </div>

              {expanded && (
                <div className="mt-4 pt-4 border-t animate-fade-in" onClick={e => e.stopPropagation()}>
                  <div className="grid grid-cols-3 gap-4 text-sm mb-4">
                    <div>
                      <p className="text-xs text-muted-foreground">Cost</p>
                      <p className="font-medium financial-number">{formatCurrency(cost.totalCost)}</p>
                    </div>
                    <div>
                      <p className="text-xs text-muted-foreground">Selling Price</p>
                      <p className="font-medium financial-number">{formatCurrency(item.sellingPrice)}</p>
                    </div>
                    <div>
                      <p className="text-xs text-muted-foreground">Margin</p>
                      <span className={margin >= 50 ? 'badge-success' : margin >= 30 ? 'badge-warning' : 'badge-danger'}>{formatPercentage(margin)}</span>
                    </div>
                  </div>

                  {/* Component breakdown */}
                  {cost.componentCosts.length > 0 && (
                    <div className="space-y-1.5 mb-4">
                      {(() => {
                        const topComp = cost.componentCosts.reduce((a, b) => a.cost > b.cost ? a : b);
                        return cost.componentCosts.map((c, i) => {
                          const pct = cost.totalCost > 0 ? (c.cost / cost.totalCost) * 100 : 0;
                          const isTop = c.name === topComp.name;
                          return (
                            <div key={i} className="flex justify-between text-sm">
                              <span className={isTop ? 'font-medium text-foreground' : 'text-muted-foreground'}>
                                {c.name}
                                {isTop && <span className="ml-1.5 text-[10px] badge-warning">Top</span>}
                              </span>
                              <span className="financial-number">{formatCurrency(c.cost)}</span>
                            </div>
                          );
                        });
                      })()}
                    </div>
                  )}

                  {isLowMargin && (
                    <p className="text-[10px] mb-3" style={{ color: 'hsl(var(--loss))' }}>⚠ Low profit margin</p>
                  )}

                  <div className="flex gap-2 justify-end">
                    <button onClick={() => startEdit(item)} className="btn-secondary text-xs px-3 py-1.5">Edit</button>
                    <button onClick={() => deleteMenuItem(item.id)} className="inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-medium transition-colors duration-150 hover:bg-destructive/5" style={{ borderColor: 'hsl(var(--destructive) / 0.2)', color: 'hsl(var(--destructive))' }}>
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
