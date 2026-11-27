# Solid Queue for async migrations

**Data Migration** processing runs in Active Job via Solid Queue so the upload request returns immediately and the UI can show **Migration Result** progress without blocking. Solid Queue is DB-backed (no Redis), which keeps the stack Rails-centric. Dev/test use the same queue backend as production so async behavior is realistic.
