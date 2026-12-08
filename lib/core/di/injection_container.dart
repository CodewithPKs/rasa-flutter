import 'package:get_it/get_it.dart';
import 'package:rasa/features/dost/data/datasources/dost_local_data_source.dart';
import 'package:rasa/features/dost/data/datasources/dost_remote_data_source.dart';
import 'package:rasa/features/dost/data/repositories/dost_repository_impl.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/dost/domain/usecases/dost_usecases.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/dost/presentation/chat/bloc/dost_chat_bloc.dart';
import 'package:rasa/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:rasa/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:rasa/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:rasa/features/notifications/domain/usecases/notification_usecases.dart';
import 'package:rasa/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:rasa/features/bookings/data/datasources/my_bookings_remote_data_source.dart';
import 'package:rasa/features/bookings/data/repositories/my_bookings_repository_impl.dart';
import 'package:rasa/features/bookings/domain/repositories/my_bookings_repository.dart';
import 'package:rasa/features/bookings/domain/usecases/my_bookings_usecases.dart';
import 'package:rasa/features/bookings/presentation/bloc/my_bookings_bloc.dart';
import 'package:rasa/features/stays/data/datasources/stays_remote_data_source.dart';
import 'package:rasa/features/stays/data/repositories/stays_repository_impl.dart';
import 'package:rasa/features/stays/domain/repositories/stays_repository.dart';
import 'package:rasa/features/stays/domain/usecases/stays_usecases.dart';
import 'package:rasa/features/stays/presentation/browse/bloc/stays_browse_bloc.dart';
import 'package:rasa/features/stays/presentation/detail/bloc/stay_detail_bloc.dart';
import 'package:rasa/features/stays/presentation/host/bloc/host_home_bloc.dart';
import 'package:rasa/features/stays/presentation/host_editor/bloc/listing_editor_bloc.dart';
import 'package:rasa/features/stays/presentation/trips/bloc/trips_bloc.dart';
import 'package:rasa/features/verification/data/datasources/verification_remote_data_source.dart';
import 'package:rasa/features/verification/data/repositories/verification_repository_impl.dart';
import 'package:rasa/features/verification/domain/repositories/verification_repository.dart';
import 'package:rasa/features/verification/domain/usecases/verification_usecases.dart';
import 'package:rasa/features/verification/presentation/id_verify/bloc/id_verify_bloc.dart';
import 'package:rasa/features/verification/presentation/verify/bloc/verify_bloc.dart';
import 'package:rasa/core/services/contact_book.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/features/reviews/data/datasources/reviews_remote_data_source.dart';
import 'package:rasa/features/reviews/data/repositories/reviews_repository_impl.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:rasa/features/reviews/domain/usecases/reviews_usecases.dart';
import 'package:rasa/features/reviews/presentation/rate/bloc/rate_bloc.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/bloc/reviews_bloc.dart';
import 'package:rasa/features/safety/data/datasources/safety_remote_data_source.dart';
import 'package:rasa/features/safety/data/repositories/safety_repository_impl.dart';
import 'package:rasa/features/safety/domain/repositories/safety_repository.dart';
import 'package:rasa/features/safety/domain/usecases/safety_usecases.dart';
import 'package:rasa/features/safety/presentation/blocked_users/bloc/blocked_users_bloc.dart';
import 'package:rasa/features/safety/presentation/privacy/bloc/privacy_bloc.dart';
import 'package:rasa/features/safety/presentation/safety_actions/bloc/safety_actions_bloc.dart';
import 'package:rasa/features/safety/presentation/safety_center/bloc/safety_center_bloc.dart';
import 'package:rasa/features/safety/presentation/trusted_contacts/bloc/trusted_contacts_bloc.dart';
import 'package:rasa/core/services/error_reporter.dart';
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/services/secure_storage/device_secure_storage.dart';
import 'package:rasa/core/services/secure_storage/secure_storage.dart';
import 'package:rasa/core/services/session_events.dart';
import 'package:rasa/core/services/sign_out_hooks.dart';
import 'package:rasa/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:rasa/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rasa/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:rasa/features/auth/domain/repositories/auth_repository.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/location/data/datasources/device_location_source.dart';
import 'package:rasa/features/location/data/datasources/location_local_data_source.dart';
import 'package:rasa/features/location/data/datasources/location_remote_data_source.dart';
import 'package:rasa/features/location/data/repositories/location_repository_impl.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/core/services/payments/payment_gateway.dart';
import 'package:rasa/core/services/payments/razorpay_payment_gateway.dart';
import 'package:rasa/features/payments/data/datasources/payment_remote_data_source.dart';
import 'package:rasa/features/payments/data/repositories/payment_repository_impl.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/spa/data/datasources/spa_remote_data_source.dart';
import 'package:rasa/features/spa/data/datasources/spa_detail_remote_data_source.dart';
import 'package:rasa/features/spa/data/repositories/spa_repository_impl.dart';
import 'package:rasa/features/spa/data/repositories/spa_detail_repository_impl.dart';
import 'package:rasa/features/spa/domain/repositories/spa_repository.dart';
import 'package:rasa/features/spa/domain/repositories/spa_detail_repository.dart';
import 'package:rasa/features/spa/domain/usecases/browse_spas.dart';
import 'package:rasa/features/spa/domain/usecases/spa_booking_usecases.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_list_bloc.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_detail_bloc.dart';
import 'package:rasa/features/dating/data/datasources/dating_remote_data_source.dart';
import 'package:rasa/features/dating/data/repositories/dating_repository_impl.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/domain/usecases/dating_usecases.dart';
import 'package:rasa/features/dating/presentation/bloc/discover_bloc.dart';
import 'package:rasa/features/dating/presentation/bloc/chats_bloc.dart';
import 'package:rasa/features/dating/presentation/bloc/chat_bloc.dart';
import 'package:rasa/features/events/data/datasources/events_remote_data_source.dart';
import 'package:rasa/features/events/data/repositories/events_repository_impl.dart';
import 'package:rasa/features/events/domain/repositories/events_repository.dart';
import 'package:rasa/features/events/domain/usecases/events_usecases.dart';
import 'package:rasa/features/events/presentation/bloc/events_list_bloc.dart';
import 'package:rasa/features/events/presentation/bloc/event_detail_bloc.dart';
import 'package:rasa/features/events/presentation/bloc/nearby_bloc.dart';
import 'package:rasa/features/events/presentation/bloc/organiser_bloc.dart';
import 'package:rasa/features/plus/data/datasources/plus_remote_data_source.dart';
import 'package:rasa/features/plus/data/repositories/plus_repository_impl.dart';
import 'package:rasa/features/plus/domain/repositories/plus_repository.dart';
import 'package:rasa/features/plus/domain/usecases/get_plus_plans.dart';
import 'package:rasa/features/plus/presentation/bloc/plus_bloc.dart';
import 'package:rasa/features/profile/data/datasources/profile_media_remote_data_source.dart';
import 'package:rasa/features/profile/data/repositories/profile_media_repository_impl.dart';
import 'package:rasa/features/profile/domain/repositories/profile_media_repository.dart';
import 'package:rasa/features/profile/domain/usecases/upload_profile_photo.dart';
import 'package:rasa/features/profile/data/datasources/my_profile_remote_data_source.dart';
import 'package:rasa/features/profile/data/repositories/my_profile_repository_impl.dart';
import 'package:rasa/features/profile/domain/repositories/my_profile_repository.dart';
import 'package:rasa/features/profile/domain/usecases/my_profile_usecases.dart';
import 'package:rasa/features/profile/presentation/bloc/my_profile_bloc.dart';
import 'package:rasa/features/profile/presentation/builder/bloc/profile_builder_bloc.dart';

