# Getting started

This guide provides step-by-step instructions to connect your Akeneo PIM to AI-powered tools using Model Context Protocol (MCP). By the end of this guide, you will have configured your MCP client and be able to interact with your PIM using natural language.

## Before You Start

::: info
Availability may vary based on your Akeneo package. If you have any questions, contact your Akeneo Customer Success Manager (CSM). We'd also love to hear about your use cases [here](https://forms.gle/UXuL5PkHnj3JkRke7).
:::

### Choose how to authenticate

There are two ways to connect an MCP client to your PIM:

| | OAuth | API credentials |
|---|---|---|
| **Who acts on the PIM** | The PIM user who signed in | The API user of the connection |
| **Permissions applied** | The Web API permissions of the user's role | The Web API permissions of the API user's role |
| **What to configure in the client** | The server URL only | The server URL and five `X-Akeneo-*` headers |
| **Client requirement** | Supports OAuth for remote MCP servers | Supports custom HTTP headers |

- To use OAuth, go to [Connect with OAuth](#connect-with-oauth).
- To use API credentials, read the rest of this section, then go to [Connecting Your Client](#connecting-your-client).

::: info
OAuth is in pilot phase and must be enabled on your PIM first. To join the pilot, contact your Akeneo Customer Success Manager (CSM).
:::

### Permissions and Governance

::: info
This section applies to API credentials. For OAuth, see [Permissions with OAuth](#permissions-with-oauth).
:::

MCP access is governed by the **API key configured in the MCP connection settings**, not by individual named-user permissions in the PIM.

This means:
- MCP actions are executed with the **permission level of the configured API key**.
- Those permissions may **not match a specific user’s PIM permissions**.
- Anyone with access to the MCP connection (via the AI tool using that API key) can perform actions allowed by that API key, including write/edit if enabled.

::: tips
**Best practice:** _We strongly recommend creating a dedicated API user for MCP Access and applying the **Principle of Least Privilege** (grant only the scopes absolutely necessary for your AI use case). Where supported, enforce this further in your MCP client by enabling only the tools/actions you need._
:::

### What you'll need

You need the following to connect with API credentials.

**From your Akeneo PIM:**

1. Your PIM SAAS instance URL (e.g., `https://yourcompany.akeneo.com`)
2. API credentials:
    - Client ID
    - Client secret
    - Username
    - Password

**To create API credentials in Akeneo:**

1. Log into your PIM
2. Go to **Connect > Connection settings**
3. Click **Create**
4. Save your credentials

::: info
Share your use cases with us here - [MCP Use Cases](https://forms.gle/UXuL5PkHnj3JkRke7); this enables us to support you better and also influences our roadmap.
:::

::: tips
Need more details? See the [complete guide for creating API credentials](https://api-dev.akeneo.com/documentation/authentication.html#client-idsecret-generation) in the Akeneo documentation.
:::

## Connect with OAuth

With OAuth, each user signs in with their own PIM account. You do not need to create API credentials or store them in the client.

### Give your users access to the API

The MCP server calls the PIM REST API on behalf of the user. The permissions (ACLs) applied are the **Web API permissions** of the user's role, not the permissions for the PIM interface.

::: warning
Each user who connects with OAuth needs API access. Without **Overall Web API access** on their role, they cannot connect. A user who can edit products in the PIM interface cannot edit them through MCP unless their role also has the matching Web API permission.
:::

1. In your PIM, go to **System > Roles** and open the role of the users who will connect
2. In the **Web API permissions** tab, enable **Overall Web API access**
3. Enable the permissions for the data that these users need, for example **List products**
4. Save the role

See [Permissions](/documentation/permissions.html#endpoint-access-restrictions) for the list of Web API permissions.

### Add the server to your client

Use this server URL:

```
https://server.mcp.akeneo.cloud/oauth/mcp
```

The client detects the other OAuth settings and registers itself. You do not need a client ID or a client secret.

**Claude (organization connector)**

An organization owner adds the connector once for all members:

1. In the organization settings of Claude, open **Connectors**
2. Click **Add connector**, then **Add a custom connector**
   ![Add connector menu in Claude](/img/mcp/claude-add-custom-connector.png)
3. Enter the server URL and click **Continue**
   ![Server URL of the custom connector in Claude](/img/mcp/claude-connector-server-url.png)
4. Check that the sign-in method is **OAuth** and that the OAuth client is **Automatic registration (DCR)**
5. Click **Add**
   ![OAuth settings of the custom connector in Claude](/img/mcp/claude-connector-oauth-settings.png)

Each member then connects to the connector and signs in with their own PIM account.

**Claude CLI**

```bash
claude mcp add --transport http akeneo-mcp https://server.mcp.akeneo.cloud/oauth/mcp
```

Then run `/mcp` in Claude, select `akeneo-mcp` and authenticate.

**Other clients**

Add a remote MCP server with the server URL above, and choose OAuth if the client asks for an authentication method. The client must support OAuth with dynamic client registration.

### Sign in

When you connect, the client opens an Akeneo page in your browser:

1. Under **View** and **Edit**, keep ticked only what the client is allowed to do. Click **Choose in detail** to select by type of data. For read-only use, untick **Edit**.
2. Enter the name of your PIM
3. Click **Allow**
4. Log in to your PIM if you are asked to

::: warning
Only click **Allow** if you started this connection yourself.
:::

### Permissions with OAuth

The client acts as the user who signed in:
- The **Web API permissions** of the user's role define which data the client can read or edit.
- The choices made on the sign-in page limit the tools that the client can use. They never give more rights than the user's role.

A tool can be listed in the client and still fail with a `403` error. This happens when the action was allowed on the sign-in page but the user's role does not have the matching Web API permission.

::: tips
Use roles to control access to your data. The choices on the sign-in page are made by each user and do not replace role permissions.
:::

## Quick Setup

This section and the next one apply to API credentials. Our hosted server is available at:

[`https://server.mcp.akeneo.cloud/mcp`](https://server.mcp.akeneo.cloud/mcp)

**No installation needed!** Just configure your client with the URL above.

## Connecting Your Client

::: warning
Since API credentials are used to connect your AI Agent to the Akeneo MCP Server, you must ensure the permissions of those credentials are limited to the actions you intend the AI Agent to perform (particularly for data edition).
:::

Configurations vary from one AI Agent to another. Please check your Agent's documentation for more details. Here are some examples:

### Claude CLI

Use the following command to add the Akeneo MCP Server to Claude CLI:

```bash
claude mcp add --transport http akeneo-mcp https://server.mcp.akeneo.cloud/mcp \
  -H "X-Akeneo-API-URL: https://yourcompany.akeneo.com" \
  -H "X-Akeneo-Client-ID: your_client_id" \
  -H "X-Akeneo-Client-Secret: your_client_secret" \
  -H "X-Akeneo-Username: your_username" \
  -H "X-Akeneo-Password: your_password"
```

### Claude Desktop

Add this to your Claude Desktop config file (`claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "akeneo-mcp": {
          "command": "npx",
          "args": [
              "mcp-remote",
              "https://server.mcp.akeneo.cloud/mcp",
              "--header",
              "X-Akeneo-API-URL:https://yourcompany.akeneo.com",
              "--header",
              "X-Akeneo-Client-ID:your_client_id",
              "--header",
              "X-Akeneo-Client-Secret:your_client_secret",
              "--header",
              "X-Akeneo-Username:your_username",
              "--header",
              "X-Akeneo-Password:your_password"
          ]
    }
  }
}
```

::: info
If Node.js is not already installed on your machine, install it using `brew install node` (macOS only).
:::

### VS Code-based IDEs (including VS Code, Cursor, Google Antigravity...)

Add this configuration to your IDE's MCP settings.

```json
{
  "mcpServers": {
    "akeneo-mcp": {
      "type": "http",
      "url": "https://server.mcp.akeneo.cloud/mcp",
      "headers": {
        "X-Akeneo-API-URL": "https://yourcompany.akeneo.com",
        "X-Akeneo-Client-ID": "your_client_id",
        "X-Akeneo-Client-Secret": "your_client_secret",
        "X-Akeneo-Username": "your_username",
        "X-Akeneo-Password": "your_password"
      }
    }
  }
}
```

**Note:** Configuration location varies by IDE:
- **Cursor**: Settings → Tools & MCP
- **Google Antigravity**: Three dots menu (...) → MCP Servers → Manage MCP Servers → View raw config
- **VS Code**: Refer to the [official IDE documentation](https://code.visualstudio.com/api/extension-guides/ai/mcp)

## Test Your Connection

Once configured, try these natural language queries:

- `"Show me the sku of my first 10 products"`
- `"List all product families"`
- `"How many attributes are available?"`

You should receive accurate responses from your PIM. If you encounter any issues, verify your credentials are correct and that your PIM instance is accessible. With OAuth, also check the [Web API permissions](#give-your-users-access-to-the-api) of your role.

::: tips
For more detailed examples and use cases, see our [Use Cases Examples](/mcp/use-cases.html) page.
:::

**Ready to start?** Configure your client with OAuth or with your API credentials, then try: `"Show me the name of my first 10 products"`