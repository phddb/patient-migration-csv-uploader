# Minitest for migration coverage

Tests use Rails’ default Minitest stack: unit coverage for **UID**/normalization, integration coverage for CSV import (including idempotent re-run and multi-contact append) on Postgres, plus a smoke request/system path through upload → job → **Migration Result** / **Patient** UI. Skipping RSpec/FactoryBot keeps the take-home dependency surface small.
