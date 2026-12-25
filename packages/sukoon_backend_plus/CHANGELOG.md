# Changelog

## 13.0.0

- Initial release: `SukoonAppwrite` (appwrite ^29.0.0: auth,
  databases, storage upload, realtime collection watch),
  `SukoonPocketBase` (pocketbase ^0.26.0: auth, records CRUD,
  realtime watch, auth changes), `SukoonGraphQL` + `SukoonQuery`
  (graphql_flutter ^5.3.0: guarded client, auth link, in-memory/Hive
  cache, Arabic loading/error states, mock data in demo),
  `SukoonSocketIo` (socket_io_client ^3.1.6: connect/emit/ack/
  listen streams, reconnect + status chip, demo echo),
  `SukoonMqtt` (mqtt_client ^10.14.0: publish/subscribe, QoS,
  auto-reconnect + resubscribe, demo loopback, topic matching),
  `SukoonSearch` (REST Algolia/Typesense bridge + mock corpus,
  `SukoonPlusSearchField`, `SukoonSearchResults`).
- Guarded demo/mock mode everywhere; Arabic errors; mock-only tests.
