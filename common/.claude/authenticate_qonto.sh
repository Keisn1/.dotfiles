#!/usr/bin/env sh

qontoctl aws login
qontoctl s3ns login

STATUS=$(claude mcp list)

for server in "plugin:sentry:sentry" metabase notion linear-server mcp-gateway mcp-gateway-staging; do
	if echo "$STATUS" | grep -q "^${server}: .*Connected"; then
		echo "✔ ${server} already connected, skipping"
	else
		claude mcp login "$server"
	fi
done
