# Active Storage for uploaded CSVs

Each **Migration Result** has an Active Storage attachment for the uploaded CSV. The web request only creates the result, attaches the file, and enqueues the job; the worker reads the attachment. That decouples upload from processing and keeps the original file available for debugging, using local disk in dev/test.
