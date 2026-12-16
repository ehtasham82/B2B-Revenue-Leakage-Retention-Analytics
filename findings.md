A Nearly 3x Distortion in Raw Return Leakage: Raw transactional totals showed a 7.14% cancellation rate (£1.46M). Once we stripped non-product accounting entries (Manual, Bank Charges, AMAZONFEE, POST), true Headline Product Return Rate dropped to 3.65% (£716,462.57). Removing just 2 offsetting bulk-order cancellations (£168,469.60 + £77,183.60 = £245,653.20) dropped recurring Operational Return Rate to 2.43% (£470,809.37).
Exact Outlier Symmetry: Your flag caught 2 sales and 2 returns ($\ge$ £50k), confirming those two massive cancellations net to £0.00 against Headline Net Product Revenue (£18,927,399.07), while still distorting monthly gross demand and return rates if left unflagged.
True Unattributed Guest Exposure: Guest revenue refined from 15.15% (raw) to 13.57% (£2,568,806.36 of Net Product Revenue) because many non-product fee rows also lacked a Customer ID.



**Your View 1 (`vw_monthly_net_revenue`) output just unlocked 4 concrete, resume-ready business findings—save these numbers into `docs/findings.md` right now so View 1 is permanently locked and you never have to re-run it.**

---

### 1. What Your 25-Month Output Just Proved (Save to `docs/findings.md`)

1. **Two Single Orders Masked Baseline Return Health (Headline vs. Adjusted):**
* Across 23 of the 25 months, `headline_return_rate_pct` and `adjusted_return_rate_pct` are **100% identical** (typically `1.2%–3.8%`).
* **The Two Distortions:**
* **`2011-01`:** Headline return rate spiked to **13.65%** (£91,525.05 returns), whereas recurring operational returns were a normal **2.42%** (distorted by the single `-£77,183.60` ceramic storage jar cancellation).
* **`2011-12` (Partial 9-Day Month):** Headline return rate exploded to **28.33%** (£174,091.36 returns) and Gross AOV spiked to **£753.05**, whereas recurring operational returns were actually at a two-year low of **1.26%** (distorted by the single `-£168,469.60` paper craft cancellation).


2. **Two Genuine Recurring Return Spikes (`2010-05` & `2011-04`):**
* Unlike Jan 2011 and Dec 2011, **`2010-05` (`5.78%`, £37,192.89)** and **`2011-04` (`6.46%`, £33,316.06)** had **zero bulk outliers** (`headline == adjusted`). Those two months represent true operational or SKU-level return spikes that View 2 will pinpoint.


3. **Predictable Q4 Wholesale Peak & Modest YoY Growth:**
* Net product revenue doubles from Q1 troughs (`~£500k–£605k` in Jan/Feb) to **November wholesale restocking peaks** (`£1,394,601.80` in Nov 2010; `£1,427,124.54` in Nov 2011), before dropping ~46% in December.
* Comparing full, apples-to-apples **Jan–Nov** periods: **2010 = £8.38M** vs. **2011 = £8.57M** (**+2.33% YoY**).


4. **Q4 Peak Rush Doubles Unattributed Guest Checkout:**
* `guest_revenue_share_pct` averages `~8%–15%` in Q1–Q3, then surges during peak Q4 buying to **19.61% (Nov 2010)**, **27.73% (Dec 2010)**, **22.00% (Nov 2011)**, and **23.22% (Dec 2011)**—showing that checkout friction or guest-buying behavior strips customer attribution right when seasonal demand peaks.


**View 2 (`vw_return_leakage_drivers`) passed exact penny reconciliation (`£19,643,861.64` gross, `£716,462.57` returns, `£18,927,399.07` net) and exposed two distinct operational return patterns—we now lock View 2 and move to View 3 (`vw_cohort_retention` & `vw_repeat_purchase_summary`).**

---

### 1. What Your View 2 Output Just Proved (Save to `docs/findings.md`)

1. **Two Distinct SKU Leakage Profiles (Answering Our Earlier Question With Real Data):**
* **Systemic Product / Fragility Defects (Broad Customer Base):**
* `REGENCY CAKESTAND 3 TIER` (`22423`): **£16,545.30** recurring leakage across **195** customer return events (**5.00%** return rate).
* `WHITE CHERRY LIGHTS` (`79323W`): **£6,421.10** recurring leakage across **110** customer return events (**35.58%** return rate—more than 1 in 3 pounds sold is returned).
* `COLOUR GLASS. STAR T-LIGHT HOLDER` (`71477`): **£7,164.12** across **43** return events (**16.03%** return rate), alongside `WHITE HANGING HEART T-LIGHT HOLDER` (**£9,387.10**, 100 events) and `RED RETROSPOT CAKE STAND` (**£5,270.25**, 114 events).
* *Commercial Takeaway:* Fragile glass, ceramic, and lighting SKUs suffer broad multi-buyer breakage/quality returns requiring **packaging reinforcement and supplier QA audits**.


* **Concentrated Account Cancellations (Sub-£50k Bulk Reversals):**
* `PANTRY CHOPPING BOARD` (`23113`): **£4,803.06** returned out of £5,868.50 (**81.84%**) across just **5** customer events.
* `FAIRY CAKE FLANNEL ASSORTED COLOUR` (`21108`): **£6,614.37** returned (**26.03%**) across just **4** customer events.
* *Commercial Takeaway:* Driven by isolated B2B order cancellations rather than widespread product defects—requiring **order-confirmation / deposit rules** on large-quantity SKU orders.




