# UID-only identity; no auto-merge

**Patients** are matched only by **UID**. If the same person appears once under an email-based UID and later under a HIN-based UID, two records are created. Migration does not attempt fuzzy merge across identity schemes; that trade-off is accepted in favor of simple, idempotent imports.
