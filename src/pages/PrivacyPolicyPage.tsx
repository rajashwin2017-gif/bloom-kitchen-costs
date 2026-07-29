import { Link } from 'react-router-dom';
import { ChefHat, ArrowLeft } from 'lucide-react';
import type { ReactNode } from 'react';

const LAST_UPDATED = 'July 29, 2026';

export default function PrivacyPolicyPage() {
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
        <h1 className="text-2xl font-semibold tracking-tight">Privacy Policy</h1>
        <p className="mt-1 text-sm text-muted-foreground">Last updated: {LAST_UPDATED}</p>

        <div className="prose-policy mt-8 space-y-8 text-sm leading-relaxed text-foreground/90">
          <Section title="Overview">
            <p>
              Zen Chef (“we”, “our”, or “the app”) helps restaurants track ingredient costs,
              recipes, menu pricing, and stock. This policy explains what information we collect,
              how we use it, and the choices you have.
            </p>
          </Section>

          <Section title="Information we collect">
            <p className="mb-3">We collect only what is needed to run the product:</p>
            <ul className="list-disc space-y-2 pl-5">
              <li>
                <strong>Account information.</strong> Email address and password when you create
                an account. Passwords are handled by our authentication provider and are never
                stored in plain text by us.
              </li>
              <li>
                <strong>Kitchen data you enter.</strong> Ingredients, recipes, menu items, stock
                levels, stock adjustments, costs, and related notes you save in the app.
              </li>
              <li>
                <strong>Device preferences (mobile app).</strong> Theme preference (light / dark /
                system) is stored on your device. Low-stock alerts use local notifications on
                your device and are not sent to our servers as push messages.
              </li>
            </ul>
            <p className="mt-3">
              We do not collect precise location, contacts, photos, health data, or advertising
              identifiers.
            </p>
          </Section>

          <Section title="How we use information">
            <ul className="list-disc space-y-2 pl-5">
              <li>To authenticate you and keep your kitchen data private to your account</li>
              <li>To calculate costs, margins, and stock insights you request in the app</li>
              <li>To show local low-stock alerts on your device (mobile app)</li>
              <li>To operate, secure, and improve the service</li>
            </ul>
            <p className="mt-3">
              We do not sell your personal information. We do not use your kitchen data for
              third-party advertising.
            </p>
          </Section>

          <Section title="Service providers">
            <p>
              We use <strong>Supabase</strong> to provide authentication and database hosting.
              Your account and kitchen data are stored in that infrastructure and are subject to
              Supabase’s security and privacy practices. Access to your data is restricted by
              row-level security so other users cannot read your kitchen records.
            </p>
          </Section>

          <Section title="Data retention">
            <p>
              We retain your account and kitchen data while your account is active. If you delete
              your account from within the app (Settings or account menu → Delete account), we
              permanently remove your profile, authentication record, and associated kitchen data
              (ingredients, recipes, menu items, and stock history).
            </p>
          </Section>

          <Section title="Your choices">
            <ul className="list-disc space-y-2 pl-5">
              <li>Access and update the kitchen data you store in the app at any time</li>
              <li>Sign out from Settings or the account menu</li>
              <li>Permanently delete your account and data from within the app</li>
              <li>Disable notification permission in your device settings (mobile)</li>
            </ul>
          </Section>

          <Section title="Children’s privacy">
            <p>
              Zen Chef is intended for business use by adults. We do not knowingly collect
              personal information from children under 13. If you believe a child has provided
              us information, contact us so we can delete it.
            </p>
          </Section>

          <Section title="Security">
            <p>
              We use industry-standard measures appropriate to our service, including encrypted
              connections (HTTPS) and authenticated, user-scoped database access. No method of
              transmission or storage is 100% secure; please use a strong, unique password.
            </p>
          </Section>

          <Section title="International users">
            <p>
              Your information may be processed in the country where our hosting provider
              operates. By using Zen Chef, you understand that your data may be transferred to
              and stored in those locations.
            </p>
          </Section>

          <Section title="Changes to this policy">
            <p>
              We may update this policy from time to time. When we do, we will revise the
              “Last updated” date above. Continued use of the app after changes means you accept
              the updated policy.
            </p>
          </Section>

          <Section title="Contact">
            <p>
              For privacy questions or data requests, email us at{' '}
              <a
                href="mailto:privacy@zenchef.app"
                className="font-medium underline underline-offset-2 hover:text-foreground"
              >
                privacy@zenchef.app
              </a>
              , or delete your account from within the app.
            </p>
            <p className="mt-3 text-muted-foreground">
              If you use a different support address on your App Store listing, that address also
              applies for privacy inquiries.
            </p>
          </Section>
        </div>

        <p className="mt-12 text-center text-xs text-muted-foreground">
          <Link to="/support" className="underline underline-offset-2 hover:text-foreground">
            Support
          </Link>
          {' · '}
          © {new Date().getFullYear()} Zen Chef
        </p>
      </main>
    </div>
  );
}

function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <section>
      <h2 className="mb-2 text-base font-semibold tracking-tight">{title}</h2>
      {children}
    </section>
  );
}
