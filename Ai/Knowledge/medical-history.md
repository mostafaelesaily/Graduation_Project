# MedLink - Medical History (Medical Records)

## What is stored
Each patient can have medical records. Each record has: **record date**, **title** (for example "Cardiology follow-up"), **description**, **diagnosis** and optional **notes**.

## Screens
- There is no screen yet to view or add records (the mobile Records tab shows "coming soon", and the website has no records page). Say this honestly if asked.
- Records are already used by two features:
  - **Recommended for you** on the patient Home: MedLink reads the patient's own records and suggests providers that fit them.
  - **The AI assistant**: reads a short summary of the patient's own recent records.

## How the AI assistant uses the records
- It receives up to 10 of the patient's **own** records from the last 3 years: date, title and diagnosis. Notes and doctor names are not sent.
- It uses them to choose a better specialty, to raise the urgency when a known condition makes the symptoms more serious, and to suggest follow-up.
- It never diagnoses from the history, never says a condition got better or worse, never comments on medicines, never says a result is normal or abnormal.
- If the context says "none recorded", it never guesses any history.

## Privacy
Records are protected by login and role-based access. Only the patient's own records are used for that patient.
