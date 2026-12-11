
/*
===============================================================================
PROJECT: B2B SaaS CRM — 30-Day Account Activation & Segmentation Analytics

SCRIPT: 02_dimensional_segmentation_checks.sql

PURPOSE:
Validate the account eligibility population, establish the overall 30-day
activation benchmark, and evaluate activation performance across four
business dimensions.

ANALYTICAL OBJECTIVES:
    1. Reconcile cohort eligibility.
    2. Calculate overall 30-day account activation.
    3. Evaluate activation by company size.
    4. Evaluate activation by industry.
    5. Evaluate activation by acquisition channel.
    6. Evaluate activation by country.

COHORT ELIGIBILITY:
    Eligible     : At least 30 days between signup_date and data_cutoff_date.
    Not Eligible : Less than 30 days of observable tenure.

ACTIVATION DEFINITION:
An eligible account is activated when it completes BOTH:
    1. Create Lead
    2. Update Deal Stage

EXPECTED COHORT:
    Total Accounts    : 1,250
    Eligible Accounts : 1,193
    Not Eligible      : 57
    Activated Accounts: 447

GLOBAL ACTIVATION BENCHMARK:
    37.47%

===============================================================================
*/


/* ============================================================================
   SECTION 1: COHORT ELIGIBILITY RECONCILIATION

   OBJECTIVE:
   Establish the eligible and not-eligible account populations.

   BUSINESS RULE:
   Accounts require at least 30 days of observable tenure to qualify
   for the 30-day activation analysis.

   EXPECTED RESULT:
       Eligible     : 1,193
       Not Eligible : 57
       Total        : 1,250
   ============================================================================ */

SELECT
    CASE
        WHEN DATEDIFF(day, signup_date, data_cutoff_date) >= 30
            THEN 'eligible'
        ELSE 'not_eligible'
    END AS eligible_group,

    COUNT(account_id) AS accounts

FROM accounts

GROUP BY
    CASE
        WHEN DATEDIFF(day, signup_date, data_cutoff_date) >= 30
            THEN 'eligible'
        ELSE 'not_eligible'
    END;


/* ============================================================================
   SECTION 2: OVERALL 30-DAY ACCOUNT ACTIVATION

   OBJECTIVE:
   Calculate the overall activation rate among eligible accounts.

   ACTIVATION DEFINITION:
   An account is activated when it completes BOTH:
       1. Create Lead
       2. Update Deal Stage

   EXPECTED RESULT:
       Eligible Accounts : 1,193
       Activated Accounts: 447
       Activation Rate   : 37.47%
   ============================================================================ */


WITH activation_flag AS (

    SELECT
        a.account_id,

        MAX(
            CASE
                WHEN e.event_name = 'Create Lead' THEN 1
                ELSE 0
            END
        ) AS has_created_lead,

        MAX(
            CASE
                WHEN e.event_name = 'Update Deal Stage' THEN 1
                ELSE 0
            END
        ) AS has_updated_deal_stage

    FROM accounts a

    LEFT JOIN events e
        ON a.account_id = e.account_id
        AND DATEDIFF(day, a.signup_date, e.timestamp) <= 30
        AND e.timestamp <= a.data_cutoff_date

    WHERE
        DATEDIFF(day, signup_date, data_cutoff_date) >= 30

    GROUP BY
        a.account_id
),

Account_Status AS (

    SELECT
        account_id,
        has_created_lead,
        has_updated_deal_stage,

        CASE
            WHEN has_created_lead = 1
                AND has_updated_deal_stage = 1 THEN 1
            ELSE 0
        END AS activation_status

    FROM activation_flag
)

SELECT
    COUNT(*) AS eligible_accounts,

    SUM(activation_status) AS activated_accounts,

    CAST(
        AVG(CAST(activation_status AS DECIMAL(5,2))) * 100
        AS DECIMAL(5,2)
    ) AS activation_rate

FROM Account_Status;


/* ============================================================================
   SECTION 3: ACTIVATION BY COMPANY SIZE

   OBJECTIVE:
   Compare activation performance across Small, Mid-Market and Enterprise
   accounts.

   BUSINESS QUESTION:
   Does company size influence the likelihood of completing core CRM workflows?

   ============================================================================ */


WITH activation_flag AS (
    SELECT
        a.account_id,
        a.company_size,

        MAX(
            CASE
                WHEN e.event_name = 'Create Lead' THEN 1
                ELSE 0
            END
        ) AS has_created_lead,

        MAX(
            CASE
                WHEN e.event_name = 'Update Deal Stage' THEN 1
                ELSE 0
            END
        ) AS has_updated_deal

    FROM accounts a

    LEFT JOIN events e
        ON a.account_id = e.account_id
        AND DATEDIFF(day, signup_date, timestamp) <= 30
        AND e.timestamp <= a.data_cutoff_date

    WHERE
        DATEDIFF(day, signup_date, data_cutoff_date) >= 30

    GROUP BY
        a.account_id,
        a.company_size
),

Account_Status AS (
    SELECT
        account_id,
        company_size,
        has_created_lead,
        has_updated_deal,

        CASE
            WHEN has_created_lead = 1
                AND has_updated_deal = 1 THEN 1
            ELSE 0
        END AS account_status

    FROM activation_flag
)

