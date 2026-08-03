import { Link } from 'react-router-dom';
import { ChefHat, Package, UtensilsCrossed, TrendingUp, BarChart3, ShieldCheck, ArrowRight } from 'lucide-react';

export default function LandingPage() {
  return (
    <div className="min-h-screen bg-background text-foreground antialiased">

      {/* Nav */}
      <nav className="sticky top-0 z-50 border-b bg-background/90 backdrop-blur-lg">
        <div className="mx-auto flex max-w-5xl items-center justify-between px-6 py-4">
          <div className="flex items-center gap-2.5">
            <div className="flex h-8 w-8 items-center justify-center rounded-xl" style={{ background: 'hsl(var(--sidebar-background))' }}>
              <ChefHat className="h-4 w-4" style={{ color: 'hsl(var(--sidebar-primary))' }} />
            </div>
            <span className="text-[15px] font-semibold tracking-tight">ZenChef</span>
          </div>
          <div className="flex items-center gap-3">
            <Link to="/login" className="text-sm text-muted-foreground transition-colors hover:text-foreground">
              Sign in
            </Link>
            <Link
              to="/login"
              className="btn-primary rounded-xl px-4 py-2 text-sm font-medium"
              style={{ background: 'hsl(var(--sidebar-primary))', color: '#fff' }}
            >
              Get started
            </Link>
          </div>
        </div>
      </nav>

      {/* Hero */}
      <section className="mx-auto max-w-5xl px-6 pb-20 pt-24 text-center">
        <div
          className="mb-4 inline-flex items-center gap-2 rounded-full border px-3 py-1.5 text-xs font-medium"
          style={{ color: 'hsl(var(--sidebar-primary))', borderColor: 'hsl(var(--sidebar-primary) / 0.3)', background: 'hsl(var(--sidebar-primary) / 0.06)' }}
        >
          <span className="h-1.5 w-1.5 rounded-full" style={{ background: 'hsl(var(--sidebar-primary))' }} />
          Kitchen Intelligence for Restaurants
        </div>
        <h1 className="mx-auto max-w-2xl text-4xl font-semibold tracking-tight sm:text-5xl" style={{ lineHeight: 1.15 }}>
          Know exactly what every dish costs you
        </h1>
        <p className="mx-auto mt-5 max-w-xl text-base leading-relaxed text-muted-foreground">
          ZenChef tracks your ingredient costs, builds accurate recipe costings, and shows you the real profit margin on every menu item — in real time.
        </p>
        <div className="mt-8 flex flex-col items-center justify-center gap-3 sm:flex-row">
          <Link
            to="/login"
            className="flex items-center gap-2 rounded-xl px-6 py-3 text-sm font-semibold text-white transition-opacity hover:opacity-90"
            style={{ background: 'hsl(var(--sidebar-primary))' }}
          >
            Start for free <ArrowRight className="h-4 w-4" />
          </Link>
          <Link
            to="/support"
            className="rounded-xl border px-6 py-3 text-sm font-medium text-muted-foreground transition-colors hover:bg-muted hover:text-foreground"
          >
            Learn more
          </Link>
        </div>
      </section>

      {/* App preview strip */}
      <div className="border-y" style={{ background: 'hsl(var(--sidebar-background))' }}>
        <div className="mx-auto max-w-5xl px-6 py-12">
          <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
            {[
              { label: 'Ingredients tracked', value: '100+' },
              { label: 'Recipe accuracy', value: '100%' },
              { label: 'Time saved per week', value: '4 hrs' },
              { label: 'Margin visibility', value: 'Real-time' },
            ].map((stat) => (
              <div key={stat.label} className="rounded-xl p-4 text-center" style={{ background: 'hsl(var(--sidebar-accent))' }}>
                <p className="text-2xl font-semibold tracking-tight" style={{ color: 'hsl(var(--sidebar-primary))' }}>{stat.value}</p>
                <p className="mt-1 text-xs text-muted-foreground">{stat.label}</p>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Features */}
      <section className="mx-auto max-w-5xl px-6 py-20">
        <h2 className="text-center text-2xl font-semibold tracking-tight">Everything you need to run a profitable kitchen</h2>
        <p className="mx-auto mt-3 max-w-lg text-center text-sm leading-relaxed text-muted-foreground">
          Built for chefs and restaurant operators who want clarity on costs — without spreadsheets.
        </p>
        <div className="mt-12 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
          {[
            {
              icon: Package,
              title: 'Ingredient costing',
              desc: 'Log purchase price, usable yield, and wastage. ZenChef calculates your true cost per unit automatically.',
            },
            {
              icon: ChefHat,
              title: 'Recipe builder',
              desc: 'Build recipes from your ingredient library. Nest recipes inside other recipes for complex dishes.',
            },
            {
              icon: UtensilsCrossed,
              title: 'Menu profitability',
              desc: 'See the cost and gross profit margin for every item on your menu, updated whenever ingredient prices change.',
            },
            {
              icon: BarChart3,
              title: 'Stock management',
              desc: 'Track stock levels in real time. Get low-stock alerts before you run out mid-service.',
            },
            {
              icon: TrendingUp,
              title: 'Cost trends',
              desc: 'Monitor how ingredient price changes affect your margins over time and make smarter purchasing decisions.',
            },
            {
              icon: ShieldCheck,
              title: 'Secure & private',
              desc: 'Your kitchen data is yours alone — row-level security means no other restaurant can see your recipes or costs.',
            },
          ].map((f) => (
            <div key={f.title} className="rounded-2xl border p-5 transition-shadow hover:shadow-sm">
              <div
                className="mb-3 flex h-9 w-9 items-center justify-center rounded-xl"
                style={{ background: 'hsl(var(--sidebar-primary) / 0.08)' }}
              >
                <f.icon className="h-4.5 w-4.5" style={{ color: 'hsl(var(--sidebar-primary))' }} />
              </div>
              <h3 className="text-sm font-semibold">{f.title}</h3>
              <p className="mt-1.5 text-sm leading-relaxed text-muted-foreground">{f.desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* How it works */}
      <section className="border-t" style={{ background: 'hsl(var(--muted))' }}>
        <div className="mx-auto max-w-5xl px-6 py-20">
          <h2 className="text-center text-2xl font-semibold tracking-tight">Up and running in minutes</h2>
          <div className="mt-12 grid gap-8 sm:grid-cols-3">
            {[
              { step: '01', title: 'Add your ingredients', desc: 'Enter what you buy, what you pay, and how much is usable after prep.' },
              { step: '02', title: 'Build your recipes', desc: 'Combine ingredients into recipes, then combine recipes into menu items.' },
              { step: '03', title: 'See your margins', desc: 'ZenChef shows you cost, margin, and low-stock warnings — all in one place.' },
            ].map((s) => (
              <div key={s.step} className="flex flex-col gap-3">
                <span className="text-xs font-semibold tracking-widest" style={{ color: 'hsl(var(--sidebar-primary))' }}>{s.step}</span>
                <h3 className="text-base font-semibold">{s.title}</h3>
                <p className="text-sm leading-relaxed text-muted-foreground">{s.desc}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* CTA */}
      <section className="mx-auto max-w-5xl px-6 py-20 text-center">
        <h2 className="text-2xl font-semibold tracking-tight">Ready to take control of your kitchen costs?</h2>
        <p className="mx-auto mt-3 max-w-md text-sm leading-relaxed text-muted-foreground">
          Free to get started. No credit card required.
        </p>
        <Link
          to="/login"
          className="mt-8 inline-flex items-center gap-2 rounded-xl px-8 py-3.5 text-sm font-semibold text-white transition-opacity hover:opacity-90"
          style={{ background: 'hsl(var(--sidebar-primary))' }}
        >
          Create your free account <ArrowRight className="h-4 w-4" />
        </Link>
      </section>

      {/* Footer */}
      <footer className="border-t">
        <div className="mx-auto flex max-w-5xl flex-col items-center justify-between gap-4 px-6 py-8 sm:flex-row">
          <div className="flex items-center gap-2">
            <div className="flex h-6 w-6 items-center justify-center rounded-lg" style={{ background: 'hsl(var(--sidebar-background))' }}>
              <ChefHat className="h-3 w-3" style={{ color: 'hsl(var(--sidebar-primary))' }} />
            </div>
            <span className="text-sm font-medium">ZenChef</span>
          </div>
          <div className="flex gap-5 text-xs text-muted-foreground">
            <Link to="/privacy" className="hover:text-foreground transition-colors">Privacy Policy</Link>
            <Link to="/support" className="hover:text-foreground transition-colors">Support</Link>
            <Link to="/login" className="hover:text-foreground transition-colors">Sign in</Link>
          </div>
          <p className="text-xs text-muted-foreground">© {new Date().getFullYear()} ZenChef</p>
        </div>
      </footer>

    </div>
  );
}
