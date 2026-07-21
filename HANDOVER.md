# SpazaSure — Client Key & Account Setup Guide

This guide walks you (SpazaSure Founders) through replacing all developer-owned keys and
accounts with your own. When finished, every service the app talks to will be
billed to and owned by **you**.

**Services covered:** Supabase (database, auth, storage, edge functions) · Mapbox
(maps) · Google Cloud (Google Sign-In) · EmailJS (complaint emails) · App signing
(Android/iOS store releases)

**Time required:** ~1–2 hours, plus waiting time if stores review your accounts.

---

## 0. What you'll create

| Account | Used for | Cost to start |
|---|---|---|
| Supabase project | Database, auth, file storage, edge function | Free tier |
| Mapbox account | Map tiles, place search | Free tier |
| Google Cloud project | Google Sign-In (OAuth) | Free |
| EmailJS account | Complaint notification emails | Free tier |
| Google Play Console + Apple Developer (optional, for store release) | Publishing the app | $25 once / $99 yr |

---

## Using a coding agent? (shortcut)

If you use an AI coding agent (Claude Code, Cursor, Copilot, etc.), it can do all
the **code-side** work for you. You still have to do the **dashboard** steps
yourself (§1–§5 — only you can create accounts and copy out keys), but then:

1. Paste **Agent Prompt 1** below (one-time cleanup of the developer's keys).
2. Do §1–§5 in the dashboards, collecting your keys as you go.
3. Paste **Agent Prompt 2** and give it your key values when asked.
4. Paste **Agent Prompt 3** to verify everything.

> The prompts are written to be self-contained — any competent coding agent can
> execute them as-is. This file (HANDOVER.md) stays in the repo, so the agent can
> also read it for context.

### Agent Prompt 1 — Remove the developer's keys and dead code

```text
Read HANDOVER.md in this repo for context, then do this one-time cleanup of the
previous developer's keys and unused config:

1. lib/home/repository/map_repo.dart — replace the hardcoded Mapbox access token
   string with dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '' (import
   package:flutter_dotenv/flutter_dotenv.dart if needed).
2. lib/home/repository/chatbot_repo.dart — replace the hardcoded Supabase URL
   (https://brklrlmcqkdxrmllbwrb.supabase.co) with dotenv.env['SUPABASE_URL'] ?? ''.
3. Delete these dead files (first confirm nothing imports them):
   lib/home/view/ecample.dart, lib/models/product copy.dart,
   lib/home/view/view_prev_scanned.dart, lib/models/chatbot.dart,
   lib/core/utils.dart, lib/home/view/progress_view/progress_view.dart.
4. Remove Firebase (it is initialized but no Firebase service is used):
   - pubspec.yaml: remove the firebase_core dependency
   - Delete lib/firebase_options.dart, firebase.json, android/app/google-services.json
   - lib/main.dart: remove the firebase_core and firebase_options imports and the
     Firebase.initializeApp line
   - android/app/build.gradle.kts: remove the com.google.gms.google-services
     plugin; remove its classpath from android/build.gradle.kts or
     android/settings.gradle.kts if present
   - lib/auth/repository/auth_repo.dart: change GoogleSignIn() to
     GoogleSignIn(serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID']) so Google
     Sign-In works without google-services.json
5. pubspec.yaml: also remove the unused emailjs and file_picker dependencies.
6. Run flutter pub get and flutter analyze. Fix only breakage caused by your
   edits; do not refactor anything else.
```

### Agent Prompt 2 — Wire in your keys

```text
Wire my keys into this Flutter project:

1. Create .env in the project root with exactly these keys (ask me for each
   value; never invent keys): SUPABASE_URL, SUPABASE_ANON_KEY,
   MAPBOX_ACCESS_TOKEN, GOOGLE_WEB_CLIENT_ID. (.env is already listed as an
   asset in pubspec.yaml.)
2. Create .env.example with the same keys and placeholder values, safe to commit.
3. Ensure .gitignore ignores: .env, android/key.properties, *.keystore, *.jks.
4. In import_products.py and update_product_sizes.py: remove the hardcoded
   Supabase URL / service-role key; read SUPABASE_URL and
   SUPABASE_SERVICE_ROLE_KEY from environment variables (os.environ) and exit
   with a clear error if missing. In import_products.py also read STORE_UID from
   an environment variable instead of the hardcoded uuid.
5. Set up Android release signing: create android/key.properties from values I
   provide (storePassword, keyPassword, keyAlias, storeFile) and update
   android/app/build.gradle.kts to load key.properties and use a
   signingConfigs.release for buildTypes.release instead of the debug config.
Then run flutter analyze to confirm nothing broke.
```

### Agent Prompt 3 — Verify the setup

```text
Verify the handover setup in this repo:
1. Run flutter pub get and flutter analyze — must pass with 0 errors.
2. Confirm no leftover keys: search the repo (excluding build/) for 'AIza',
   'eyJhbGci', the old Supabase URL 'brklrlmcqkdxrmllbwrb', and any
   'com.example.authentic8' identifiers. Report anything found.
3. Print the manual verification checklist from HANDOVER.md §7 for me to walk
   through in the running app.
```

---

## 1. Supabase (the backend — do this first)

### 1.1 Create the project

1. Go to [supabase.com](https://supabase.com) → **New project**.
2. Choose a name (e.g. `spazasure`), a strong database password (save it), and a
   region close to your users.
3. Wait for provisioning (~2 min), then open **Project Settings → API** and copy:
   - **Project URL** → goes in `.env` as `SUPABASE_URL`
   - **anon public key** → goes in `.env` as `SUPABASE_ANON_KEY`
   - **service_role key** → used only by the data-import scripts — **never put
     this in the app or commit it anywhere** (see §6).

### 1.2 Create the database schema

The app needs 8 tables. Your developer will give you a `schema.sql` dump of the
current database (generated with `supabase db dump`). To load it:

1. In your Supabase dashboard, open **SQL Editor → New query**.
2. Paste the contents of `schema.sql` → **Run**.
3. Verify under **Table Editor** that these tables exist: `users`, `stores`,
   `products`, `reviews`, `community_posts`, `community_comments`, `bot_queries`,
   `store_reports`.

See **Appendix B** for the expected column list to spot-check against.

> **Row Level Security:** ask your developer whether RLS policies were configured
> on the original project. If so, export and recreate them too — the app will
> silently fail to read/write tables if policies are missing or wrong.

### 1.3 Create the storage buckets

Go to **Storage → New bucket** and create these **5 buckets, all public**:

| Bucket name | Stores |
|---|---|
| `profile_avatars` | User profile pictures |
| `store_banners` | Store banner images |
| `products` | Product photos |
| `complaint_images` | Complaint evidence photos |
| `report-evidence` | Store report evidence photos |

Names must match exactly (note `report-evidence` uses a hyphen, the rest use
underscores).

### 1.4 Enable authentication

1. **Authentication → Providers → Email** — enabled by default; keep it on.
2. **Authentication → Providers → Google** — leave off for now; you'll configure
   it in §3 and come back.

### 1.5 Deploy the complaint-email edge function

Requires the [Supabase CLI](https://supabase.com/docs/guides/cli) on your machine:

```bash
supabase login
supabase link --project-ref <your-project-ref>   # ref = the id in your Project URL
supabase functions deploy send-complaint-email
```

You'll set its secrets in §4 (EmailJS).

---

## 2. Mapbox (maps)

1. Create an account at [mapbox.com](https://www.mapbox.com).
2. Go to **Account → Tokens** and copy your **default public token** (or create a
   new token with the default public scopes — no secret scopes needed).
3. Put it in `.env` as `MAPBOX_ACCESS_TOKEN`.

---

## 3. Google Sign-In (Google Cloud)

Google Sign-In is authenticated through Supabase, but needs an OAuth client from
**your** Google Cloud project:

1. Go to [console.cloud.google.com](https://console.cloud.google.com) → create a
   project (e.g. `spazasure`).
2. **APIs & Services → OAuth consent screen** → External → fill in app name,
   support email, developer email → Save.
3. **Credentials → Create Credentials → OAuth client ID**:
   - **Web application** — name it e.g. `Supabase auth`. Under *Authorized
     redirect URIs* add:
     `https://<your-project-ref>.supabase.co/auth/v1/callback`
   - **Android** — package name: `com.spazasure.app`, and the **SHA-1 fingerprint**
     of your signing keystore (get it after §5 with:
     `keytool -list -v -keystore <keystore> -alias <alias>` — add your debug
     SHA-1 too for development: `keytool -list -v -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore`, password `android`).
4. Back in **Supabase → Authentication → Providers → Google**: enable it, paste
   the **Web client ID** and **Web client secret** from step 3 → Save.

---

## 4. EmailJS (complaint emails)

Complaint submissions trigger an email via a Supabase edge function that calls
EmailJS.

1. Create an account at [emailjs.com](https://www.emailjs.com).
2. **Email Services → Add New Service** → connect the mailbox that should send
   complaint notifications → note the **Service ID**.
3. **Email Templates → Create New Template**. The template can use these
   variables (sent by the edge function):
   `{{name}}`, `{{time}}`, `{{typeOfQuery}}`, `{{descriptionOfProblem}}`,
   `{{locationOfProblem}}`, `{{image_url}}`, `{{url}}`, `{{followUp}}`,
   `{{refund}}`
   → note the **Template ID**.
4. **Account → General** → note your **Public Key** (this is the "user id").
5. Set all three as secrets on your Supabase project:

```bash
supabase secrets set EMAILJS_SERVICE_ID=... EMAILJS_TEMPLATE_ID=... EMAILJS_USER_ID=...
```

6. Test it: submit a complaint from the app → the mailbox should receive an email.

---

## 5. App signing (for store release)

### Android

The project's release build is currently configured to sign with the **debug
key** (`android/app/build.gradle.kts`) — this must be replaced before Play Store
submission:

1. Generate your own upload keystore and **guard it carefully** (losing it means
   you can never update your app):

   ```bash
   keytool -genkey -v -keystore spazasure-upload.keystore -alias spazasure -keyalg RSA -keysize 2048 -validity 10000
   ```

2. Create `android/key.properties` (do **not** commit it):

   ```properties
   storePassword=<your password>
   keyPassword=<your password>
   keyAlias=spazasure
   storeFile=../spazasure-upload.keystore
   ```

3. Update the `release` block in `android/app/build.gradle.kts` to read
   `key.properties` instead of `signingConfigs.getByName("debug")`
   (standard Flutter signing setup — see the Flutter docs, or ask your developer).
4. When creating the app in **Google Play Console**, use package name
   `com.spazasure.app` and enroll in **Play App Signing** (recommended — Google
   keeps the real signing key, your upload key becomes replaceable).

### iOS

You need an **Apple Developer** account ($99/yr). In Xcode, set the Team under
**Runner → Signing & Capabilities**; the bundle ID is `com.spazasure.app`.

---

## 6. Fill in `.env` and import the product data

1. In the project root, create/edit `.env` (this file must **never** be
   committed — it's listed in `.gitignore`):

   ```dotenv
   SUPABASE_URL=https://<your-project-ref>.supabase.co
   SUPABASE_ANON_KEY=<your anon public key>
   MAPBOX_ACCESS_TOKEN=<your mapbox public token>
   GOOGLE_WEB_CLIENT_ID=<web OAuth client id from §3, e.g. ....apps.googleusercontent.com>
   ```

2. Import the products catalog (the app verifies barcodes against this table).
   The import scripts need your service key as an **environment variable**
   (not pasted into the file):

   ```powershell
   $env:SUPABASE_URL="https://<your-project-ref>.supabase.co"
   $env:SUPABASE_SERVICE_ROLE_KEY="<your service_role key>"
   python import_products.py
   ```

   > **Note:** `import_products.py` assigns every product to a hardcoded
   > `store_uid`. Register one store through the app first, then update the
   > script's `store_uid` to that store's id before running the import.

---

## 7. Verification checklist

Run the app (`flutter run`) and confirm:

- [ ] Sign up with email + log in
- [ ] Google Sign-In works
- [ ] Map loads and shows your location (Mapbox key OK)
- [ ] Register a store → appears on the map; banner image uploads (storage OK)
- [ ] Add a product with a photo → appears in "My Products"
- [ ] Scan a barcode of an imported product → product details show (database OK)
- [ ] Scan an unknown barcode → "product not found" screen
- [ ] Submit a complaint → email arrives in the mailbox connected to EmailJS
- [ ] Post in the Community tab

---

## Appendix A — Where every key lives

| Key | Location | Committed to git? |
|---|---|---|
| `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `MAPBOX_ACCESS_TOKEN`, `GOOGLE_WEB_CLIENT_ID` | `.env` (project root) | **No** — must stay gitignored |
| Service role key | env var for Python scripts only | **Never** |
| EmailJS credentials | `supabase secrets set` (server-side) | **Never** |
| Android keystore + `key.properties` | `android/` | **No** — back up the keystore somewhere safe |
| OAuth client ID/secret | Supabase dashboard → Auth → Providers | n/a (dashboard) |

> **Developer note:** the code-side cleanup has already been done — no
> hardcoded keys remain in source (Mapbox token, Supabase URL and service-role
> key all moved to `.env`/environment variables), the unused Firebase config was
> removed, and `.env` is gitignored. The client only needs to supply their own
> values (§6).

## Appendix B — Database schema (expected tables & columns)

- **users**: `uid` (uuid PK), `full_name`, `email`, `cell_no`, `address`,
  `display_preference`, `avatar_url`
- **stores**: `uid` (uuid PK), `created_at`, `business_name`, `business_address`,
  `business_reg_no`, `business_email`, `business_phone_no`, `owner_name`,
  `coordinates`, `banner_url`
- **products**: `product_id`, `product_name`, `product_brand`,
  `product_ingredients`, `product_barcode`, `product_image`, `product_size`,
  `product_expiry_date`, `product_price`, `store_uid`, `category`, `created_at`
- **reviews**: `id` (uuid PK), `store_uid`, `user_uid`, `user_name`, `rating`,
  `comment`, `created_at`
- **community_posts**: `id` (uuid PK), `user_id`, `user_name`, `avatar_url`,
  `content`, `comment_count`, `created_at`
- **community_comments**: `id` (uuid PK), `post_id`, `user_id`, `user_name`,
  `avatar_url`, `content`, `created_at`
- **bot_queries**: `id`, `type_of_query`, `image`, `location_of_problem`,
  `description_of_problem`, `follow_up`, `refund`, `uid`, `progress`, `created_at`
- **store_reports**: `id` (uuid PK), `store_uid`, `user_uid`, `category`,
  `comment`, `image_url`, `location_of_problem`, `follow_up`, `refund`,
  `progress`, `created_at`
