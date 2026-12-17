# Getting Started

This guide provides a step-by-step walkthrough to help you use the PX Insights API.
By the end, you’ll have successfully authenticated, triggered the synchronization of your reviews, and read the suggestions
PX Insights produced for your catalog.

## Prerequisites

Before proceeding, make sure you have either a <a href="https://api.akeneo.com/apps/create-custom-app.html" target="_blank">Custom App</a> or a standard <a href="https://api.akeneo.com/getting-started/connect-the-pim-4x/step-1.html#you-said-connection" target="_blank">Connection</a> to an Akeneo PIM.

To learn how to create a connection, refer to the <a href="https://api.akeneo.com/documentation/authentication.html#client-idsecret-generation" target="_blank">Authentication Guide</a>.
If you're setting up a custom App, follow <a href="https://api.akeneo.com/tutorials/how-to-get-your-app-token.html" target="_blank">this tutorial</a> to obtain an App token.

---

## Using Postman

The easiest way to explore the PX Insights API is via our Postman Collection.

### 1. Import the Postman Collection

1. Download the <a href="https://storage.googleapis.com/akecld-prd-cipr-prd-api-assets/generated_postman_collection.json" target="_blank">Postman Collection</a>
2. Download the <a href="https://storage.googleapis.com/akecld-prd-cipr-prd-api-assets/postman_environment_template.json" target="_blank">Postman environment template</a>
3. Import both files into Postman (see <a href="https://learning.postman.com/docs/getting-started/importing-and-exporting/importing-data/" target="_blank">this guide</a> if needed)

### 2. Configure the environment

The collection includes a built-in script to handle authentication when using a PIM connection.

Fill in the environment variables with your PIM connection credentials — if valid, the script will automatically generate an `access_token`.

![postman-collection.png](../img/px-insights/postman-collection.png)

### 3. Trigger the synchronization of your reviews

1. Select your Postman environment
2. Use the `Ingest reviews data asynchronously` request
3. Paste your review payload and send it

---

## Using Curl

### 1. Set up authentication

This example uses a PIM `connection` to authenticate and retrieve an API token.


**Set environment variables:**
```bash
export CLIENT_ID="your-client-id"
export CLIENT_SECRET="your-client-secret"
export API_USERNAME="your-API-username"
export API_PASSWORD="your-API-password"
export TARGET_PIM_URL="https://your-pim.cloud.akeneo.com"
```

Replace the placeholders with your actual credentials and host URL.

**Encode the Client ID and Secret in base64 format, separated by a colon `:`:**
```bash [snippet:Shell]
export BASE64_ENCODED_CLIENTID_AND_SECRET=$(echo -n "$CLIENT_ID:$CLIENT_SECRET" | base64 -w 0)
# For Mac users, remove the -w 0 option
```

**Get your API token:**
```bash [snippet:Shell]
 curl --request POST "$TARGET_PIM_URL/api/oauth/v1/token" \
  --header "Content-Type: application/json" \
  --header "Authorization: Basic $BASE64_ENCODED_CLIENTID_AND_SECRET" \
  --data-raw '{
    "grant_type": "password",
    "username": "'"$API_USERNAME"'",
    "password": "'"$API_PASSWORD"'"
  }'
```

**Store the access_token from the response:**
```bash [snippet:Shell]
export PIM_API_TOKEN="..." # Replace with the actual token
```

::: info
ℹ️ Tokens are valid for one hour.
:::

::: info
🛠 You may also use a custom App. As long as you have a valid `client_id` and API token, you're good to go.
:::

### 2. Trigger the synchronization of your reviews

From here, we'll use the PX Insights REST API at: https://px-insights.app.akeneo.cloud/api/v1

::: info
🛠 For all requests to the PX Insights API, you must include these headers: `X-PIM-URL`, `X-PIM-TOKEN`, and `X-PIM-CLIENT-ID`.
:::

**Asynchronous mode (recommended)**

This is the standard production-safe endpoint:
```bash [snippet:Shell]
curl --request POST 'https://px-insights.app.akeneo.cloud/api/v1/reviews/ingest/async' \
 --header "X-PIM-URL: $TARGET_PIM_URL" \
 --header "X-PIM-TOKEN: $PIM_API_TOKEN" \
 --header "X-PIM-CLIENT-ID: $CLIENT_ID" \
 --header 'Content-Type: application/json' \
 --data-raw '{
  "sync_id": "1a2b6453-45d0-4892-b3f6-836c2d2be758",
  "review": {
    "product_identification": {
      "origin": "Yotpo",
      "metadata": {
        "sku": "product-123"
      }
    },
    "raw_reviews": [
      {
        "external_id": "review-001",
        "score": 5,
        "title": "Excellent product!",
        "text": "This product exceeded my expectations. The quality is outstanding and it works perfectly."
      },
      {
        "external_id": "review-002",
        "score": 3,
        "title": "Good but could be better",
        "text": "The product is good overall, but I had some issues with the packaging."
      }
    ]
  }
}'
```