import 'package:rasa/features/language/data/datasources/language_local_data_source.dart';
import 'package:rasa/features/language/data/repositories/language_repository_impl.dart';
import 'package:rasa/features/language/domain/repositories/language_repository.dart';
import 'package:rasa/features/language/domain/usecases/language_usecases.dart';
import 'package:rasa/features/language/presentation/bloc/language_bloc.dart';

import 'package:rasa/features/appearance/data/datasources/appearance_local_data_source.dart';
import 'package:rasa/features/appearance/data/repositories/appearance_repository_impl.dart';
import 'package:rasa/features/appearance/domain/repositories/appearance_repository.dart';
import 'package:rasa/features/appearance/domain/usecases/appearance_usecases.dart';
import 'package:rasa/features/appearance/presentation/bloc/appearance_bloc.dart';
import 'package:rasa/features/saved/data/datasources/saved_local_data_source.dart';
import 'package:rasa/features/saved/data/repositories/saved_repository_impl.dart';
import 'package:rasa/features/saved/domain/repositories/saved_repository.dart';
import 'package:rasa/features/saved/domain/usecases/saved_usecases.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';

import 'package:rasa/features/account/data/datasources/account_remote_data_source.dart';
import 'package:rasa/features/account/data/repositories/account_repository_impl.dart';
import 'package:rasa/features/account/domain/repositories/account_repository.dart';
import 'package:rasa/features/account/domain/usecases/account_usecases.dart';
import 'package:rasa/features/account/presentation/delete/bloc/delete_account_bloc.dart';
import 'package:rasa/features/events/data/datasources/door_remote_data_source.dart';
import 'package:rasa/features/events/data/repositories/door_repository_impl.dart';
import 'package:rasa/features/events/domain/repositories/door_repository.dart';
import 'package:rasa/features/events/domain/usecases/door_usecases.dart';
import 'package:rasa/features/events/presentation/door/bloc/door_bloc.dart';
import 'package:rasa/features/events/presentation/door/bloc/hosted_events_bloc.dart';
import 'package:rasa/features/notifications/data/datasources/device_push_source.dart';
import 'package:rasa/features/notifications/data/datasources/push_remote_data_source.dart';
import 'package:rasa/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:rasa/features/notifications/domain/repositories/push_repository.dart';
import 'package:rasa/features/notifications/domain/usecases/push_usecases.dart';
import 'package:rasa/features/notifications/presentation/push/bloc/push_bloc.dart';

