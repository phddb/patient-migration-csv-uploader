# CSV Upload / Patient Migration

Rails app that uploads a clinic patient-demographics CSV, migrates rows into Postgres asynchronously, and shows **Migration Results** plus **Patients**.

## How did I make this?

This app was generated agentically using [/grill-with-docs](https://www.aihero.dev/skills-grill-with-docs). /grill-with-docs is a workflow that dialogs with the user to establish project terminology and make design decisions. Settled terminology is documented in [Glossary.md](GLOSSARY.md). Settled design decisions are documented in Architecture Decision Records ([docs/adr](docs/adr/)). 

<details>
<summary>Prompt used for /grill-with-docs</summary>

`/grill-with-docs` Consider the software developer assignment in docs/ and the csv file next to it. Implement this assignment.

Respect the following design decisions. Feel free to add these to ADRs or the Glossary is you deem it appropriate.

**1. To uniquely identify patients, use a database column called UID.** A patient’s UID is constructed as follows:
- If Health Identifier Number (HIN) and Health Identifier Province (HIP) are both valid (not unknown) use “hin-#{HIN}_#{HIP}”. 
- If either HIN or HIP is invalid, use “email-#{first_name}_#{last_name}_#{email}”
- if email is blank/invalid use “phone-#{first_name}_#{last_name}_#{phone}‘”, where phone is a normalized phone number returned by phony
- if the row has no valid HIN/HIP combination, email, phone, or date of birth, reject the row and note ths in the migration result

- Pros: stores HIN-less patients, and does so idempotently if migration is re-run
- Cons: possibility of creating duplicate patient records if patients gives slightly different identifying info to different clincs


**2. Allow patients to have multiple addresses, emails and phone numbers.** If a subsequent row contains a new address, email or phone number for a patient, add it to the patient’s record. Include a “preferred” flag on these columns. Each patient must have one preferred record of each type (if they have any records of that type). By default, the first record received should be flagged as preferred. 
- Pros: handles the case of address / email / phone multiplicity, as might arise, for example, in cases of minors in shared custody
- Cons: this is an edge case which isn’t present in the test data. Although it’s plausible in real life, handling it might be overkill


**3. Each data migration should produce a migration result.** These result records should be viewable in the web app, and should list any rows in the csv that were rejected or generated warnings.
- Pros: allows for human review of migration problems
- Cons: requires extra code and database tables

**4. Validate emails, phone numbers and birth dates.** If any is invalid, generate a warning and do not import the field.
For phone numbers use the phony_rails gem. E.g.
`phony_normalize :phone_number, default_country_code: 'CA’`
`validates_plausible_phone :phone_number`
- Pros: helps to keep nonsense data out of the database
- Cons: introduces library dependency; slight chance of rejecting good numbers if validation methods are buggy

**5. Allow four values in the sex/gender field.** M(ale), F(emale), NB (non-binary)), U(nspecified). Also allow null. (Assumes ‘u’ in the csv means “unspecified”)
- Pros: makes a distinction between intentionally and unintentionally unspecified gender
- Cons: this distinction may not be necessary (FWIW I think Petal’s systems only allowed m/f/x)


**6. On the migration result, store the name of the csv file**
- Pros: keeps a record of where migration data came from, especially if the filename includes the name of the clinic
- Cons: requires a descriptive filename for the data to be useful

**7. Uses Rails only, not Rails+React**
- Pros: fewer technologies means easier to maintain

**8. Make the migration asynchronous by handing off the task to a background worker**
- Pros: allows user to complete other tasks in UI while the migration is running
- Cons: slightly more complex code to maintain

**9. Include tests**

</details>


## Key design decisions

**1. To uniquely identify patients, use a database column called UID.** The UID is constructed from the patient's health insurance number (HIN) and province, but falls back to their email or phone number if the HIN is unknown or invalid. This allows for idempotent import of HIN-less patients, at the cost of occasionally creating duplicate patient records.

**2. Patients may have multiple addresses, emails and phone numbers.** This allows for graceful resolution of conflicts in migration data from different clinics, at the cost of a modest increase in code complexity.

**3. Each migration produces a migration record.** This record stores any warnings or errors raised. It is designed for human review.

**4. Migrations run asynchronously on background threads.** Compared with running synchronously on web threads, this keeps the UI more responsive, avoids timeouts on large files, and allows for greater concurrency. 

For other design decisions, see [docs/adr](docs/adr/).

## Key Features

#### 1. Idempotency

Running the same migration twice doesn't change the database. 

<details open>
<summary>demo</summary>
  
https://github.com/user-attachments/assets/adada669-969d-4e65-93a2-b05b05869271

</details>

#### 2. Support for multiple addresses, emails and phone numbers

For each patient, multiple address, email and phone numbers are permitted. One of each is always marked as "preferred", so Ava knows which to use for communications. 

<details>
<summary>demo</summary>
  
https://github.com/user-attachments/assets/35821840-05d8-4f7c-8101-183c86028eb5

</details>

#### 3. Asynchronous migrations

Migrations run on background threads to keep the UI responsive.

<details>
<summary>demo</summary>
  
https://github.com/user-attachments/assets/017a37c5-ae12-45af-8b09-92cc4fdca738

</details>

## Setup

1. PostgreSQL running locally (Postgres.app is fine).
2. Ruby 3.2+ / Rails 7.2.

```bash
bundle install
bin/rails db:prepare
```

## Run

In two terminals:

```bash
bin/rails server
bin/jobs
```

Open http://localhost:3000, upload  
`docs/Health For You Clinic Patient Demographics - patient_demographics.csv`.

## Tests

```bash
bin/rails test
```

## TODO

- validate health insurance numbers using provincial health authority APIs (e.g., Alberta's [Person Directory](https://www.albertanetcare.ca/learningcentre/Person-Directory.htm))
- add role-based authorization for app/data security
- add rate limiting and size checks on file uploads, to mitigate against denial of service attacks