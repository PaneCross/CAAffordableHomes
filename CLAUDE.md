# CA Affordable Homes — Project Memory (CLAUDE.md)
*Updated after each phase. Always read this before making changes.*

---

## Project Status
- **Phase 13 complete** — Programs expanded display fields (MLS badge, full address, bathrooms, parking, sqft, program type, selection process); content overhaul (index, about, programs pages); SQL migration 012; admin.html + admin.js updated; new CSS classes
- **Phase 12 complete** — Mobile admin card views, program auto-sync from listings, auto-inactivate, program status pill on listings, public program card redesign
- **Phase 11 complete** — AMI table, org inquiries, program card redesign, weekly digest, matching engine update
- **Phase 10 complete** — Supabase migration: database, Edge Functions, new admin.html. Apps Script retired.
- **Not yet live** — currently hosted on GitHub Pages (test environment)
- **Phase 14 complete** — Content refinements (redundancy reduction, footer updates, about page image, listings page header); Edge Functions redeployed; SQL migration 012 run
- **Phase 15 complete** — Kacee content round: index "income-qualified buyers" addition; about h3 "Buyers"; FAQ 7 + 10 wording; questionnaire overhaul (SDHC removed, W2 Yes/No, citizenship merged, 401k required, areas simplified to 5, all dollar fields text+inputmode, buildPayload updated)
- **Phase 16 complete** — Employment income type split (W-2/1099 + Annual Salary Yes/No); cents-first dollar formatting (MutationObserver); auto-slash date inputs (MM/DD/YYYY + MM/YYYY); buildPayload ISO conversion + salaried field clearing; migration 013 (emp_N_salaried columns)
- **Phase 19 complete** — Admin-editable AMI income limits: Settings tab in admin portal (editable 8x4 grids for all 3 tiers + effective date + median income), stored in site_settings as JSON, public site fetches from DB at load with hardcoded fallback; disclaimer uses dynamic label + median income; section title "2025" removed. SQL migration 019 created (PENDING RUN).
- **Phase 18 complete** — Programs tab retired; listings table now feeds public site directly. Questionnaire cleanup (co-borrower label, rent subsidized removed, annual income label, 2 tax years, employment block restructure, debt label, US citizen, other assets). Public listings page rewrite (filter bar, card grid, expanded popup with AMI tables). SQL migrations 015/016/017. Admin: Site Display section on listing modal (show_on_site, mls_listed, community_name, home_type, ami_percent, public_status, features, comments + sync warning), Programs btn removed, IL manual entry button + modal + Manual filter. Help FAQ rewritten.
- **Phase 17 complete** — Admin review capabilities: computeFlags engine (9 automated checks, 3 severity levels), buildFlagsPanelHtml with dismiss/restore, Admin Notes field with save, Has Flags filter, Flags column in IL table, Export CSV, Print Profile, print CSS; migration 014 (admin_notes + flags_dismissed); Help FAQ updated with 5 new entries
- **Next up** — Go-live prep

## ⚠️ Legal Context — MLS Display Rules
California MLS Clear Cooperation Policy (adopted by NAR and all major CA MLSs): any property publicly marketed must be submitted to the MLS within 1 business day.

**MLS Listed flag (`mls_listed` on listings):** Controls whether the full address is shown on the public listing popup. When `mls_listed = true`, the full street address is displayed. When false, only city + zip is shown. Also controls the MLS badge and SDAR attribution line inside the popup.

**Public listings page:** `programs.js` now fetches `listings` rows where `show_on_site = true` (anon SELECT RLS policy added in migration 015). Each listing becomes a public card with an expanded popup including AMI income limits tables. The programs table is no longer used for any public display.

**Programs tab retired:** All public site content is managed through the Listings tab using the Site Display section of the listing modal. The Programs tab and sidebar button have been removed from the admin portal.

---

## Deployment