final GetIt sl = GetIt.instance;

/// Called once by `bootstrap()`, after `Env.load()` and the storage `init()`s.
void configureDependencies() {
  _registerCore();
  _registerLanguageData();
  registerLanguageFeature();
  _registerAppearanceData();
  registerAppearanceFeature();
  _registerSavedData();
  registerSavedFeature();
  _registerAuthData();
  registerAuthFeature();
  _registerLocationData();
  registerLocationFeature();
  _registerPayments();
  _registerSpaData();
  registerSpaFeature();
  _registerDatingData();
  registerDatingFeature();
  _registerEventsData();
  registerEventsFeature();
  _registerPlusData();
  registerPlusFeature();
  _registerProfileData();
  registerProfileFeature();
  _registerSafetyData();
  registerSafetyFeature();
  _registerVerificationData();
  registerVerificationFeature();
  _registerStaysData();
  registerStaysFeature();
  _registerNotificationsData();
  registerNotificationsFeature();
  _registerMyBookingsData();
  registerMyBookingsFeature();
  _registerReviewsData();
  registerReviewsFeature();
  _registerDostData();
  registerDostFeature();
  _registerAccountData();
  registerAccountFeature();
  _registerDoorData();
  registerDoorFeature();
  _registerPushData();
  registerPushFeature();
}

