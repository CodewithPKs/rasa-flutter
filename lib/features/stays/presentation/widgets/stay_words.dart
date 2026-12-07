import 'package:rasa/core/l10n/strings/stays_strings.dart';

import '../../domain/entities/stay_entities.dart';
import 'stay_format.dart';

/// Turns the stays domain's values (kinds, statuses, policies, amenities,
/// what a draft is missing, date ranges, distances) into words, in the
/// language the user picked: `context.l10n.stays.tripStatus(t.status)`.
/// The words themselves are entries in [StaysStrings]; this only picks one.
extension StayWords on StaysStrings {
  String kind(StayKind k) => switch (k) {
    StayKind.entireHome => entireHome,
    StayKind.privateRoom => privateRoom,
  };

  String listingStatus(StayListingStatus s) => switch (s) {
    StayListingStatus.draft => listingDraft,
    StayListingStatus.live => listingLive,
    StayListingStatus.flagged => listingBeingChecked,
    StayListingStatus.paused => listingPaused,
    StayListingStatus.suspended => listingTakenDown,
  };

  String tripStatus(TripStatus s) => switch (s) {
    TripStatus.pendingPayment => statusAwaitingPayment,
    TripStatus.requested => statusWaitingForHost,
    TripStatus.confirmed => statusConfirmed,
    TripStatus.checkedIn => statusCheckedIn,
    TripStatus.completed => statusCompleted,
    TripStatus.declined => statusDeclined,
    TripStatus.expired => statusExpired,
    TripStatus.cancelledByGuest => statusCancelled,
    TripStatus.cancelledByHost => statusHostCancelled,
    TripStatus.abandoned => statusNotPaid,
  };

  String policyName(CancellationPolicyKind p) => switch (p) {
    CancellationPolicyKind.flexible => policyFlexible,
    CancellationPolicyKind.moderate => policyModerate,
    CancellationPolicyKind.strict => policyStrict,
  };

  String policyLine(CancellationPolicyKind p) => switch (p) {
    CancellationPolicyKind.flexible => policyFlexibleLine,
    CancellationPolicyKind.moderate => policyModerateLine,
    CancellationPolicyKind.strict => policyStrictLine,
  };

  String amenity(StayAmenity a) => switch (a) {
    StayAmenity.wifi => amenityWifi,
    StayAmenity.ac => amenityAc,
    StayAmenity.kitchen => amenityKitchen,
    StayAmenity.parking => amenityParking,
    StayAmenity.tv => amenityTv,
    StayAmenity.washingMachine => amenityWashingMachine,
    StayAmenity.hotWater => amenityHotWater,
    StayAmenity.powerBackup => amenityPowerBackup,
    StayAmenity.workspace => amenityWorkspace,
    StayAmenity.balcony => amenityBalcony,
    StayAmenity.fridge => amenityFridge,
    StayAmenity.lift => amenityLift,
  };

  /// An amenity as a listing saved it: one the app knows in the user's
  /// language, anything else exactly as the host's listing has it.
  String amenityNamed(String value) {
    final known = StayAmenity.parse(value);
    return known == null ? value : amenity(known);
  }

  String draftGap(StayDraftGap g) => switch (g) {
    StayDraftGap.title => gapTitle,
    StayDraftGap.city => gapCity,
    StayDraftGap.area => gapArea,
    StayDraftGap.address => gapAddress,
    StayDraftGap.location => gapLocation,
    StayDraftGap.price => gapPrice,
  };

  /// "Add a title, the city first".
  String addMissing(List<StayDraftGap> gaps) =>
      addFirst(gaps.map(draftGap).join(', '));

  /// "Fri, 5 Dec → Sun, 7 Dec · 2 nights".
  String stayRange(String checkIn, String checkOut) =>
      '${prettyDay(checkIn)} → ${prettyDay(checkOut)} · '
      '${nightCount(nightsBetween(checkIn, checkOut))}';

  /// "1.8 km away" / "650 m away".
  String distanceAway(int meters) => away(distanceText(meters));
}
