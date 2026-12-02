# PesaPap Growth Memo: Simplified Sign-up Screen

**To:** Head of Growth  **Data:** 3,000 users in the onboarding experiment (A = current screen, B = simplified screen), transactions 15 Jan to 13 Jun 2026

## Result
The simplified sign-up screen converted better. Group B converted at **13.81%** (215 of 1,557) against **10.46%** for group A (151 of 1,443). That is **+3.34 percentage points, a 32.0% relative lift**. The chi-square test gives p = 0.006, so we reject the hypothesis that the screens perform the same. The 95% confidence interval for the true gain is **+1.0 to +5.7 percentage points** (about +10% to +54% relative).

## Impact
- PesaPap onboards about **750 new users a month** (3,000 sign-ups in Jan to Apr).
- At the measured lift that is about **25 extra converted users a month**, in a plausible range of **8 to 43**.
- **Illustrative value:** if an extra converted user is worth as much as the average active user (KES 4,034 of payment value over the data window), 25 extra users add about **KES 101,000 of payment value per monthly sign-up cohort** (range KES 31,000 to 172,000). This is payment value (GPV), not PesaPap revenue, and it rests on an assumption the data cannot confirm (see Caveats).

## Recommendation
**Roll out the simplified sign-up screen to all new users.** The gain is statistically clear, the change is a simpler screen rather than a costly product, and even the low end of the interval is positive. Roll out in stages and keep a small holdout on the old screen for the first two weeks. Track conversion and 30-day activation (currently 54.6% of users transact within 30 days of signing up), and stop the rollout if conversion falls back toward the old rate.

## Caveats
1. **Group sizes were slightly uneven** (1,443 vs 1,557, p = 0.037 against a 50/50 split). Groups matched well on county, channel and signup date, so I do not think this changes the result, but the team that assigned users should check how it was done.
2. **"Converted" is not defined in the data, and it is not linked to transactions.** Converted users did not transact more than others (KES 3,439 vs 3,682 average, not significant), so the KES figure above is an assumption, not a measured effect.
3. **The true lift may be smaller than 32%.** The interval is wide, and observed lifts from a single test tend to be overstated.
4. **31% of transactions (3,737, covering 1,749 users) were dated before the user's signup date.** I excluded them from all KPIs. The source of the date error should be fixed.
5. **Short window, one test.** Results come from one experiment over about four months, with no cost data and no check for a novelty effect.