- **Repo:** https://github.com/PaneCross/CAAffordableHomes
- **Live test URL:** GitHub Pages (auto-deploys from main branch on push)
- **Production domain (LIVE since 2026-11-01):** https://caaffordablehomes.com (GitHub Pages custom domain, HTTPS enforced; www and the old panecross.github.io URL both 301 to it)
- **Working directory for all edits:** `C:\Users\TJ\Desktop\Kacee Website\.claude\worktrees\website-files\`
- All commits push to `origin/main` from the worktree above

---

## Tech Stack

- **Frontend:** Static HTML/CSS/JS — no build tools, no frameworks
- **Hosting:** GitHub Pages
- **Database:** Supabase (PostgreSQL) — replacing Google Sheets
- **Backend/automation:** Supabase Edge Functions (Deno/TypeScript) — replacing Apps Script
- **Admin portal:** `admin.html` + `js/admin.js` on GitHub Pages — replacing Apps Script HtmlService
- **Email:** Resend API (called from Edge Functions)
- **Cron:** Supabase pg_cron + pg_net (since 2026-11-01) — jobs `weekly-match-digest` (Mon 14:00 UTC) and `daily-expiry-check` (daily 15:00 UTC) call the edge functions directly. GitHub Actions workflow kept as manual "run now" button only.
- **Fonts:** Cormorant Garamond + Inter (Google Fonts)
- **Icons:** Font Awesome 6 Free (CDN)
- **CSS:** `css/styles.css` (public site) + `css/admin.css` (admin)

### ⚠️ Apps Script Status
`notify-script.gs` and `admin-script.gs` are **retired** after Phase 10 cutover. Do not edit them. The old Apps Script web app URL no longer needs to be maintained.

---

## File Structure

```
/
├── index.html          — Home page
├── about.html          — About page
├── faq.html            — FAQ (accordion, buyers + partners)
├── contact.html        — Interest List form (POSTs to submit-interest Edge Function)
├── thankyou.html       — Post-submission confirmation page
├── admin.html          — Admin portal (Supabase auth, replaces Apps Script admin)
├── favicon.svg
├── css/
│   ├── styles.css      — All public site styles
│   └── admin.css       — Admin portal styles
├── js/
│   ├── main.js         — Nav hamburger, FAQ accordion, shared UI
│   ├── admin.js        — Admin app (Supabase client, all CRUD)
│   ├── programs.js     — Fetches programs from Supabase REST, renders cards
│   └── testimonials.js — Fetches testimonials from Supabase REST
├── supabase/
│   ├── config.toml     — Supabase CLI config
│   ├── migrations/
│   │   └── 001_schema.sql   — Full DB schema + RLS + upsert function (run once in SQL Editor)
│   └── functions/
│       ├── submit-interest/ — Form submission handler + welcome/notification emails
│       ├── daily-match/     — Matching engine (13 checks) + digest email
│       ├── check-expiry/    — 11-month reminder + 12-month expiry
│       └── ga4-stats/       — Proxies GA4 Data API; returns 7-day sessions/users/pages for admin dashboard
└── .github/
    └── workflows/
        └── scheduled-triggers.yml — Cron: 6 AM daily-match, 7 AM check-expiry
```

---

## Supabase

**Project URL:** `https://monybdfujogcyseyjgfx.supabase.co`
**Publishable key (safe for frontend):** `sb_publishable_Y36wJc0oJ_0f9JOf3co6BA_Re749E7U`
**Service role key:** in Supabase dashboard → Settings → API (never commit to repo)

### Tables
| Table | RLS |
|-------|-----|
| `interest_list` | anon INSERT (form), authenticated read/write |
| `listings` | authenticated only |
| `programs` | anon SELECT active rows, authenticated write |
| `property_submissions` | anon INSERT, authenticated read/write |
| `match_results` | authenticated only |
| `testimonials` | anon SELECT active, authenticated write |

### Edge Functions (deploy with Supabase CLI)
```bash
supabase functions deploy submit-interest --project-ref monybdfujogcyseyjgfx
supabase functions deploy submit-inquiry  --project-ref monybdfujogcyseyjgfx
supabase functions deploy daily-match     --project-ref monybdfujogcyseyjgfx
supabase functions deploy check-expiry    --project-ref monybdfujogcyseyjgfx
supabase functions deploy ga4-stats       --project-ref monybdfujogcyseyjgfx
```

### Edge Function Secrets (set in Supabase dashboard → Edge Functions → Manage secrets)
| Secret | Value |
|--------|-------|
| `SUPABASE_URL` | `https://monybdfujogcyseyjgfx.supabase.co` |
| `SUPABASE_SERVICE_ROLE_KEY` | from Supabase dashboard |
| `RESEND_API_KEY` | from Resend dashboard → API Keys. Never commit the value — a prior key was committed here and must be rotated (see go-live checklist). |
| `NOTIFY_EMAIL` | `kacee@caaffordablehomes.com` (switched 2026-12-07 after Kacee confirmed her Fastmail inbox) |
| `FROM_EMAIL` | *(unset — falls back to `onboarding@resend.dev`)*. Set to `noreply@caaffordablehomes.com` once Resend domain is verified. |
| `HEALTHCHECK_URL_CHECK_EXPIRY` / `HEALTHCHECK_URL_DAILY_MATCH` | Healthchecks.io ping URLs (set 2026-11-01). Function pings on full success, `/fail` on error. Unset = no-op. |
| `SITE_URL` | *(unset — falls back to `https://panecross.github.io/CAAffordableHomes`)*. Set to `https://caaffordablehomes.com` at go-live; drives links inside emails from daily-match, submit-inquiry, check-expiry. |
| `GA4_SERVICE_ACCOUNT_JSON` | full JSON key contents from Google Cloud service account (see GA4 Setup below) |
| `GA4_PROPERTY_ID` | numeric GA4 property ID, e.g. `123456789` (see GA4 Setup below) |

