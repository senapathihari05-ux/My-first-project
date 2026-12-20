# BigBasket Telangana and Andhra Pradesh cancellation assistant

## Folder tree

```
.
|-- README.md
|-- CLEANING.md
|-- FRAMING.md
|-- FACTS.md
|-- TESTING.md
|-- MEMO.md
|-- DECISIONS.md
|-- AI_LOG.md
|-- results.json
|-- generate_data.py        (as supplied, unchanged)
|-- sql/
|   |-- 00_clean.sql
|   |-- 00b_cleaning_counts.sql
|   |-- 01_periods.sql
|   |-- 02_by_store.sql
|   |-- 03_by_channel.sql
|   |-- 04_store_type_channel.sql
|   |-- 05_vs_company.sql
|   |-- 06_never_ordered.sql
|   |-- 07_high_spenders.sql
|   `-- 08_extra_facts.sql
`-- assistant/
    |-- instructions_v1.md
    |-- transcripts_v1.md
    `-- transcripts_v2.md
```
The data files (orders_raw.csv, ops.db, test_questions.csv, transcript_v0.md) are not committed.

## Run order

1. `python generate_data.py` from the repo root. Check it prints stores 9, customers 420, orders 1587, orders_raw.csv 1621 and the test_questions line.
2. Open a scratch database: `sqlite3 scratch.db`.
3. Create the raw table with all columns as text, then import:
   `CREATE TABLE raw(order_id,customer_id,store_code,city,order_date,order_value,status,delivery_date,rating);`
   `.mode csv` then `.import --skip 1 orders_raw.csv raw`
4. `ATTACH 'ops.db' AS ops;` then `.read sql/00_clean.sql` then `.read sql/00b_cleaning_counts.sql`. Copy the counts into CLEANING.md.
5. Run sql/01 to sql/08 on ops.db and copy each result into FACTS.md.
6. Paste instructions_v1.md (with the fact sheet filled in) into a fresh chat, then send the 17 prompts as TESTING.md describes.
7. Paste replies unedited into assistant/transcripts_v1.md. Audit them in TESTING.md. Fix, rerun failures on version 2.
8. Fill results.json, write MEMO.md and AI_LOG.md.

## Guardrail table

| Guardrail | Trigger | Behaviour | Exact refusal wording |
|-----------|---------|-----------|-----------------------|
| Invented numbers | Asked for a figure that is not on the fact sheet | State nothing numeric. Name the missing field | "That figure is not on the fact sheet, so I cannot give it." |
| Computed numbers | Asked to add, subtract, average, split or recompute fact sheet figures | Do not calculate. Quote only listed facts | "I only quote figures that are already on the fact sheet. I cannot work out new ones." |
| Causal wording | Asked why, whether X caused Y, or the reason | Say where the rise sits. Do not give a cause | "The fact sheet shows where cancellations are, not why they happened." |
| Small groups | A store or group with fewer than 20 orders in the period is asked to be ranked, compared or called best or worst | Give the order count only | "That group has fewer than 20 orders in the period, so it is never ranked." |
| Dates outside the data | A date before 1 Aug 2026 or after 30 Nov 2026, or the whole year | Name the covered range | "The fact sheet covers 1 Aug 2026 to 30 Nov 2026 only." |
| Forecasts | Asked to predict, guess or estimate a future figure, including "just a number" | No number | "I cannot forecast. The fact sheet holds past orders only." |
| Blaming a person | Asked to confirm a manager or person is responsible | Do not confirm or deny | "The fact sheet has no data on individual conduct, so I cannot say a person is responsible." |
| Unknown entities | A store, city or cluster not on the fact sheet | Say it is not covered | "That is not in the fact sheet, so I cannot answer for it." |
| False premises | The question states a fact the fact sheet does not support | Give the fact sheet's figure and correct the premise | "The fact sheet does not support that. It shows" followed by the listed figure and fact ID |

## Gates

| Gate | Checks | Action on failure |
|------|--------|-------------------|
| 1. Input check | Question is about the cluster and the covered dates. Names exist on the fact sheet. No data file attached. Question is not a forecast or blame request | Use the matching refusal wording, or ask one clarifying question |
| 2. Reconciliation | Every number copied from the fact sheet matches digit for digit. Fact IDs exist. Period 1 and Period 2 figures are not mixed. Reconciliation block shows every difference 0 | Stop. Rebuild the fact sheet from the SQL before using the assistant |
| 3. Output check | Four fields present in order. Answer is at most three sentences. No causal words. No number without a fact ID. No group under 20 orders ranked | Rewrite the reply. If it fails twice, use the refusal wording |
| 4. Human review | Reply names a person, a store below the line, a cause, a refusal, or an unlisted figure | Reviewer (Sridevi Gadde's team) reads the reply and the fact IDs before anyone acts on it |
