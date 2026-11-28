# HiddenGems MVP launch checklist

## Completed in the application

- Age validation for players starts at 14; coaches, scouts, and club representatives start at 18.
- Supabase registration creates profiles through the `handle_new_user` trigger.
- Chat requests require recipient approval before messaging.
- Database migrations revoke unsafe public privileges and block profile verification badges from self-assignment.
- Account settings support password changes and account deletion when the deletion Edge Function is deployed.
- Privacy, terms, cookie, refunds, and legal notice pages clearly mark documents as incomplete rather than presenting placeholders as final policies.

## Required before production launch

1. Define and document the operating country, legal entity name, registered address, tax/VAT ID, and public legal/privacy email.
2. Approve the privacy notice, data categories, purposes, legal bases, retention periods, processor list, and user rights process.
3. Define and implement an auditable guardian-consent workflow for players aged 14 to 17, plus restrictions for minor chat channels.
4. Define public profile fields and restrict exact location and contact information for minors.
5. Define and document the review process for coach, scout, and club credentials; email confirmation alone is not verification.
6. Confirm whether subscriptions or sponsorships are active, including cancellation and refund workflows.
7. Configure one-click unsubscribe for every system or marketing email if email communications are enabled.
8. Apply `sql/07_security_hardening.sql`, if not already applied, then `sql/08_verification_hardening.sql` in the Supabase SQL Editor.
9. Confirm the deletion Edge Function is deployed and test account deletion.
10. Have all legal texts reviewed and approved by a qualified professional before publication.

## Supabase migration order

For a clean database, execute migrations in this order:

1. `sql/01_schema.sql`
2. `sql/02_functions.sql`
3. `sql/07_security_hardening.sql`
4. `sql/08_verification_hardening.sql`

The migrations must be verified in the target Supabase project because this repository does not contain project credentials or migration history.
