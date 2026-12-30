# Key platform behaviors

Your subscribing service implementation and architecture must deal with the following capabilities and constraints to consume events from the platform at its best.

## At least once

We're not in a "at most once" paradigm but in a **`at least once`** one. This paradigm involves two things your service must compose with:

- Expect duplicates
- Expect un-ordered events

To help identify duplicated events and deal with un-ordered events if it's something critical for your business, you can rely on both fields  **`id`** and **`time`** from the event, which provide unique identifiers and publication timestamp for each event.

## Optimized throughput

If your subscription has an HTTPS destination, our delivery engine adapts the event delivery rate based on your system's capacity, operating within these limits:

**Maximum rate:** `100` events per second

**Minimum rate:** `1` event per second


The throughput automatically adjusts between these limits based on your endpoint's responses:
- `2xx` (e.g. `200 OK` or `202 Accepted`): The delivery rate gradually increases up to the maximum rate
- `429 Too Many Requests`: The delivery rate decreases to prevent system overload

::: warning
Events that are throttled and remain undelivered for more than one hour will negatively impact your success rate, as it indicates a potential queuing risk. This may trigger the [suspension policy](/event-platform/key-platform-behaviors.html#suspension-policy).
:::

Consider using another [subscription type](/event-platform/concepts.html#subscription-types) to get around these limitations.


## Delivery timeout

Specifically for the HTTPS destination type, the delivery timeout ensures that messages are processed within a specified  time frame. Your endpoint is expected to acknowledge each event with a `2xx` status (e.g. `200 OK` or `202 Accepted`) within **`5 seconds`**. If processing exceeds this duration, the event will enter the retry process ([see below](/event-platform/key-platform-behaviors.html#retry-policy-for-transient-failures)).

Under normal circumstances, your HTTPS endpoint must handle the event as fast as possible.
**Our recommendation** is to put the message in a `queuing system` or in a `database` for asynchronous processing.

## Retry policy for transient failures

Our retry policy helps ensure event delivery during transient failures, allowing for multiple attempts to deliver messages when temporary issues arise. The retry back-off mechanism is managed internally and is not configurable on a per-tenant basis.

If your destination is unable to ingest an event, we will retry deliver as follow:
 - First retry: 5 minutes after the previous attempt.
 - Second retry: 10 minutes after the previous attempt.
 - Third retry: 20 minutes after the previous attempt.

These retries are on a best-effort basis and apply only to transient errors or timeouts. After **three retry attempts**, the message is dropped.
This type of failure may trigger the suspension policy ([see below](/event-platform/key-platform-behaviors.html#suspension-policy)).

## Suspension policy

Our system enforces a strict suspension policy to ensure the integrity and reliability of event delivery. We distinguish two types of suspension conditions: criteria-based suspensions and threshold-based suspensions.

### Criteria-Based Suspension:

Your subscription is immediately suspended if you meet one of these conditions:

- Your HTTPS endpoint responds with a `404 Not Found` HTTP status.
- Your HTTPS endpoint responds with `3xx Redirection` HTTP statuses, as we do not support redirections.
- We're not authorized to publish message in your Google Cloud Topic.

### Threshold-Based Suspension:

This type of suspension is based on the success rate of your HTTPS endpoint. If the success rate drops below 90% within the last rolling hour, your subscription will be suspended.

Here are the errors type that decrease the success rate:

- `5XX Server Error` HTTP statuses
- `429 Too Many Requests` HTTP statuses (while the event remains undelivered for more than one hour)
- `4xx Client Error Response` HTTP status
- Delivery timeout

When the platform suspends, revokes, or resumes your subscription, a notification is sent on the channels configured on your subscriber. By default an email is sent to the `technical_email` you provided; you can also opt into a webhook notification on a URL of your choice. See the [Notification webhooks](/event-platform/notification-webhooks.html) page for the contract.

If your subscription has an HTTPS or Kafka destination, the events it misses while it is suspended are captured for 10 days, and you can replay them once it is resumed. See [Capture and replay](/event-platform/capture-and-replay.html).

::: panel-link Let's see how notification webhooks work! [Next](/event-platform/notification-webhooks.html)
:::
