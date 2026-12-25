# Intake Questions

Ask in rounds, each question with options and a marked recommendation. Write every answer into the spec. Stop only when no question is open.

## 1. Purpose
- Who uses it, how many, on which devices? Literacy and language of users?
- One sentence mission. What does success look like in numbers?
- Which UI language(s)? RTL needed?
- Is there a mobile app? (Options: no mobile app (web works on phones), iOS app with Expo, iOS and Android later. Karkhana builds and tests iOS today; Android is planned.) If yes: which roles use it, which screens, which flows must be tested on phones?

## 2. Roles
- List every role. Who creates each role's accounts (self signup, admin, bulk Excel)?
- Login identifier: phone, email or username? Password rules? Forgot password flow?
- Can a higher role "log in as" a lower one? Is it logged?
- Password export or one-time reset link? (Recommend reset link: Bcrypt hashes cannot be exported.)

## 3. Ownership and scope
- For each entity: who owns it, when is ownership set, can it move?
- What does each role see: all, own, assigned region/district/team?
- Can one account cover many scopes? Can one scope have many accounts?

## 4. Entities
- For each entity: fields, required fields, unique fields, formats.
- Created singly or in bulk? For bulk: exact Excel columns, sample rows.
- Bulk upload with one bad row: fail entirely or skip the row? (Recommend fail entirely with a row-level error list.)
- Edit inline or in a dialog? Delete hard or soft? What cascades (files, children)?
- Export to Excel: which columns?

## 5. Workflows and approvals
- Draw each status flow: draft, pending, approved, rejected, done.
- Who approves at each step? Individually and in bulk? Remarks mandatory on reject?
- What happens on reject: edit and resubmit, does it reset the chain?
- What blocks a delete or an edit (for example a child record exists)?

## 6. Files and media
- Which uploads, which mime types, max size, private or public?
- Captured from camera in the web app, or picked from gallery?
- Location capture needed? What if permission is denied?

## 7. Dashboards and reports
- Metrics per role, their scope, filters and defaults.
- Generated documents (certificate, invoice, report): exact fields, signatures, logo.

## 8. Edge cases
- Empty states, duplicates, very large lists, two people editing the same record.
- Dates, time zones and formats. Phone number format and uniqueness.
- What must never happen (data leak between scopes, double approval)?

## 9. Delivery
- Sibling reference project for UI/UX and structure?
- Lite mode (v1 + v2) or full (v1 + v2 + v3)?
- Git repo name, AI co-author trailer yes or never?
- Demo data: which story should the recording tell, start to end?
- With a mobile app: how many phones should test it (quick 3, standard 6 (Recommended), full 12, devices: every device type)?
