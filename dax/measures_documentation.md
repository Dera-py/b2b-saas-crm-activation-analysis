
# DAX Measures Documentation
## B2B SaaS CRM — 30-Day Account Activation Performance

## 1. Overview

This document describes the DAX measures used to calculate, benchmark, and display account activation performance in the Power BI dashboard.

The dashboard analyzes 1,250 B2B SaaS CRM accounts to understand the proportion of eligible accounts that complete the two required product actions within 30 days of signup.

**Data source:** SQL Server view loaded into Power BI.

**Data model:** One table (`Accounts`), containing one row per account.

**Activation definition:** An eligible account is considered activated when it completes both `Create Lead` and `Update Deal Stage` within the first 30 days after signup.

### Verified results

| Metric | Result |
|---|---:|
| Total accounts | 1,250 |
| Eligible accounts | 1,193 |
| Not eligible | 57 |
| Activated accounts | 447 |
| Non-activated accounts | 746 |
| Activation rate | 37.47% |

---

## 2. Account Count Measures

These measures calculate the size of the account population and separate eligible accounts from accounts that have not yet completed the required observation period.

### 2.1 Total Accounts

```dax
Total Accounts = COUNTROWS(Accounts)
```

**Purpose:** Counts all accounts in the dataset.

**Why it matters:** Establishes the total account population and preserves visibility into accounts that are not yet eligible for activation measurement.

**Expected result:** 1,250.

### 2.2 Eligible Accounts

```dax
Eligible Accounts =
CALCULATE(
    COUNTROWS(Accounts),
    Accounts[eligible_group] = "eligible"
)
```

**Purpose:** Counts accounts with at least 30 days of tenure.

**Why it matters:** Only accounts with a complete 30-day observation window should be included in the activation-rate denominator.

**Expected result:** 1,193.

### 2.3 Not Eligible

```dax
Not Eligible = [Total Accounts] - [Eligible Accounts]
```

**Purpose:** Calculates the number of accounts that have not yet reached 30 days of tenure.

**Why it matters:** Keeps newer accounts visible without incorrectly treating them as non-activated.

**Expected result:** 57.

### 2.4 Activated Accounts

```dax
Activated Accounts =
CALCULATE(
    COUNTROWS(Accounts),
    Accounts[eligible_group] = "eligible",
    Accounts[activation_status] = 1
)
```

**Purpose:** Counts eligible accounts that completed both required activation actions.

**Why it matters:** Measures the number of accounts that reached the defined activation milestone.

**Expected result:** 447.

### 2.5 Non-Activated

```dax
Non-Activated = [Eligible Accounts] - [Activated Accounts]
```

**Purpose:** Calculates eligible accounts that did not complete both activation actions.

**Why it matters:** Identifies the eligible account population that has not reached the activation milestone.

**Expected result:** 746.

---

## 3. Activation Rate Measures

### 3.1 Activation Rate

```dax
Activation Rate =
DIVIDE([Activated Accounts], [Eligible Accounts])
```

**Purpose:** Calculates the proportion of eligible accounts that activated.

**Why it matters:** This is the dashboard's primary performance metric. It allows activation performance to be compared across acquisition channels, company sizes, industries, and countries.

**Format:** Percentage, 2 decimal places.

**Calculation:**

447 / 1,193 = 37.47%

### 3.2 Overall Rate

```dax
Overall Rate =
CALCULATE(
    [Activation Rate],
    ALLSELECTED(Accounts)
)
```

**Purpose:** Calculates the overall activation benchmark within the current selection.

**Why it matters:** Provides a reference point for comparing individual categories against the overall activation rate.

**Filter behavior:** Removes the individual category split used in the chart while retaining applicable external selections and slicers.

**Dashboard application:**
- Dashed benchmark line on segmentation charts.
- Comparison point for the conditional bar colours.

**Expected unfiltered result:** 37.47%.

---

## 4. Conditional Formatting Measure

### 4.1 Bar Color

```dax
Bar Color =
IF(
    [Activation Rate] >= [Overall Rate],
    "#4A63C8",
    "#6E8294"
)
```

**Purpose:** Assigns a colour to each category based on its activation rate relative to the overall benchmark.

**Logic:**
- `#4A63C8`: Category activation rate is equal to or above the overall rate.
- `#6E8294`: Category activation rate is below the overall rate.

**Dashboard application:** Applied through Power BI conditional formatting using Field value.

**Why it matters:** Makes above-benchmark and below-benchmark segments easier to distinguish visually.

---

## 5. Card Caption Measures

These measures generate supporting text displayed alongside the dashboard's KPI cards.

### 5.1 Not Eligible Label

```dax
Not Eligible Label =
"(" & [Not Eligible] & " Not Eligible)"
```

**Purpose:** Dynamically displays the number of accounts that have not reached the required tenure.

**Expected display:** (57 Not Eligible)

### 5.2 Non-Activated Label

```dax
Non-Activated Label =
"(" & [Non-Activated] & " Non-Activated)"
```

**Purpose:** Displays the number of eligible accounts that have not activated.

**Expected display:** (746 Non-Activated)

### 5.3 Tenure Label

