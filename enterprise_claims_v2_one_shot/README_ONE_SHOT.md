# Enterprise Claims V2 — One-shot destructive reset package

## What this does
Running `RUN_RESET_AND_IMPORT.ps1` will:
1. Connect to PostgreSQL database `agentic_ai_db` on localhost:5432 as user `postgres`.
2. **DROP the entire `public` schema with CASCADE** (all tables, views, sequences, functions, and data in that schema).
3. Recreate the original 13-table schema.
4. Import the 13 baseline CSV files included in `csv/existing`.
5. Apply the V2 schema upgrade.
6. Import V2 field configuration, mapping configuration, validation rules, and vehicle/rental snapshots.
7. Print row counts.

This is destructive. It does not drop or recreate the PostgreSQL database itself, roles, or objects in other schemas. It does delete everything in the `public` schema.

## Run it (Windows PowerShell)
1. Extract the ZIP to a folder, for example:
   `E:\prashanth-ai\claim_intake\enterprise_claims_v2_one_shot`
2. Open PowerShell.
3. Run:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   cd "E:\prashanth-ai\claim_intake\enterprise_claims_v2_one_shot"
   .\RUN_RESET_AND_IMPORT.ps1
   ```
4. Read the warning and type exactly `RESET` to proceed.
5. Enter the PostgreSQL password if prompted.
6. Wait for the final row-count output.

## Before running
- Close applications currently writing to this database.
- Make sure `agentic_ai_db` is the intended database.
- If you need a rollback path, take a backup first. Destructive reset cannot be undone without a backup.
- The launcher assumes PostgreSQL 19 is installed at:
  `C:\Program Files\PostgreSQL\19\bin\psql.exe`
  If yours is elsewhere, edit `$Psql` near the top of `RUN_RESET_AND_IMPORT.ps1`.

## Important dataset limitations
The included records are synthetic examples, not validated Hertz production records. The incident, parties, estimates, and financial-transaction CSVs are header-only because the supplied source data did not contain those facts. No fake rows are inserted into those tables. The billing rules are synthetic placeholders and must not be treated as approved legal/business rules.

The vehicle/rental snapshots are derived from the supplied current master records; they are not genuine historical point-in-time snapshots.

## If execution fails
`ON_ERROR_STOP=1` stops at the first SQL/import error. Do not rerun blindly after a partial failure. Because the script begins by dropping `public`, rerunning it will reset the schema again and reload the bundled CSVs. Investigate the first error, correct it, then rerun only if you accept another full reset.
