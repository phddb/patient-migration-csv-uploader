# Sex allows M, F, NB, U, and null

CSV `sex` is mapped case-insensitively to `M`, `F`, `NB`, or `U`. Blank becomes `null` (unintentionally unspecified, distinct from intentional `U`). Unrecognized tokens warn and store `null` without rejecting the row. This preserves intent when clinics mark unspecified explicitly, at the cost of a wider domain than a simple binary/X model.
