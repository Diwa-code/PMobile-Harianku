# Harianku

Flutter personal finance app. Transactions and budgets are stored in Supabase;
sign-in uses Supabase Auth and every exposed financial table is protected by
Row Level Security (RLS).

## Supabase setup

The project URL is configured for the Supabase project `uyunzdhstzbzecbnupax`.
Get its **publishable key** from the Supabase Dashboard, then run locally:

```sh
flutter pub get
flutter run --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

The publishable key is client-side configuration and is visible in a built
application. It is safe to ship only because RLS restricts each authenticated
user to their own rows. Never use a PostgreSQL connection string, database
password, `service_role` key, or Supabase secret key in Flutter, GitHub
variables, or a downloadable app. Do not add a `.env` file to Flutter assets;
assets are packaged into the app.

### Apply the database migration

Install the Supabase CLI, then authenticate and link this local project:

```sh
npx supabase login
npx supabase link --project-ref uyunzdhstzbzecbnupax
npx supabase db push --dry-run --remote
npx supabase db push --remote
```

The CLI may ask for the database password in its interactive prompt. Enter it
there; do not put it in a command, file, or source control. The migration
creates the PRD tables, owner-only RLS policies, a profile-on-signup trigger,
and `budget_categories` to support the existing per-category budget screen.
The monthly `budgets.total_limit` is maintained from those category
allocations.

If you already created application tables manually in the Dashboard, first
capture and review that schema with `npx supabase db pull --remote`. Reconcile
the migration with the live schema before pushing; do not reset a project that
contains data.

## Downloadable Android releases

The `Android release` GitHub Actions workflow builds a signed APK when a `v*`
tag is pushed. It also uploads the APK as a workflow artifact. Configure these
values under the GitHub repository's **Settings → Secrets and variables →
Actions**:

- Repository variable `SUPABASE_PUBLISHABLE_KEY`: the project's publishable key.
- Repository secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD`, and `ANDROID_STORE_PASSWORD`: the Android upload
  keystore and its credentials.

Generate and back up the Android upload keystore securely before enabling the
workflow. Keep the keystore and passwords out of GitHub source files. The
workflow writes them to ignored local build files and uses the publishable key
only as a build-time define. Create a release by pushing a version tag, for
example:

```sh
git tag v1.0.0
git push origin v1.0.0
```

The generated APK contains no database password, service-role key, or personal
financial records. RLS is still required: a publishable key is public by
design, while RLS and the signed-in user's session protect database rows.
