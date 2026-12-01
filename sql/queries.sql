-- =====================================================================
-- PesaPap growth analytics: SQL queries (SQLite)
-- Database: pesapap.db  (tables: users, transactions, experiment)
-- Each block starts with "-- ### <id>" so the notebook can run it by name.
-- =====================================================================


-- ### setup_view
-- Setup (not a question): a clean view of transactions that happened ON or AFTER
-- the user's signup date. A transaction cannot precede the account it belongs to,
-- so rows that do are excluded from every KPI below (see the validation query).
DROP VIEW IF EXISTS valid_txns;
CREATE VIEW valid_txns AS
SELECT t.txn_id, t.user_id, t.txn_date, t.product, t.amount
FROM transactions AS t
JOIN users AS u
  ON u.user_id = t.user_id
WHERE t.txn_date >= u.signup_date;


-- ### validation
-- Business question: Can we trust the dates? How many transactions are dated before
-- the user signed up (or belong to a user that does not exist), and how much value is affected?
SELECT
    COUNT(*)                                                           AS total_txns,
    SUM(CASE WHEN u.user_id IS NULL THEN 1 ELSE 0 END)                 AS orphan_txns,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)        AS txns_before_signup,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                               AS pct_txns_affected,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date
                        THEN t.user_id END)                            AS users_affected,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date
                           THEN t.amount ELSE 0 END)
          / SUM(t.amount), 1)                                          AS pct_value_affected
FROM transactions AS t
LEFT JOIN users AS u
  ON u.user_id = t.user_id;


-- ### a
-- Business question (a): What are PesaPap's headline numbers: total value processed (GPV),
-- number of transactions, active users, average transaction value and transactions per active user?
SELECT
    COUNT(*)                                       AS total_txns,
    COUNT(DISTINCT vt.user_id)                     AS active_users,
    ROUND(SUM(vt.amount), 0)                       AS total_value_kes,
    ROUND(AVG(vt.amount), 0)                       AS avg_txn_value_kes,
    ROUND(1.0 * COUNT(*) / COUNT(DISTINCT vt.user_id), 2) AS txns_per_active_user
FROM valid_txns AS vt;


-- ### b
-- Business question (b): Which products drive the business? Transactions, value, share of
-- total value and average ticket size by product.
SELECT
    vt.product,
    COUNT(*)                                                         AS txns,
    ROUND(SUM(vt.amount), 0)                                         AS value_kes,
    ROUND(100.0 * SUM(vt.amount) / (SELECT SUM(amount) FROM valid_txns), 1) AS pct_of_value,
    ROUND(AVG(vt.amount), 0)                                         AS avg_txn_value_kes
FROM valid_txns AS vt
GROUP BY vt.product
ORDER BY value_kes DESC;


-- ### c
-- Business question (c): How do the five counties compare on users, activation (share of users
-- with at least one valid transaction), value and value per active user?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id)                                        AS users,
    COUNT(DISTINCT vt.user_id)                                       AS active_users,
    ROUND(100.0 * COUNT(DISTINCT vt.user_id) / COUNT(DISTINCT u.user_id), 1) AS activation_pct,
    ROUND(COALESCE(SUM(vt.amount), 0), 0)                            AS value_kes,
    ROUND(SUM(vt.amount) / COUNT(DISTINCT vt.user_id), 0)            AS value_per_active_user_kes
FROM users AS u
LEFT JOIN valid_txns AS vt
  ON vt.user_id = u.user_id
GROUP BY u.county
ORDER BY value_kes DESC;


-- ### d
-- Business question (d): Which acquisition channels bring the most valuable users?
-- Users, activation, value per active user and a rank by value per active user.
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id)                                        AS users,
    COUNT(DISTINCT vt.user_id)                                       AS active_users,
    ROUND(100.0 * COUNT(DISTINCT vt.user_id) / COUNT(DISTINCT u.user_id), 1) AS activation_pct,
    ROUND(SUM(vt.amount), 0)                                         AS value_kes,
    ROUND(SUM(vt.amount) / COUNT(DISTINCT vt.user_id), 0)            AS value_per_active_user_kes,
    RANK() OVER (ORDER BY SUM(vt.amount) / COUNT(DISTINCT vt.user_id) DESC) AS value_rank
FROM users AS u
LEFT JOIN valid_txns AS vt
  ON vt.user_id = u.user_id
