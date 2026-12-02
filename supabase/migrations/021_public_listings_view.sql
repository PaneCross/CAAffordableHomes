-- 021_public_listings_view.sql
-- The public listings page used to read the listings table directly with the anon key,
-- which exposed every column (internal_notes, source rows, full address and price on
-- non-MLS rows) to anyone who queried the REST API, even though the page never rendered them.
-- This view is the only listings surface anon can read: public columns only, show_on_site
-- rows only, and address/price blanked unless the listing is on the MLS.
-- Apply: supabase db query --linked -f supabase/migrations/021_public_listings_view.sql

create or replace view public.public_listings as
select
  id, community_name, area, city, zip_code,
  case when mls_listed then address end as address,
  case when mls_listed then price   end as price,
  home_type, bedrooms, bathrooms, sqft, parking, program_type, features, comments,
  ami_percent, public_status, mls_listed, units_available,
  min_household_size, max_household_size, min_credit_score, max_dti_percent, max_monthly_debt,
  first_time_buyer_required, no_ownership_years,
  sd_county_residency_required, sd_residency_months, household_together_months,
  sdhc_prior_purchase_allowed, foreclosure_allowed, foreclosure_min_years,
  bankruptcy_allowed, bankruptcy_min_years, judgments_allowed,
  citizenship_required, permanent_resident_acceptable,
  min_assets, max_assets, min_down_payment_pct, max_down_payment_pct,
  min_employment_months, min_income
from public.listings
where show_on_site = true;

comment on view public.public_listings is
  'Anon-readable projection of listings. Owner-privileged on purpose: it filters rows itself and hides non-public columns.';

revoke all on public.public_listings from anon, authenticated;
grant select on public.public_listings to anon, authenticated;

-- Close the direct path.
revoke all on public.listings from anon;
drop policy if exists "anon can view public listings" on public.listings;
