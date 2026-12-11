# B2B SaaS CRM — 30-Day Account Activation Performance

**Product Analytics | SQL Server | T-SQL | Power BI | DAX | GitHub**

---

![B2B SaaS CRM 30-Day Account Activation Dashboard](assets/dashboard_overview.png)

## Project Overview

How effectively are new customers reaching their first meaningful product milestone after signing up for a B2B SaaS CRM platform?

This project investigates **30-day account activation** across **1,250 B2B SaaS CRM accounts**. Using **SQL Server (T-SQL)** and **Microsoft Power BI**, we developed an account-level activation model, classified accounts with insufficient observation time as not eligible without losing top-of-funnel visibility, evaluated activation performance across four business dimensions, and identified segments requiring further investigation and onboarding support.

The analysis focuses on understanding how many tenure-eligible accounts complete both required product actions within 30 days of signup and how activation performance varies across **acquisition channel**, **company size**, **industry**, and **country**.

---

## Business Problem

For a B2B SaaS company, acquiring new accounts is only part of the growth equation—customers must also experience early value in the product. When accounts fail to reach core workflow milestones early in their lifecycle, adoption, retention, and long-term expansion suffer.

This project was built to answer five core questions:

- What proportion of tenure-eligible accounts successfully activate within 30 days?
- Which acquisition channels are associated with higher or lower activation relative to the overall benchmark?
- How does activation performance differ across company size tiers (Small, Mid-Market, Enterprise)?
- Are activation patterns consistent across industries and countries?
- Which segments and non-activated account pools warrant immediate investigation?

---

## Project Objectives

1. Establish a consistent, reproducible 30-day account activation measurement.
2. Apply cohort eligibility guardrails so recently signed-up accounts with fewer than 30 days of observable tenure are not misclassified as non-activated.
3. Measure overall baseline activation performance across eligible accounts.
4. Segment activation performance across acquisition channel, company size, industry, and country.
5. Highlight percentage-point spreads, benchmark comparisons, and volume-versus-rate dynamics.
6. Translate findings into recommendations, separating what can be investigated with the current account-level data from what requires richer event or billing data.

---

## Dataset & Data Model

The account-level dataset contains **1,250 B2B SaaS CRM accounts**, modeled in SQL Server and loaded into Power BI as an `Accounts` table at a grain of **one row per account**.

| Column | Description |
| :--- | :--- |
| `account_id` | Unique account identifier (`1,250` distinct accounts) |
| `signup_date` | Date the account signed up |
| `data_cutoff_date` | Snapshot / observation cutoff date used to evaluate tenure and event windows |
| `company_size` | Account company-size tier (`Small`, `Mid-Market`, `Enterprise`) |
| `acquisition_channel` | Channel through which the account was acquired (`Referral`, `Organic`, `Paid Search`, `Outbound`) |
| `industry` | Account industry vertical (`Software`, `Retail`, `Healthcare`, `Finance`, `Manufacturing`) |
| `country` | Account country (`Australia`, `UK`, `USA`, `Germany`, `Canada`) |
| `eligible_group` | Cohort tenure classification (`eligible` vs. `not_eligible`) |
| `has_created_lead` | Flag (`1` / `0`) indicating whether `Create Lead` occurred within 30 days of signup |
| `has_updated_deal_stage` | Flag (`1` / `0`) indicating whether `Update Deal Stage` occurred within 30 days of signup |
| `activation_status` | Final 30-day activation flag (`1` if eligible and both core actions occurred within 30 days; otherwise `0`) |
| `Size Sort` | Helper column in Power BI to enforce logical ordering of company size tiers |

---

## Activation Definition & Cohort Eligibility

### Cohort Eligibility Rule

- **Eligible (`eligible`):** At least **30 days** between `signup_date` and `data_cutoff_date` (`DATEDIFF(day, signup_date, data_cutoff_date) >= 30`).
- **Not Eligible (`not_eligible`):** Fewer than **30 days** of observable tenure (`< 30` days).

Rather than filtering out `not_eligible` accounts in a SQL `WHERE` clause, eligibility is stored as an `eligible_group` flag. This keeps all **1,250** accounts visible in top-of-funnel KPIs while ensuring conversion rates are calculated strictly on mature cohorts.

### 30-Day Activation Definition