**Synchronous mode (development only)**

For troubleshooting and debugging during development, you can use the **synchronous** endpoint:
```bash [snippet:Shell]
curl --request POST 'https://px-insights.app.akeneo.cloud/api/v1/reviews/ingest/' \
 --header "X-PIM-URL: $TARGET_PIM_URL" \
 --header "X-PIM-TOKEN: $PIM_API_TOKEN" \
 --header "X-PIM-CLIENT-ID: $CLIENT_ID" \
 --header 'Content-Type: application/json' \
 --data-raw '{ ... }'
```

::: warning
This endpoint processes reviews immediately and returns the ingested review in the response.
⚠️ It is not intended for production use. Rate limits are much stricter, and it should only be used for debugging.
:::

**Request Body Parameters:**

Both endpoints take the same envelope: the review data under the `review` key, along with the synchronization metadata.

| Parameter                                    | Type   | Required | Description                                                                       |
|----------------------------------------------|--------|----------|-----------------------------------------------------------------------------------|
| `sync_id`                                    | string | **yes**  | UUID you generate to identify the synchronization operation. Accepted but ignored by the synchronous endpoint, which creates no synchronization report |
| `review`                                     | object | **yes**  | The consolidated review data for one product, coming from a single origin          |
| `review.product_identification`              | object | **yes**  | Information to identify the product associated with the reviews                    |
| `review.product_identification.origin`       | string | **yes**  | Source identifier for the reviews (e.g., Yotpo, Amazon, your own website)          |
| `review.product_identification.metadata`     | object | no       | Additional information to identify the product                                     |
| `review.product_identification.metadata.sku` | string | no       | Product SKU that these reviews are associated with                                 |
| `review.raw_reviews`                         | array  | no       | Collection of review objects to be ingested (500 max per request)                  |
| `review.raw_reviews[].external_id`           | string | **yes**  | Unique identifier for the review in your system                                    |
| `review.raw_reviews[].score`                 | number | **yes**  | Rating score for the review (1–5)                                                  |
| `review.raw_reviews[].title`                 | string | no       | Review title or headline                                                           |
| `review.raw_reviews[].text`                  | string | no       | The full review content                                                            |

**Response:**

The two endpoints share the same payload, but not the same response.

Asynchronous endpoint: upon successful submission, the API returns a `202 Accepted` acknowledging receipt of your reviews for background processing.

```json [snippet:Response]
"reviews received for processing"
```

Synchronous endpoint: the reviews are ingested during the request, and the API returns a `200 OK` with the ingested review,
so that the reconciled product identification and the computed aggregates are immediately visible.

```json [snippet:Response]
{
  "uuid": "3f8e1c02-64b5-4a2f-9d1a-6c0f2b7e5a41",
  "product_identification": {
    "product_uuid": "8b1f5a3e-2c47-4d9b-9f0a-71e6c8d4b2a9",
    "product_type": "product",
    "origin": "Yotpo",
    "metadata": {
      "sku": "product-123"
    }
  },
  "sync_date": "2025-06-12T09:31:44.512Z",
  "average_score": 4,
  "maximum_score": 5,
  "count": 2,
  "breakdown": { ... },
  "raw_reviews": [ ... ]
}
```

**Possible Error Responses:**

- `400 Bad Request`: Invalid request format or missing required fields
- `401 Unauthorized`: Invalid authentication credentials
- `403 Forbidden`: Not authorized to perform this action
- `404 Not Found`: No product matches the given identification (synchronous endpoint only)
- `500 Internal Server Error`: Server-side error, retry recommended

### 3. Read your suggestions

The suggestions endpoints are read-only `GET` endpoints, using the same headers as the ingestion endpoints.

**List the catalog suggestions**

Catalog suggestions aggregate, across your catalog, the product suggestions of the same action:
```bash [snippet:Shell]
curl --request GET 'https://px-insights.app.akeneo.cloud/api/v1/suggestions/catalog?action_type=data_model&limit=10' \
 --header "X-PIM-URL: $TARGET_PIM_URL" \
 --header "X-PIM-TOKEN: $PIM_API_TOKEN" \
 --header "X-PIM-CLIENT-ID: $CLIENT_ID"
```

```json [snippet:Response]
{
  "items": [
    {
      "action_type": "data_model",
      "code": "create_attribute_dimensions",
      "title": "Create Attribute Dimensions",
      "description": "Add width, height and depth attributes so AI assistants can answer size questions.",
      "long_description": "Products in the furniture family lack dimensions. Adding width, height and depth attributes would let AI assistants answer size-related questions accurately, which is one of the top reasons shoppers abandon a product page.",
      "priority": "high",
      "mentions_count": 42,
      "affected_families_count": 3,
      "status": null
    }
  ],
  "items_count": 12,
  "total_products_analyzed": 310,
  "generated_at": "2026-11-30T10:00:00Z",
  "_links": {
    "next": {
      "href": "/api/v1/suggestions/catalog?search_after=eyJ2IjoxLCJvIjoxMCwiaCI6ImFiYzEyMyIsInQiOiIyMDI2LTExLTMwVDEwOjAwOjAwWiJ9&limit=10"
    }
  }
}
```

