# HiddenGems MVP launch checklist

## Completed in the application

- Age validation for players starts at 14; coaches, scouts, and club representatives start at 18.
- Supabase registration creates profiles through the `handle_new_user` trigger.
- Chat requests require recipient approval before messaging.
- Database migrations revoke unsafe public privileges and block profile verification badges from self-assignment.
- Account settings support password changes and account deletion when the deletion Edge Function is deployed.
- Privacy, terms, cookie, refunds, and legal notice pages clearly mark documents as incomplete rather than presenting placeholders as final policies.
- Cookie consent preferences are stored locally and block no undeclared non-essential tools.
- Professional verification remains an admin-managed decision; email ownership is not treated as professional verification.
- Minor player detail rows are restricted from general authenticated users.
- Direct chat creation is replaced by a server-side safeguarding RPC.
- Supabase migrations `09_mvp_safeguarding.sql` and `10_consent_and_verification_cleanup.sql` implement consent/audit and minor chat safeguards.
- Registration forms require unchecked Terms and Privacy acknowledgements.
- Privacy and Terms pages contain operational MVP drafts and a dedicated privacy contact.
- Registration consent metadata is recorded in `registration_consents` by migration `09`.

## Required before production launch

1. Business/legal values now populated in the notice: Italy, HiddenGemsCalcio, and hiddengemsitaly2026@gmail.com. Registered address and tax/VAT ID still require completion.
2. Approve the privacy notice, data categories, purposes, legal bases, retention periods, processor list, and user rights process.
3. Implemented DOB-only registration for players 14+ and server-side minor chat restrictions. Contract capacity and minor-facing terms require legal review.
4. Define public profile fields and restrict exact location and contact information for minors.
5. Define and document the review process for coach, scout, and club credentials; email confirmation alone is not verification.
6. The MVP scope excludes payments, subscriptions, sponsorships, and advertising; keep them disabled unless new terms and legal review are completed.
7. There is no marketing-email system in the MVP. Add one-click unsubscribe before introducing marketing emails.
8. Apply `sql/07_security_hardening.sql`, `sql/08_verification_hardening.sql`, `sql/09_mvp_safeguarding.sql`, then `sql/10_consent_and_verification_cleanup.sql` in the Supabase SQL Editor.
9. Confirm the deletion Edge Function is deployed and test account deletion.
10. Have all legal texts reviewed and approved by a qualified professional before publication.

## Supabase migration order

For a clean database, execute migrations in this order:

1. `sql/01_schema.sql`
2. `sql/02_functions.sql`
3. `sql/07_security_hardening.sql`
4. `sql/08_verification_hardening.sql`
5. `sql/09_mvp_safeguarding.sql`
6. `sql/10_consent_and_verification_cleanup.sql`

The migrations must be verified in the target Supabase project because this repository does not contain project credentials or migration history.
