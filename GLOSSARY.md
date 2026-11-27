# Patient Demographics Migration

Domain language for migrating clinic patient demographics from CSV into Ava’s system.

## Language

**Patient**:
A person whose demographics are stored in the system after a **Data Migration**, including scalar identity/demographics (names, **HIN**, **HIP**, date of birth, **Sex**) and multi-valued emails, phones, and addresses.
_Avoid_: Record, row, contact

**UID**:
The stable unique key for a **Patient**, derived from the best available identifying fields on a CSV row (HIN+HIP when valid, otherwise email, phone, or date of birth plus name).
_Avoid_: ID, primary key, external id

**Health Identifier Number (HIN)**:
The patient’s health-card number as supplied by the clinic. Blank or the sentinel `unknown` (case-insensitive) is treated as missing.
_Avoid_: Health number, PHN, MRN

**Health Identifier Province (HIP)**:
The Canadian province/territory of origin for the **HIN**, always stored and compared as a normalized two-letter code (e.g. `Alberta` → `AB`).
_Avoid_: Province, province of origin, health province

**Data Migration**:
One run of importing a clinic CSV of patient demographics into the database.
_Avoid_: Upload, import job, sync

**Migration Result**:
The reviewable outcome of a **Data Migration**, including the source CSV filename and any rejected rows or warnings.
_Avoid_: Import report, job status

**Warning**:
A non-fatal issue on a CSV row during a **Data Migration** (invalid field skipped, or a valid value overwriting an existing scalar) that is recorded on the **Migration Result** without rejecting the row.
_Avoid_: Error, notice, log line

**Preferred**:
The single email, phone, or address currently treated as the default for a **Patient** among that type; the first successfully stored value of the type becomes **Preferred** and later imports do not reassign it.
_Avoid_: Primary, default, main

**Sex**:
A **Patient** demographic stored as one of `M`, `F`, `NB`, `U`, or `null`, where `U` means intentionally unspecified and `null` means absent/unrecognized in the source row.
_Avoid_: Gender, sex/gender

**Rejection**:
A CSV row that cannot form a **UID** (no valid HIN/HIP, email, phone, or date of birth) and is therefore not imported; recorded on the **Migration Result**.
_Avoid_: Failed row, skipped row, error row

**Migration Issue**:
One **Rejection** or **Warning** tied to a specific CSV row within a **Migration Result**.
_Avoid_: Log entry, problem, anomaly
