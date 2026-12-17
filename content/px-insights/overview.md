# PX Insights Overview

**PX Insights** is a powerful add-on module that provides a comprehensive view of your product performance.
It works by collecting and analyzing a wide range of customer behavior and shopping signals, turning them into actionable
insights that help you grow sales and reduce returns. To learn more, visit our [help center](https://help.akeneo.com/discovering-px-insights/what-is-px-insights).

## Prerequisites

To use PX Insights and the associated API, you must:

- Be an active PX Insights customer.
- Have valid API credentials to use the PX Insights API (see “Getting Access” below).

## The Role of the PX Insights API

The PX Insights API serves two purposes:

- **Ingestion**: feed ratings and reviews data into the module from systems that we do not have a pre-built integration for.
- **Suggestions**: read the AI-driven suggestions that PX Insights produces from its analyses, and use them in your own tools and workflows.

### Ingestion

To ensure the PX Insights module has the most complete data set, the ingestion API allows you to push ratings and
reviews from systems that we do not have a pre-built integration for.

This is ideal for clients who use:

- Homegrown, in-house ratings and reviews systems.
- Third-party platforms that are not natively supported by PX Insights.

### Suggestions

PX Insights analyzes your products and the signals collected about them, and suggests what to change in the product data,
the data model or elsewhere to improve the product experience. For example, a suggestion can make products easier for
AI assistants and search engines to understand and recommend (AI discoverability).

The suggestions API gives you read access to these suggestions, at two levels:

- **Catalog suggestions**: an action aggregated across the catalog, e.g. "create width, height and depth attributes", with its priority and the number of products concerned.
- **Product suggestions**: the same action for one product or product model, from the analysis of this product.

This lets you, for instance, build dashboards, feed your own enrichment workflows, or prioritize the work of your product teams.

## API Scope

The current version of the PX Insights API provides:

| Domain      | Capability                                  | Endpoints                                                          |
|-------------|---------------------------------------------|--------------------------------------------------------------------|
| Reviews     | Push ratings and reviews                    | `POST /api/v1/reviews/ingest/async`<br>`POST /api/v1/reviews/ingest` |
| Suggestions | List the catalog suggestions                | `GET /api/v1/suggestions/catalog`                                  |
| Suggestions | List the product suggestions of a catalog suggestion | `GET /api/v1/suggestions/catalog/{action_type}/{code}/products` |
| Suggestions | Search the product suggestions              | `GET /api/v1/suggestions/products`                                 |

Support for additional data signals and capabilities will be added in future releases.
For more details about ratings and reviews data, check [this article](https://help.akeneo.com/discovering-px-insights/rating-reviews).


::: panel-link Getting Started [Next](/px-insights/getting-started.html)
:::
