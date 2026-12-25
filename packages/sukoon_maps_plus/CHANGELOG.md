# Changelog

## 13.0.0

- Initial release: `SukoonGoogleMap` (google_maps_flutter ^2.20.1)
  with Sukoon light/dark map styles, seed markers, route polyline
  with casing, guarded no-key placeholder, `SukoonGoogleMapController`;
  own grid clustering (`sukoonClusterPlaces`) with drawn seed
  cluster badges (`sukoonClusterBitmap`) — google_maps_cluster_manager
  3.1.0 dropped: it does not compile against google_maps_flutter
  2.20's platform interface (ClusterManager/Cluster name clash); `SukoonDirectionsClient`
  (Google Directions REST, Arabic instructions, mock mode),
  `SukoonDirectionsCard` (mode chips, Arabic totals, steps),
  `SukoonGooglePlaceCard`; pure helpers: polyline decode, Directions
  JSON parser, mock routes, bounds/distance, Arabic formatters.
