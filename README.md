# CSV Upload / Patient Migration

Rails app that uploads a clinic patient-demographics CSV, migrates rows into Postgres asynchronously (Solid Queue), and shows **Migration Results** plus **Patients**.

Design decisions live in `GLOSSARY.md` and `docs/adr/`.

## Setup

1. PostgreSQL running locally (Postgres.app is fine).
2. Ruby 3.2+ / Rails 7.2.

```bash
bundle install
bin/rails db:prepare
```

## Run

In two terminals:

```bash
bin/rails server
bin/jobs
```

Open http://localhost:3000, upload  
`docs/Health For You Clinic Patient Demographics - patient_demographics.csv`.

## Tests

```bash
bin/rails test
```

## Notes

- Patient **UID** prefers `hin-{HIN}_{HIP}`; otherwise email → phone → DOB (see ADR 0001).
- Invalid email/phone/DOB fields warn and are skipped; rows with no identity path are rejected.
- Re-running the same CSV is idempotent for patients and contact details.