```dax
Tenure Label = "(30+ Days Tenure)"
```

**Purpose:** Provides a static caption explaining the eligibility requirement behind the activation metric.

### 5.4 Hero Label

```dax
Hero Label = "(Hero Metric)"
```

**Purpose:** Provides a static supporting caption for the dashboard's primary KPI.

---

## 6. Dynamic Chart Title Measures

The four dynamic title measures calculate the spread between the highest and lowest category activation rates.

Spread is expressed in percentage points (pp).

The general calculation is:

**Spread = Highest category activation rate − Lowest category activation rate**

These titles provide additional context about the variation in activation performance across segments.

### 6.1 Channel Title

```dax
Channel Title =
VAR t =
    ADDCOLUMNS(
        VALUES(Accounts[acquisition_channel]),
        "r", [Activation Rate]
    )
VAR spread = MAXX(t, [r]) - MINX(t, [r])
RETURN
    "Primary Drivers: Activation by Acquisition Channel (Spread: "
        & FORMAT(spread * 100, "0.00") & " pp)"
```

**Purpose:** Dynamically displays the spread between the highest and lowest acquisition-channel activation rates.

**Expected spread:** 16.99 pp.

### 6.2 Size Title

```dax
Size Title =
VAR t =
    ADDCOLUMNS(
        VALUES(Accounts[company_size]),
        "r", [Activation Rate]
    )
VAR spread = MAXX(t, [r]) - MINX(t, [r])
RETURN
    "Company Size Tier Breakdown (Spread: "
        & FORMAT(spread * 100, "0.00") & " pp)"
```

**Purpose:** Displays the activation-rate spread across company-size categories.

**Expected spread:** 15.01 pp.

### 6.3 Industry Title

```dax
Industry Title =
VAR t =
    ADDCOLUMNS(
        VALUES(Accounts[industry]),
        "r", [Activation Rate]
    )
VAR spread = MAXX(t, [r]) - MINX(t, [r])
RETURN
    "Industry Activation Rate (Spread: "
        & FORMAT(spread * 100, "0.00") & " pp)"
```

**Purpose:** Displays the activation-rate spread across industries.

**Expected spread:** 14.98 pp.

### 6.4 Country Title

```dax
Country Title =
VAR t =
    ADDCOLUMNS(
        VALUES(Accounts[country]),
        "r", [Activation Rate]
    )
VAR spread = MAXX(t, [r]) - MINX(t, [r])
RETURN
    "Country Activation Rate (Spread: "
        & FORMAT(spread * 100, "0.00") & " pp)"
```

**Purpose:** Displays the activation-rate spread across countries.

**Expected spread:** 10.47 pp.

---

## 7. DAX Function Reference

The measures use the following DAX functions and operators.

| Function / Operator | Application |
|---|---|
| `COUNTROWS` | Counts rows in the Accounts table. |
| `CALCULATE` | Evaluates an expression under modified filter conditions. |
| `DIVIDE` | Performs division safely, including handling a zero denominator. |
| `ALLSELECTED` | Retains external selections while removing the relevant visual category context. |
| `IF` | Evaluates a condition and returns one of two results. |
| `VAR` / `RETURN` | Stores intermediate calculations and returns the final expression. |
| `VALUES` | Returns the distinct values of a column in the current context. |
| `ADDCOLUMNS` | Adds a calculated column to a table expression. |
| `MAXX` | Evaluates an expression across a table and returns its maximum. |
| `MINX` | Evaluates an expression across a table and returns its minimum. |
| `FORMAT` | Converts a numeric result into formatted text. |
| `&` | Joins text expressions together. |

---

## 8. Measure Summary

| Category | Measure | Purpose |
|---|---|---|
| Counts | Total Accounts | Total account population |
| Counts | Eligible Accounts | Accounts with 30+ days of tenure |
| Counts | Not Eligible | Accounts below the tenure threshold |
| Counts | Activated Accounts | Eligible accounts that activated |
| Counts | Non-Activated | Eligible accounts that did not activate |
| Rates | Activation Rate | Primary activation performance metric |
| Benchmark | Overall Rate | Overall comparison benchmark |
| Formatting | Bar Color | Above/below benchmark colour |
| Captions | Not Eligible Label | Dynamic KPI caption |
| Captions | Non-Activated Label | Dynamic KPI caption |
| Captions | Tenure Label | Static tenure caption |
| Captions | Hero Label | Static primary KPI caption |
| Titles | Channel Title | Acquisition-channel rate spread |
| Titles | Size Title | Company-size rate spread |
| Titles | Industry Title | Industry rate spread |
| Titles | Country Title | Country rate spread |

**Total documented measures: 16.**

---

## 9. Analytical Considerations

- Activation is measured only among accounts with at least 30 days of tenure.
- Not-eligible accounts remain visible in the overall account population but are excluded from the activation-rate denominator.
- The overall activation rate is used as a benchmark for interpreting segment performance.
- Category spreads describe differences in observed activation rates; they do not establish that a particular segment characteristic caused those differences.
- The DAX measures operate on an account-level table, preserving one row per account and avoiding event-level double counting.
