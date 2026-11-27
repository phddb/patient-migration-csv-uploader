# Per-row migration transactions

Each CSV data row runs in its own database transaction. Earlier accepted **Patients** stay committed if a later row fails, and unexpected row-level failures are recorded against that row on the **Migration Result** instead of aborting the whole file. Re-runs stay safe via **UID** and normalized contact matching.
