# Patient UID from best available identity

Patients are uniquely identified by a derived **UID**, not by database id alone. Prefer `hin-{HIN}_{HIP}` when the HIN is present/non-`unknown` and the HIP normalizes to a known Canadian province/territory code; otherwise fall through to email, then phone, then date of birth (each combined with first and last name). This stores HIN-less patients and keeps re-runs idempotent, at the cost of possible duplicates when the same person appears under slightly different identifying info.

Fallback UID pieces are canonicalized before concatenation: names stripped and downcased; email stripped and downcased (and only used if valid); phone Phony-normalized for `CA` (and only used if plausible); date of birth as ISO `YYYY-MM-DD` (and only used if a real date).
