# SDK in Depth

## Integration Architecture

Extensions run within the Akeneo PIM application itself, executed in a secure sandbox environment. This architecture provides several benefits:

1. **Direct Access**: Your code runs within the PIM context, allowing direct access to the current context.
2. **Security**: The SDK code operates in a secure sandbox environment using the [SES (Secure ECMAScript)](https://github.com/endojs/endo) library, which restricts access to potentially harmful JavaScript capabilities.
3. **Controlled API Access**: All API calls are automatically authenticated using the current user's session.

Your extension is protected by two independent layers. SES restricts the JavaScript capabilities available to your code, while the browser sandbox of the iframe hosting your extension restricts what the page itself is allowed to do, such as opening windows, or reading cookies and local storage. Both shape what you can build, so read the constraints below before you start.

## Important Constraints

When developing with the SDK, keep these constraints in mind:

- **Restricted Environment**: Your code runs in a secure sandbox that limits JavaScript capabilities.
- **External Access**: Direct network requests (fetch, XMLHttpRequest) to external services are not allowed. All API interactions must go through the SDK methods. There is a specific method available to allow access to external resources.
- **DOM Access**: Limited access to the DOM is provided, with restrictions on what elements can be modified.
- **Global State**: The sandbox isolates your code from affecting the global state of the PIM application.
- **Opening Windows and Tabs**: `window.open()` and `target="_blank"` links are blocked by the browser sandbox. Use [`PIM.navigate.external()`](#navigation-to-external-domains) to open an external URL in a new tab, or [`PIM.navigate.internal()`](#navigation-within-the-pim) for a PIM page.
- **Embedded Frames**: Your extension can embed an `<iframe>` pointing to an external host, and a static page will display correctly. However, the embedded page inherits the browser sandbox of your extension, so it runs with an opaque origin and has no access to cookies or local storage. Any external application that relies on an existing session, on cookies, or on an interactive sign-in will therefore load and then stall, usually without a clear error. The same applies to third-party libraries that inject their own iframe to display an external UI. To embed such an application as-is, use an [iframe extension](/extensions/iframe.html) instead, which is not sandboxed.
- **Resources**: Your script should be efficient as it runs within the PIM application context. Also, note that the uploaded file must not exceed 10MB.

[![indepth_custom_extension.png](../img/extensions/ui-extensions/indepth_custom_extension.png)](../img/extensions/ui-extensions/indepth_custom_extension.png)

## Permissions and Access Control

The SDK operates under the permissions of the currently logged-in user. This means:

- **Inherited Permissions**: All API calls made through the SDK inherit the Web API permissions of the user who is currently logged into the PIM.
- **Role-Based Access**: What your extension can do depends entirely on the role and permissions assigned to the user running it.
- **Permission Variations**: The same extension may have different capabilities depending on who is using it.
- **Error Handling**: Your code should gracefully handle permission-denied scenarios, as different users may have different access levels.

For example, if a user doesn't have permission to edit products, any SDK calls attempting to update products will fail, even if your code is technically correct. Always design your extensions with these permission constraints in mind.

You can refer to the [Akeneo Web API permissions documentation](https://api.akeneo.com/documentation/permissions.html) for more details on the permission system.

## TypeScript Support

The SDK comes with comprehensive TypeScript declarations (`global.d.ts`), providing rich intellisense and autocompletion in compatible editors. This makes development faster and helps prevent errors by ensuring you're using the API correctly.

Benefits of the TypeScript declarations:
- **Autocomplete**: Get suggestions for available methods and properties
- **Type Checking**: Catch type errors before runtime
- **Documentation**: View parameter descriptions and requirements directly in your editor
- **Improved Developer Experience**: Navigate the SDK easily with proper typing

## Available Features

The SDK provides access to the following API resources:

### Product Management
- **Product UUID API** (`PIM.api.product_uuid_v1`): Create, update, and retrieve products by UUID
- **Product Model API** (`PIM.api.product_model_v1`): Work with product models
- **Product Media File API** (`PIM.api.product_media_file_v1`): Upload and manage product images and files

### Attribute Management
- **Attribute API** (`PIM.api.attribute_v1`): Manage product attributes
- **Attribute Group API** (`PIM.api.attribute_group_v1`): Organize attributes into groups
- **Attribute Option API** (`PIM.api.attribute_option_v1`): Work with attribute options

### Catalog Structure
- **Family API** (`PIM.api.family_v1`): Manage product families
- **Family Variant API** (`PIM.api.family_variant_v1`): Work with family variants
- **Category API** (`PIM.api.category_v1`): Manage the category tree
- **Association Type API** (`PIM.api.association_type_v1`): Define product associations

### Asset Management
- **Asset API** (`PIM.api.asset_v1`): Create and manage assets
- **Asset Family API** (`PIM.api.asset_family_v1`): Work with asset families
- **Asset Attribute API** (`PIM.api.asset_attribute_v1`): Manage asset attributes
- **Asset Attribute Option API** (`PIM.api.asset_attribute_option_v1`): Work with asset attribute options
- **Asset Media File API** (`PIM.api.asset_media_file_v1`): Upload and manage asset files

### Reference Entities
- **Reference Entity API** (`PIM.api.reference_entity_v1`): Manage reference entities
- **Reference Entity Attribute API** (`PIM.api.reference_entity_attribute_v1`): Work with reference entity attributes
- **Reference Entity Attribute Option API** (`PIM.api.reference_entity_attribute_option_v1`): Manage reference entity attributes option
- **Reference Entity Record API** (`PIM.api.reference_entity_record_v1`): Manage reference entity records

### System & Configuration
- **System API** (`PIM.api.system`): Get system information
- **Currency API** (`PIM.api.currency_v1`): Work with currencies
- **Channel API** (`PIM.api.channel_v1`): Manage channels
- **Locale API** (`PIM.api.locale_v1`): Work with locales
- **Measurement Family API** (`PIM.api.measurement_family_v1`): Manage measurement families

### Workflows
- **Workflow API** (`PIM.api.workflows_v1`): Manage workflows and their configurations
- **Workflow Tasks API** (`PIM.api.workflow_tasks_v1`): Work with workflow tasks
- **Workflow Executions API** (`PIM.api.workflow_executions_v1`): Monitor and manage workflow executions

## Common Patterns

Most API methods follow these common patterns:

### List Resources
```js
// List with optional filtering and pagination
const listParams = {
  // Required parameters specific to the resource
  // Optional filters, search, pagination
};
const items = await PIM.api.resource_v1.list(listParams);
```

### Get a Single Resource
```js
// Fetch a specific resource by its identifier
const getParams = {
  // Required parameters to identify the resource
};
const item = await PIM.api.resource_v1.get(getParams);
```

### Create or Update Resources
```js
// Create or update a resource
const upsertParams = {
  // Resource identifier
  // Data to create or update
};
const response = await PIM.api.resource_v1.upsert(upsertParams);
```

```js
// Patch a resource
const patchParams = {
  // Resource identifier
  // Data to patch
};
const response = await PIM.api.resource_v1.patch(patchParams);
```

```js
// Create a resource
const createParams = {
  // Resource identifier
  // Data to create
};
const response = await PIM.api.resource_v1.create(createParams);
```

## Product Readiness

::: warning
Readiness is currently in beta and is available by request only. If you would like to participate, please reach out to your Customer Success Manager.
:::

The `get` and `list` methods of `PIM.api.product_uuid_v1` and `PIM.api.product_model_v1` do not return readiness information by default. To get it, set the `withReadiness` parameter to one of these values:

- `scores_only`: returns the readiness scores
- `detailed`: returns the readiness scores and the list of unmet requirements

```js
const product = await PIM.api.product_uuid_v1.get({
  uuid: PIM.context.product.uuid,
  withReadiness: 'scores_only'
});

// Average score per channel, across all the readiness configurations that apply to it
const channelScores = product.readiness?.aggregated_scores_by_scope;
// [{scope: 'ecommerce', score: 75}]

// Scores of one readiness configuration, per channel and locale
const scores = product.readiness?.scores_by_scope_and_locale?.['camcorders_ecommerce'];
// [{scope: 'ecommerce', locale: 'en_US', score: 100}, {scope: 'ecommerce', locale: 'fr_FR', score: 50}]
```

Scores are integers between 0 and 100. With `detailed`, each entry of `scores_by_scope_and_locale` also contains an `unmet_requirements` array.

The properties inside `readiness` keep the snake_case names of the REST API. See the [REST API reference](/api-reference.html#get_product_uuid_by_uuid) for the full format.

::: info
The SDK has no method to list the readiness configurations. Your extension must know the code of the readiness configuration it reads, for example through a [custom variable](#using-custom-variables).
:::

## User Information

The SDK provides access to the current user information through `PIM.user`:

- `username`: The user's username
- `uuid`: The user's UUID
- `first_name`: The user's first name
- `last_name`: The user's last name
- `email`: The user's email
- `groups`: Array of user groups, each containing:
  - `id`: The group ID
  - `name`: The group name

```js
const currentUser = PIM.user;
console.log(`Current user: ${currentUser.first_name} ${currentUser.last_name}`);
```

## Context Data by Extension Position

The SDK provides access to the contextual information through `PIM.context`:

### Product Page Positions
- `product.uuid`: The product's UUID for simple product
- `product.identifier`: The product's identifier for product-model & sub-product-model

### Category Page Position
- `category.code`: The category code

### Product Grid Position
- `productGrid.productUuids`: Array of selected product UUIDs
- `productGrid.productModelCodes`: Array of selected product model codes

### All Positions

Extension postion:
- `position`: The extension display position

User Context:
- `user.catalog_locale`: The user's selected locale
- `user.catalog_scope`: The user's selected channel

::: info
Use type guards to determine which context is available:
:::

```js
if ('product' in PIM.context) {
  // Product page context
} else if ('category' in PIM.context) {
  // Category page context
} else if ('productGrid' in PIM.context) {
  // Product grid context
}
```

## PIM context changes

`PIM.context` and `PIM.user` are a snapshot taken when your component loads. To keep track of the **locale** or **channel** currently selected by the user, listen for [PostMessage](https://developer.mozilla.org/docs/Web/API/Window/postMessage) events — the same mechanism used by iframe extensions.

The PIM sends this message when your component loads, and again whenever the user changes locale or channel:

```json
{
  "context": {
    "locale": "en_US",
    "channel": "ecommerce"
  },
  "user": {
    "uuid": "c71228d3-695c-4ded-8f3d-b3ed881a1f59",
    "username": "admin",
    "groups": [
      {"id": 8, "name": "IT support"},
      {"id": 11, "name": "All"}
    ]
  }
}
```

Listen for it with:

```js
window.addEventListener('message', event => {
  if (event.data?.context) {
    const {locale, channel} = event.data.context;
    // React to the new locale/channel
  }
});
```

### Requesting context on demand

In modern JavaScript frameworks like React, components may initialize after the initial context message was already sent, causing them to miss it. In that case, request it explicitly:

```js
window.parent.postMessage(
  {
    type: 'request_context'
  },
  '*'
);
```

## Navigation within the PIM

The SDK provides a navigation method that allows you to open new tabs. This is useful for directing users to different sections of the PIM from your extension:

```js
// Navigate to a product edit page
PIM.navigate.internal('#/enrich/product/6b7546f8-929c-4ba3-b7ed-d55b61753313');

// Navigate to a category page
PIM.navigate.internal('#/enrich/product-category-tree/');

// Navigate to an asset page
PIM.navigate.internal('#/asset/video/asset/absorb_video/enrich');
```

Important limitations to keep in mind:
- The internal navigation method can **only** open tabs within the PIM application
- It cannot be used to navigate to external websites or applications
- The paths must be valid PIM routes that the user has permission to access
- Navigation will open in a new tab, preserving the current extension context

Use this feature to create helpful shortcuts or workflows that connect your extension's functionality with standard PIM screens.

## Navigation to External Domains

The SDK also provides a method to navigate to external websites outside the PIM application using `PIM.navigate.external()`. This is the supported replacement for `window.open()`, which the browser sandbox blocks:

```js
// Navigate to an external website
PIM.navigate.external('https://example.com/page');
```

Important limitations to keep in mind:
- **HTTPS Only**: Only HTTPS URLs are allowed for security reasons
- **Maximum Length**: The URL must not exceed 2048 characters
- Navigation will open in a new tab, preserving the current extension context

## Refresh current page

In some cases, after executing an action within the custom component, you may need to refresh the parent PIM page to reflect the changes made. Due to browser security constraints, direct access to the parent window is restricted.

To address this, the SDK provides a method to trigger a page reload `PIM.navigate.refresh()`:

```js
// Reload current page
PIM.navigate.refresh();
```

## External API Calls

The SDK provides a secure gateway for making calls to external APIs and services. Since direct network requests (fetch, XMLHttpRequest) are not allowed within the sandbox environment, the SDK offers a dedicated method for external communication:

```js
// Make a GET request to an external API
const response = await PIM.api.external.call({
  method: 'GET',
  url: 'https://api.example.com/data',
  headers: {
    'Accept': 'application/json',
    'X-Custom-Header': 'my-value'
  }
});

// Make a POST request with a body
const createResponse = await PIM.api.external.call({
  method: 'POST',
  url: 'https://api.example.com/items',
  body: JSON.stringify({
    name: 'New Item',
    description: 'Item description'
  })
});
```

::: warning
For security reasons, sensitive and hop-by-hop headers such as `Host`, `Authorization`, `Cookie`, `Content-Length` and `X-Forwarded-*` are stripped before the request is forwarded, and cannot be overridden. For authentication, use the `credentials_code` parameter instead of setting an `Authorization` header.
:::

### Request Content Type

The request body is sent with `Content-Type: application/json` by default. To send something else, set the `Content-Type` header on the call. Three content types are accepted:

- `application/json`
- `application/x-www-form-urlencoded`
- `text/plain`

Any other value is discarded and the default `application/json` applies. Parameters are preserved, so `application/json; charset=utf-8` is forwarded as you wrote it.

```js
// Send a form-encoded body
const response = await PIM.api.external.call({
  method: 'POST',
  url: 'https://api.example.com/token',
  headers: {
    'Content-Type': 'application/x-www-form-urlencoded'
  },
  body: {
    grant_type: 'client_credentials',
    scope: 'products:read'
  }
});
```

When `body` is an object and the content type is `application/x-www-form-urlencoded`, the PIM URL-encodes it for you. When `body` is a string, it is forwarded as-is under the declared content type, which is what you need for `text/plain` or for a payload you have already serialized yourself.

### Authenticated Calls

For authenticated API calls, you can use stored credentials by referencing them with the `credentials_code` parameter:

```js
// Make a request using stored credentials
const secureResponse = await PIM.api.external.call({
  method: 'GET',
  url: 'https://api.secure-service.com/data',
  credentials_code: 'my_api_credentials' // Reference credentials stored in PIM
});
```

The referenced credential can be a Bearer token, Basic authentication, a custom header, or an OAuth2 credential. With OAuth2, the PIM requests a short-lived access token from the configured token endpoint before forwarding your call, so your extension never fetches, stores or refreshes a token itself.

::: info
**Never hardcode credentials** in your extension code. Always use the `credentials_code` parameter to reference credentials that are securely stored in the PIM. For detailed information on configuring and using credentials, see the [Credentials guide](/advanced-extensions/sdk-credentials.html).
:::

### Timeouts and Long Calls

`PIM.api.external.call()` waits 5 seconds for the external service to answer. When the service takes longer, or cannot be reached, the call returns a `504` status, and the response body carries the code `TIMEOUT_ERROR`.

For a request that needs more time, use `PIM.api.external.longCall()` instead. It takes the same parameters as `call()` and waits up to 60 seconds:

```js
// Allow up to 60 seconds for a slow endpoint
const response = await PIM.api.external.longCall({
  method: 'GET',
  url: 'https://api.example.com/reports/heavy',
  credentials_code: 'my_api_credentials'
});
```

Each extension can run only one long call at a time. A `longCall()` started while another one is still running is not sent: it returns a `429` status with the code `LONG_CALL_IN_PROGRESS`. Wait for the first long call to complete before starting the next one. Calls made with `call()` are not blocked meanwhile.

### Important Considerations

- `call()` and `longCall()` are the **only methods** allowed for accessing external resources from your extension
- For security reasons, requests are proxied through the PIM server
- For security reasons, sensitive and hop-by-hop headers are stripped and cannot be overridden; the body is sent with a default `Content-Type: application/json`, which you can override with one of the accepted content types
- The method supports standard HTTP methods (GET, POST, PUT, DELETE, etc.)
- Responses are returned as promises that can be handled with async/await

The external gateway provides a secure way to integrate your extension with external systems while maintaining the security of the PIM environment.

## Using Custom variables

Custom Variables allow you to define configuration data that will be securely passed to your SDK Custom Component extensions at runtime. They are stored as encrypted JSON objects in the PIM database and made available in your extension's code through a global variable.

This feature is designed to make your extensions adaptable across multiple PIM instances. By externalizing configuration through Custom Variables, you can deploy the same extension code to different environments (development, staging, production) or different customer PIM instances, and simply adjust the configuration values without modifying your extension code.

  ```js
  // Access the entire custom variables object
  const config = globalThis.PIM.custom_variables;

  // Given the following custom_variables added to your extension configuration.
  {
    "apiUrl": "your-api-url",
    "timeout": 5,
    "locales": ["EN_us", "FR_fr"]
  }
  
  // You are able to access specific values
  const apiUrl = globalThis.PIM.custom_variables.apiUrl;
  const timeout = globalThis.PIM.custom_variables.timeout;
  const features = globalThis.PIM.custom_variables.locales;
  ```

## Error Handling

The SDK methods return promises that you can handle with try/catch:

```js
try {
  const result = await PIM.api.resource_v1.method(params);
  // Process successful result
} catch (error) {
  // Handle errors
  console.error('API Error:', error.message);
  // You may want to check for specific error types/codes
}
```

::: panel-link [Learn more about the development workflow](/advanced-extensions/development-workflow.html)
:::
