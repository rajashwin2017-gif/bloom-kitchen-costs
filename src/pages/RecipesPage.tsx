import { useState } from 'react';
import { useAppState } from '@/context/AppContext';
import { getRecipeCost, formatCurrency, formatPercentage, exportToCSV } from '@/lib/costEngine';
import { Plus, Trash2, Download, X, Check, ChevronDown } from 'lucide-react';
import { Recipe, RecipeComponent, Unit } from '@/types/restaurant';

const UNITS: Unit[] = ['kg', 'g', 'litre', 'ml', 'piece'];

export default function RecipesPage() {
  const { ingredients, recipes, addRecipe, updateRecipe, deleteRecipe } = useAppState();
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [expandedId, setExpandedId] = useState<string | null>(null);

  const [name, setName] = useState('');
  const [yieldQty, setYieldQty] = useState('');
  const [yieldUnit, setYieldUnit] = useState<Unit>('kg');
  const [components, setComponents] = useState<RecipeComponent[]>([]);
  const [search, setSearch] = useState('');

  const resetForm = () => {
    setName(''); setYieldQty(''); setYieldUnit('kg'); setComponents([]); setSearch('');
    setShowForm(false); setEditingId(null);
  };

  const startEdit = (r: Recipe) => {
    setEditingId(r.id); setName(r.name); setYieldQty(String(r.yieldQuantity));
    setYieldUnit(r.yieldUnit); setComponents([...r.components]); setShowForm(true);
  };

  const addComponent = (type: 'ingredient' | 'recipe', id: string) => {
    if (components.find(c => c.id === id && c.type === type)) return;
    setComponents([...components, { type, id, quantity: 0 }]);
    setSearch('');
  };

  const updateComponent = (idx: number, qty: number) => {
    const updated = [...components];
    updated[idx] = { ...updated[idx], quantity: qty };
    setComponents(updated);
  };

  const removeComponent = (idx: number) => setComponents(components.filter((_, i) => i !== idx));

  const handleSubmit = () => {
    const data = { name, components, yieldQuantity: parseFloat(yieldQty) || 0, yieldUnit };
    if (editingId) updateRecipe(editingId, data);
    else addRecipe(data);
    resetForm();
  };

  const liveCost = showForm ? (() => {
    const tempRecipe: Recipe = { id: 'temp', name, components, yieldQuantity: parseFloat(yieldQty) || 1, yieldUnit };
    return getRecipeCost(tempRecipe, ingredients, recipes);
  })() : null;

  const handleExport = () => {
    const data = recipes.map(r => {
      const c = getRecipeCost(r, ingredients, recipes);
      return { Name: r.name, Yield: r.yieldQuantity, Unit: r.yieldUnit, TotalCost: c.totalCost.toFixed(2), CostPerUnit: (c.totalCost / r.yieldQuantity).toFixed(3) };
    });
    exportToCSV(data, 'recipes');
  };

  const getComponentName = (comp: RecipeComponent) => {
    if (comp.type === 'ingredient') return ingredients.find(i => i.id === comp.id)?.name ?? 'Unknown';
    return recipes.find(r => r.id === comp.id)?.name ?? 'Unknown';
  };

  const getComponentUnit = (comp: RecipeComponent) => {
    if (comp.type === 'ingredient') return ingredients.find(i => i.id === comp.id)?.unit ?? '';
    return recipes.find(r => r.id === comp.id)?.yieldUnit ?? '';
  };

  const filteredIngredients = ingredients.filter(i => i.name.toLowerCase().includes(search.toLowerCase()));
  const filteredRecipes = recipes.filter(r => r.id !== editingId && r.name.toLowerCase().includes(search.toLowerCase()));

  // Find most expensive component in live cost
  const maxCostIdx = liveCost?.componentCosts.length
    ? liveCost.componentCosts.reduce((maxI, c, i, arr) => c.cost > arr[maxI].cost ? i : maxI, 0)
    : -1;

  return (
    <div className="animate-fade-in space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-semibold tracking-tight">Recipes</h1>
          <p className="text-sm text-muted-foreground mt-1">{recipes.length} recipes</p>
        </div>
        <div className="flex gap-2">
          <button onClick={handleExport} className="btn-secondary"><Download className="h-4 w-4" /> Export</button>
          <button onClick={() => { resetForm(); setShowForm(true); }} className="btn-primary"><Plus className="h-4 w-4" /> New Recipe</button>
        </div>
      </div>

      {showForm && (
        <div className="grid grid-cols-1 lg:grid-cols-5 gap-5 animate-slide-up">
          <div className="lg:col-span-3 stat-card">
            <div className="flex justify-between items-center mb-5">
              <h3 className="text-sm font-semibold">{editingId ? 'Edit Recipe' : 'New Recipe'}</h3>
              <button onClick={resetForm} className="text-muted-foreground hover:text-foreground transition-colors"><X className="h-4 w-4" /></button>
            </div>

            <div className="grid grid-cols-3 gap-4 mb-5">
              <div>
                <label className="form-label">Name</label>
                <input value={name} onChange={e => setName(e.target.value)} className="form-input" />
              </div>
              <div>
                <label className="form-label">Yield Qty</label>
                <input type="number" step="any" value={yieldQty} onChange={e => setYieldQty(e.target.value)} className="form-input" />
              </div>
              <div>
                <label className="form-label">Yield Unit</label>
                <select value={yieldUnit} onChange={e => setYieldUnit(e.target.value as Unit)} className="form-input">
                  {UNITS.map(u => <option key={u}>{u}</option>)}
                </select>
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
                {components.map((comp, idx) => (
                  <div key={idx} className="flex items-center gap-3 rounded-xl border px-4 py-2.5 transition-colors duration-100 hover:bg-muted/30">
                    <span className="text-sm flex-1 font-medium">{getComponentName(comp)}</span>
                    <input type="number" step="any" value={comp.quantity || ''} onChange={e => updateComponent(idx, parseFloat(e.target.value) || 0)}
                      className="w-24 form-input text-right py-1.5" placeholder="Qty" />
                    <span className="text-xs text-muted-foreground w-10">{getComponentUnit(comp)}</span>
                    <button onClick={() => removeComponent(idx)} className="text-muted-foreground hover:text-destructive transition-colors"><X className="h-3.5 w-3.5" /></button>
                  </div>
                ))}
              </div>
            )}

            <div className="mt-5 flex justify-end">
              <button onClick={handleSubmit} className="btn-primary"><Check className="h-4 w-4" /> {editingId ? 'Update' : 'Save'}</button>
            </div>
          </div>

          {/* Live Cost Panel with contribution % */}
          <div className="lg:col-span-2 cost-panel">
            <h3 className="text-sm font-semibold mb-5">Cost Summary</h3>
            {liveCost && (
              <div className="space-y-2">
                {liveCost.componentCosts.map((c, i) => {
                  const pct = liveCost.totalCost > 0 ? (c.cost / liveCost.totalCost) * 100 : 0;
                  const isMax = i === maxCostIdx;
                  return (
                    <div key={i} className="group">
                      <div className="flex justify-between items-center text-sm py-1">
                        <span className={`${isMax ? 'font-semibold text-foreground' : 'text-muted-foreground'}`}>
                          {c.name}
                          {isMax && <span className="ml-1.5 text-[10px] badge-warning">Top cost</span>}
                        </span>
                        <div className="flex items-center gap-2">
                          <span className="text-[11px] text-muted-foreground">{formatPercentage(pct)}</span>
                          <span className={`financial-number ${isMax ? 'font-semibold' : ''}`}>{formatCurrency(c.cost)}</span>
                        </div>
                      </div>
                      {/* Cost bar */}
                      <div className="h-1 rounded-full bg-muted overflow-hidden">
                        <div
                          className="h-full rounded-full transition-all duration-300"
                          style={{
                            width: `${pct}%`,
                            background: isMax ? 'hsl(var(--warning))' : 'hsl(var(--primary) / 0.2)',
                          }}
                        />
                      </div>
                    </div>
                  );
                })}
                <div className="border-t pt-4 mt-4 space-y-2">
                  <div className="flex justify-between">
                    <span className="text-xs text-muted-foreground">Total Cost</span>
                    <span className="financial-number text-xl font-bold">{formatCurrency(liveCost.totalCost)}</span>
                  </div>
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Wastage included</span>
                    <span className="financial-number" style={{ color: 'hsl(var(--warning))' }}>{formatCurrency(liveCost.wastageLoss)}</span>
                  </div>
                  {liveCost.wastageLoss > liveCost.totalCost * 0.1 && (
                    <p className="text-[11px] mt-1" style={{ color: 'hsl(var(--warning))' }}>
                      ⚠ Wastage is {formatPercentage((liveCost.wastageLoss / liveCost.totalCost) * 100)} of total cost
                    </p>
                  )}
                  {parseFloat(yieldQty) > 0 && (
                    <div className="flex justify-between text-sm">
                      <span className="text-muted-foreground">Per {yieldUnit}</span>
                      <span className="financial-number font-medium">{formatCurrency(liveCost.totalCost / parseFloat(yieldQty))}</span>
                    </div>
                  )}
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Recipe list with cost contribution */}
      <div className="space-y-3">
        {recipes.map(recipe => {
          const cost = getRecipeCost(recipe, ingredients, recipes);
          const expanded = expandedId === recipe.id;
          const topComponent = cost.componentCosts.length
            ? cost.componentCosts.reduce((a, b) => a.cost > b.cost ? a : b)
            : null;
          return (
            <div key={recipe.id} className="stat-card">
              <div className="flex items-center justify-between cursor-pointer" onClick={() => setExpandedId(expanded ? null : recipe.id)}>
                <div>
                  <h3 className="font-medium text-sm">{recipe.name}</h3>
                  <p className="text-xs text-muted-foreground">
                    {recipe.yieldQuantity} {recipe.yieldUnit} · {recipe.components.length} components
                    {topComponent && <span className="ml-1 opacity-70">· top cost: {topComponent.name}</span>}
                  </p>
                </div>
                <div className="flex items-center gap-4">
                  <span className="financial-number font-semibold">{formatCurrency(cost.totalCost)}</span>
                  <ChevronDown className={`h-4 w-4 text-muted-foreground transition-transform duration-200 ${expanded ? 'rotate-180' : ''}`} />
                </div>
              </div>
              {expanded && (
                <div className="mt-4 pt-4 border-t animate-fade-in">
                  <div className="space-y-2 mb-4">
                    {cost.componentCosts.map((c, i) => {
                      const pct = cost.totalCost > 0 ? (c.cost / cost.totalCost) * 100 : 0;
                      const isTop = topComponent && c.name === topComponent.name;
                      return (
                        <div key={i}>
                          <div className="flex justify-between text-sm">
                            <span className={isTop ? 'font-medium text-foreground' : 'text-muted-foreground'}>
                              {c.name} — {c.quantity} {c.unit}
                              {isTop && <span className="ml-1.5 text-[10px] badge-warning">Top</span>}
                            </span>
                            <div className="flex items-center gap-2">
                              <span className="text-[11px] text-muted-foreground">{formatPercentage(pct)}</span>
                              <span className="financial-number">{formatCurrency(c.cost)}</span>
                            </div>
                          </div>
                          <div className="h-0.5 rounded-full bg-muted overflow-hidden mt-1">
                            <div className="h-full rounded-full" style={{
                              width: `${pct}%`,
                              background: isTop ? 'hsl(var(--warning))' : 'hsl(var(--primary) / 0.15)',
                            }} />
                          </div>
                        </div>
                      );
                    })}
                  </div>
                  <div className="flex justify-between text-xs text-muted-foreground">
                    <span>Wastage: <span style={{ color: 'hsl(var(--warning))' }}>{formatCurrency(cost.wastageLoss)}</span></span>
                    <span>Per unit: <span className="font-medium text-foreground">{formatCurrency(cost.totalCost / recipe.yieldQuantity)}/{recipe.yieldUnit}</span></span>
                  </div>
                  <div className="flex gap-2 mt-4 justify-end">
                    <button onClick={() => startEdit(recipe)} className="btn-secondary text-xs px-3 py-1.5">Edit</button>
                    <button onClick={() => deleteRecipe(recipe.id)} className="inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-medium transition-colors duration-150 hover:bg-destructive/5" style={{ borderColor: 'hsl(var(--destructive) / 0.2)', color: 'hsl(var(--destructive))' }}>Delete</button>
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