---

## Google Analytics Setup

GA4 tracking scripts are in all 7 public HTML pages (`index.html`, `homes.html`, `about.html`, `faq.html`, `contact.html`, `programs.html`, `thankyou.html`; services.html is a redirect stub only) — **NOT admin.html**. Current Measurement ID: **`G-YKJBH603X5`** (property created under the correct Gmail account June 2026).

The admin dashboard pulls live 7-day stats via the `ga4-stats` edge function (sessions, users, page views, new users, daily sparkline, top 5 pages).

### One-time setup steps

**Step 1 — Create GA4 property** ✅ Done
- Measurement ID: `G-YKJBH603X5`
- All 8 public HTML files updated with this ID

**Step 2 — Create Google Cloud service account**
1. Go to https://console.cloud.google.com → create or select a project (must be same Google account as GA4)
2. APIs & Services → Enable APIs → search "Google Analytics Data API" → Enable
3. IAM & Admin → Service Accounts → + Create Service Account
   - Name: "CA Homes Analytics Reader" → Create and Continue → Done
4. Click the service account → Keys tab → Add Key → Create new key → JSON → Download the file

**Step 3 — Grant the service account access to GA4**
- Option A (preferred): GA4 → Admin → Property → Property Access Management → + → Add users → enter service account email → Role: Viewer
- Option B (fallback if GA4 rejects the email): Google Cloud Console → IAM & Admin → IAM → Grant Access → add service account email → Role: Viewer

**Step 4 — Get the GA4 property ID**
1. In GA4: Admin → Property Settings → Property ID (numeric, e.g. `123456789`)

**Step 5 — Set Supabase secrets**
```bash
# Paste the full contents of the downloaded JSON key file as one value:
supabase secrets set GA4_SERVICE_ACCOUNT_JSON='{"type":"service_account",...}' --project-ref monybdfujogcyseyjgfx
supabase secrets set GA4_PROPERTY_ID=123456789 --project-ref monybdfujogcyseyjgfx
```
Or set them in the Supabase dashboard: Edge Functions → Manage secrets.

**Step 6 — Deploy the edge function**
```bash
supabase functions deploy ga4-stats --project-ref monybdfujogcyseyjgfx
```

Once these steps are complete, the analytics panel will appear on the admin dashboard showing live data.

---

### Scheduled jobs (pg_cron)
Defined in `supabase/migrations/020_pg_cron_schedules.sql`. Auth header comes from Vault secret `service_role_key` (dashboard → Integrations → Vault; never commit the value).
```sql
-- list jobs / recent runs / HTTP results (run via: supabase db query --linked "<sql>" -o table)
select jobid, jobname, schedule, active from cron.job;
select jobname, status, start_time from cron.job_run_details d join cron.job j using (jobid) order by start_time desc limit 10;
select id, status_code, left(content::text,120), error_msg from net._http_response order by id desc limit 5;
```
Why not GitHub cron: public repos lose scheduled workflows after 60 days without a commit (bit us 2026-10-21 → 11-01).

