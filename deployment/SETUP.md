# Graphite refresh — setup and migration

This is a source ZIP (the stale original build directory was deliberately omitted). The app still uses the original Firebase project, collection names, Cloudinary cloud/presets and EmailJS configuration. It has not been connected to or deployed against the live project. The existing hardcoded admin password was removed: rotate it anywhere it was reused, since it was already exposed in prior web bundles. Do not use it again.

## Required once: Firebase admin security

1. Back up/export existing Firestore records and save the current production security rules. Do not delete any collection. Do this on a staging project first if possible.
2. Firebase console → Authentication → Sign-in method → enable Email/Password. Under Users, add your own admin email with a new strong password. Copy its UID. Add your production and development hosts under Authorized domains if required.
3. Copy `deployment/firestore.rules.template` into a separate staging rules file. Replace `REPLACE_WITH_ADMIN_UID` with that exact UID. Compare it to your existing rules, preserve any additional legitimate access rules you need, and test with Firebase Rules Playground/emulator. The template locks content writes to your UID, protects message reads, keeps reviews public and validates basic fields. Do not deploy the template with the placeholder still in place. Deploy the updated rules and app together; the old client cannot write with these rules.
4. From the project root (Flutter stable with Dart 3; original dependency constraints retained):

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --dart-define=PORTFOLIO_ADMIN_UID=YOUR_FIREBASE_UID
flutter build web --release --dart-define=PORTFOLIO_ADMIN_UID=YOUR_FIREBASE_UID
```

On Vercel, use your existing Flutter build pipeline, adding the same `--dart-define=PORTFOLIO_ADMIN_UID=...` flag; publish `build/web`. The UID is public configuration, not a secret. The Firebase web API key is public client identification and not an authorization mechanism; its existing value is preserved as a default and can be overridden via `--dart-define=FIREBASE_WEB_API_KEY=...`. Do not put private keys, admin passwords, service account credentials or Cloudinary API secrets in Flutter, HTML, Vercel client variables or dart-defines. If adding a server, use a public base URL via `String.fromEnvironment('API_BASE_URL')`, and store private credentials only server-side.

## Content reset and recovery

Photos, skills, certificates, projects, designs, hobbies and FAQs now read only documents marked `portfolioEdition: graphite-2026-11`. Existing unmarked docs are untouched, and are hidden in both public and admin lists. New uploads/entries automatically receive the marker in the same collections; admin edits retain the marker. No Cloudinary files were deleted. Photo uploads now surface Firestore save failures instead of reporting success after a failed save. With the proposed rules, legacy Firestore documents are not publicly readable, but old Cloudinary URLs remain accessible if already known. This is not a permanent deletion or privacy erasure. To restore an old entry, add the string field `portfolioEdition` with value `graphite-2026-11` to its Firestore document via the console. Export first if you choose to delete old records manually. Existing reviews, profile photo, contact settings and inbox are intentionally kept. Hardcoded project, skill, education and hobby seed content is removed. The About bio is kept but the outdated education paragraph is removed. Hobbies now use the already-existing Firestore service rather than hardcoded cards.

Admin → Education → Add education: school, degree/strand, level, start year, optional end year (toggle Ongoing). Edit and delete supported. Public About timeline uses the existing visual timeline, newest completion first, ongoing first, latest start year breaks ties. No composite indexes are required by the reset queries.

## Integrations and hardening

- Cloudinary remains unsigned (existing preset names and upload functions preserved). Restrict file sizes, formats, allowed folders and other preset options in the Cloudinary console; unsigned uploads can be abused. For production-grade abuse prevention, migrate to server-signed uploads with Firebase ID token verification. This is not implemented because it changes the existing upload backend.
- EmailJS uses its existing public browser key and templates. The contact form still sends via EmailJS, as in the original; the existing messages inbox is retained, but the original contact form did not also write to Firestore. Configure allowed origins, rate limits and CAPTCHA in EmailJS if needed. The Flutter hidden honeypot and regex validation are client-side only and cannot stop direct API abuse. Existing inline contact form is retained; an optional Quick inquiry dialog uses the same form and EmailJS submission.
- Analytics is opt-in only. Set `portfolioGA` in `web/index.html` to your public GA measurement ID if desired. It is intentionally blank, so no analytics script loads by default. Accept/Decline persisted locally; Privacy includes a consent reset. Legal text is a draft to review for actual privacy practices, not a compliance guarantee.
- Public HTTPS sitemap, canonical/OG/Twitter metadata and preview image use the portfolio Vercel domain. Confirm the production domain before shipping. GoRouter errorBuilder handles 404 UI (Vercel SPA rewrite can still return HTTP 200). Real per-page metadata or HTTP 404 requires hosting/server changes. Security headers provided; no restrictive CSP was added without testing all Firebase/Cloudinary/EmailJS/Flutter dependencies.
- Skeleton placeholders on startup and major data-loading screens; action-specific progress spinners retained for uploads and send actions. A real remaining-time estimate is not fabricated when the service has no progress measurement. Existing animation patterns retained, new shimmer respects reduced motion. No optimistic updates for deletes or uploads: the UI follows actual Firestore completion.
- Accessibility: improved contrast palette, labeled dock controls, safe-area navigation, profile image semantics; full WCAG audit, screen-reader review and device testing remain required.

## Smoke test before production

- Home, all nine existing pages and `/admin`, `/privacy`, `/terms`, invalid route.
- Desktop >=1024, tablet 600–1023, phone <600, keyboard navigation and browser zoom.
- Before adding entries verify reset collections show empty states and contacts, profile, reviews remain. Add/edit/remove an item in each admin tab; confirm public pages update. Upload photo, PDF/design, certificate and profile photo. Send test inquiry to yourself. Verify review submission and private inbox.
- Verify unauthorized users cannot write content or read inbox; confirm public visitors can read new edition entries but cannot access unmarked archive records. Confirm login/logout and admin UID mismatch behavior.
- Verify SEO links, social image, icons, sitemap, robots and consent persistence in production. Confirm unknown route UI and deep links work.

Validation limitation: Flutter/Dart SDK was unavailable in the editing environment, and package downloads were unavailable. The original `pubspec.lock` is retained as baseline; `flutter pub get` must update it for the added dependencies. Source changes were statically inspected, not compiled, executed, or deployed. Run the commands above before replacing the working site.

## Rates & services (v2)

The public `/rates` page is reachable from desktop navigation, the mobile five-tab dock (Home, About, Rates, Contact, More), and the home hero/services area. Projects and Photography remain accessible in More on mobile. The new admin Rates module manages both service categories, package title, displayed PHP price or quotation label, coverage/inclusions and display order. Package inquiries open the existing Contact route with a preselected service and editable message; EmailJS validation, honeypot and delivery are unchanged.

The rates catalog uses the existing Firestore project, in `settings/rates` with an `items` list. The updated rules template explicitly allows public reads and admin-UID-only create/update for that document (maximum 40 items). Merge those changes into your reviewed existing rules before running the new version. No new Firebase project, collection index, Cloudinary setting, or EmailJS template is required. If your existing rules already allow broader access, remove conflicting grants; Firestore rules are additive. Do not publish secrets in this public document.

When `settings/rates` does not exist, the app displays the seven initial packages from `RateEntry.defaults` after a confirmed server read. These are the previously discussed PHP rates: landing page from 6,000; business site from 12,000; web app from 35,000; maintenance/custom quotation; photo coverage up to 2 hours 1,500, over 2 through 5 hours 3,000, beyond 5 hours email inquiry. Development prices are suggested starting prices. Review before deployment. The first add/edit/remove persists the full catalog transactionally; subsequent updates use the stored catalog, not the defaults. Deleting every package stores an empty list, so defaults do not reappear. Do not delete the `settings/rates` document manually unless you want to restore the initial defaults. No remote data was written during development.

Smoke tests: verify `/rates` on phone, tablet and desktop; tap a package and check the selected service and draft message; sign in, add/edit/reorder/delete a rate, reload and check another browser tab; check that public visitors cannot write the catalog, and that empty catalogs remain empty. Run `flutter test test/rates_test.dart` along with the existing checks. Flutter/Dart SDK remains unavailable in the editing environment; the v2 source has not been compiled or deployed.