void _registerDostData() {
  sl
    ..registerLazySingleton<DostRemoteDataSource>(
      () => DostRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<DostLocalDataSource>(
      () => DostLocalDataSourceImpl(secureStorage: sl(), prefs: sl()),
    )
    ..registerLazySingleton<DostRepository>(
      () => DostRepositoryImpl(remote: sl(), local: sl()),
    );
  // Dost chats never outlive the session: the next person on this phone
  // starts with no chats and sees the consent note again.
  sl<SignOutHooks>().add(() => sl<DostLocalDataSource>().clearAll());
}

/// Rasa Dost, the AI companion. Depends only on [DostRepository] (and
/// [ExternalActions] for the helpline buttons), so tests can register fakes
/// and call this.
void registerDostFeature() {
  sl
    ..registerLazySingleton(() => GetDostStatus(sl()))
    ..registerLazySingleton(() => SendDostMessage(sl()))
    ..registerLazySingleton(() => ReportDostReply(sl()))
    ..registerLazySingleton(() => LoadDostChat(sl()))
    ..registerLazySingleton(() => SaveDostChat(sl()))
    ..registerLazySingleton(() => ClearDostChat(sl()))
    ..registerLazySingleton(() => GetDostConsent(sl()))
    ..registerLazySingleton(() => SetDostConsent(sl()))
    ..registerFactory(
      () => DostStatusBloc(getStatus: sl(), getConsent: sl(), setConsent: sl()),
    )
    ..registerFactory(
      () => DostChatBloc(
        loadChat: sl(),
        saveChat: sl(),
        clearChat: sl(),
        sendMessage: sl(),
        reportReply: sl(),
        actions: sl(),
      ),
    );
}

void _registerAccountData() {
  sl
    ..registerLazySingleton<AccountRemoteDataSource>(
      () => AccountRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<AccountRepository>(
      () => AccountRepositoryImpl(remote: sl()),
    );
}

/// Deleting the account. Depends only on [AccountRepository].
void registerAccountFeature() {
  sl
    ..registerLazySingleton(() => CheckDeletion(sl()))
    ..registerLazySingleton(() => DeleteAccount(sl()))
    ..registerFactory(
      () => DeleteAccountBloc(checkDeletion: sl(), deleteAccount: sl()),
    );
}

void _registerDoorData() {
  sl
    ..registerLazySingleton<DoorRemoteDataSource>(
      () => DoorRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<DoorRepository>(
      () => DoorRepositoryImpl(remote: sl()),
    );
}

/// The events someone hosts and their door. Depends only on
/// [DoorRepository].
void registerDoorFeature() {
  sl
    ..registerLazySingleton(() => GetHostedEvents(sl()))
    ..registerLazySingleton(() => CheckInTicket(sl()))
    ..registerFactory(() => HostedEventsBloc(getHostedEvents: sl()))
    ..registerFactory(() => DoorBloc(checkIn: sl()));
}

void _registerPushData() {
  sl
    ..registerLazySingleton<DevicePushSource>(FirebasePushSource.new)
    ..registerLazySingleton<PushRemoteDataSource>(
      () => PushRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<PushRepository>(
      () => PushRepositoryImpl(device: sl(), remote: sl()),
    );
}

/// Notifications on the phone itself. Depends only on [PushRepository].
void registerPushFeature() {
  sl
    ..registerLazySingleton(() => EnablePush(sl()))
    ..registerLazySingleton(() => WatchPush(sl()))
    ..registerLazySingleton(() => DisablePush(sl()))
    ..registerFactory(() => PushBloc(enablePush: sl(), watchPush: sl()));
}

void _registerNotificationsData() {
  sl
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(remote: sl()),
    );
}

/// The bell and its inbox. Depends only on [NotificationsRepository].
void registerNotificationsFeature() {
  sl
    ..registerLazySingleton(() => GetInbox(sl()))
    ..registerLazySingleton(() => GetUnreadCount(sl()))
    ..registerLazySingleton(() => MarkNotificationsRead(sl()))
    ..registerFactory(
      () => NotificationsBloc(getInbox: sl(), getUnread: sl(), markRead: sl()),
    );
}

void _registerMyBookingsData() {
  sl
    ..registerLazySingleton<MyBookingsRemoteDataSource>(
      () => MyBookingsRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<MyBookingsRepository>(
      () => MyBookingsRepositoryImpl(remote: sl()),
    );
}

/// Spa bookings + tickets. Depends only on [MyBookingsRepository].
void registerMyBookingsFeature() {
  sl
    ..registerLazySingleton(() => GetSpaBookings(sl()))
    ..registerLazySingleton(() => GetMyTickets(sl()))
    ..registerLazySingleton(() => CancelSpaBooking(sl()))
    ..registerFactory(
      () => MyBookingsBloc(
        getSpaBookings: sl(),
        getTickets: sl(),
        cancelSpaBooking: sl(),
      ),
    );
}

void _registerStaysData() {
  sl
    ..registerLazySingleton<StaysRemoteDataSource>(
      () => StaysRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<StaysRepository>(
      () => StaysRepositoryImpl(remote: sl(), media: sl(), location: sl()),
    );
}

/// Home stays (guests and hosts). Depends on [StaysRepository], [PaymentFlow]
/// and [ExternalActions], so tests can register fakes and call this.
void registerStaysFeature() {
  sl
    ..registerLazySingleton(() => BrowseStays(sl()))
    ..registerLazySingleton(() => GetStayDetail(sl()))
    ..registerLazySingleton(() => QuoteStay(sl()))
    ..registerLazySingleton(() => BookStay(sl()))
    ..registerLazySingleton(() => GetTrips(sl()))
    ..registerLazySingleton(() => GetTrip(sl()))
    ..registerLazySingleton(() => CancelTrip(sl()))
    ..registerLazySingleton(() => GetHostStatus(sl()))
    ..registerLazySingleton(() => GetMyListings(sl()))
    ..registerLazySingleton(() => SaveListing(sl()))
    ..registerLazySingleton(() => PublishListing(sl()))
    ..registerLazySingleton(() => SetListingPaused(sl()))
    ..registerLazySingleton(() => SetBlockedDates(sl()))
    ..registerLazySingleton(() => GetHostBookings(sl()))
    ..registerLazySingleton(() => AcceptBooking(sl()))
    ..registerLazySingleton(() => DeclineBooking(sl()))
    ..registerLazySingleton(() => CancelAsHost(sl()))
    ..registerLazySingleton(() => CheckInGuest(sl()))
    ..registerLazySingleton(() => GetHostEarnings(sl()))
    ..registerLazySingleton(() => SetHostPayout(sl()))
    ..registerLazySingleton(() => UploadStayPhoto(sl()))
    ..registerLazySingleton(() => GetCurrentPosition(sl()))
    ..registerFactory(() => StaysBrowseBloc(browseStays: sl()))
    ..registerFactory(
      () => StayDetailBloc(
        getDetail: sl(),
        quoteStay: sl(),
        bookStay: sl(),
        getTrip: sl(),
        paymentFlow: sl(),
      ),
    )
    ..registerFactory(
      () => TripsBloc(
        getTrips: sl(),
        getTrip: sl(),
        cancelTrip: sl(),
        actions: sl(),
      ),
    )
    ..registerFactory(
      () => HostHomeBloc(
        getStatus: sl(),
        getListings: sl(),
        getBookings: sl(),
        getEarnings: sl(),
        setPaused: sl(),
        publish: sl(),
        accept: sl(),
        decline: sl(),
        checkIn: sl(),
        cancelAsHost: sl(),
        setPayout: sl(),
        actions: sl(),
      ),
    )
    ..registerFactory(
      () => ListingEditorBloc(
        saveListing: sl(),
        publishListing: sl(),
        uploadPhoto: sl(),
        currentPosition: sl(),
        setBlockedDates: sl(),
      ),
    );
}

void _registerVerificationData() {
  sl
    ..registerLazySingleton<VerificationRemoteDataSource>(
      () => VerificationRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<VerificationRepository>(
      () => VerificationRepositoryImpl(remote: sl()),
    );
}

/// Selfie + ID verification. Depends only on [VerificationRepository].
void registerVerificationFeature() {
  sl
    ..registerLazySingleton(() => GetVerification(sl()))
    ..registerLazySingleton(() => GetSelfieChallenge(sl()))
    ..registerLazySingleton(() => SubmitSelfie(sl()))
    ..registerLazySingleton(() => SubmitIdDocument(sl()))
    ..registerFactory(
      () => VerifyBloc(
        getVerification: sl(),
        getChallenge: sl(),
        submitSelfie: sl(),
      ),
    )
    ..registerFactory(
      () => IdVerifyBloc(getVerification: sl(), submitId: sl()),
    );
}

void _registerReviewsData() {
  sl
    ..registerLazySingleton<ReviewsRemoteDataSource>(
      () => ReviewsRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<ReviewsRepository>(
      () => ReviewsRepositoryImpl(remote: sl()),
    );
}

/// Reading and writing reviews. Depends only on [ReviewsRepository].
void registerReviewsFeature() {
  sl
    ..registerLazySingleton(() => GetPlaceReviews(sl()))
    ..registerLazySingleton(() => SubmitReview(sl()))
    ..registerFactory(() => ReviewsBloc(getPlaceReviews: sl()))
    ..registerFactory(() => RateBloc(submitReview: sl()));
}

void _registerSafetyData() {
  sl
    ..registerLazySingleton<SafetyRemoteDataSource>(
      () => SafetyRemoteDataSourceImpl(
        networking: sl(),
        location: sl(),
        contacts: sl(),
      ),
    )
    ..registerLazySingleton<SafetyRepository>(
      () => SafetyRepositoryImpl(remote: sl()),
    );
}

/// Report, block, trusted contacts and SOS. Depends only on [SafetyRepository]
/// (and [ExternalActions]), so tests can register fakes and call this.
void registerSafetyFeature() {
  sl
    ..registerLazySingleton(() => ReportUser(sl()))
    ..registerLazySingleton(() => BlockUser(sl()))
    ..registerLazySingleton(() => UnblockUser(sl()))
    ..registerLazySingleton(() => GetBlockedUsers(sl()))
    ..registerLazySingleton(() => GetTrustedContacts(sl()))
    ..registerLazySingleton(() => SaveTrustedContacts(sl()))
    ..registerLazySingleton(() => GetSosLocation(sl()))
    ..registerLazySingleton(() => RaiseSos(sl()))
    ..registerLazySingleton(() => GetPrivacy(sl()))
    ..registerLazySingleton(() => SetPrivacySwitch(sl()))
    ..registerLazySingleton(() => HideFromContacts(sl()))
    ..registerLazySingleton(() => StopHidingFromContacts(sl()))
    ..registerFactory(
      () => PrivacyBloc(
        getPrivacy: sl(),
        setPrivacySwitch: sl(),
        hideFromContacts: sl(),
        stopHidingFromContacts: sl(),
      ),
    )
    ..registerFactory(
      () => SafetyCenterBloc(
        getTrustedContacts: sl(),
        getSosLocation: sl(),
        raiseSos: sl(),
        actions: sl(),
      ),
    )
    ..registerFactory(
      () => TrustedContactsBloc(
        getTrustedContacts: sl(),
        saveTrustedContacts: sl(),
      ),
    )
    ..registerFactory(
      () => BlockedUsersBloc(getBlockedUsers: sl(), unblockUser: sl()),
    )
    ..registerFactory(
      () => SafetyActionsBloc(reportUser: sl(), blockUser: sl()),
    );
}

void _registerPlusData() {
  sl
    ..registerLazySingleton<PlusRemoteDataSource>(
      () => PlusRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<PlusRepository>(
      () => PlusRepositoryImpl(remote: sl()),
    );
}

void registerPlusFeature() {
  sl
    ..registerLazySingleton(() => GetPlusPlans(sl()))
    ..registerFactory(() => PlusBloc(getPlans: sl(), paymentFlow: sl()));
}

void _registerProfileData() {
  sl
    ..registerLazySingleton<ProfileMediaRemoteDataSource>(
      () => ProfileMediaRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<MyProfileRemoteDataSource>(
      () => MyProfileRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<MyProfileRepository>(
      () => MyProfileRepositoryImpl(remote: sl()),
    )
    ..registerLazySingleton<ProfileMediaRepository>(
      () => ProfileMediaRepositoryImpl(remote: sl()),
    );
}

void registerProfileFeature() {
  sl
    ..registerLazySingleton(() => UploadProfilePhoto(sl()))
    ..registerLazySingleton(() => GetMyProfile(sl()))
    ..registerLazySingleton(() => SaveMyProfile(sl()))
    ..registerFactory(() => MyProfileBloc(getMyProfile: sl()))
    ..registerFactory(
      () => ProfileBuilderBloc(
        getMyProfile: sl(),
        saveMyProfile: sl(),
        uploadPhoto: sl(),
      ),
    );
}

void _registerEventsData() {
  sl
    ..registerLazySingleton<EventsRemoteDataSource>(
      () => EventsRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<EventsRepository>(
      () => EventsRepositoryImpl(remote: sl()),
    );
}

void registerEventsFeature() {
  sl
    ..registerLazySingleton(() => BrowseEvents(sl()))
    ..registerLazySingleton(() => GetEvent(sl()))
    ..registerLazySingleton(() => BuyTicket(sl()))
    ..registerLazySingleton(() => GetNearby(sl()))
    ..registerLazySingleton(() => EnableNearby(sl()))
    ..registerLazySingleton(() => DisableNearby(sl()))
    ..registerLazySingleton(() => GetOrganiserStatus(sl()))
    ..registerLazySingleton(() => CreateUserEvent(sl()))
    ..registerFactory(() => EventsListBloc(browseEvents: sl()))
    ..registerFactory(
      () => EventDetailBloc(getEvent: sl(), buyTicket: sl(), paymentFlow: sl()),
    )
    ..registerFactory(
      () => NearbyBloc(enable: sl(), disable: sl(), getNearby: sl()),
    )
    ..registerFactory(
      () =>
          OrganiserBloc(getStatus: sl(), createEvent: sl(), paymentFlow: sl()),
    );
}

void _registerDatingData() {
  sl
    ..registerLazySingleton<DatingRemoteDataSource>(
      () => DatingRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<DatingRepository>(
      () => DatingRepositoryImpl(remote: sl()),
    );
}

void registerDatingFeature() {
  sl
    ..registerLazySingleton(() => GetDatingFeed(sl()))
    ..registerLazySingleton(() => SwipeProfile(sl()))
    ..registerLazySingleton(() => GetDatingMatches(sl()))
    ..registerLazySingleton(() => GetDatingConversations(sl()))
    ..registerLazySingleton(() => GetDatingMessages(sl()))
    ..registerLazySingleton(() => SendDatingMessage(sl()))
    ..registerLazySingleton(() => MarkConversationRead(sl()))
    ..registerLazySingleton(() => GetLikedMe(sl()))
    ..registerLazySingleton(() => RewindSwipe(sl()))
    ..registerLazySingleton(() => GetSwipeLimits(sl()))
    ..registerFactory(
      () => DiscoverBloc(
        getFeed: sl(),
        swipe: sl(),
        getMyProfile: sl(),
        rewind: sl(),
      ),
    )
    ..registerFactory(
      () => ChatsBloc(
        getMatches: sl(),
        getConversations: sl(),
        getLikedMe: sl(),
        swipe: sl(),
      ),
    )
    ..registerFactory(
      () => ChatBloc(getMessages: sl(), sendMessage: sl(), markRead: sl()),
    );
}

void _registerPayments() {
  sl
    ..registerLazySingleton<PaymentGateway>(RazorpayPaymentGateway.new)
    ..registerLazySingleton<PaymentRemoteDataSource>(
      () => PaymentRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<PaymentRepository>(
      () => PaymentRepositoryImpl(remote: sl()),
    )
    ..registerLazySingleton(() => PaymentFlow(repository: sl(), gateway: sl()));
}

void _registerCore() {
  sl
    ..registerLazySingleton<PrefUtils>(PrefUtils.new)
    ..registerLazySingleton<ExternalActions>(DeviceExternalActions.new)
    ..registerLazySingleton<ContactBook>(DeviceContactBook.new)
    ..registerLazySingleton<SecureStorage>(DeviceSecureStorage.new)
    ..registerLazySingleton<SessionEvents>(SessionEvents.new)
    ..registerLazySingleton<SignOutHooks>(SignOutHooks.new)
    ..registerLazySingleton<Networking>(
      () => NetworkingService(
        secureStorage: sl(),
        sessionEvents: sl(),
        prefs: sl(),
      ),
    )
    ..registerLazySingleton<ErrorReporter>(
      () => ErrorReporter(networking: sl()),
    );
}

void _registerLanguageData() {
  sl
    ..registerLazySingleton<LanguageLocalDataSource>(
      () => LanguageLocalDataSourceImpl(prefs: sl()),
    )
    ..registerLazySingleton<LanguageRepository>(
      () => LanguageRepositoryImpl(local: sl()),
    );
}

/// The app language and the one app-wide [LanguageBloc]. Depends only on
/// [LanguageRepository], so a test can register a fake one and call this.
void registerLanguageFeature() {
  sl
    ..registerLazySingleton(() => GetAppLanguage(sl()))
    ..registerLazySingleton(() => SetAppLanguage(sl()))
    ..registerLazySingleton(
      () => LanguageBloc(getLanguage: sl(), setLanguage: sl()),
    );
}

void _registerAppearanceData() {
  sl
    ..registerLazySingleton<AppearanceLocalDataSource>(
      () => AppearanceLocalDataSourceImpl(prefs: sl()),
    )
    ..registerLazySingleton<AppearanceRepository>(
      () => AppearanceRepositoryImpl(local: sl()),
    );
}

/// Light, dark or the phone's setting, and the one app-wide
/// [AppearanceBloc]. Depends only on [AppearanceRepository].
void registerAppearanceFeature() {
  sl
    ..registerLazySingleton(() => GetAppearance(sl()))
    ..registerLazySingleton(() => SetAppearance(sl()))
    ..registerLazySingleton(
      () => AppearanceBloc(getAppearance: sl(), setAppearance: sl()),
    );
}

void _registerSavedData() {
  sl
    ..registerLazySingleton<SavedLocalDataSource>(
      () => SavedLocalDataSourceImpl(prefs: sl()),
    )
    ..registerLazySingleton<SavedRepository>(
      () => SavedRepositoryImpl(local: sl()),
    );
  // What one person saved or opened is never shown to the next one.
  sl<SignOutHooks>().add(() => sl<SavedLocalDataSource>().clearAll());
}

/// Saved and recently opened places, and the one app-wide [SavedBloc].
/// Depends only on [SavedRepository].
void registerSavedFeature() {
  sl
    ..registerLazySingleton(() => GetSavedPlaces(sl()))
    ..registerLazySingleton(() => ToggleSavedPlace(sl()))
    ..registerLazySingleton(() => RememberPlace(sl()))
    ..registerLazySingleton(
      () => SavedBloc(getPlaces: sl(), toggle: sl(), remember: sl()),
    );
}

void _registerAuthData() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(secureStorage: sl(), prefs: sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), local: sl(), signOutHooks: sl()),
    );
}

/// The auth use cases and the app-wide [AuthBloc]. Depends only on
/// [AuthRepository], so a test can register a fake one and call this.
void registerAuthFeature() {
  sl
    ..registerLazySingleton(() => RequestOtp(sl()))
    ..registerLazySingleton(() => VerifyOtp(sl()))
    ..registerLazySingleton(() => RestoreSession(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(
      () => AuthBloc(
        requestOtp: sl(),
        verifyOtp: sl(),
        restoreSession: sl(),
        signOut: sl(),
      ),
    );
}

void _registerSpaData() {
  sl
    ..registerLazySingleton<SpaRemoteDataSource>(
      () => SpaRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<SpaRepository>(
      () => SpaRepositoryImpl(remote: sl()),
    )
    ..registerLazySingleton<SpaDetailRemoteDataSource>(
      () => SpaDetailRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<SpaDetailRepository>(
      () => SpaDetailRepositoryImpl(remote: sl()),
    );
}

void registerSpaFeature() {
  sl
    ..registerLazySingleton(() => BrowseSpas(sl()))
    ..registerLazySingleton(() => GetSpaDetail(sl()))
    ..registerLazySingleton(() => GetAvailability(sl()))
    ..registerLazySingleton(() => QuoteBooking(sl()))
    ..registerLazySingleton(() => CreateBooking(sl()))
    ..registerFactory(() => SpaListBloc(browseSpas: sl()))
    ..registerFactory(
      () => SpaDetailBloc(
        getDetail: sl(),
        getAvailability: sl(),
        quoteBooking: sl(),
        createBooking: sl(),
        paymentFlow: sl(),
      ),
    );
}

void _registerLocationData() {
  sl
    ..registerLazySingleton<DeviceLocationSource>(GeolocatorLocationSource.new)
    ..registerLazySingleton<LocationLocalDataSource>(
      () => LocationLocalDataSourceImpl(prefs: sl()),
    )
    ..registerLazySingleton<LocationRemoteDataSource>(
      () => LocationRemoteDataSourceImpl(networking: sl()),
    )
    ..registerLazySingleton<LocationRepository>(
      () => LocationRepositoryImpl(device: sl(), local: sl(), remote: sl()),
    );
}

/// App-wide location (one instance for the app and the router redirect).
void registerLocationFeature() {
  sl
    ..registerLazySingleton(() => GetSavedLocation(sl()))
    ..registerLazySingleton(() => DetectLocation(sl()))
    ..registerLazySingleton(() => SaveLocation(sl()))
    ..registerLazySingleton(
      () => LocationBloc(getSaved: sl(), detect: sl(), save: sl()),
    );
}