An **eligible** account is considered **activated (`activation_status = 1`)** only when it completes **both** of the following core workflow events within 30 days of `signup_date` (on or before `data_cutoff_date`):

1. **`Create Lead`**
2. **`Update Deal Stage`**

Completing only one of the two actions does not satisfy the activation definition.

### Cohort Summary

| Cohort Group | Account Count | Notes |
| :--- | :---: | :--- |
| **Total Accounts** | **1,250** | Full account population in `Accounts` model |
| **Eligible Accounts** | **1,193** | `30+` days observable tenure (denominator for activation rate) |
| **Not Eligible Accounts** | **57** | `< 30` days observable tenure (retained for full funnel visibility) |

**30-Day Activation Rate** = Activated Accounts ÷ Eligible Accounts = 447 ÷ 1,193 = **37.47%**

---

## Tools & Technologies

| Tool / Technology | Application in This Project |
| :--- | :--- |
| **SQL Server & T-SQL** | Account-level activation modeling, `LEFT JOIN` event-window filtering, `DATEDIFF` tenure flags, conditional aggregation (`MAX(CASE WHEN ...)`), and cohort reconciliation |
| **Power BI Desktop** | Single-page `1920 × 1080` dark-obsidian executive dashboard layout, slicers, KPI cards, bar/column charts, and `37.47%` benchmark reference lines |
| **DAX** | Reconciled KPI counts, baseline benchmark (`ALLSELECTED`), conditional bar colors (`#4A63C8` vs. `#6E8294`), dynamic status labels, and dynamic spread titles |
| **JSON** | Custom Power BI report theme (`B2B_SaaS_Activation_Obsidian_Cobalt.json`) defining obsidian canvas (`#181A20`), card surfaces (`#22252E`), borders (`#343846`), and royal cobalt accents (`#4F6BED`) |
| **GitHub** | Version control, SQL/DAX documentation, theme/report storage, and portfolio case study presentation |

---

## Analytical Methodology

1. **Account-Level Activation Modeling (SQL Server):** Built a reusable T-SQL model preserving one row per account (`1,250` rows), placing 30-day and cutoff timestamp conditions inside the `LEFT JOIN` `ON` clause so accounts with zero events remain in the cohort, flagging `Create Lead` and `Update Deal Stage` completion, and assigning `activation_status`.
2. **Cohort Reconciliation:** Validated account counts, eligibility splits (`1,193` eligible + `57` not eligible = `1,250` total), activated vs. non-activated counts (`447` activated + `746` non-activated = `1,193` eligible), and dimensional totals across every slice.
3. **Dimensional Segmentation:** Evaluated eligible accounts, activated accounts, and 30-day activation rates across four dimensions: **Acquisition Channel**, **Company Size**, **Industry**, and **Country**.
4. **Interactive Power BI Reporting:** Connected the reconciled model into Power BI Desktop with a custom dark-obsidian theme, dynamic spread titles (`16.99 pp`, `15.01 pp`, `14.98 pp`, `10.47 pp`), dynamic non-activated/not-eligible labels, benchmark reference lines at `37.47%`, and conditional bar coloring.

---

## Key Findings

### Overall Activation Performance

- **Eligible Accounts:** `1,193`
- **Activated Accounts:** `447` (**`37.47%`** 30-day activation rate)
- **Non-Activated Eligible Accounts:** `746` (**`62.53%`**)

### 1. Acquisition Channel (Spread: `16.99 pp`)

| Channel | Eligible Accounts | Activated Accounts | Activation Rate | vs. `37.47%` Benchmark |
| :--- | :---: | :---: | :---: | :---: |
| **Referral** | 248 | 113 | **45.56%** | +8.09 pp |
| **Organic** | 401 | 168 | **41.90%** | +4.43 pp |
| **Paid Search** | 278 | 90 | **32.37%** | -5.10 pp |
| **Outbound** | 266 | 76 | **28.57%** | -8.90 pp |

- **Takeaway:** **Referral** (`45.56%`) and **Organic** (`41.90%`) have higher observed activation rates than the `37.47%` baseline, whereas **Paid Search** (`32.37%`) and **Outbound** (`28.57%`) trail the benchmark—creating a **16.99 percentage-point** spread between highest and lowest channels.

### 2. Company Size (Spread: `15.01 pp`)

