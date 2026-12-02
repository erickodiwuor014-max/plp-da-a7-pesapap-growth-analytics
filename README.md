# PesaPap Growth Analytics: SQL, KPIs and an Onboarding Experiment

Growth analysis for **PesaPap**, a Kenyan digital-payments start-up. The project builds a KPI scorecard, answers business questions in SQL, segments users with RFM, tracks cohort retention, and tests whether a simplified sign-up screen should be rolled out.

## Headline recommendation
**Roll out the simplified sign-up screen to all new users.** Group B converted at 13.81% against 10.46% for group A: **+3.34 percentage points (+32.0% relative)**, chi-square p = 0.006, 95% CI +1.0 to +5.7 percentage points. At about 750 sign-ups a month that is roughly 25 extra converted users a month (range 8 to 43). Roll out in stages with a short holdout and watch conversion and 30-day activation. Full memo: [`reports/growth_memo.md`](reports/growth_memo.md).

## Data validation finding
31.1% of transactions (3,737 of 12,000, covering 1,749 users and 31.4% of value) are dated **before the user's signup date**. They are excluded from all KPIs through the `valid_txns` view and stay untouched in the raw table. Reasoning and a raw-vs-clean sensitivity table are in the notebook.

## Repository contents
| Path | Purpose |
|---|---|
| `generate_data.py` | PesaPap data generator (seed 77), unchanged from the assignment |
| `sql/queries.sql` | Clean-data view, validation query and questions a–h, each with its business question as a comment |
| `pesapap_analysis.ipynb` | Builds `pesapap.db`, runs every query, KPI scorecard and metric dictionary, RFM, cohort retention, experiment analysis |
| `reports/growth_memo.md` | One-page memo: Result, Impact, Recommendation, Caveats |
| `requirements.txt` | Python libraries |
| `.gitignore` | Excludes `*.db` and the generated CSV files |

## Tables
**`users`** (3,000 rows): one row per registered user.
- `user_id` **PK**
- `signup_date`, `county`, `acquisition_channel`

**`transactions`** (12,000 rows): one row per payment.
- `txn_id` **PK**
- `user_id` **FK → users.user_id**
- `txn_date`, `product`, `amount` (KES)

**`experiment`** (3,000 rows): one row per user in the onboarding test.
- `user_id` **PK and FK → users.user_id**
- `group` (A = current screen, B = simplified screen), `converted` (0/1)

Derived view: **`valid_txns`** holds transactions dated on or after the user's signup date.

## SQL questions
| ID | Business question |
|---|---|
| validation | How many transactions are dated before signup, and how much value is affected? |
| a | Headline totals: value, transactions, active users, average ticket |
| b | Which products drive the business? |
| c | How do counties compare on activation and value? |
| d | Which acquisition channels bring the most valuable users? |
| e | Which users never transacted, by channel? |
| f | Conversion rate by experiment group |
| g | Monthly value trend with month-on-month growth (CTE, CASE WHEN, LAG) |
| h | Product growth by month (CTE, CASE WHEN, LAG partitioned by product) |

The assignment brief did not list the wording of questions a–h, so I wrote them to cover the KPIs, segmentation and experiment the scenario asks for.

## How to run
```bash
git clone https://github.com/erickodiwuor014-max/plp-da-a7-pesapap-growth-analytics.git
cd plp-da-a7-pesapap-growth-analytics
pip install -r requirements.txt
python generate_data.py          # creates users.csv, transactions.csv, experiment.csv
jupyter notebook pesapap_analysis.ipynb   # Kernel > Restart & Run All
```
The notebook creates the CSVs itself if they are missing, builds `pesapap.db`, and runs every query in `sql/queries.sql` through `pd.read_sql`. It also runs in Google Colab: the first cell clones the repo.

## Key results
- 8,263 valid transactions, 2,716 active users, KES 10.96M payment value (GPV, not revenue)
- Activation 90.5%, 30-day activation 54.6%, repeat-user rate 79.7%
- Send Money is the largest product (34.9% of value)
- Champions are 20.3% of active users and 32.3% of value; At Risk users (11.4%) are the best win-back target
- Cohort retention is about 52–58% in complete months; cells in the partial month of June are flagged

## Limitations
- Group sizes in the experiment were slightly uneven (p = 0.037 against 50/50).
- Conversion is not linked to transactions in the data, so KES impact is illustrative.
- Month-on-month growth is partly mechanical, because only post-signup transactions are counted and users joined through April.
- January and June are partial months and are flagged.
