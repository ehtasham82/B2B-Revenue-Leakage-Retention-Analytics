**Here is your final, audit-grounded Problem Statement and 6-KPI Executive Scoreboard—rebuilt around the exact data traps you uncovered in your 1,033,036-row audit.** Lock this permanently into your `README.md` and do not rewrite it again; every hour spent polishing problem text from here onward is an hour delayed on SQL, Power BI, and job applications.

---

### 1. Locked Problem Statement (Audit-Verified & COGS-Safe)

**Project Title:** B2B Wholesale Net Revenue, Return Leakage & Account Retention Analytics

**Business Context**
A UK-based B2B online wholesaler processed **1,033,036 deduplicated transactional line items** across domestic (UK) and international accounts over 24 full months plus a partial final month (**Dec 1, 2009 – Dec 9, 2011**). Leadership currently evaluates performance using raw billing totals, which masks true commercial health.

**The Problem**
Raw transactional records mix valid product sales with non-product operational adjustments (`POST`, `Manual`, `BANK CHARGES`, `DOT`), internal £0 inventory write-offs (`3,393` negative-quantity stock adjustments), extreme bulk-order cancellations (two single cancellations exceeding £245k combined), and unattributed guest orders (`22.76%` of rows; `15.15%` of raw gross sales). As a result, leadership faces four critical blind spots:

1. **Distorted Net Revenue & Return Leakage:** Non-product fee reversals and one-off bulk cancellations inflate headline cancellation rates, obscuring which actual product SKUs and markets drive recurring return erosion.
2. **Unmeasured Account Concentration:** Account teams lack visibility into Pareto dependency—how heavily net revenue relies on the top 20% of wholesale buyers.
3. **Silent Account Churn:** Without right-censored cohort tracking or RFM lifecycle scoring, the business cannot identify when new buyers stop reordering or which high-value accounts are disengaging.
4. **Customer Attribution Blind Spot:** Roughly 15% of revenue lacks a `Customer ID`, risking either under-reported company revenue (if dropped) or corrupted retention/Pareto metrics (if treated as a single account).

**Objective & Data Boundaries**
Build an end-to-end analytics pipeline (**Python → MySQL Star Schema → Modular SQL Views → 3-Page Power BI Dashboard**) to establish a single source of truth for net product revenue, return leakage, cohort retention, and RFM account risk, culminating in prioritized B2B retention and operational recommendations.

* **Facts Available:** Transaction timestamps, product SKUs, quantities, unit prices, cancellation invoices (`'C'`), customer IDs, and countries.
* **Hard Constraints (Out of Scope):** Product cost (COGS/gross margin), marketing CAC, and qualitative return reasons do not exist in the dataset and will not be fabricated. Partial **December 2011** (Dec 1–9) is excluded from monthly trend and MoM growth comparisons.

---

### 2. The 6 Most Important KPIs (Project + Resume Scoreboard)

A 13-KPI dashboard looks unfocused to hiring managers; senior analysts anchor on **1 Primary Scoreboard KPI + 5 Supporting Diagnostic KPIs** (plus 1 Data Governance callout). Every metric below is **resume-worthy** because it requires solving a real data-modeling trap in SQL.

| Role | Core KPI | Audit-Safe Formula | Mandatory Scope / Filter Rule | Why It Wins on Your Resume |
| --- | --- | --- | --- | --- |
| **Primary** | **Net Product Revenue (£)** | `Gross Product Sales - Product Return Leakage` | Product SKUs only; excludes operational fees & £0 write-offs; **includes `'GUEST'**`. | Proves you can separate real product revenue from accounting noise (`Manual`, `POST`, `BANK CHARGES`) and reconcile to the raw ledger. |
| **Supporting 1** | **Operational Return Rate (%)** | `(Product Return Leakage / Gross Product Sales) * 100` | Product SKUs only; reported **both Headline and Adjusted (ex-bulk outliers)**. | Shows commercial maturity—isolating recurring SKU/fulfillment leakage from two massive one-off cancellations (`-£168k`, `-£77k`). |
| **Supporting 2** | **Monthly Cohort Retention (M1, M3, M6 %)** | `(Active Buyers in Month N / Eligible Cohort Buyers in Month 0) * 100` | **Excludes `'GUEST'**`; right-censoring safe (denominator only includes cohorts old enough to reach Month $N$). | Tests advanced SQL (window functions, self-joins, date math) and proves you catch right-censoring errors. |
| **Supporting 3** | **Repeat Purchase Rate (%)** | `(Identified Buyers with >= 2 Valid Product Orders / Total Identified Buyers) * 100` | **Excludes `'GUEST'**` and `'C'` invoices; counts distinct valid sales invoices only. | Measures baseline B2B stickiness cleanly without cancellation-invoice inflation. |
| **Supporting 4** | **Pareto Revenue Concentration (%)** | `(Net Product Revenue of Top 20% Identified Buyers / Total Identified Net Product Revenue) * 100` | **Excludes `'GUEST'**` so anonymous sales don't masquerade as your #1 account. | Directly mirrors how B2B commercial and RevOps teams measure key-account dependency risk. |
| **Supporting 5** | **Revenue at Risk (£)** | `Historical Net Product Revenue of 'At-Risk' & 'Hibernating' High-Value RFM Accounts` | **Excludes `'GUEST'**`; built from SQL `NTILE()` RFM scoring on valid product net revenue. | Converts analytics into a concrete **£ value** and an exportable account-manager outreach list. |

**Data Governance Callout (1 KPI Card on Page 1):**

* **Unattributed (Guest) Revenue (%):** `(Net Product Revenue from 'GUEST' / Total Net Product Revenue) * 100` — tells executives the exact % of revenue sitting outside retention and RFM tracking.

---

### 3. What We Trimmed (So You Don't Lose Focus)

* **Demoted to Supporting Chart Context (Not Headline KPIs):** `MoM Net Revenue Growth %` (shown on your monthly trend line, excluding Dec 2011), `Gross AOV` (`Gross Product Revenue / Valid Sales Invoices` — fixed from your earlier Net-AOV formula bug), and `Median Days Between Orders` (used strictly to set your RFM/churn inactivity threshold).
* **Explicitly Removed:** Combining `Manual`/`Bank Charges` inside Product Return Rate; treating `3,393` £0 write-offs as customer returns.

---