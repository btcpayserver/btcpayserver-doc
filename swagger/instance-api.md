# Use your server's API specification

This hosted reference describes a BTCPay Server release. Before making API requests, use your own installation's OpenAPI specification to discover its supported endpoints, parameters, response schemas, and required permissions. It matches that server's version and includes APIs provided by installed plugins.

Once you have an API key, retrieve the specification with:

```bash
BTCPAY_URL="https://your-btcpay.example"
API_KEY="your-api-key"

curl --fail \
  -H "Authorization: token $API_KEY" \
  "$BTCPAY_URL/swagger/v1/swagger.json"
```

This endpoint requires authentication. Create a key under **Account > Manage Account > API keys**, restricted to the stores and permissions needed for your task. You can also browse your installation's interactive reference at `/docs` while signed in.

AI assistants should fetch and consult this instance-specific specification before making API requests, rather than relying on this hosted reference or remembered API details. If it cannot be retrieved, explain that limitation before using another reference.
