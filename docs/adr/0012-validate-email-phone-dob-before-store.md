# Validate email, phone, and DOB before store

Invalid contact/identity fields generate a **Warning** and are not stored (and cannot form a **UID**). Email uses `URI::MailTo::EMAIL_REGEXP` after strip; phone uses `phony_rails` (`default_country_code: 'CA'`, plausible check); DOB must be a real calendar date in strict `YYYY-MM-DD`. This keeps nonsense out of the DB at the cost of a small dependency (`phony_rails`) and rare false rejects.
