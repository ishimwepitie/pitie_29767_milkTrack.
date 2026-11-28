# Phase V - PL/SQL Development

**Student:** ISHIMWE Pitie | **ID:** 29767 | **Group:** B | **Project:** MilkTrack (Dairy Milk Collection and Quality Monitoring System)
**PDB:** b_29767_pitie_milktrack_db | **Schema:** pitie_admin

## Objects planned

| Type | Name | Task |
|---|---|---|
| Procedure | sp_register_farmer | Adds a farmer; cleans the phone number (IN OUT), returns the new id (OUT). |
| Procedure | sp_register_delivery | Records a milk delivery as PENDING; returns the delivery id (OUT). |
| Procedure | sp_record_quality_test | Saves a quality test, sets the grade (OUT) and ACCEPTED/REJECTED status in one transaction. |
| Procedure | sp_process_payment | Pays one accepted delivery; returns the amount (OUT). |
| Function | fn_is_valid_phone | Validation: is a phone number acceptable? |
| Function | fn_get_rate | Lookup: price per litre of a grade on a date. |
| Function | fn_derive_grade | Calculation: grade from the test results. |
| Function | fn_calc_payment | Calculation: amount owed for a delivery. |
| Package | pkg_milktrack_ops | Groups the batch payment procedure (explicit cursor, BULK COLLECT, FORALL) with a private helper. |
| Analytics | 4 window-function queries | Ranking, previous-row comparison, running total, quartiles. |

## Design questions

**1. Business problem and why in the database.**
Registering a farmer, recording a delivery, grading a test and paying a farmer are the daily tasks of a collection centre. The rules (litres limit, grade, price, no payment for rejected milk) must be the same for every user and every application, so they live in the database. This also keeps the grade, status and payment changes of one delivery in one transaction, and avoids sending many rows to an application to process them.

**2. Surviving column changes.**
Variables and parameters use `%TYPE` (for example `farmers.phone%TYPE`) and row variables use `%ROWTYPE`. If a column's type or size changes, the code adapts after recompilation without editing.

**3. Values that may change.**
Prices are not written in the code: they are read from PAYMENT_RATES, so a new price is only a new row. Grade thresholds (pH range, minimum good tests) and the maximum litres are named constants in the package specification, so one place changes them. Rejected status and phone length are not scattered in the code either.

**4. Oracle errors and user messages.**
Each subprogram catches the errors it can cause and raises a clear message with `RAISE_APPLICATION_ERROR` (-20001 to -20010):
NO_DATA_FOUND (unknown farmer, centre, delivery or rate) -> "Delivery 99 does not exist";
DUP_VAL_ON_INDEX (duplicate phone, second test or second payment) -> "Phone already registered";
ORA-02291 (missing parent) and ORA-02290 (check constraint, such as litres or pH out of range) -> a message naming the rule;
user-defined exceptions (`e_invalid_phone`, `e_not_accepted`, `e_already_paid`) for business rules. A final `WHEN OTHERS` re-raises with the Oracle error text so nothing is hidden.

**5. Where COMMIT happens.**
Procedures do not commit. The calling program (or test script) commits, because it knows when the whole unit of work is finished, and several procedures can then succeed or fail together. Procedures use SAVEPOINT and ROLLBACK TO the savepoint on error so a half-done step never remains. The batch payment procedure commits per batch only when called with the commit option.

**6. Window functions: meaning and decisions.**
- RANK of farmers by litres inside each centre: shows the best suppliers per centre; decision: who to reward or contact first.
- LAG of daily litres: compares each day with the previous day; decision: spot sudden drops in collection.
- Running total (SUM OVER ORDER BY date) of litres per centre: shows progress over time; decision: planning transport and capacity.
- NTILE(4) of farmers by total payments: groups farmers into quartiles; decision: which farmers are top contributors and which need support.

**7. Proof that objects compiled.**
After creating everything, the script `00_compile_check.sql` queries `USER_OBJECTS` (status must be VALID for every object) and `USER_ERRORS` (must return no rows). A screenshot is kept.

**8. Naming convention.**
Procedures `sp_`, functions `fn_`, packages `pkg_`, cursors `cur_`, exceptions `e_`, parameters `p_`, local variables `v_`, constants `c_`, all lowercase with underscores. A convention makes the scope of a name obvious, avoids clashes with column names (a parameter named like a column breaks queries) and lets the team read any script quickly.

## Testing questions
Answered in `tests/` with a results table (test, input, expected, actual, PASS/FAIL), one block each for normal, edge-case and invalid inputs, and a rollback proof showing counts before and after a failed transaction.
