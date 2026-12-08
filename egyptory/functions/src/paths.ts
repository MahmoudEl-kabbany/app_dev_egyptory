/** Mirrors lib/core/firestore/firestore_paths.dart and lib/core/router/routes.dart */
export const Col = {
  users: "users",
  visits: "visits",
  publicProfiles: "publicProfiles",
  places: "places",
  trips: "trips",
  members: "members",
  stops: "stops",
  votes: "votes",
  joinRequests: "joinRequests",
  photos: "photos",
  reviews: "reviews",
  checkIns: "checkIns",
  reports: "reports",
} as const;

/** App locations put in push `data.route`, so a tap opens the right screen. */
export const Routes = {
  trip: (tripId: string) => `/trips/${tripId}`,
  tripRequests: (tripId: string) => `/trips/${tripId}/requests`,
  publicPlans: "/trips/public",
} as const;