SELECT
    company_size,
    COUNT(*) AS accounts,
    SUM(account_status) AS activated_accounts,

    CAST(
        AVG(CAST(account_status AS DECIMAL(5,2))) * 100
        AS DECIMAL(5,2)
    ) AS activation_rate

FROM Account_Status

GROUP BY company_size;


/* ============================================================================
   SECTION 4: ACTIVATION BY INDUSTRY

   OBJECTIVE:
   Examine activation differences across the industries represented in
   the customer base.

   BUSINESS QUESTION:
   Are certain industries more successful at completing core CRM workflows?

   ============================================================================ */


WITH activation_flag AS (
    SELECT
        a.account_id,
        a.industry,

        MAX(
            CASE
                WHEN e.event_name = 'Create Lead' THEN 1
                ELSE 0
            END
        ) AS has_created_lead,

        MAX(
            CASE
                WHEN e.event_name = 'Update Deal Stage' THEN 1
                ELSE 0
            END
        ) AS has_updated_deal

    FROM accounts a

    LEFT JOIN events e
        ON a.account_id = e.account_id
        AND DATEDIFF(day, signup_date, timestamp) <= 30
        AND e.timestamp <= a.data_cutoff_date

    WHERE
        DATEDIFF(day, signup_date, data_cutoff_date) >= 30

    GROUP BY
        a.account_id,
        a.industry
),

Account_Status AS (
    SELECT
        account_id,
        industry,
        has_created_lead,
        has_updated_deal,

        CASE
            WHEN has_created_lead = 1
                AND has_updated_deal = 1 THEN 1
            ELSE 0
        END AS account_status

    FROM activation_flag
)

SELECT
    industry,
    COUNT(*) AS accounts,
    SUM(account_status) AS activated_accounts,

    CAST(
        AVG(CAST(account_status AS DECIMAL(5,2))) * 100
        AS DECIMAL(5,2)
    ) AS activation_rate

FROM Account_Status

GROUP BY industry;


/* ============================================================================
   SECTION 5: ACTIVATION BY ACQUISITION CHANNEL

   OBJECTIVE:
   Compare activation performance across acquisition channels.

   BUSINESS QUESTION:
   Which acquisition channels bring accounts that are more likely to
   complete the required CRM workflows?

   ============================================================================ */


WITH activation_flag AS (
    SELECT
        a.account_id,
        a.acquisition_channel,

        MAX(
            CASE
                WHEN e.event_name = 'Create Lead' THEN 1
                ELSE 0
            END
        ) AS has_created_lead,

        MAX(
            CASE
                WHEN e.event_name = 'Update Deal Stage' THEN 1
                ELSE 0
            END
        ) AS has_updated_deal

    FROM accounts a

    LEFT JOIN events e
        ON a.account_id = e.account_id
        AND DATEDIFF(day, signup_date, timestamp) <= 30
        AND e.timestamp <= a.data_cutoff_date

    WHERE
        DATEDIFF(day, signup_date, data_cutoff_date) >= 30

    GROUP BY
        a.account_id,
        a.acquisition_channel
),

Account_Status AS (
    SELECT
        account_id,
        acquisition_channel,
        has_created_lead,
        has_updated_deal,

        CASE
            WHEN has_created_lead = 1
                AND has_updated_deal = 1 THEN 1
            ELSE 0
        END AS account_status

    FROM activation_flag
)

SELECT
    acquisition_channel,
    COUNT(*) AS accounts,
    SUM(account_status) AS activated_accounts,

    CAST(
        AVG(CAST(account_status AS DECIMAL(5,2))) * 100
        AS DECIMAL(5,2)
    ) AS activation_rate

FROM Account_Status

GROUP BY acquisition_channel;


/* ============================================================================
   SECTION 6: ACTIVATION BY COUNTRY

   OBJECTIVE:
   Evaluate activation performance across geographical markets.

   BUSINESS QUESTION:
   Are there geographical differences in account activation that could
   inform market-specific onboarding and growth strategies?

   ============================================================================ */


WITH activation_flag AS (
    SELECT
        a.account_id,
        a.country,

        MAX(
            CASE
                WHEN e.event_name = 'Create Lead' THEN 1
                ELSE 0
            END
        ) AS has_created_lead,

        MAX(
            CASE
                WHEN e.event_name = 'Update Deal Stage' THEN 1
                ELSE 0
            END
        ) AS has_updated_deal

    FROM accounts a

    LEFT JOIN events e
        ON a.account_id = e.account_id
        AND DATEDIFF(day, signup_date, timestamp) <= 30
        AND e.timestamp <= a.data_cutoff_date

    WHERE
        DATEDIFF(day, signup_date, data_cutoff_date) >= 30

    GROUP BY
        a.account_id,
        a.country
),

Account_Status AS (
    SELECT
        account_id,
        country,
        has_created_lead,
        has_updated_deal,

        CASE
            WHEN has_created_lead = 1
                AND has_updated_deal = 1 THEN 1
            ELSE 0
        END AS account_status

    FROM activation_flag
)

SELECT
    country,
    COUNT(*) AS accounts,
    SUM(account_status) AS activated_accounts,

    CAST(
        AVG(CAST(account_status AS DECIMAL(5,2))) * 100
        AS DECIMAL(5,2)
    ) AS activation_rate

FROM Account_Status

GROUP BY country;


/* ============================================================================
   END OF SCRIPT
   ============================================================================
*/
