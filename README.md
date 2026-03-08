# Diabetes Dynamic Triage (Hackathon Prototype)

Mobile-first patient check-ins + a clinician-facing triage dashboard to move diabetes care from calendar-based follow-ups to need-based scheduling.

This is a Rails 8.1 + Hotwire (Turbo) prototype solving for the Accurx challenge.

## What The App Does

### Patient side
- **Daily Check-In** (`/daily-check-in`)
  - Patient logs glucose, BP, weight, symptoms, notes.
  - Submission is Turbo-powered and immediately updates the page.
  - After saving, the app runs clinician-side triage for that patient (creating/updating alerts for clinicians).

- **Scheduling Hub** (`/scheduling-hub`)
  - Shows upcoming appointment(s).
  - If a clinician has offered an earlier review, shows a simple banner: "You're eligible for an earlier appointment slot. Book now."
  - Booking is not implemented in-app; it redirects to a Calendly link.

### Clinician side (desktop-first)
- **Clinician Dashboard** (`/clinician`)
  - Shows open alerts grouped into:
    - **Critical alerts**: severe warning signs (example triggers: chest pain, shortness of breath, consecutive extreme hyperglycaemia).
    - **High priority**: likely needs earlier review.
    - **Schedule optimisation**: stable enough that cancelling an upcoming appointment could free a slot.
  - Each alert row includes:
    - recommended action buttons (offer earlier slot, cancel next appt, resolve, dismiss)
    - a **"See more"** disclosure with the AI summary + latest check-in snapshot
    - a **"View patient data"** link to a placeholder patient page (page content intentionally not implemented).

## Local Setup

### Prereqs
- Ruby `3.4.4` (see `.ruby-version`)
- Bundler
- PostgreSQL (local install or Docker)

The app uses the `pg` gem, so you may also need libpq headers installed:
- macOS (Homebrew): `brew install libpq`
- Debian/Ubuntu: `sudo apt-get install libpq-dev`

### Install
```sh
bundle install
```

### Database
```sh
bin/rails db:setup
```

This creates the database, runs migrations, and seeds demo users + demo data.

If you don't have Postgres installed locally, you can run it via Docker:
```sh
docker compose up -d postgres
```

If you're running Postgres via Docker, you can set:
```sh
export POSTGRES_HOST=127.0.0.1
export POSTGRES_PORT=5432
export POSTGRES_USER=postgres
export POSTGRES_PASSWORD=postgres
```

### Run
```sh
bin/dev
```

Then open:
- Patient: `http://localhost:3000/daily-check-in`
- Clinician: `http://localhost:3000/clinician`

## Configuration

### Calendly redirect (optional)
The "Book now" button redirects to an external URL set via:
- `CALENDLY_EARLY_APPOINTMENT_URL`

Example:
```sh
export CALENDLY_EARLY_APPOINTMENT_URL="https://calendly.com/your-org/early-diabetes-review"
bin/dev
```

Note: `.env.example` is provided for convenience, but this app does not auto-load a `.env` file unless you use your own tooling (direnv, shell profile exports, etc.).

## How To Use (Demo Flow)

1. Go to `/daily-check-in`, pick a patient from the dropdown, and submit a check-in.
2. Go to `/clinician` and click **Refresh alerts** (or just reload).
3. In an alert row, expand **See more** to view the AI summary + latest check-in.
4. Click **Offer earlier slot** on a patient.
5. Switch back to that patient and open `/scheduling-hub` to see the eligibility banner.
6. Click **Book now** to redirect to Calendly (requires `CALENDLY_EARLY_APPOINTMENT_URL`).

## Seeded Demo Users (No Auth)

The app does not implement authentication (hackathon prototype). Seeds create:
- Clinician: `clinician@demo.local` (Dr. Priya Shah)
- Patients:
  - `jane@demo.local` (extreme hypoglycaemia example)
  - `aisha@demo.local` (consecutive extreme hyperglycaemia example)
  - `grace@demo.local` (high-risk example)
  - `tom@demo.local` (stable example)
  - `sam@demo.local` (schedule optimisation example)

To refresh demo data later:
```sh
bin/rails db:seed
```

## Notes / Limitations
- The triage logic is a rules-based stub located in `app/services/smart_scheduling/`.
- "View patient data" page exists only as a placeholder for demo navigation.
