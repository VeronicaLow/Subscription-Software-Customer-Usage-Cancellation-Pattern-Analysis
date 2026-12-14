# Subscription Software Customer Usage and Cancellation Pattern Analysis
This project uses SQL and PostgreSQL to analyse customer subscriptions, plan usage and cancellation patterns in a Software-as-a-Service (SaaS) business.

The objective is to understand which customer segments and subscription plans experience higher cancellation rates, investigate patterns that may be associated with customer cancellations, and identify opportunities to improve customer retention.

The analysis uses SQL to explore customer distribution, subscription performance, monthly recurring revenue (MRR), seat utilisation, subscription duration and payment behaviour.

## Tools
PostgreSQL · VS Code

**SQL skills:** JOINs, aggregations, GROUP BY, CASE WHEN, CTEs, window functions and date calculations.

## Lets connect:
[Go to my LinkedIn](https://www.linkedin.com/in/veronica-low-4a4b931bb/)

## Dataset
**Source:** [Analytics Engineering – SaaS Subscriptions & Customer Churn Dataset](https://www.analyticsengineering.com/sql/playground?dataset=saas-subscriptions)

5 related tables: accounts, plans, subscriptions, invoices, payments.

  ## Key findings
The key findings show the following logical progression of my investigation/analysis of the dataset:
1. Understand the customer base.
2. Understand subscription revenue.
3. Identify where cancellations occur.
4. Investigate potential usage-related patterns.
5. Examine subscription duration.
6. Investigate payment behaviour.

### 1. Which customer segments contribute the most to active subscription revenue?
SMBs represent the largest customer segment across all regions, accounting for 70.0% of active accounts. However, they contribute only 24.1% of active MRR.

| Segment | Active Accounts | Share of Accounts | Active MRR | Share of MRR |
|---|---:|---:|---:|---:|
| Enterprise | 246 | 6.1% | $461,008 | 33.2% |
| Mid-market | 966 | 23.9% | $591,734 | 42.7% |
| SMB | 2,823 | 70.0% | $334,699 | 24.1% |

**Finding:** Enterprise customers generate the highest average active MRR per account ($1,874), despite representing only 6.1% of active accounts. This demonstrates that customer volume and revenue contribution do not necessarily move together.

### 2. Which subscription plans generate the most MRR, and how are they used across customer segments? (active subscriptions only)
Enterprise generates the highest active MRR despite having the fewest active subscriptions, while Starter has the highest subscription volume.

| Plan | Active Subscriptions | Active MRR | Share of MRR |
|---|---:|---:|---:|
| Enterprise | 223 | $558,069 | 40.2% |
| Scale | 548 | $458,912 | 33.1% |
| Growth | 1,313 | $272,071 | 19.6% |
| Starter | 1,951 | $98,389 | 7.1% |

Plan distribution also differs by customer segment:

- Enterprise customers: 62.2% Enterprise plan.
- Mid-market customers: 54.9% Growth plan.
- SMB customers: 69.1% Starter plan.

**Finding:** Higher-tier plans contribute disproportionately to active MRR, while lower-tier plans account for most subscriptions. This makes it important to examine whether cancellation patterns also differ between plans and customer segments.

<img width="567" height="203" alt="image" src="https://github.com/user-attachments/assets/1d47c0d9-2095-42c9-9818-43740eacd7b7" />

### 3. Which customer segments and subscription plans have the highest cancellation rates?

Of the 5,000 recorded subscriptions, 965 (19.3%) are cancelled.

Overall cancellation rates are relatively similar across plans, ranging from 18.4% to 21.2%. However, comparing customer segments and plans together reveals some differences.

| Customer Segment | Plan | Cancelled / Total | Cancellation Rate |
|---|---|---:|---:|
| Enterprise | Enterprise | 44 / 197 | 22.34% |
| SMB | Growth | 196 / 979 | 20.02% |
| Mid-market | Scale | 91 / 457 | 19.91% |
| SMB | Starter | 482 / 2,433 | 19.81% |
| SMB | Scale | 21 / 110 | 19.09% |
| Mid-market | Enterprise | 16 / 86 | 18.60% |
| Mid-market | Growth | 100 / 630 | 15.87% |
| Enterprise | Scale | 15 / 108 | 13.89% |

**Finding:** Enterprise customers on the Enterprise plan have the highest cancellation rate (22.34%), compared with 13.89% for Enterprise customers on Scale. This 8.45-percentage-point difference suggests that retention patterns should be examined at a more detailed level rather than relying on overall cancellation rates.

<img width="1057" height="300" alt="image" src="https://github.com/user-attachments/assets/eca11f5a-2ab8-407f-b0de-cee59c2c306a" />

### 4.  Is lower seat utilisation associated with higher subscription cancellations?
Seat utilisation was compared between active and cancelled subscriptions across customer segments and plans.

Enterprise-plan customers use a smaller proportion of their included seat capacity than most other customer groups.

For example, active Enterprise customers use 69.0% of included seats, while active mid-market Enterprise customers use 66.6%.

Comparing active and cancelled subscriptions reveals that the relationship is not consistent:

| Segment / Plan | Active Utilisation | Cancelled Utilisation |
|---|---:|---:|
| Enterprise / Enterprise | 69.00% | 64.04% |
| Enterprise / Scale | 84.30% | 99.47% |
| Mid-market / Enterprise | 66.55% | 71.61% |
| Mid-market / Growth | 83.43% | 81.45% |
| Mid-market / Scale | 86.11% | 87.54% |
| SMB / Growth | 80.94% | 81.73% |
| SMB / Scale | 88.07% | 76.71% |
| SMB / Starter | 74.41% | 74.07% |

**Finding:** Cancelled subscriptions do not consistently show lower seat utilisation. Some groups have lower utilisation before cancellation, while others have higher utilisation. Therefore, seat utilisation alone does not adequately explain cancellation patterns.

### 5.  How long do customers typically remain subscribed before cancelling? (cancelled subscriptions only)

Median subscription duration was calculated for cancelled subscriptions across different customer segments and plans.

For cancelled subscriptions, median duration varies across customer segments and plans.

- Enterprise / Enterprise: 387 days.
- Mid-market / Scale: 379 days.
- SMB / Growth: 350 days.
- SMB / Starter: 341 days.
- Enterprise / Scale: 316 days.
- Mid-market / Growth: 275.5 days.

**Finding:** Mid-market Growth subscriptions have the shortest median duration before cancellation (275.5 days). This may indicate an opportunity to investigate earlier customer engagement and retention efforts. These results describe cancelled subscriptions only, not the lifetime of all customers. It also shows when cancellations occur, but does not explain why customers leave.

### 6. Are failed payments associated with subscription cancellations?

The analysis compared payment failures at both subscription and invoice level.

| Metric | Active | Cancelled |
|---|---:|---:|
| Subscriptions | 4,035 | 965 |
| Subscriptions with at least one failed payment | 72.07% | 61.76% |
| Average invoices per subscription | 18.29 | 12.09 |
| Invoices with at least one failed payment attempt | 8.41% | 8.42% |

<img width="896" height="128" alt="image" src="https://github.com/user-attachments/assets/b47bb7a7-c61c-4d10-9c14-8a09d876b0fa" />

**Finding:** Although a higher proportion of active subscriptions experienced at least one failed payment attempt (72.07%), active subscriptions also generated more invoices (18.29). At invoice level, failure rates were almost identical (4.41% vs 8.42%).

This suggests that the higher proportion of active subscriptions with at least one failed payment may partly reflect greater exposure to payment attempts rather than a stronger relationship with cancellation.


## Business Recommendations

Based on the analysis, here are some areas that are recommended for further investigation:

1. **Review Enterprise-plan retention:** Investigate why Enterprise customers on the Enterprise plan have higher cancellation rates than those on the Scale plan. Customer feedback, pricing expectations and plan suitability may provide further insight.

2. **Review seat allocation:** Assess whether Enterprise-plan seat allowances align with actual customer requirements, particularly given the lower utilisation among active Enterprise-plan customers.

3. **Improve early retention efforts:** Investigate onboarding and customer engagement among mid-market Growth customers, whose cancelled subscriptions have the shortest median duration.

4. **Monitor payment recovery:** Review payment retry and recovery processes. Although invoice-level failure rates are similar, improving payment recovery may still help reduce operational issues.

## Limitations of this project
- The analysis is based on a synthetic dataset and should not be interpreted as evidence about an actual SaaS company's customers.
- Cancellation rates represent the proportion of recorded subscriptions marked as cancelled, not churn over a defined time period.
- The findings are descriptive and do not establish that any particular factor causes cancellations.
- Subscription duration is calculated for cancelled subscriptions only.
- Failed payment attempts do not necessarily mean invoices remained unpaid.
- The dataset does not include customer feedback, cancellation reasons or detailed plan feature usage, which would help with further investigation on what exactly needs to be done.



