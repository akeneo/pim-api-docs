# Event Filters

Event filters let you **focus only on the events that matter to you** by applying simple, readable conditions. Instead
of receiving every single event, you can choose to receive just a subset—like changes made by a specific user or updates
to a specific attribute.

This feature helps reduce irrelevant events in your subscription.
However, to truly tailor it to your needs, more specific filtering may be required on the subscriber side.

::: info
**Filters are optional**  
If no filter is defined, your subscription will receive **all events** that match its type and source.
:::

::: tips
For best results, create a dedicated subscription for delta events and apply these filters there.
:::

## How filters work

Filters are defined during the subscription configuration (more details
on [the Subscriptions page](/event-platform/concepts.html)) and are automatically evaluated when an event is processed.
If the event **matches your filter**, it is forwarded to your destination. If not, it is silently skipped.

---

## Available Filters

### User

Filters events based on the user.

**Type:** Field Match  
**Syntax:** `user="<user_uuid>"`  
**Parameter:** UUID string of the user who triggered the event.  
**Example:** `user="57616f6f-1a4d-490e-bc23-c5877d2b30d9"`  
**Supported Events:** All PIM event types, `com.akeneo.pim.*` ([list](/event-platform/available-events.html))

::: tips
Useful for ignoring updates from designated user like job automation.
:::

### User Type
Filters events based on the user type.

**Type:** Field Match  
**Syntax:** `user_type="<user_type>"`  
**Parameter:** type string of the user who triggered the event.  
**Example:** `user_type="api"` Possible values are `user`, `api`, `job`, `system`, and `unknown-user-type`  
**Supported Events:** All PIM event types, `com.akeneo.pim.*` ([list](/event-platform/available-events.html))

::: tips
Useful for ignoring updates from jobs.
:::

---

### Attribute

Filters events based on modified attribute codes.

**Type:** Field Changed  
**Syntax:** `attribute="<attribute_code>"`  
**Parameter:** String identifier of the attribute code  
**Example:** `attribute="description"`  
**Supported Events:**

- `com.akeneo.pim.v1.product-model.updated.delta`
- `com.akeneo.pim.v1.product.updated.delta`

::: tips
Useful for tracking changes to business-critical fields like price, title, or status.
:::

---

### Scope and Channel

Filters product and product-model delta events based on the scope or channel of their modified attribute(s).
For practical reasons, this filter also matches when the modified attribute(s) are non-scopable.

**Type:** Field Exists and Match  
**Syntax:** `scope="<channel_code>"` or `channel="<channel_code>"`  
**Parameter:** String identifier of the channel  
**Example:** `scope="ecommerce"`  
**Supported Events:**

- `com.akeneo.pim.v1.product-model.updated.delta`
- `com.akeneo.pim.v1.product.updated.delta`

::: tips
Useful for filtering updates specific to a distribution channel like "mobile", "print", or "marketplace".
:::

---

### Locale

Filters product or product-model delta events based on the locale of their modified attribute(s).
For practical reasons, this filter also matches when the modified attribute(s) are non-localizable.

**Type:** Field Exists and Match  
**Syntax:** `locale="<locale_code>"`  
**Parameter:** ISO language-region code  
**Example:** `locale="en_US"`  
**Supported Events:**

- `com.akeneo.pim.v1.product-model.updated.delta`
- `com.akeneo.pim.v1.product.updated.delta`

::: tips
Useful for filtering updates specific to a particular language or region.
:::

---

### Product Readiness

Filters product and product-model events based on their readiness on one or more channels.
A product is considered **ready** on a channel when its readiness score reaches 100 for every locale and
readiness configuration that involves it. A channel with no readiness information is not included in the
`ready_on_scopes` list.

The filter reads the `ready_on_scopes` list of the event payload.

::: warning
Became-not-ready events are never delivered to a subscription whose filter uses `ready_on_scopes`, even when
another part of the filter matches. Subscribe to them separately, without this filter, if you need them.
:::

**Type:** Field Match  
**Syntax:** `ready_on_scopes="<channel_code>"`  
**Parameter:** String identifier of the channel  
**Example:** `ready_on_scopes="ecommerce"`  
**Supported Events:**

- `com.akeneo.pim.v1.product.created`
- `com.akeneo.pim.v1.product.updated`
- `com.akeneo.pim.v1.product.updated.delta`
- `com.akeneo.pim.v1.product.became-ready`
- `com.akeneo.pim.v1.product-model.created`
- `com.akeneo.pim.v1.product-model.updated`
- `com.akeneo.pim.v1.product-model.updated.delta`
- `com.akeneo.pim.v1.product-model.became-ready`

This filter composes with the usual operators:

| Filter Expression                                          | Meaning                                     |
|------------------------------------------------------------|---------------------------------------------|
| `ready_on_scopes="ecommerce"`                              | Ecommerce is listed as ready                |
| `ready_on_scopes in ["ecommerce", "mobile"]`               | Ecommerce **or** mobile is listed as ready  |
| `ready_on_scopes="ecommerce" and ready_on_scopes="mobile"` | Ecommerce **and** mobile are listed as ready |
| `not ready_on_scopes="ecommerce"`                          | Ecommerce is absent from `ready_on_scopes`  |

