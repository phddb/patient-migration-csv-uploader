# Migration issues as child records

Each **Migration Result** owns many **Migration Issue** rows (`row_number`, `severity` rejection|warning, `message`, optional `raw_payload`) plus summary counts and the source `csv_filename`. A normalized table makes rejects/warnings easy to list and filter in the UI, versus stuffing everything into a JSON column.