| Company Size | Eligible Accounts | Activated Accounts | Activation Rate | Share of All Activations (`447`) |
| :--- | :---: | :---: | :---: | :---: |
| **Small** | 726 | 310 | **42.70%** | **69.4%** |
| **Mid-Market** | 337 | 101 | **29.97%** | 22.6% |
| **Enterprise** | 130 | 36 | **27.69%** | 8.1% |

- **Takeaway:** **Small** accounts have the highest activation rate (**`42.70%`**) and the most activations (**`310` of `447`**, **`69.4%`**). They also hold the largest pool of non-activated eligible accounts (**`416` of `746`**, **`55.8%`**), because they make up **`60.9%`** of eligible accounts. **Mid-Market** (`29.97%`) and **Enterprise** (`27.69%`) fall well below the benchmark and together account for **`39.1%`** of eligible accounts but only **`30.6%`** of activations. Rate and volume point to different priorities, so both should be read together. Whether onboarding complexity or setup cycles explain the gap would need further investigation.

### 3. Industry (Spread: `14.98 pp`)

| Industry | Eligible Accounts | Activated Accounts | Activation Rate |
| :--- | :---: | :---: | :---: |
| **Software** | 240 | 113 | **47.08%** |
| **Retail** | 217 | 91 | **41.94%** |
| **Healthcare** | 261 | 88 | **33.72%** |
| **Finance** | 232 | 77 | **33.19%** |
| **Manufacturing** | 243 | 78 | **32.10%** |

- **Takeaway:** **Software** (`47.08%`) and **Retail** (`41.94%`) exceed the overall benchmark, whereas **Healthcare** (`33.72%`), **Finance** (`33.19%`), and **Manufacturing** (`32.10%`) underperform—a **14.98 percentage-point** spread.

### 4. Country (Spread: `10.47 pp`)

| Country | Eligible Accounts | Activated Accounts | Activation Rate | Non-Activated Eligible |
| :--- | :---: | :---: | :---: | :---: |
| **Australia** | 236 | 100 | **42.37%** | 136 |
| **UK** | 208 | 83 | **39.90%** | 125 |
| **USA** | 273 | 107 | **39.19%** | 166 |
| **Germany** | 266 | 90 | **33.83%** | **176** |
| **Canada** | 210 | 67 | **31.90%** | 143 |

- **Takeaway:** **Australia** (`42.37%`), **UK** (`39.90%`), and **USA** (`39.19%`) perform above the `37.47%` baseline, while **Germany** (`33.83%`) and **Canada** (`31.90%`) trail—a **10.47 percentage-point** spread. Notably, **Germany** has **176** non-activated eligible accounts, making it the largest single-country pool of unactivated eligible accounts for targeted investigation.

---

## Business Recommendations

1. **Investigate Mid-Market and Enterprise Onboarding:** Evaluate whether multi-stakeholder workflows, data import friction, or longer setup cycles explain why Mid-Market (`29.97%`) and Enterprise (`27.69%`) lag Small accounts (`42.70%`), and test tailored onboarding support or extended evaluation windows.
2. **Audit Acquisition Quality & Expectation Alignment:** Examine why **Referral** (`45.56%`) and **Organic** (`41.90%`) show higher activation rates than than **Paid Search** (`32.37%`) and **Outbound** (`28.57%`) to refine targeting, messaging, and post-signup expectation setting.
3. **Decompose the 746 Non-Activated Journeys:** Break down non-activated eligible accounts into:
   - Accounts that completed **neither** `Create Lead` nor `Update Deal Stage`
   - Accounts that completed **`Create Lead` only** (without `Update Deal Stage`)
   - Accounts that completed **`Update Deal Stage` only** (without `Create Lead`)
4. **Pair Volume with Commercial Value:** Combine activation metrics with billing/subscription data (such as **ARR** and **ACV**) so high-volume lagging pools (such as **Germany** with `176` non-activated accounts or **Mid-Market** with `236`) are prioritized by revenue impact alongside account volume.

---

## Project Files

```text
b2b-saas-crm-activation-analysis/
│
├── README.md
│
├── sql/
│   ├── 01_account_level_activation_model.sql
│   └── 02_dimensional_segmentation_checks.sql
│
├── dax/
│   └── measures_documentation.md
│
├── powerbi/
│   ├── B2B_SaaS_Activation_Dashboard.pbix
│   └── B2B_SaaS_Activation_Obsidian_Cobalt.json
│
└── assets/
    └── dashboard_overview.png
```