::: info
The `ready_on_scopes` list describes the current state, not only the channels that just changed.
Became-ready events list every channel on which all available readiness scores are 100. A filter on `ecommerce`
therefore also matches a became-ready event triggered by the `mobile` channel when the product was already ready
on `ecommerce`.
:::

::: info
The `ready_on_scopes` list is delivered in the event payload. Readiness scores are only used on the PIM side
to compute it and are never delivered to your destination.
:::

::: warning
If a filter field is not in the event payload, the filter may silently skip the event.
:::
---

### Shopify Store

Filters Shopify app events based on the Shopify store they relate to. A PIM can be connected to several Shopify stores: without this filter, a subscription receives the events of all of them.

The filter reads the `shop` field of the event payload, the myshopify domain of the store.

**Type:** Field Match  
**Syntax:** `shopify_shop="<myshopify_domain>"`  
**Parameter:** myshopify domain of the store, in lowercase, as Shopify returns it  
**Example:** `shopify_shop="eu-store.myshopify.com"`  
**Supported Events:**

- `com.akeneo.shopify.v1.sync.started`
- `com.akeneo.shopify.v1.sync.completed`

Use the `in` operator to receive the events of several stores:

| Filter Expression                                                                 | Meaning                                   |
|-----------------------------------------------------------------------------------|-------------------------------------------|
| `shopify_shop="eu-store.myshopify.com"`                                           | Events of the EU store only               |
| `shopify_shop in ["eu-store.myshopify.com", "us-store.myshopify.com"]`            | Events of the EU **or** US store          |
| `not shopify_shop="eu-store.myshopify.com"`                                       | Events of every store except the EU store |

::: warning
This filter only applies to Shopify app events. A subscription that combines it with other events,
for example `com.akeneo.pim.v1.product.updated`, is rejected with a `400` error.
Create a separate subscription for those events.
:::

::: warning
The domain is not checked against the stores connected to your PIM. A filter on a domain that is misspelled,
written in uppercase, or belongs to a store that is not connected is accepted, but never matches any event.
:::

::: tips
Useful when each store is run by a different team or feeds a different workflow.
:::

---

## Filter Operators

Filters support **basic logic operators** that let you build more flexible and expressive conditions. This means you can
combine or exclude criteria in a single filter expression.

---

### Supported Operators

| Operator | Description                                     |
|----------|-------------------------------------------------|
| `and`    | All conditions must match.                      |
| `or`     | At least one condition must match.              |
| `not`    | Reverse matching condition.                     |
| `in`     | Checks if a field's value is present in a list. |

::: info
**`in` operator behavior used with `channel`, `scope` and `locale` filters:**

For practical reasons, when using the `in` operator with these filters will match not only the values you specify in the list but also any items where the filtered field is null.

For example, the following filter: `locale in ["en_US", "fr_FR"]` will also match events for attributes that are non-localizable.
:::

---

## Filter Examples

| Scenario                    | Filter Expression                                             | Use Case                                                                |
|-----------------------------|---------------------------------------------------------------|-------------------------------------------------------------------------|
| User and Attribute Changes  | `user="john-uuid" and attribute="price"`                      | Track price changes made by a specific user                             |
| Multiple Attributes (or)    | `attribute="description" or attribute="title"`                | Track changes to customer-facing content                                |
| Multiple Attributes (in)    | `attribute in ["description", "title"]`                       | A more concise way to track changes to multiple attributes              |
| Exclude System Updates      | `not user="system"`                                           | Focus on human-made changes only                                        |
| Exclude Specific Attributes | `not (attribute in ["price", "internal_notes"])`              | Focus on content changes while ignoring logistical or internal updates. |
| Complex Filtering           | `(attribute="name" and locale="fr_FR") and not user="system"` | Monitor French content updates while excluding automated changes        |
| Product Readiness           | `ready_on_scopes in ["ecommerce", "mobile"]`                  | Trigger your export flows when products are ready on your sales channels |
| Shopify Store               | `shopify_shop="eu-store.myshopify.com"`                       | Follow the synchronizations of one Shopify store only                   |

::: tips
Remember to use parentheses to group conditions when combining multiple operators. This ensures correct evaluation order
and makes the filter more readable.
:::

## Limitations & Rules

### Filter Constraints

| Constraint               | Limit          | Description                                    |
|--------------------------|----------------|------------------------------------------------|
| Filters per subscription | 1              | Only one filter expression per subscription    |
| Maximum length           | 500 characters | Total length of filter expression              |
| Maximum operators        | 10             | Number of logical operators in a single filter |

### Syntax Rules

#### String Values

All values must be wrapped in double quotes:

- `user="system"`: ✅
- `user=system`: ❌

#### Grouping Conditions

Use parentheses to group conditions and control evaluation order:
`user="system" and (attribute="name" or attribute="description")`

#### Query Complexity

Complex filters may be rejected if they:

- Have deeply nested conditions
- Use too many operators
- Exceed length limits

::: tips
If your filter is rejected, try:

- Splitting into multiple subscriptions
- Simplifying the logic
- Reducing nesting levels
  :::

::: panel-link Let's see our best practices! [Next](/event-platform/best-practices.html)
:::
