# Postgres for persistence

All environments use PostgreSQL via the `pg` gem. That matches the usual Ava production database and keeps Solid Queue, uniqueness constraints on **UID**, and test behavior aligned with how the app would run for real clinics.
