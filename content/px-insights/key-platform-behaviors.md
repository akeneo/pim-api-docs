# Key Platform Behaviors

## Asynchronous Processing of Ingested Data

The PX Insights API processes reviews asynchronously. When you submit reviews to the `/api/v1/reviews/ingest/async` endpoint, it is placed in a processing queue. This approach offers several benefits:

- **Improved reliability**: Requests return quickly without waiting for review processing to complete.
- **Enhanced scalability**: The system handles large volumes of reviews without performance degradation.
- **Simplified client logic**: You don’t need to implement complex retry or timeout handling in your client application.

For development and troubleshooting purposes, a **synchronous** endpoint is also available at `/api/v1/reviews/ingest`. This endpoint processes reviews immediately and returns results in the response.
It is **intended only for non-production use**, such as debugging.
Please note that rate limits for this endpoint are **much more restrictive**, and using it in production environments is not supported.

## Error Handling, Retries, and Rate Limiting

The PX Insights API intelligently manages errors, retries, and rate limiting to ensure reliable operation:

### Automatic Error Handling and Retries

When reviews are submitted:

1. The API acknowledges receipt of the data immediately.
2. If errors occur during processing, the system retries automatically using intelligent backoff strategies.
3. Permanent failures are logged and made available for review by administrators.

### PIM Rate Limiting Management

PX Insights includes built-in logic to handle rate limits when interacting with your Akeneo PIM:

1. **Automatic throttling**: The system respects your PIM’s API rate limits and adjusts request frequency accordingly.
2. **Queue prioritization**: During high-load periods, requests are queued and prioritized based on system conditions.
3. **Back-pressure handling**: If the PIM API becomes unavailable or overloaded, PX Insights reduces throughput and retries later.
4. **Automatic recovery**: Once rate limits reset or the PIM becomes responsive again, processing resumes automatically — no action required on your side.

These mechanisms ensure stability and performance, even under heavy load, without requiring additional logic in your integration.

## ID Reconciliation

PX Insights uses a flexible and reliable ID reconciliation system to associate each review with the correct product in your PIM.

1. **Direct product identification**: If your request includes `product_type` and either `product_uuid` or `product_model_code`, PX Insights uses these for direct mapping.
2. **Metadata-based matching**: If direct identifiers are missing, PX Insights uses the `metadata` object — typically the `sku` — to find the matching product.
3. **Flexible mapping logic**: Additional metadata fields can be leveraged to improve matching accuracy where needed.

To maximize reconciliation success, always include at least one reliable identifier — preferably the `sku` — in the `metadata` object of your request.

## Suggestions

### Catalog and product suggestions

PX Insights suggests actions at two levels:

- A **product suggestion** is an action for one product or product model, from one analysis of this product.
- A **catalog suggestion** aggregates the product suggestions of the same action across the catalog. It is identified by its `action_type` and its `code`, and tells how many products (`mentions_count`) and families (`affected_families_count`) are concerned.

A catalog suggestion is built for a set of filters (`country`, `family_code`, `start_date`, `end_date`). To get the
product suggestions behind it, call `GET /api/v1/suggestions/catalog/{action_type}/{code}/products` with the same filters.

New kinds of suggestions can be added over time: your integration must accept `code` values it doesn't know yet.

### Identifiers are not permanent

The `code` of a catalog suggestion can change when new products are analyzed, for example when similar product
suggestions are grouped differently. Use the identifiers of a list right away, and list again rather than storing them.

### Freshness

The catalog suggestions are built from the product analyses processed so far, and built again when more are processed.
Analyses that just finished are added within a few minutes, once processed. The `generated_at` field of the response
tells when the returned list was built.

### Order

- **Catalog suggestions**: suggestions about product data and the data model come first, then technical and marketing ones. Inside each group, they are ordered by `priority` (`high`, `medium`, then `low`), then by `mentions_count` descending.
- **Product suggestions**: most recent analyses first.

The order is stable across the pages of the same list.

### Status

The `status` of a catalog suggestion reflects the progress set by the users in the PIM: `done` when all its product
suggestions are done, `hidden` when all are hidden, and `todo` otherwise. It is `null` when none has a status yet, or
when suggestion tracking is not enabled for the PIM.

### Pagination

All the suggestions endpoints use cursor-based pagination with `search_after`, as in the other Akeneo APIs:

1. Call the endpoint without `search_after` to get the first page.
2. If the response contains `_links.next.href`, call this URL to get the next page. Its absence means you reached the last page.

The cursor is opaque: do not build or modify it. It is bound to:

- **Its filters**: using it with different filters returns `400 Bad Request`.
- **The version of the list it started on**, so that every page comes from the same version and the data is consistent across pages. If that version is no longer available, the response is `410 Gone`: start again from the first page.

By default, `items_count` is only computed for the catalog suggestions. For the product suggestions, pass `with_count=true` to get the total number of results.

::: panel-link Let's see the API reference! [Next](/px-insights/api-reference.html)
:::