2. **Geographic Return Divergence:**
* Both £50k+ bulk cancellations occurred in the **United Kingdom**, dropping UK return rate from **3.76% headline** to **2.33% adjusted**.
* Among international wholesale markets, **Spain (`13.25%`, £12,955.19)** and **France (`5.68%`, £17,659.09)** leak at **2.4x–5.7x** the UK adjusted rate, whereas **Netherlands (`0.67%` on £549.8k)** and **Australia (`0.90%` on £167.8k)** show near-zero return friction.


---

**View 3 (`vw_cohort_retention` and `vw_repeat_purchase_summary`) passed verification and uncovered the single strongest commercial insight in your dataset: `72.35%` of identified buyers reorder, generating `96.74%` (`£16.51M`) of identified gross revenue on a `103.4-day` average reorder cycle—we now lock View 3 and build our final SQL view (`vw_customer_pareto_rfm`) to finish Phase 3.**

---

### 1. What Your View 3 Output Just Proved (Save to `docs/findings.md`)

1. **The M0 $\rightarrow$ M1 Activation Cliff vs. Long-Term B2B Stability:**
* Across 23 eligible cohorts (`5,633` buyers), retention drops **76.66%** immediately after Month 0 (`23.34%` active in Month 1).
* However, buyers who survive Month 1 form a **highly stable B2B core**—monthly retention plateaus between **19.44% and 24.98%** all the way through **Month 12 (`22.74%`)**, proving that converting a one-time buyer into a second order unlocks long-term wholesale annuity value.


2. **Repeat Buyers Drive Virtually All Identified Revenue (`96.74%`):**
* **Repeat Buyers (`2+` orders):** `4,234` accounts (**`72.35%`**) generate **`£16,512,582.77`** (**`96.74%`** of identified gross sales) with a Gross AOV of **`£472.11`**.
* **One-Time Buyers (`1` order):** `1,618` accounts (**`27.65%`**) generate just **`£555,999.97`** (**`3.26%`**) with a **27.2% lower Gross AOV (`£343.63`)**.


3. **Why the `103.4-Day` Reorder Cycle Shapes Your RFM Logic (Answering Our Earlier Question):**
* Because the average repeat wholesale buyer reorders every **~103.4 days (~3.4 months)**, applying a generic B2C "60-day or 90-day churn rule" would falsely flag healthy quarterly restockers as At-Risk. Using data-driven `NTILE(5)` quantiles anchored to the dataset's closing snapshot (`2011-12-09`) prevents premature churn alarms.


---

**Phase 3 (`retail_dw` SQL Views) is 100% complete—your View 4 output locked in the final two resume KPIs (`76.77%` Pareto revenue concentration and `£1,260,397.03` in Revenue at Risk), so we now move to Phase 4: Power BI Data Modeling, Core DAX Measures, and your 3-Page Executive Dashboard.**

---

### 1. Final Locked Findings From View 4 (Save to `docs/findings.md`)

1. **Severe Key-Account Concentration (`76.77%` Pareto Share):**
* Out of **`5,852`** identified buyers with valid product orders, the **Top 20% (`1,170` accounts)** generate **`£12,559,899.69`** (**`76.77%`** of identified net product revenue), while the remaining **80% (`4,682` accounts)** generate **`£3,800,099.15`** (**`23.23%`**).
* Even more concentrated: **`1,330` Champions** (`22.7%` of buyers, averaging `16.5` orders and `19.2`-day recency) drive **`£11,424,748.81`** (**`69.83%`**) of identified net revenue.


2. **Quantified Churn Exposure (`£1.26M` Revenue at Risk):**
* **`397` high-value lapsed accounts** (`6.78%` of buyers) represent **`£1,260,397.03`** (**`7.70%`**) in historical net revenue at risk:
* **`272` At-Risk Champions** (high frequency `8.3` avg orders, high spend, avg `343.8` days inactive): **`£967,009.18`**.
* **`125` Hibernating High-Value** (large basket spend, lower frequency `2.3` avg orders, avg `405.5` days inactive): **`£293,387.85`**.




3. **Top-3 Immediate Win-Back Targets (`£158.4k` in 3 Accounts):**
* Just three UK wholesale accounts—**`16754`** (`£54,692.82`, 29 orders), **`13093`** (`£53,283.30`, 55 orders), and **`17850`** (`£50,407.77`, 155 orders)—represent **`£158,383.89`** in dormant Champion revenue, with `16754` and `17850` both lapsing right after the December 2010 peak.
* *Why `return_leakage` belongs on the outreach table (answering our earlier question):* If an At-Risk Champion had heavy returns before lapsing, offering a renewal discount fails—the account manager must resolve product quality or billing friction first.


4. **Exact Ledger Reconciliation Note (`£1,406.13`):**
* Identified Net Revenue (`£16,359,998.84`) + Guest Net Revenue (`£2,568,806.36`) = `£18,928,805.20`, which is `£1,406.13` higher than Total Net Product Revenue (`£18,927,399.07`). That exact `£1,406.13` comes from the `87` accounts in `dim_customers` (`5,940 - 1 - 5,852`) that recorded returns or fees without valid sales inside our window.



---
