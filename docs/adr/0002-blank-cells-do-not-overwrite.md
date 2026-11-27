# Blank cells do not overwrite

On re-import of an existing **Patient** (same **UID**), blank or invalid CSV cells never clear or replace stored scalar fields. A new valid non-blank value does overwrite the stored scalar, and that overwrite is recorded as a warning on the **Migration Result** so reviewers can see unexpected changes.
