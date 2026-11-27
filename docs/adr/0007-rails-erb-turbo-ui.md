# Rails ERB + Turbo UI (no React)

The app is server-rendered Rails with Hotwire/Turbo: upload a CSV, browse **Migration Results** (index + show with status/rejects/warnings), and browse **Patients** (read-only index + show: scalars, preferred contact summary on index, full emails/phones/addresses on show). Keeping React out reduces moving parts for a take-home while still supporting async migration feedback via Turbo. No authentication for this assignment.
