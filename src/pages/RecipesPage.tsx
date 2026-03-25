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

  const resetForm = () => {
    setName(''); setYieldQty(''); setYieldUnit('kg'); setComponents([]);
    setShowForm(false); setEditingId(null);
  };

  const startEdit = (r: Recipe) => {
    setEditingId(r.id); setName(r.name); setYieldQty(String(r.yieldQuantity));
    setYieldUnit(r.yieldUnit); setComponents([...r.components]); setShowForm(true);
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

  const removeComponent = (idx: number) => {
    setComponents(components.filter((_, i) => i !== idx));
  };

  const handleSubmit = () => {
    const data = { name, components, yieldQuantity: parseFloat(yieldQty) || 0, yieldUnit };
    if (editingId) updateRecipe(editingId, data);
    else addRecipe(data);
    resetForm();
  };

  // Live cost for form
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

  return (
    <div className="animate-fade-in space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight">Recipes</h1>
          <p className="text-sm text-muted-foreground mt-1">{recipes.length} recipes defined</p>
        </div>
        <div className="flex gap-2">
          <button onClick={handleExport} className="inline-flex items-center gap-2 rounded-lg border px-3 py-2 text-sm hover:bg-muted transition-colors">
            <Download className="h-4 w-4" /> Export
          </button>
          <button onClick={() => { resetForm(); setShowForm(true); }} className="inline-flex items-center gap-2 rounded-lg bg-primary px-3 py-2 text-sm text-primary-foreground hover:opacity-90 transition-opacity">
            <Plus className="h-4 w-4" /> New Recipe
          </button>
        </div>
      </div>

      {showForm && (
        <div className="grid grid-cols-1 lg:grid-cols-5 gap-4 animate-fade-in">
          {/* Left: Components */}
          <div className="lg:col-span-3 stat-card">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-sm font-semibold">{editingId ? 'Edit Recipe' : 'New Recipe'}</h3>
              <button onClick={resetForm} className="text-muted-foreground hover:text-foreground"><X className="h-4 w-4" /></button>
            </div>

            <div className="grid grid-cols-3 gap-4 mb-4">
              <div className="col-span-1">
                <label className="text-xs font-medium text-muted-foreground">Name</label>
                <input value={name} onChange={e => setName(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="text-xs font-medium text-muted-foreground">Yield Qty</label>
                <input type="number" step="any" value={yieldQty} onChange={e => setYieldQty(e.target.value)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm" />
              </div>
              <div>
                <label className="text-xs font-medium text-muted-foreground">Yield Unit</label>
                <select value={yieldUnit} onChange={e => setYieldUnit(e.target.value as Unit)} className="mt-1 w-full rounded-lg border bg-background px-3 py-2 text-sm">
                  {UNITS.map(u => <option key={u}>{u}</option>)}
                </select>
              </div>
            </div>

            {/* Add components */}
            <div className="mb-3">
              <label className="text-xs font-medium text-muted-foreground mb-2 block">Add Components</label>
              <div className="flex flex-wrap gap-2">
                {ingredients.map(i => (
                  <button key={i.id} onClick={() => addComponent('ingredient', i.id)} className="rounded-full border px-2.5 py-1 text-xs hover:bg-muted transition-colors">
                    {i.name}
                  </button>
                ))}
                {recipes.filter(r => r.id !== editingId).map(r => (
                  <button key={r.id} onClick={() => addComponent('recipe', r.id)} className="rounded-full border border-sidebar-primary/30 px-2.5 py-1 text-xs hover:bg-muted transition-colors text-sidebar-primary">
                    📋 {r.name}
                  </button>
                ))}
              </div>
            </div>

            {/* Component list */}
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

          {/* Right: Live Cost */}
          <div className="lg:col-span-2 cost-panel">
            <h3 className="text-sm font-semibold mb-4">Live Cost Calculation</h3>
            {liveCost && (
              <div className="space-y-3">
                {liveCost.componentCosts.map((c, i) => (
                  <div key={i} className="flex justify-between text-sm">
                    <span className="text-muted-foreground">{c.name} ({c.quantity} {c.unit})</span>
                    <span className="financial-number">{formatCurrency(c.cost)}</span>
                  </div>
                ))}
                <div className="border-t pt-3">
                  <div className="flex justify-between text-sm font-semibold">
                    <span>Total Cost</span>
                    <span className="financial-number">{formatCurrency(liveCost.totalCost)}</span>
                  </div>
                  <div className="flex justify-between text-sm mt-1">
                    <span className="text-muted-foreground">Wastage Loss</span>
                    <span className="financial-number text-wastage">{formatCurrency(liveCost.wastageLoss)}</span>
                  </div>
                  {parseFloat(yieldQty) > 0 && (
                    <div className="flex justify-between text-sm mt-1">
                      <span className="text-muted-foreground">Cost per {yieldUnit}</span>
                      <span className="financial-number">{formatCurrency(liveCost.totalCost / parseFloat(yieldQty))}</span>
                    </div>
                  )}
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Recipe list */}
      <div className="space-y-3">
        {recipes.map(recipe => {
          const cost = getRecipeCost(recipe, ingredients, recipes);
          const expanded = expandedId === recipe.id;
          return (
            <div key={recipe.id} className="stat-card">
              <div className="flex items-center justify-between cursor-pointer" onClick={() => setExpandedId(expanded ? null : recipe.id)}>
                <div>
                  <h3 className="font-medium text-sm">{recipe.name}</h3>
                  <p className="text-xs text-muted-foreground">Yield: {recipe.yieldQuantity} {recipe.yieldUnit} · {recipe.components.length} components</p>
                </div>
                <div className="flex items-center gap-4">
                  <span className="financial-number font-semibold text-sm">{formatCurrency(cost.totalCost)}</span>
                  <ChevronDown className={`h-4 w-4 text-muted-foreground transition-transform ${expanded ? 'rotate-180' : ''}`} />
                </div>
              </div>
              {expanded && (
                <div className="mt-4 pt-4 border-t animate-fade-in">
                  <div className="space-y-2 mb-3">
                    {cost.componentCosts.map((c, i) => (
                      <div key={i} className="flex justify-between text-sm">
                        <span className="text-muted-foreground">{c.name} — {c.quantity} {c.unit}</span>
                        <span className="financial-number">{formatCurrency(c.cost)}</span>
                      </div>
                    ))}
                  </div>
                  <div className="flex justify-between text-xs text-muted-foreground">
                    <span>Wastage loss: <span className="text-wastage">{formatCurrency(cost.wastageLoss)}</span></span>
                    <span>Cost per unit: <span className="font-medium text-foreground">{formatCurrency(cost.totalCost / recipe.yieldQuantity)}/{recipe.yieldUnit}</span></span>
                  </div>
                  <div className="flex gap-2 mt-3 justify-end">
                    <button onClick={() => startEdit(recipe)} className="text-xs border rounded px-2 py-1 hover:bg-muted">Edit</button>
                    <button onClick={() => deleteRecipe(recipe.id)} className="text-xs border border-destructive/30 text-destructive rounded px-2 py-1 hover:bg-destructive/10">Delete</button>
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