**List the product suggestions of a catalog suggestion**

Use the `action_type` and `code` of a catalog suggestion to get the products for which this action was suggested.
Pass the same filters (`country`, `family_code`, `start_date`, `end_date`) as the ones used to list the catalog suggestions:
```bash [snippet:Shell]
curl --request GET 'https://px-insights.app.akeneo.cloud/api/v1/suggestions/catalog/data_model/create_attribute_dimensions/products?with_count=true' \
 --header "X-PIM-URL: $TARGET_PIM_URL" \
 --header "X-PIM-TOKEN: $PIM_API_TOKEN" \
 --header "X-PIM-CLIENT-ID: $CLIENT_ID"
```

```json [snippet:Response]
{
  "items": [
    {
      "product_uuid": "550e8400-e29b-41d4-a716-446655440000",
      "product_model_code": null,
      "family_code": "shoes",
      "analysis_uuid": "660e8400-e29b-41d4-a716-446655440000",
      "analysis_date": "2026-11-15T10:30:00Z",
      "analysis_type": "AI Discovery",
      "action_type": "data_model",
      "code": "create_attribute_dimensions",
      "title": "Create Attribute Dimensions",
      "description": "Products in the shoes family lack dimensions.",
      "suggested_attributes": [
        {
          "code": "width",
          "type": "pim_catalog_metric",
          "description": "Product width for size-related questions"
        }
      ],
      "country": "FR"
    }
  ],
  "items_count": 42,
  "generated_at": "2026-11-30T10:00:00Z",
  "_links": {
    "next": {
      "href": "/api/v1/suggestions/catalog/data_model/create_attribute_dimensions/products?search_after=eyJ2IjoxfQ&limit=10"
    }
  }
}
```

**Search the product suggestions**

Search the product suggestions directly, for instance all the suggestions for one product:
```bash [snippet:Shell]
curl --request GET 'https://px-insights.app.akeneo.cloud/api/v1/suggestions/products?product_uuid=550e8400-e29b-41d4-a716-446655440000' \
 --header "X-PIM-URL: $TARGET_PIM_URL" \
 --header "X-PIM-TOKEN: $PIM_API_TOKEN" \
 --header "X-PIM-CLIENT-ID: $CLIENT_ID"
```

By default, only the latest analysis of each product is used. Pass `analyses=all` to include every analysis still kept.

**Query Parameters:**

| Parameter            | Catalog suggestions | Catalog → products | Product suggestions | Description                                                                                       |
|----------------------|:-------------------:|:------------------:|:-------------------:|---------------------------------------------------------------------------------------------------|
| `country`            | ✓                   | ✓                  | ✓                   | Only use the analyses made for this country (ISO 3166-1 alpha-2 code, e.g. `FR`)                 |
| `family_code`        | ✓                   | ✓                  | ✓                   | Only use the analyses of the products of this family                                              |
| `action_type`        | ✓                   | path parameter     | ✓                   | `product_data`, `data_model`, `technical` or `marketing`                                          |
| `start_date`         | ✓                   | ✓                  | ✓                   | Only use the analyses started on or after this day (RFC 3339, applied as a whole UTC day)         |
| `end_date`           | ✓                   | ✓                  | ✓                   | Only use the analyses started on or before this day (RFC 3339, applied as a whole UTC day)        |
| `product_uuid`       |                     |                    | ✓                   | Only return the suggestions for this product                                                      |
| `product_model_code` |                     |                    | ✓                   | Only return the suggestions for this product model                                                |
| `analyses`           |                     |                    | ✓                   | `latest` (default): only the latest analysis of each product; `all`: every analysis still kept    |
| `with_count`         |                     | ✓                  | ✓                   | When `true`, `items_count` is the total number of results (`null` otherwise)                      |
| `limit`              | ✓                   | ✓                  | ✓                   | Page size, from 1 to 100 (default: 10)                                                            |
| `search_after`       | ✓                   | ✓                  | ✓                   | Opaque pagination cursor: use the `_links.next.href` of the previous page                         |

**Action types:**

The `action_type` tells who carries out the action:

- `product_data`: fill or improve the values of existing attributes.
- `data_model`: create new attributes. The product suggestions then list the attributes to create in `suggested_attributes`.
- `technical`: a technical change outside the PIM, such as structured data on the product pages.
- `marketing`: a marketing action outside the PIM.

**Possible Error Responses:**

- `400 Bad Request`: Invalid parameters, or a `search_after` cursor used with different filters than the page that produced it
- `401 Unauthorized`: Invalid authentication credentials
- `404 Not Found`: No catalog suggestion matches the given `action_type` and `code`
- `410 Gone`: The version of the list you were paging through is no longer available. Start again from the first page
- `500 Internal Server Error`: Server-side error, retry recommended

::: panel-link Let's see the API reference! [Next](/px-insights/key-platform-behaviors.html)
:::
