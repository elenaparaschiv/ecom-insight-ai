# Business problem: investigating a sales decline

[Back to README](../README.md)

## Problem Statement

The e-commerce business behind EcomInsight AI operates across five
European markets, generating data from orders, payments, returns,
products, and marketing activities.

When unexpected revenue changes occur, analysts must combine these
datasets, validate financial metrics, and investigate performance
across different business dimensions to understand the underlying factors.

## Case Study: August–September 2026

During a performance review, analysts identified a **35.7% sales decline**
between August and September 2026.

| Metric                  |          Value |
| ----------------------- | -------------: |
| August 2026 Sales       |     932,482.14 |
| September 2026 Sales    |     599,619.63 |
| Absolute Decline        | **332,862.51** |
| Month-over-Month Change |     **-35.7%** |

### Key Findings

The investigation revealed:

| Area                       | Finding                                           |
| -------------------------- | ------------------------------------------------- |
| **Order Volume**           | Accounted for **97.1%** of the decline            |
| **Average Order Value**    | Accounted for **2.9%** of the decline             |
| **Product Performance**    | Electronics was the largest contributing category |
| **Geographic Performance** | Sweden contributed most among the five markets    |
| **Marketing Performance**  | Paid Search was the largest contributing channel  |

These findings show **where revenue losses were concentrated**, helping analysts prioritize further investigation across products, markets, and marketing channels.

## From Manual Analysis to AI-Powered Insights

The September decline highlights a broader challenge:
**business investigations often require repetitive manual analysis.**

EcomInsight AI is designed to make these investigations accessible
through an AI-powered interface, allowing business users to ask:

- Why did revenue decline last month?
- Which products contributed most to the decline?
- Which markets are underperforming?
- Are increasing returns affecting profitability?
- Which marketing channels are driving revenue changes?

The planned AI agent will retrieve trusted business metrics,
investigate contributing factors, and generate evidence-based
explanations without requiring users to write SQL.

**The goal is to build a reusable analytical solution that supports
faster investigations across different business scenarios,
not just a single revenue decline.**

### Explore the Technical Solution

- [Solution Architecture](architecture.md)
- [AI Agent Lifecycle](agent-lifecycle.md)