GROUP BY u.acquisition_channel
ORDER BY value_rank;


-- ### e
-- Business question (e): How many registered users have never made a valid transaction,
-- and which channels do they come from?
SELECT
    u.acquisition_channel,
    COUNT(*)                                                         AS never_transacted_users,
    ROUND(100.0 * COUNT(*) /
          (SELECT COUNT(*) FROM users u2
           WHERE u2.acquisition_channel = u.acquisition_channel), 1) AS pct_of_channel_users
FROM users AS u
LEFT JOIN valid_txns AS vt
  ON vt.user_id = u.user_id
WHERE vt.txn_id IS NULL
GROUP BY u.acquisition_channel
ORDER BY never_transacted_users DESC;


-- ### f
-- Business question (f): In the onboarding experiment, what is the conversion rate of each group
-- (A = current sign-up screen, B = simplified screen)?
SELECT
    e."group"                                        AS experiment_group,
    COUNT(*)                                         AS users,
    SUM(e.converted)                                 AS converted_users,
    ROUND(100.0 * SUM(e.converted) / COUNT(*), 2)    AS conversion_rate_pct
FROM experiment AS e
GROUP BY e."group"
ORDER BY e."group";


-- ### g
-- Business question (g): How is monthly transaction value trending? Month-on-month growth
-- using LAG, with a flag for months that are only partly covered by the data.
WITH monthly AS (
    SELECT
        strftime('%Y-%m', vt.txn_date)               AS month,
        COUNT(*)                                     AS txns,
        COUNT(DISTINCT vt.user_id)                   AS active_users,
        ROUND(SUM(vt.amount), 0)                     AS value_kes,
        COUNT(DISTINCT vt.txn_date)                  AS days_with_data,
        CAST(strftime('%d', date(strftime('%Y-%m', vt.txn_date) || '-01',
                                 '+1 month', '-1 day')) AS INTEGER) AS days_in_month
    FROM valid_txns AS vt
    GROUP BY strftime('%Y-%m', vt.txn_date)
)
SELECT
    m.month,
    m.txns,
    m.active_users,
    m.value_kes,
    LAG(m.value_kes) OVER (ORDER BY m.month)         AS prev_month_value_kes,
    ROUND(100.0 * (m.value_kes - LAG(m.value_kes) OVER (ORDER BY m.month))
          / LAG(m.value_kes) OVER (ORDER BY m.month), 1) AS mom_growth_pct,
    CASE WHEN m.days_with_data < m.days_in_month
         THEN 'PARTIAL MONTH' ELSE 'full month' END  AS coverage_flag
FROM monthly AS m
ORDER BY m.month;


-- ### h
-- Business question (h): Which products are growing or shrinking month on month?
-- LAG partitioned by product, with a growth label.
WITH product_month AS (
    SELECT
        strftime('%Y-%m', vt.txn_date)               AS month,
        vt.product,
        ROUND(SUM(vt.amount), 0)                     AS value_kes,
        COUNT(DISTINCT vt.txn_date)                  AS days_with_data,
        CAST(strftime('%d', date(strftime('%Y-%m', vt.txn_date) || '-01',
                                 '+1 month', '-1 day')) AS INTEGER) AS days_in_month
    FROM valid_txns AS vt
    GROUP BY strftime('%Y-%m', vt.txn_date), vt.product
),
with_growth AS (
    SELECT
        pm.*,
        LAG(pm.value_kes) OVER (PARTITION BY pm.product ORDER BY pm.month) AS prev_value_kes
    FROM product_month AS pm
)
SELECT
    wg.product,
    wg.month,
    wg.value_kes,
    wg.prev_value_kes,
    ROUND(100.0 * (wg.value_kes - wg.prev_value_kes) / wg.prev_value_kes, 1) AS mom_growth_pct,
    CASE
        WHEN wg.prev_value_kes IS NULL                                  THEN 'first month'
        WHEN wg.days_with_data < wg.days_in_month                       THEN 'partial month'
        WHEN (wg.value_kes - wg.prev_value_kes) / wg.prev_value_kes >  0.05 THEN 'growing'
        WHEN (wg.value_kes - wg.prev_value_kes) / wg.prev_value_kes < -0.05 THEN 'shrinking'
        ELSE 'flat'
    END                                                                  AS trend
FROM with_growth AS wg
ORDER BY wg.product, wg.month;
