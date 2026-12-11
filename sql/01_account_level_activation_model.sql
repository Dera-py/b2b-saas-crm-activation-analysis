
/*
===============================================================================
PROJECT: B2B SaaS CRM — 30-Day Account Activation & Segmentation Analytics

SCRIPT: 01_account_level_activation_model.sql

PURPOSE:
Transform raw account and event data into an account-level activation model
for measuring 30-day CRM workflow activation.

BUSINESS OBJECTIVE:
Measure the proportion of eligible B2B SaaS CRM accounts that successfully
complete the two required core workflow events within 30 days of signup.

ACTIVATION DEFINITION:
An eligible account is activated when it completes BOTH:
    1. Create Lead
    2. Update Deal Stage

COHORT ELIGIBILITY:
    Eligible     : At least 30 days between signup_date and data_cutoff_date.
    Not Eligible : Less than 30 days of observable tenure.

SOURCE TABLES:
    1. accounts
    2. events

OUTPUT GRAIN:
    One row per account_id.

EXPECTED OUTPUT:
    1,250 account-level records.

KEY ANALYTICAL DECISIONS:
    - LEFT JOIN preserves accounts with no recorded events.
    - Event-window conditions are placed in the JOIN ON clause.
    - Not-eligible accounts remain visible in the output.
    - Activation requires completion of BOTH core workflow events.

===============================================================================
*/


/* ============================================================================
   SECTION 1: ACCOUNT-LEVEL EVENT FLAGS AND COHORT ELIGIBILITY
   ============================================================================ */

WITH activation_flag AS (

    SELECT
        a.account_id,
        a.signup_date,
        a.data_cutoff_date,
        a.company_size,
        a.acquisition_channel,
        a.industry,
        a.country,

        -- Classify accounts according to their observable tenure.

        CASE
            WHEN DATEDIFF(day, a.signup_date, a.data_cutoff_date) >= 30
                THEN 'eligible'
            ELSE 'not_eligible'
        END AS eligible_group,


        -- Identify accounts that completed the Create Lead workflow event.

        MAX(
            CASE
                WHEN e.event_name = 'Create Lead' THEN 1
                ELSE 0
            END
        ) AS has_created_lead,


        -- Identify accounts that completed the Update Deal Stage workflow event.

        MAX(
            CASE
                WHEN e.event_name = 'Update Deal Stage' THEN 1
                ELSE 0
            END
        ) AS has_updated_deal


    FROM accounts a

    /*
    LEFT JOIN preserves all accounts, including those without matching events.

    The temporal conditions are deliberately placed in the ON clause
    to retain zero-event accounts in the account-level output.
    */

    LEFT JOIN events e
        ON a.account_id = e.account_id
        AND DATEDIFF(day, a.signup_date, e.timestamp) <= 30
        AND e.timestamp <= a.data_cutoff_date


    /*
    Aggregate event-level records into one record per account.

    MAX(CASE WHEN...) identifies whether each required workflow event
    occurred at least once within the defined observation window.
    */

    GROUP BY
        a.account_id,
        a.signup_date,
        a.data_cutoff_date,
        a.company_size,
        a.acquisition_channel,
        a.industry,
        a.country
)


/* ============================================================================
   SECTION 2: FINAL ACCOUNT-LEVEL ACTIVATION CLASSIFICATION
   ============================================================================ */

SELECT
    account_id,
    signup_date,
    data_cutoff_date,
    company_size,
    acquisition_channel,
    industry,
    country,
    eligible_group,
    has_created_lead,
    has_updated_deal,


    /*
    Activation classification:

    1 = Eligible account completed BOTH required workflow events.
    0 = Account did not satisfy the activation definition.

    Not-eligible accounts are assigned 0 but excluded from the
    eligible-cohort activation-rate denominator.
    */

    CASE
        WHEN eligible_group = 'eligible'
            AND has_created_lead = 1
            AND has_updated_deal = 1
                THEN 1
        ELSE 0
    END AS account_status


FROM activation_flag

ORDER BY account_id;