### Monitoring (set up 2026-11-01)
- **Healthchecks.io** (dead-man's switch) — two checks, `daily expiry check` (cron `0 15 * * *` UTC, 1 h grace) and `weekly match digest` (cron `0 14 * * 1` UTC, 2 h grace). Emails when a ping is missed or a `/fail` ping arrives. A run counts as success only if matching finished AND Resend accepted the email. Add Kacee as an email integration at handoff.
- **Better Stack Uptime** (betterstack.com, account tj@nostos.tech, magic-link login) — HTTP monitors on the public site URL and the Supabase REST endpoint (`/rest/v1/public_listings?select=id&limit=1&apikey=<publishable>`; it pointed at the raw `listings` table until migration 021 revoked anon access there, which made it 401 and Better Stack paused it 2026-12), 3-min interval, email alerts. The REST probe also keeps a Free-plan project from auto-pausing. Swap the site monitor to the custom domain at go-live. (UptimeRobot was tried first; its new-account onboarding wizard was broken for this account's A/B bucket on 2026-11-01 — the UptimeRobot account exists but is empty.)
- **Failure behavior in functions:** non-2xx from Resend throws → run returns 500 → `/fail` ping. `check-expiry` marks `renewal_reminder_sent` only after Resend accepts, continues past per-row failures, fails the run at the end if any.
- Not covered by automation: GoDaddy domain renewal / payment card expiry — yearly human task.

### Applying migrations
Remote migration history is empty — every file in `supabase/migrations/` has been applied by hand. **Never run `supabase db push`** (it would replay all of them). Apply a new file with `supabase db query --linked -f supabase/migrations/NNN_name.sql`.

### GitHub Actions Secret (repo Settings → Secrets → Actions)
| Secret | Value |
|--------|-------|
| `SUPABASE_SERVICE_KEY` | service role key — used only by the manual-dispatch `Scheduled Triggers` workflow |

---

## Google Sheet (RETIRED after Phase 10 cutover)

**Spreadsheet ID:** `1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw`
*Keep as read-only archive. No new data writes after cutover.*

### Tab CSV Links (for monitoring/reference)

| Tab | CSV Export URL |
|-----|---------------|
| **Dashboard** | https://docs.google.com/spreadsheets/d/1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw/export?format=csv&gid=1209341559 |
| **Listings** | https://docs.google.com/spreadsheets/d/1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw/export?format=csv&gid=0 |
| **Requirements** | https://docs.google.com/spreadsheets/d/1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw/export?format=csv&gid=1529130864 |
| **Testimonials** | https://docs.google.com/spreadsheets/d/1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw/export?format=csv&gid=1033476955 |
| **Interest List** | https://docs.google.com/spreadsheets/d/1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw/export?format=csv&gid=1719947801 |
| **Match Results** | https://docs.google.com/spreadsheets/d/1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw/export?format=csv&gid=1757839286 |

### Published CSV URL (used by listings.js)
`https://docs.google.com/spreadsheets/d/e/2PACX-1vSLIxTKpwY7klY87Ac612ZDTJJg8AxTD35MPPjLATKp5qoAenw7j4SEhT4S9KnMrEP5cjbvwNEYu1Nb/pub?gid=0&single=true&output=csv`

### Listings Tab Column Schema (A–V)
```
A  Property Name    H  Status              O  image_url_3
B  Address          I  listing_type        P  image_url_4
C  City             J  AMI Range           Q  Description (modal section 1)
D  Price            K  Program Type        R  description_2 (Program Details)
E  Bedrooms         L  Photo URL           S  description_3 (Eligibility Notes)
F  Bathrooms        M  image_url_2         T  description_4 (Location Notes)
G  Sqft             N  (reserved)          U  description_5 (Additional Info)
                                           V  requirements_pdf_url
```
- `listing_type` values: `affordable` (default) or `mls`
- Cards show status `Available` and `Coming Soon`; filter out `closed`

---

## ⚠️ Writing Style Rules

**No em dashes anywhere on the site.** This applies to all HTML files, visible text, attributes (aria-labels, titles, meta descriptions), and form content. Do not use `—` (em dash character) or `&mdash;` (HTML entity) in any user-visible content when building or editing this site. Use a comma, a period, a colon, or a regular hyphen (` - `) as appropriate for the sentence structure.

**Phone number format: `(xxx) xxx-xxxx` everywhere.** Every phone input across the public site and admin portal must:
- Use `type="tel"` — this is what triggers the auto-formatter
- Use `placeholder="(555) 000-0000"` — consistent hint text
- The formatter in `main.js` (public site) and `admin.js` (admin portal) both use event delegation on `document`, so dynamically-injected fields are covered automatically — no extra wiring needed
- The formatter auto-formats as the user types and caps input at 10 digits
- Do not use `maxlength` on tel inputs — the digit cap is enforced by the JS formatter

---

## Commit Protocol

**After every update or request — no matter how small — always commit the changes before responding as complete.** Include a clear, descriptive commit message. Do not batch up multiple sessions worth of changes. Each request = its own commit.

---

## ⚠️ Apps Script Change Protocol

**Any time a change is made to `notify-script.gs`, always explicitly call this out** with a reminder that the user must manually copy the updated script into the Google Apps Script editor and redeploy (Deploy → Manage deployments → Edit → New version → Deploy). The Web App URL does not change. Do not assume the user remembers this step — always state it clearly in the response after making script changes.

Triggers are set once and do not need to be re-created after redeployment unless the function name changes.

---

## Apps Script

**Script URL (Web App):**
`https://script.google.com/macros/s/AKfycbw0MOVFTvtDia4k_bcGVtgcwb-7EhWczMzSdLpaesRDUqV4ZmUpJ6CU75B09ee9tXHO/exec`

**To update:** Edit `notify-script.gs` → copy into Apps Script editor → Deploy → Manage deployments → Edit → New version → Deploy. URL stays the same.

### Triggers (set once in Apps Script Triggers panel)
| Trigger | Function | When |
|---------|----------|------|
| A | `onRequirementsEdit` | On edit of Requirements sheet |
| B | `runMatchingForAllListings` | Time-driven, 6–7 AM daily |
| C | `checkExpiryDates` | Time-driven, 7–8 AM daily |

### Configuration Variables in notify-script.gs
```javascript
SPREADSHEET_ID = '1YCdiFVSRTipvDD-Ylt7nv6Sq5coAG-Zjasnu9tIrmFw'
NOTIFY_EMAIL   = 'tj@nostos.tech'   // ← switch to Kacee's email at Phase 8 launch
REPLY_TO       = 'Info@CAAffordableHomes.com'
FROM_NAME      = 'CA Affordable Homes Team'
CLOSE_THRESHOLD = 2  // max failed fields to score "Close" (vs "Fail")
```

---

## Email Automations

| # | Email | To | Fired By | Subject |
|---|-------|----|----------|---------|
| 1 | Interest List Welcome | Applicant | Every form submit | "You're on the Interest List" |
| 2 | Internal Submission Alert | Team | Every form submit | [NEW] / [UPDATED] / [RE-ENROLLMENT] Interest List: Name |
| 3 | Daily Match Digest | Team | Trigger B (if any listing has Pass/Close) | "[CA Affordable Homes] Daily Match Report — {date} (X Pass, Y Close)" |
| 4 | 11-Month Renewal Reminder | Applicant | Trigger C (11mo + no reminder sent) | "Your CA Affordable Homes profile is expiring soon" |

**Removed emails (Phase 9):**
- ~~Email 2: Pre-Screening Results~~ — sent applicants Pass/Close/Fail per listing. Removed: users must never see listing-specific match data.
- ~~Email 6: MLS Inquiry Notification~~ — fired from homes.html modal. Removed with homes page.

**Email 1 note:** Now always sent on every submission (previously only sent when no listings were selected). No listing names, scores, or match results — only confirms receipt and sets expectation that Kacee will reach out if there's a fit.

---

## Interest List Status Lifecycle

| Status | Set By | In Matching? | Auto-Expiry? |
|--------|--------|-------------|-------------|
| `new` | Auto on submit | ✅ Yes | ❌ No |
| `reviewing` | Kacee manually | ✅ Yes | ❌ No |
| `active` | Kacee manually | ✅ Yes | ✅ Yes — 12 months |
| `matched` | Kacee manually | ❌ No | ❌ No |
| `expired` | Auto at 12 months | ❌ No | N/A |

- Expiry only runs on `active` rows. `new` and `reviewing` are Kacee's responsibility.
- Re-enrollment (expired user re-submits same email): row updated in-place, clock reset, status → `active`, `renewal_reminder_sent` cleared.
- Regular re-submit (non-expired): original `submitted_at`, `status`, and `renewal_reminder_sent` preserved.

---

## Matching Engine

- Runs against all applicants with status `new`, `reviewing`, or `active`
- Skips `matched` and `expired`
- Scores: **Pass** (0 failures), **Close** (1–2 failures), **Fail** (3+ failures)
- 13 checks: credit score, first-time buyer, household size, income (AMI), DTI, monthly debt, SD County residency, household together months, SDHC prior purchase, foreclosure, bankruptcy, judgments, citizenship
- Results written to Match Results tab (upserted by listing_id + email key)
- Dashboard rebuilt automatically after each matching run

---

## Interest List Form (contact.html)

- Multi-section questionnaire: personal info, income members (up to 6), tax-year income, employment (up to 4), financial/disclosures, area preference
- Area preference: static checkboxes for 6 San Diego regions + "Other" with free-text entry. No live fetch, no listing names exposed to users.
  - North County Coastal, North County Inland, Central San Diego, East County, South Bay, City of San Diego - Urban Core, Other (free text)
- Stored in `area_preference` column of Interest List sheet (replaces `listing_interest_summary`)
- Deduplication: matches on email. Expired → re-enrollment path. Non-expired → update path.
- Post-submit: redirects to `thankyou.html`
- **No listing data is ever sent to the front-end.** `?action=getListings` endpoint removed from Apps Script.

---

## Known Pending Items

### SQL Migrations run (all confirmed complete)
- 001_schema.sql, 004–007 patches, 008_phase11.sql — all run
- 009_program_auto_sync.sql — adds zip_code/min_household_size/max_household_size to listings, household_size to programs, sync function + trigger
- 010_program_auto_inactive.sql — extends sync function with auto-inactivation when all linked listings sell out
- 011_fix_ami_percent_manual.sql — removes ami_percent from auto-sync (Kacee sets it manually as a single number)
- 012_phase13_programs_expanded.sql — adds mls_listed, full_address, bathrooms, parking, sqft, program_type, selection_process to programs; parking to listings
- 013_emp_salaried_field.sql — adds emp_1-4_salaried TEXT columns to interest_list (Phase 16) — confirmed applied
- 014_admin_review.sql — adds admin_notes TEXT + flags_dismissed JSONB DEFAULT '[]' to interest_list (Phase 17) — confirmed applied
- 015_listings_public.sql — adds show_on_site, mls_listed, community_name, home_type, features, comments, ami_percent, public_status to listings; adds anon SELECT RLS policy for show_on_site=true rows — confirmed applied
- 016_site_settings.sql — creates site_settings key/value table; seeds ami_pdf_url key; anon read + authenticated write RLS — confirmed applied
- 017_il_entry_type.sql — adds entry_type TEXT DEFAULT 'form' to interest_list ('form' = questionnaire, 'manual' = admin-added) — confirmed applied
- 018_listings_area.sql — adds `area TEXT` to listings (general geographic area for non-MLS public cards, e.g. "South Bay") — confirmed applied
- 019_ami_table_data.sql — seeds `ami_table_data` JSON (all 96 2025 HUD San Diego County values) and `ami_updated_date` into site_settings — confirmed applied
- 020_pg_cron_schedules.sql — enables pg_cron + pg_net, schedules weekly-match-digest + daily-expiry-check calling the edge functions with Vault `service_role_key` — confirmed applied 2026-11-01

### Go-live checklist (domain: caaffordablehomes.com, registrar: GoDaddy)
Waiting on Kacee for GoDaddy delegate access (requested 2026-10-22).

**Do first, no dependency on Kacee:**
- ~~Cron host~~ — done 2026-11-01: both jobs moved to pg_cron (see Scheduled jobs section). Verified end-to-end (HTTP 200 via pg_net). First real scheduled run: daily-expiry-check 2026-11-02 15:00 UTC.
- ~~Rotate the Resend API key~~ — done 2026-11-01 (new key in Supabase, verified by test inquiry + digest). Confirm the old `re_UfJN…` key was deleted in Resend.

**Cutover progress (2026-11-01):** steps 1, 2, 4 and 7 DONE. GoDaddy DNS: 4 GitHub A records + www CNAME set via delegate access (GoDaddy Domain Protection requires identity verification on every DNS save, and Claude's permission system blocks the confirm click, so TJ clicks Save/Verify while Claude pre-fills). Info@CAAffordableHomes.com is a live Microsoft 365 mailbox; its MX/SPF/DMARC/SRV/CNAME records were left untouched. Steps 3 (Resend verified, FROM_EMAIL=noreply@caaffordablehomes.com set 2026-11-01), 5 (Auth URLs), 8 (social icons REMOVED from all 8 footers; Kacee has no accounts) DONE. Better Stack site monitor now points at https://caaffordablehomes.com/. Test email from noreply@caaffordablehomes.com landed in inbox (not spam) with the existing M365 DMARC p=quarantine, so DKIM alignment is good. **Remaining: 6 (NOTIFY_EMAIL)** only. 2026-12-03: Fastmail DNS done at GoDaddy and verified at ns71: MX us1/us2-smtp.messagingengine.com (10/20), DKIM CNAMEs fm1/fm2/fm3._domainkey, SPF `v=spf1 include:spf.messagingengine.com ?all` (old GoDaddy SPF was locked by the M365 product, so it was deleted and re-added rather than edited). Outlook MX and autodiscover CNAME deleted. Resend records and DMARC untouched. Leftover harmless M365 records (lyncdiscover, msoid, sip, SRV, NETORG TXT) can go once M365 is cancelled. Kacee confirmed kacee@ and info@ receive mail; NOTIFY_EMAIL switched to kacee@caaffordablehomes.com 2026-12-07. GO-LIVE CHECKLIST COMPLETE. Resend is unaffected (own subdomain + DKIM). She should cancel the GoDaddy M365 line item if billed separately.

robots.txt + sitemap.xml added 2026-11-01 (sitemap lists index/about/programs/faq/contact; admin + thankyou disallowed; admin.html has noindex). services.html RETIRED 2026-11-01: content removed, file kept as a noindex meta-redirect stub to about.html so old links do not 404 (Kacee considered the page redundant). homes.html is still orphaned + noindex; retire it too if it is never revived. Search Console: DONE 2026-11-01 (URL-prefix property https://caaffordablehomes.com/, auto-verified via GA4 ownership, sitemap.xml submitted, 5 URLs discovered). Same Google account as GA4.

Post-launch nice-to-haves (not blockers): canonical/og:url meta tags; replace the hotlinked Unsplash background in css/styles.css (~line 1914) with a locally hosted image; GA4 data-stream URL cosmetic update; remove the old panecross.github.io entry from the Supabase Auth redirect list once nobody uses it.

**Email blocker found 2026-11-01:** Kacee has NO working mailboxes on the domain yet. The site publishes Info@CAAffordableHomes.com and every automated email uses it as reply-to, so inbound mail currently bounces. Her GoDaddy account already includes a Microsoft 365 plan with 4 seats (1 created but never used: kathleen@caaffordablehomes.com, expired temp password; 3 unused) and all M365 DNS is in place. Plan: Kacee creates kacee@caaffordablehomes.com in GoDaddy Email & Office, adds info@ as an alias on it, logs in and confirms receipt. Only then switch NOTIFY_EMAIL to kacee@caaffordablehomes.com (she requested that address in writing 2026-11-01).

Original ordered checklist:
1. **DNS at GoDaddy** — add GitHub Pages apex A records (`185.199.108.153`, `.109.153`, `.110.153`, `.111.153`) and `www` CNAME → `panecross.github.io`. Remove GoDaddy's parked A record / forwarding. Do NOT touch MX or other mail records if `Info@CAAffordableHomes.com` is a live inbox.
2. **GitHub Pages custom domain** — repo Settings → Pages → Custom domain `caaffordablehomes.com`, wait for DNS check, enable Enforce HTTPS. Only after DNS points — setting it earlier makes the github.io test URL redirect to a dead domain.
3. **Resend domain** — add `caaffordablehomes.com` in Resend, add its DKIM/SPF records at GoDaddy, verify. Then set secret `FROM_EMAIL=noreply@caaffordablehomes.com`.
4. **SITE_URL secret** — set `SITE_URL=https://caaffordablehomes.com` so email links stop pointing at the test URL. No redeploy needed.
5. **Supabase Auth URLs** — dashboard → Authentication → URL Configuration: set Site URL to the custom domain and add `https://caaffordablehomes.com/admin.html` to Redirect URLs (keep the github.io entry until the test URL is retired).
6. **NOTIFY_EMAIL switch** — change `tj@nostos.tech` → Kacee's email. Do NOT do this proactively; only on Kacee's explicit go-live confirmation.
7. **Form cooldown** — `contact.html` `COOLDOWN_MS` is the DEV value (2 min). Set to `30 * 24 * 60 * 60 * 1000` (30 days).
8. ~~Social links~~ removed from footers 2026-11-01; re-add if Kacee creates accounts (markup in git history, commit 26796a8).
9. Update **Production domain** line above and the GitHub Pages test-URL references in this file.

---

## Phase Log

| Phase | Summary |
|-------|---------|
| 1 | Initial site build — all pages, nav, footer, CSS design system |
| 2 | homes.html listings — CSV fetch from Sheets, property cards, modal, carousel |
| 3 | MLS listing type — modal contact form, Apps Script `handleMLSContact` |
| 4 | Listings schema expanded to 22 columns (5 description sections, 4 photos, PDF link) |
| 5 | Interest List form — multi-section questionnaire in contact.html, Apps Script `doPost`, deduplication, `buildILRow`, `sendILNotification` |
| 6 | Listing interest checkboxes — live fetch from Apps Script `?action=getListings`, mutual-exclusion JS logic; `sendApplicantMatchEmail` with per-listing Pass/Close/Fail + bonus section; Kacee dashboard setup |
| 7 | Annual expiry lifecycle — `checkExpiryDates()` (Trigger C), `sendRenewalReminderEmail()` with same-email instruction, re-enrollment path in `doPost`, `renewal_reminder_sent` column |
| 8 | Kacee round-3 content updates — wording edits across all pages, removed "Our Commitment" section (index), removed "Our Approach" section (about), added "What We Offer" services section (about), Services page removed from nav/footer + meta redirect to about.html, EHO logo + DRE licensing in all footers, `feature-grid--2x2` CSS class added |
| 9 | Legal/compliance redesign — Available Homes page redirected to index, removed from nav/footer sitewide; listing interest checkboxes replaced with San Diego area preference; `sendApplicantMatchEmail` and `handleMLSContact` removed from Apps Script; `?action=getListings` endpoint removed; `listing_interest_summary` column renamed `area_preference`; all applicant-facing emails now listing-agnostic |
| 10 | Supabase migration — full DB schema, RLS policies, Edge Functions (submit-interest, daily-match, check-expiry), admin.html portal with Google auth, GitHub Actions cron. Apps Script retired. |
| 11 | AMI table + org inquiries + program redesign — listings: replace 9 per-person income columns with JSONB ami_table (8x4 HH size x AMI%); programs: new fields zip_code/property_type/ami_percent, remove program_type/first_time_buyer/household_size_limit; org_inquiries table + admin tab + Edge Function; interest list extended to 8 income members; programs.js redesign (area as card title); weekly digest cron (Monday); matching engine updated for ami_table with legacy fallback |
| 12 | Mobile admin card views + program automation — PS/Successes/Testimonials render as sleek cards on <=768px (table on desktop); resize listener re-renders active tab on breakpoint crossing; program auto-sync trigger (zip, bedrooms, household size, price range derived from linked active listings); AMI% stays manual (single value: 50/80/100/120); auto-inactivate program when all linked listings sell out; program status pill on Listings tab (Live on Site/Coming Soon/Inactive); listing form gains zip_code + household size fields; success modal made async with Supabase fallback (no longer breaks when IL tab not visited first); public program card redesign (soft colored backgrounds, Cormorant heading, AMI in detail list, units under title, colored left border accent) |
| 13 | Programs expanded display + content overhaul — 7 new program fields (mls_listed, full_address, bathrooms, parking, sqft, program_type, selection_process); parking added to listings; SQL migration 012; programs.js rewritten (MLS badge row, specs pill row, address/zip display, SDAR attribution injection); admin.html programs modal + listings modal updated; admin.js HELP_CONTENT updated + 3 new FAQs; new CSS classes (pc-mls-row, pc-mls-badge, pc-address-line, pc-specs-row, pc-spec-tag, pc-mls-attribution, pc-eligibility-note); index.html intro + hero copy updates; about.html story/mission/who-we-serve rewrite + local image swap; programs.html header/disclaimer overhaul + eligibility note |
| 14 | Content refinements + infrastructure — footer "San Diego County" copy + "Information deemed reliable" line across all 5 pages; about page red door image with stretch-to-column CSS; listings page moved to page-header green section; Edge Functions redeployed; all 12 SQL migrations confirmed applied |
| 15 | Kacee content round + questionnaire overhaul — index "and income-qualified buyers"; about h3 "Buyers"; FAQ 7 last sentence removed + em dash eliminated; FAQ 10 "market your property" removed; SDHC question removed; employment W2 Yes/No radios (was W-2/1099); citizenship merged to single Yes/No question; 401k made required; area checkboxes simplified to 5 clean options; all dollar inputs changed to text+inputmode=decimal; buildPayload updated (Yes/No logic, dollar stripping, permanent_resident sync) |
| 16 | Employment income type split + form UX — "Income type" W-2/1099 radio + "Annual Salary?" Yes/No radio (was single W2 Yes/No); cents-first dollar formatter (MutationObserver picks up dynamic emp blocks); auto-slash date inputs replacing type=date/month; buildPayload converts MM/DD/YYYY and MM/YYYY to ISO before submit; migration 013 adds emp_1-4_salaried TEXT columns |
| 17 | Admin review capabilities — computeFlags engine (9 checks: credit low/borderline, DTI high/elevated, income mismatch, income members vs HH size, foreclosure, bankruptcy, judgment, first-time buyer, citizenship); buildFlagsPanelHtml with dismiss/restore/show-dismissed; Admin Notes textarea with Save; Flags column in IL table; Has Flags filter button; Export CSV (respects current filter+search, includes flag descriptions + admin notes); Print Profile (window.print + @media print CSS isolating modal); migration 014 adds admin_notes + flags_dismissed JSONB; Help FAQ updated with 5 new entries |
| 18 | Programs tab retired; listings table drives public site. Questionnaire: co-borrower label, rent subsidized removed, annual income label, 2 tax years (removed year 3), employment restructure (start+end dates, no current/previous/breaks), debt label, US citizen, other assets. programs.js rewritten: fetches listings (show_on_site=true), filter bar (area/city/beds/AMI), card grid, popup with AMI income tables (96 HUD 2025 values, highlighted column). CSS: lst-card, lst-popup-overlay, ami-public-table classes. admin.html: listing modal Site Display section, Programs btn removed from sidebar, IL manual entry btn + modal + Manual filter, sync warning badge. admin.js: save payload updated, manual IL entry modal functions, HELP_CONTENT rewritten. SQL migrations 015/016/017 created (PENDING RUN). |
| 19 | Admin-editable AMI income limits: Settings tab → AMI Limits (reclassified to Site Content group). Migration 019 seeded 96 HUD 2025 San Diego values into site_settings. Phone formatter unified site-wide (event delegation on document in main.js + admin.js, all tel inputs, placeholder "(555) 000-0000"). Manual IL entries: computeFlags early-returns an info flag; evaluateApplicant early-returns status "Manual"; match display shows blue "Manual Review" badge; weekly digest adds Manual Review section. Help/FAQ full rewrite across all 8 admin tabs. |
| 20 | Admin dashboard redesign + Google Analytics integration. Dashboard: greeting banner (time-of-day + date + attention summary), 4 color-coded KPI cards (gold/green/blue/teal), Interest List donut chart with center total, Applicant Pipeline horizontal bar chart; Chart.js 4 added via CDN. GA4 integration: tracking snippet added to all 8 public HTML pages (G-C5E00M6CGT placeholder), ga4-stats edge function (JWT service account auth + GA4 Data API: summary stats + daily sparkline + top pages), analytics panel on dashboard loads async after main stats, shows unconfigured state gracefully until secrets are set. |
| 21 | Post-launch Kacee requests (2026-12-01) - Property Submissions delete (modal + row + mobile card); public listing popup "Eligibility Requirements" section driven by the listing's rule columns; `public_listings` view (migration 021) replaces anon access to the raw listings table (public columns only, address/price nulled for non-MLS); Interest List "Edit Details" mode in the applicant modal (schema-driven form, email read-only, diff-only save, `edited` entry in status_history with field labels, timeline renders it); Help FAQ updated |
