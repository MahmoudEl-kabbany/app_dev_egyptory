/// Every enum stored in Firestore. Stored as `.name` strings (see converters.dart
/// `enumFrom`). Adding a value is safe; renaming one breaks existing data.
library;

/// Account role. "Local" is NOT a role; it's a badge computed from homeCityId.
/// "Organizer" is NOT a role; it's the trip's organizerId.
enum UserRole { traveler, restaurantOwner }

enum Gender { female, male, unspecified }

enum TripStatus { planning, locked, active, completed }

enum TripVisibility { private, public }

/// Access a trip member has (proposal: "edit, vote or view-only access").
enum MemberAccess { organizer, edit, vote, view }

enum VoteType { boost, veto }

enum JoinRequestStatus { pending, accepted, rejected, cancelled }

enum Pace { slow, medium, fast }

enum ReviewTargetType { place, restaurant, city, tripMate }

/// Egyptures per-photo visibility.
enum PhotoVisibility { onlyMe, group, everyone }

enum ReportTargetType { user, photo, review, tip }

enum FeaturingStatus { pending, approved, rejected, expired }

enum MealSlot { breakfast, lunch, dinner, family }

enum PlaceType { monument, museum, mosque, church, temple, market, nature, viewpoint, restaurant, cafe, other }

enum NarrationDepth { short, deep }

extension MemberAccessX on MemberAccess {
  bool get canEdit => this == MemberAccess.organizer || this == MemberAccess.edit;
  bool get canVote => this != MemberAccess.view;
}
