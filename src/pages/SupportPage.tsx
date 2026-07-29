import { Link } from 'react-router-dom';
import { ChefHat, ArrowLeft, Mail, Trash2, Shield } from 'lucide-react';
import type { ReactNode } from 'react';

export default function SupportPage() {
  return (
    <div className="min-h-screen bg-background">
      <header className="border-b">
        <div className="mx-auto flex max-w-2xl items-center gap-3 px-4 py-4">
          <Link
            to="/"
            className="rounded-lg p-1.5 text-muted-foreground transition-colors hover:bg-muted hover:text-foreground"
            aria-label="Back"
          >
            <ArrowLeft className="h-4 w-4" />
          </Link>
          <div className="flex items-center gap-2">
            <div
              className="flex h-8 w-8 items-center justify-center rounded-xl"
              style={{ background: 'hsl(var(--sidebar-bg))' }}
            >
              <ChefHat className="h-4 w-4" style={{ color: 'hsl(var(--sidebar-active))' }} />
            </div>
            <span className="text-sm font-semibold tracking-tight">Zen Chef</span>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-2xl px-4 py-10">
        <h1 className="text-2xl font-semibold tracking-tight">Support</h1>
        <p className="mt-1 text-sm text-muted-foreground">
          Help with your Zen Chef account, data, and kitchen costing tools.
        </p>

        <div className="mt-8 space-y-4">
          <a
            href="mailto:support@zenchef.app"
            className="flex items-start gap-3 rounded-xl border p-4 transition-colors hover:bg-muted/50"
          >
            <Mail className="mt-0.5 h-5 w-5 shrink-0 text-muted-foreground" />
            <div>
              <p className="text-sm font-medium">Email support</p>
              <p className="mt-0.5 text-sm text-muted-foreground">
                support@zenchef.app — we typically reply within 2 business days.
              </p>
            </div>
          </a>

          <Link
            to="/privacy"
            className="flex items-start gap-3 rounded-xl border p-4 transition-colors hover:bg-muted/50"
          >
            <Shield className="mt-0.5 h-5 w-5 shrink-0 text-muted-foreground" />
            <div>
              <p className="text-sm font-medium">Privacy policy</p>
              <p className="mt-0.5 text-sm text-muted-foreground">
                How we collect, use, and store your account and kitchen data.
              </p>
            </div>
          </Link>
        </div>

        <h2 className="mt-10 text-base font-semibold tracking-tight">Common questions</h2>
        <div className="mt-4 space-y-6 text-sm leading-relaxed text-foreground/90">
          <Faq
            q="How do I delete my account?"
            a={
              <>
                On the website, open the account menu (or sidebar) and choose{' '}
                <strong>Delete account</strong>. In the mobile app, go to{' '}
                <strong>Settings → Delete account</strong>. Confirming permanently removes your
                login and all kitchen data (ingredients, recipes, menu items, stock history).
                This cannot be undone.
              </>
            }
          />
          <Faq
            q="I forgot my password"
            a={
              <>
                Password reset is handled through your Zen Chef login email. If you cannot sign
                in, email{' '}
                <a href="mailto:support@zenchef.app" className="underline underline-offset-2">
                  support@zenchef.app
                </a>{' '}
                from the address on your account and we will help you regain access.
              </>
            }
          />
          <Faq
            q="Why am I asked for notification permission?"
            a={
              <>
                The mobile app can send <strong>local</strong> low-stock alerts on your device
                when an ingredient drops to or below its threshold. These alerts stay on your
                phone — we do not run a remote push notification service. You can deny or later
                disable notifications in iOS Settings.
              </>
            }
          />
          <Faq
            q="Is my kitchen data shared with other restaurants?"
            a={
              <>
                No. Each account only sees its own ingredients, recipes, menu items, and stock.
                Access is enforced with row-level security in our database.
              </>
            }
          />
          <Faq
            q="How do I export my data?"
            a={
              <>
                From Stock (and related screens that offer export), you can share a CSV of your
                data via the device share sheet. For a full account wipe, use Delete account.
              </>
            }
          />
        </div>

        <div className="mt-10 flex items-start gap-3 rounded-xl border border-destructive/20 bg-destructive/5 p-4">
          <Trash2 className="mt-0.5 h-5 w-5 shrink-0 text-destructive" />
          <div className="text-sm">
            <p className="font-medium text-destructive">Need to leave Zen Chef?</p>
            <p className="mt-1 text-muted-foreground">
              You can delete your account anytime from inside the app. No email request is
              required.
            </p>
          </div>
        </div>

        <p className="mt-12 text-center text-xs text-muted-foreground">
          © {new Date().getFullYear()} Zen Chef
        </p>
      </main>
    </div>
  );
}

function Faq({ q, a }: { q: string; a: ReactNode }) {
  return (
    <div>
      <h3 className="font-medium">{q}</h3>
      <p className="mt-1.5 text-muted-foreground">{a}</p>
    </div>
  );
}
