# Rules for AI agents and developers

**The app is called Relaxxify.** That is the name everywhere a user can see it:
the launcher, words on screen, shared texts, payments. `rasa` survives only
inside the code (the Dart package, the Android namespace `com.rasa.rasa`,
`RasaMark`, storage keys, API paths): don't rename those, and never show them.
The app's ID on phones and Google Play is `com.relaxxify.app`. It can never
change once the app is on Play.

**The same code is also the website**, https://jiifto.in/rasa/ (Flutter web).
What the website leaves to the phone app, and how it looks on a big screen,
is in [section 24](#24-the-website). Every change must keep working there.

This app follows the **standard architecture**, the one shared by every
Katyayani Flutter app: the same folders, the same class and file names, the
same services and the same UI kit. Someone who knows one of these apps can
work in all of them.

These rules are **mandatory** for every change in this repository.

- If a task seems to require breaking a rule, **stop and ask** before
  writing code. Say which rule and why.
- If existing code breaks a rule, do not copy it. See
  [Legacy code — do not copy](#16-legacy-code--do-not-copy).
- Before creating anything (a widget, service, helper, model, failure…),
  search the codebase. **Reuse or extend what exists; never create a
  second copy.** For UI, start with the catalogue in
  [section 21](#21-shared-components-catalogue).
- **Whenever you create a generic component, or add an option to one,
  record it in [section 21](#21-shared-components-catalogue) in the same
  change.**

---

## 0. This app's data strategies

Each feature keeps the data strategy it has. The table below is the
contract; **a feature never moves to another strategy** (no cache added to
a network-only feature, no offline queue, no local-first) unless the user
asks for that change in so many words.

<!-- FILL: one row per feature, e.g. `notes` · network-only · every load hits the network; a failed load shows the error -->

| Feature | Strategy | What that means here |
|---|---|---|
| auth | network-only | OTP request/verify hit the Rasa API; nothing is cached. The session is the only stored state: access + refresh tokens in `SecureStorage`, the user JSON in `PrefUtils`, written/read/cleared only by `AuthLocalDataSource`. An expired access token is refreshed transparently by `AuthRefreshInterceptor` (one refresh for parallel 401s); a dead refresh token signs the user out via `SessionEvents`. |
| location | device-first | The browsing location (GPS fix or a picked city) lives in `PrefUtils` (`location.selected`) and drives every feed; each change is also sent to `PATCH /users/me` (city + lng/lat) best-effort, never blocking the UI. |
| profile | network-only | `GET/PUT /profiles/me`; nothing cached. Photos upload straight to R2 via a presigned URL as they are picked. Discover is gated on `MyProfile.isComplete` (mirrors the server's rule). |
| dost | network + device-only chats | `GET /dost`, `POST /dost/chat` and `/dost/report` hit the API; nothing from them is cached. Each chat lives only on the phone, written only by `DostLocalDataSource`: `SecureStorage` key `dost.chat.<personaId>`, a JSON list of `{role, text, sig?, at, crisis?}` (last 300; turns older than 7 days are deleted when the chat opens). The consent flag is `PrefUtils` `dost.consent.v1`. A send carries the last 24 turns, replies with their `sig` exactly as received; the greeting is never stored or sent. Sign-out deletes every Dost chat and the consent flag (`clearAll`, run through `SignOutHooks`). |
| language | device-only | The app language (English by default, or Hinglish) in `PrefUtils` `app.language` (`StringConstants.appLanguage`), written only by `LanguageLocalDataSource`; the app-wide `LanguageBloc` (made in `bootstrap()`) loads it, and `NetworkingService` sends it as the `X-App-Language` header on every API request so the API can answer in it. Never cleared on sign-out. |
| appearance | device-only | Dark (the default), light or the phone's own setting in `PrefUtils` `app.appearance`, written only by `AppearanceLocalDataSource`; the app-wide `AppearanceBloc` drives `MaterialApp.themeMode`. Never cleared on sign-out. |
| saved | device-only | Places the user hearted (`PrefUtils` `saved.places`) and the last 12 they opened (`saved.recent`): kind, id, title, place, photo. Written only by `SavedLocalDataSource`; never sent to the API; deleted on sign-out through `SignOutHooks`. The app-wide `SavedBloc` keeps every heart in step. |
| account | network-only | `GET /account/deletion` (what is unfinished, what would be lost) and `DELETE /account`; nothing cached. After a deletion the app signs out, which clears the phone. The way in is Profile → Delete account, in exactly those words: the public deletion page and the privacy policy name them. |
| events: the door | network-only | `GET /events/organiser/events` and `POST /events/{id}/check-in` with a typed code. Never offline: a ticket counts only once the server has said yes. |
| push | network + device token | `FirebasePushSource` asks for permission and gets this phone's token, `POST /notifications/devices` registers it, and nothing is stored by the app. `bootstrap()` deletes the token whenever nobody is signed in. Off without the Firebase keys. |

Strategies:

- **network-only** — remote data source only. No `LocalCache`, no
  `GetCached…` use case, no `isStale`.
- **device-first** — the device's copy is the truth, the server gets a copy
  in the background ([Device-first data](#device-first-data)).
- **device-only** — settings and flags kept in `PrefUtils`, never sent.

---

## 1. Stack

| Concern | Package / class |
|---|---|
| State management | `flutter_bloc` / `bloc` |
| Equality | `equatable` (states and entities only) |
| Functional results | `fpdart` (`Either`, `Unit`, `Option`) |
| Dependency injection | `get_it` → `sl` in `lib/core/di/injection_container.dart` |
| Routing | `go_router` → `lib/core/router/` |
| HTTP | `NetworkingService` (Dio) → `lib/core/services/networking/` |
| Config | `flutter_dotenv` → `Env` in `lib/core/config/env.dart` |
| Loading placeholders | `skeletonizer` |
| Tests | `flutter_test` with hand-written fakes (no mockito / mocktail / bloc_test) |
| Local storage | `PrefUtils` (SharedPreferences) → `lib/core/services/pref_utils.dart` |
| Tokens and sessions | `flutter_secure_storage` → `SecureStorage` in `lib/core/services/secure_storage/` (section 7) |
| Network images | `cached_network_image` → `AppNetworkImage` in `lib/core/widgets/app_network_image.dart` (section 19) |
| Online payment | `razorpay_flutter` → `PaymentGateway` / `RazorpayPaymentGateway` in `lib/core/services/payments/` |
| Other apps (dialer, SMS, WhatsApp, maps, share sheet) | `url_launcher`, `share_plus` → `ExternalActions` / `DeviceExternalActions` in `lib/core/services/external_actions.dart` (the only file that imports them; fake it in tests) |
| Phone contacts ("hide me from my contacts") | `flutter_contacts` → `ContactBook` / `DeviceContactBook` in `lib/core/services/contact_book.dart` (the only file that imports it; read only by the safety data source) |
| Push | `firebase_core`, `firebase_messaging` → `initFirebase()` in `lib/core/services/firebase/firebase_setup.dart` and `FirebasePushSource` in the notifications feature (the only file that imports `firebase_messaging`). Off unless all four `FIREBASE_…` keys are in `.env` |
| Usage statistics | `firebase_analytics` → `UsageStats` in `lib/core/services/usage/`; the steps counted are listed only in `lib/app/usage_observer.dart`. **Only the step's name is sent: never a user, phone, city, search, message, profile, id or amount, and nothing from dating, chats, Dost, safety or verification** |
| Words on screen (English / Hinglish) | `context.l10n` → `AppStrings` in `lib/core/l10n/` (section 23) |
| Screenshot / screen-recording block | Android `FLAG_SECURE` via the `rasa/screen_guard` channel in `MainActivity.kt` → `ScreenGuard` / `ChannelScreenGuard` in `lib/core/services/screen_guard.dart` (counts holders); screens use `SecureScreen` |

Do not add a package without asking first.

---

## 2. Project layout

```
lib/
├── main.dart                  # only calls bootstrap()
├── app/
│   ├── bootstrap.dart         # startup: Env, DI, awaited start-up work, runApp
│   └── app.dart               # MaterialApp.router + app-wide BlocProviders
├── core/                      # shared, feature-agnostic code
│   ├── app/                   # Failure, API response types, AppException
│   ├── assets/app_assets.dart # every asset path
│   ├── config/env.dart        # every .env value
│   ├── di/injection_container.dart
│   ├── repositories/base_api_repository.dart  # one Dio per ApiHost
│   ├── router/                # app_router.dart, app_routes.dart, navigator_keys.dart
│   ├── services/networking/   # Networking, NetworkingService, Endpoints
│   ├── theme/                 # app_colors, app_theme, app_tones, app_tokens
│   ├── usecases/usecase.dart  # UseCase<T, Params>, NoParams
│   └── widgets/               # shared UI kit (buttons, form_helper, …)
└── features/<feature>/
    ├── data/
    │   ├── datasources/       # remote / local data sources
    │   ├── exceptions/        # typed exceptions (data layer only)
    │   ├── models/            # JSON + entity conversion
    │   └── repositories/      # *RepositoryImpl
    ├── domain/
    │   ├── entities/
    │   ├── failures/          # feature Failure subclasses
    │   ├── repositories/      # abstract repository contracts
    │   ├── usecases/
    │   └── utils/             # pure Dart helpers
    └── presentation/
        ├── bloc/              # feature-level (app-wide) bloc, e.g. AuthBloc
        ├── <screen>/
        │   ├── bloc/          # screen bloc: *_bloc, *_event, *_state
        │   ├── pages/
        │   ├── widgets/
        │   └── utils/
        └── widgets/           # widgets shared by the feature's screens
```

Folder and file names are `lower_snake_case`. Always write `core` and
`features` in lower case.

---

## 3. Clean Architecture — dependency rules

```
presentation  →  domain  ←  data
```

| Layer | May import | Must NOT import |
|---|---|---|
| `domain/` | `core/app/failure.dart`, `core/usecases/`, `equatable`, `fpdart`, other domain files | Flutter, Dio, `dart:convert`, anything in `data/` or `presentation/` |
| `data/` | `domain/`, `core/`, infrastructure packages | `presentation/` |
| `presentation/` | `domain/`, `core/`, Flutter, bloc | `data/` (models, data sources, exceptions, JSON) |

The request flow is always:

```
Widget → Bloc → UseCase.call(params) → Repository (abstract) → RepositoryImpl → DataSource → NetworkingService / PrefUtils / LocalCache
```

Skipping a layer is not allowed. A bloc never calls a repository or a data
source directly.

---

## 4. Domain layer

### Entities
- Immutable, `extends Equatable`, every field listed in `props`.
- Pure Dart: no JSON, no `fromJson`/`toJson`, no Flutter types.
- Derived values are getters.

### Repository contracts
- `abstract interface class XRepository` in `domain/repositories/`.
- Every method that can fail returns `Future<Either<Failure, T>>`. Use
  `Unit` (`unit`) for "no value".

### Use cases — one class, one job, one `call`
Every use case implements `UseCase<Type, Params>` from
`lib/core/usecases/usecase.dart` and exposes **exactly one** public method,
`call(Params params)`:

```dart
class DeleteNote implements UseCase<Unit, DeleteNoteParams> {
  const DeleteNote(this._repository);

  final NotesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(DeleteNoteParams params) {
    return _repository.deleteNote(params.id);
  }
}
```

- The parameter is an entity or a dedicated params class (section 18).
  Use `NoParams` when there is no input: `await _signOut(const NoParams())`.
- Never make the parameter optional, never add a second public method,
  never put Flutter or data code in a use case.

### Failures
- Base class: `Failure` in `lib/core/app/failure.dart`
  (`Failure({required String message, int? code})`, where `code` is the
  HTTP status). Shared: `NetworkFailure`, `ServerFailure(errorCode)`,
  `CacheMissFailure`.
- Feature failures go in `domain/failures/<feature>_failures.dart` and
  extend `Failure` with a default message.
- Presentation maps failure **types** to user-facing text in a
  `presentation/<screen>/utils/failure_message.dart` helper. Never show raw
  API codes, `detail` strings or exception messages to the user — unless
  the app always showed the server's message; then the failure carries it
  and the helper returns it, exactly as before.

---

## 5. Data layer

### Models own serialization
Every model/entity pair ships with all four conversions **on the model**:

```dart
factory XModel.fromJson(Map<String, dynamic> json)
Map<String, dynamic> toJson()
factory XModel.fromEntity(X entity)
X toEntity()
```

- Keep API field names exactly as the API defines them.
- Every pair gets a round-trip test:
  `fromJson → toEntity → fromEntity → toJson == original map`.

### Data sources
- Abstract `interface class` plus an `…Impl`; dependencies come in through
  the constructor.
- Return a **model** or throw a **typed exception** from
  `core/app/exceptions/` (`ServerException`, `ConnectionException` in
  `api_exceptions.dart`, shared) or the feature's `data/exceptions/` (its
  own). Never return JSON maps, `Either` or entities.
- Split by responsibility: `XRemoteDataSource` (HTTP through
  `Networking`), `XLocalDataSource` (device storage), and for auth an
  `AuthLocalDataSource` that alone reads and writes the token.

### Repository implementations
- Call data sources, convert models ↔ entities, catch typed exceptions and
  return `Left(SomeFailure)` / `Right(entity)`.
- Map every known error to a specific `Failure`, with `ServerFailure` as
  the fallback. `ConnectionException` → `NetworkFailure`.
- Nothing above the repository ever sees an exception, a model, JSON or an
  SDK type.

---

## 6. Networking — every HTTP request

**All HTTP goes through `Networking` / `NetworkingService`** in
`lib/core/services/networking/networking.dart`. Never create a `Dio`,
`http.Client` or `HttpClient` anywhere else.

1. **Inject it.** Data sources receive `Networking` in their constructor;
   `get_it` provides the single `NetworkingService`.
2. **Endpoints live in `Endpoints`** (`endpoints.dart`) as
   `static const String` paths, one class per host. Never hardcode a path
   or URL anywhere else.
3. **Relative paths.** Each `ApiHost` has its own Dio and base URL in
   `BaseApiRepo` (`lib/core/repositories/base_api_repository.dart`), with
   that host's timeouts. Path parameters use `{name}` plus
   `pathParameters:`.
4. **Headers.** The default host gets `Content-Type: application/json`
   when there is a body, and `Authorization: Bearer <token>` when a token
   is saved (read at request time) and `NetworkingService` was given
   `secureStorage`. Give it `secureStorage` only when the app sent exactly
   that header on every call to that host; otherwise leave it out and
   reproduce the old headers per call. A body the app sent in another
   encoding keeps its `Content-Type`. Pass `headers:` to add or override
   headers **for that call only**; a header every call to a host needs
   (an API key) comes from one getter in the data source, with the key
   injected from `Env` through DI.
5. **How responses come back:**
   - Whenever the server replied, the service **returns** an `APIResponse`:
     `SuccessResponse` for 200, 201 or 202 (body in `rawData`), and
     `ErrorResponse` for any other status (body in `rawData`, status in
     `errorCode`). A 204 therefore arrives as an `ErrorResponse` with
     `errorCode == '204'`: a data source for which 204 means success
     checks for it.
   - It **throws** an `AppException` only when **no response arrived**
     (offline, timeout): `InternetException`, `RequestTimeoutException`,
     `FetchDataException`.

### Required pattern in a data source
```dart
@override
Future<NoteModel> createNote(NoteDraftModel draft) async {
  final Object? response;
  try {
    response = await _networking.postAPICall(
      endpoint: Endpoints.notes,
      data: draft.toJson(),
    );
  } on AppException catch (e) {   // app_exceptions.dart, imported `show AppException`:
                                  // it has a ServerException of its own
    throw ConnectionException(e.toString());   // no response arrived
  }

  if (response is SuccessResponse) {
    final body = response.rawData;
    return NoteModel.fromJson(body is Map<String, dynamic> ? body : const {});
  }
  if (response is ErrorResponse) throw _toServerException(response);
  throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
}
```
Parse the error body in one private `_toServerException` helper per data
source, and reuse it for every method.

In debug builds `NetworkingService` adds `CurlLoggerInterceptor` to every
host's Dio. Don't add another request logger.

If `NetworkingService` lacks something, extend it **in place** with an
optional parameter that keeps existing callers working. Never write a
second client.

---

## 7. Sessions and tokens

- **Is the user signed in?** Only the auth feature decides: `AuthBloc`
  (app-wide) holds `Authenticated(user)` / `Unauthenticated`, restored at
  start-up by a `RestoreSession` use case.
- **The token** is saved and cleared by `AuthLocalDataSource`, in
  `SecureStorage` under `StringConstants.appAuthToken`, never in
  `PrefUtils` or `LocalCache`. `DeviceSecureStorage` is the only file that
  imports `flutter_secure_storage`; `DeviceSecureStorage.init()` runs in
  `bootstrap.dart` and wipes what a previous install left behind (the iOS
  Keychain survives an uninstall).
- **Updates are not fresh installs.** `init()` wipes the store when the
  `DeviceSecureStorage.installedKey` flag is missing, which is true for
  every user updating from a build without this architecture. If that
  build already kept anything in `flutter_secure_storage`, `bootstrap()`
  sets the flag first whenever one of the old build's prefs keys exists, so
  only a true fresh install is wiped.
- **Earlier builds** kept the token in SharedPreferences under the app's
  old key. `AuthLocalDataSource.readToken` moves it over on first read and
  deletes the prefs copy, so nobody is signed out by the update. Keep that
  old key in the data source for as long as old installs may exist.
- **Sign-out clean-up:** a feature that keeps the user's own data on the
  phone registers a hook on `SignOutHooks`
  (`lib/core/services/sign_out_hooks.dart`) in its `_register<Feature>Data()`;
  `AuthRepositoryImpl.signOut` runs every hook after clearing the session,
  so the next person on a shared phone starts clean (Dost does this).
- **Tests:** `FakeSecureStorage` (`test/helpers/`).

---

## 8. Configuration and secrets

- Every configuration value comes from `.env` through a typed getter on
  `Env` (`lib/core/config/env.dart`), which throws if the value is missing.
  An optional one (`LEGAL_URL`, `APP_DOWNLOAD_URL`, the `FIREBASE_…` keys) is
  null and its feature stays off.
  To add a key: add it to `.env`, add it with a placeholder to
  `.env.example`, add a getter on `Env`.
- Never hardcode URLs, keys or IDs in Dart code.
- The CI build writes `.env` from the repository's Actions *variables*. The
  signing key comes only from Actions *secrets*; locally it is optional, in the
  git-ignored `android/key.properties`.
- `.env` is git-ignored and bundled as a Flutter asset, so it holds only
  client-safe values.

---

## 9. Dependency injection (get_it)

- One container: `lib/core/di/injection_container.dart`, exposing
  `final GetIt sl = GetIt.instance;` and `configureDependencies()`, called
  by `bootstrap()` after `Env.load()`.
- `_registerCore()` registers the core services; each feature has
  `_register<Feature>Data()` (data sources, repository) and a public
  `register<Feature>Feature()` (use cases, blocs) that depends only on the
  repository, so tests can register a fake repository and reuse it.

  | What | Registered as |
  |---|---|
  | Core services, data sources, repositories, use cases | `registerLazySingleton`, by abstract type |
  | Blocs | `registerFactory` |

- Blocs receive **use cases**, never repositories or data sources.
- Only composition code calls `sl<…>()`: `injection_container.dart`,
  `bootstrap.dart` (e.g. to hand one `AuthBloc` to both
  `App` and `AppRouter`), and the `create:` of `BlocProvider`s in `app.dart`
  and pages.

---

## 10. Presentation — BLoC rules

- **Events:** plain Dart classes; never `Equatable`, never `props`.
- **States:** `extends Equatable`, immutable, **every** field in `props`,
  with a `copyWith`. Clearable nullable fields take a getter:
  `copyWith(failure: () => null)`.
- **Extend, don't duplicate.** Add events, fields and handlers to the
  existing bloc; never create a parallel bloc or state class.
- **Blocs never** hold a `BuildContext`, `TextEditingController`,
  `FocusNode` or `GoRouter`, navigate, show dialogs or snackbars, or call
  data sources or repositories directly.
- **Navigation and feedback happen in the UI**, in `BlocListener`s with a
  precise `listenWhen` (section 22 says which kind of feedback). A one-shot
  outcome for a listener (a message to show) carries a counter or id that
  changes every time, so two equal outcomes in a row both reach the UI.
- **Scope:** a screen bloc owns that screen's form and flow; an app-wide
  bloc (provided in `app.dart`) owns cross-screen state such as
  `AuthBloc`. Screens report to app-wide blocs through events.
- **Widgets:** keep `build` free of business logic; read state with
  `context.select`; give interactive widgets stable `Key`s for tests.

---

## 11. UI — theme, colours, assets, routes

- **Colours:** always read them from the theme
  (`Theme.of(context).colorScheme.primary`, `.surface`, `.onSurface`,
  `.error`, …). Colour values live **only** in `AppColors` and are mapped
  into the `ColorScheme` in `AppTheme`. Never use `Color(0x…)`,
  `Colors.xyz` or `AppColors.*` inside a widget.
- **The feel:** Relaxxify is a night-time app about desire and romance: black
  cherry, hot red and pink, champagne, loud italics, Rasa's own drawings.
  Suggestive, never explicit: no nudity and no sexual wording. Spa, therapist,
  stay, payment and safety screens share the colours but stay professional.
- **Two themes, both first-class:** `AppTheme.dark` ("After dark", what a new
  user sees) and `AppTheme.light` ("Skin"). Check every screen in both.
- **Surfaces:** the page is `surface`; a card is `surfaceContainerLow`
  (`AppCard`); a quiet fill is `surfaceContainerHigh`; a decorative line is
  `outlineVariant`; the edge of an input or an outline button is `outline`.
- **The accent:** `colorScheme.primary` (red) is a **fill** for the main
  action or the selected state, with `onPrimary` on it. Red **text and line
  icons** use `AppTones.of(context).accentText`, because the fill is too deep to
  read on the dark theme. Champagne (`secondary`) marks trusted things.
- **Never a plain list on a plain page.** A screen that is only text rows with
  hairlines is unfinished. Show a thing with a photo as a `PhotoCard`, a thing
  with a date as a ticket (`TicketBorder`), an invitation as a `HeatBanner`,
  progress as a `HeatRing`, settings rows grouped in an `AppCard`. A page opens
  in its aura (`PageHeader` has it; otherwise `PageAura`).
- **Never bare without data.** No photo shows the waves placeholder of
  `AppNetworkImage` or a bundled photo (`PhotoCard.asset`); an empty pane is an
  `EmptyState` with a drawing, a photo or an icon.
- **Drawings:** `HeatArt` (two people about to kiss, or the lips) opens the
  places about people: sign-in, the top of Explore, Discover, matches, Plus.
  At most one on a screen, never on spa, payment or safety screens.
  `HeatPattern` (thin waves) is the texture for headers and filled cards
  everywhere. Their colours are `AppTones.of(context).art`, the same in both
  themes.
- **Motion:** the blocks of a screen arrive with `Reveal` (`order` 0, 1, 2…),
  anything tappable that has a surface gives under the finger (`PressScale`;
  `AppCard`, `PhotoCard` and `PrimaryButton` have it), a choice slides or fills
  rather than jumps. Every animation ends by itself (no endless loops: they
  drain the battery and hang `pumpAndSettle`) and is still with less motion.
- **Tones (`AppTones`):** `success`, `info`, `warning`, `rating`,
  `accentText`, `art`, `onPhoto`, `photoShade`, `aura`, `bar` (the navigation bar)
  and the shadows `floating`, `lifted` and `glow`, a
  `ThemeExtension` registered on both themes; read them with
  `AppTones.of(context).success`.
- **Tokens:** spacing, radius and motion come from `AppSpace`, `AppRadius` and
  `AppMotion` (`app_tokens.dart`); the website's widths on a big screen from
  `AppLayout`. Page margin `AppSpace.page`; a tab's content
  ends with `AppSpace.tabBottom`. Wrap durations in `AppMotion.of(context, …)`.
- **Gradients:** `art.fire` (red into magenta: the main button, like, the open
  tab or chosen chip, ticket stubs, small icon tiles, my chat bubbles, the Plus
  banner), `PhotoScrim`, wine into night (a missing photo) and the page's aura.
  Something in fire that floats may have `AppTones.glow`; a card that opens has
  `AppTones.lifted`. No glass, no hard offset shadows, no emoji used as icons.
  Keep screens compact: portraits in headers are at most 100 px.
- **Text:** `Theme.of(context).textTheme.*` with `copyWith`. When
  overriding a button's `textStyle`, start from the theme style.
- **Fonts:** Plus Jakarta Sans is the interface font. Heavy italic Playfair
  Display is the loud voice and comes with the `display*` and `headline*`
  styles: greetings, section titles, names, confirmations, empty states. A large
  amount that is the point of its block (earnings, the price of a service) may
  use it too. Never for buttons, labels, bills, forms or chat. Nothing below 12 px, no all-caps
  labels, and never write a font family name in a widget.
- **Assets:** every path is a `static const` on `AppAssets`, registered in
  `pubspec.yaml`.
- **Page headers:** a page with a title uses `PageHeader`; a page with no
  back button (a tab's root) gets an optional `showBack` (default true)
  added to `PageHeader` in place. A page with a back button and a title uses
  `PageHeader` as its app bar, wrapped in a small feature widget that
  passes the title, the back action and anything shown at the end.
- **Routes:** every route is an entry in the `AppRoute` enum
  (`app_routes.dart`, name + path) and registered in `AppRouter`
  (`app_router.dart`). Navigate with `context.goNamed(AppRoute.x.name)` /
  `pushNamed`; never hardcode a path string. Keep each navigation's kind
  (`go` replaces the stack, `push` adds to it) as the app had it.
- **Network images:** always `AppNetworkImage` (section 19).

---

## 12. Buttons — `PrimaryButton`

**Every primary call-to-action uses `PrimaryButton`**
(`lib/core/widgets/buttons/primary_button.dart`):

```dart
PrimaryButton(
  key: const Key('login_signInButton'),
  label: 'Sign in',
  isLoading: state.isSubmitting,      // shows progress, blocks taps
  onPressed: state.canSubmit ? _submit : null,   // null = disabled look
)
```

- Full width by default; `expand: false` for a pill only as wide as its
  label. Disable it with `onPressed: null`; show progress with
  `isLoading`. Do not restyle it at the call site; add an optional
  parameter to `PrimaryButton` itself if something is missing.
- Other buttons: `SecondaryButton` (outline, the lesser of two actions),
  `CircleIconButton` (round icon button). A new kind of button goes in
  `lib/core/widgets/buttons/`, generic and theme-driven, and into
  section 21.
- Small inline text actions ("Edit", "Resend code") may use Material
  `TextButton` with theme styles.

---

## 13. Form fields — `UniversalFormField` for every input

**Every user input is built with `UniversalFormField`**
(`lib/core/widgets/form_helper/universal_form_field.dart`). Never put a raw
`TextField` / `TextFormField` / `DropdownButton` in a screen.

```dart
UniversalFormField(
  fieldType: UFFType.text,
  label: 'Email',
  initialValue: '',
  onChanged: (value) => context.read<LoginBloc>().add(EmailChanged(value as String)),
).build(
  textInputConfig: TextInputConfig(
    hintText: 'you@example.com',
    textInputType: TextInputType.emailAddress,
    errorText: state.emailError,
  ),
)
```

- Pick the type from `UFFType` with its config class: `TextInputConfig`
  (text, phone, password via `obscureText`), `OtpConfig`,
  `DatePickerConfig`, `TimePickerConfig`, `DropdownConfig`,
  `MultiChipDropdownConfig`, `SearchConfig`, `MultiChipConfig`,
  `RadioConfig`, `ChoiceChipsConfig`, `RatingConfig`.
- **Implemented types:** `text`, `phone`, `search`, `dropdown`,
  `multiChipField`, `radio`, `date`, `time`, `otp`, `choiceChips`,
  `rating`. Every other `UFFType` value renders nothing yet: for such an
  input (a switch, a checkbox, a slider) use the Material widget with theme
  colours, or add the field to the universal system (below).
- Errors held in a bloc go in the config's `errorText`.
- **Keep `initialValue: ''` (non-null)** on a text field unless you pass
  your own `controller` with `useController: true`.
- **Validate on the phone, before the API call.** What an input accepts lives in
  `InputRules` (`lib/core/utils/input_rules.dart`): formatters stop wrong
  characters (`digits`, `indianPhone`, `phone`, `name`, `upiId`), checks such as
  `isIndianMobile` decide. The field says what is wrong when the user leaves it
  (`validator` with `AutovalidateMode.onUnfocus`; `LabelledTextField` does this
  by itself), in words from `context.l10n.common`. Never write a phone or name
  pattern in a feature.
- Wrap a field in `KeyedSubtree(key: const Key('<screen>_<field>Field'))`
  for tests.
- The look comes from `FieldDecorator` and the theme; never style a field
  at the call site.
- A missing input type is added to the universal system
  (`fields/<name>_field.dart`, a `UFFType` value at the end, a config
  class, a `case` in the switch), never built one-off in a feature.

---

## 14. Testing

- Every change keeps `flutter test` green and adds tests for new
  behaviour. Use hand-written fakes that `implements` the interface, in
  `test/helpers/` (`FakeNetworking`, `Fake<X>Repository`, …).

  | Layer | Test |
  |---|---|
  | Domain helpers | pure unit tests |
  | Models | JSON shape and round-trip |
  | Data sources | against `FakeNetworking` returning `SuccessResponse` / `ErrorResponse` or throwing `AppException` |
  | Repositories | exception → failure mapping, order of side effects |
  | Blocs | constructed directly with use cases over a fake repository; assert emitted states |
  | Widgets | register fakes in `sl`, pump `App(router: AppRouter().router)` |

- Widget tests: `sl.registerSingleton<XRepository>(FakeXRepository());
  registerXFeature();` in `setUp`, `tearDown(sl.reset)`.
- Test file paths mirror `lib/`.
- **Look at what you build.** `test/helpers/preview.dart`: call `usePhone`,
  `preparePreview` and `shoot(tester, 'name')` in a widget test, then run
  `flutter test --dart-define=PREVIEW=true <file>`; the pictures land in
  `build/previews/`.

---

## 15. Definition of done

1. `dart format` on every touched file.
2. `flutter analyze` reports no issues.
3. `flutter test` passes in full.
4. No hardcoded colours, routes, endpoints, URLs, keys or asset paths.
5. No new packages without approval.
6. Every generic component created or extended is in section 21.
7. Section 0's strategies are unchanged unless the user asked.
8. No user-visible text in a widget: every word is an entry in
   `lib/core/l10n/strings/`, in both languages (section 23).

---

## 16. Legacy code — do not copy

Files kept as they were, which predate these rules. Leave them alone unless
asked, and never use them as a pattern:

<!-- FILL: one row per file kept outside the architecture, or "none" -->

| File | Problem |
|---|---|

---

## 17. Reference feature

`features/auth` is the reference feature — the full standard shape for a
**network-only** feature: models with four-way conversion (`auth_user_model`,
`auth_session_model`), an `AuthRemoteDataSource` over `Networking` plus an
`AuthLocalDataSource` for the session, a `RepositoryImpl` mapping typed
exceptions to failures, one use case per action (`RequestOtp`, `VerifyOtp`,
`RestoreSession`, `SignOut`), the app-wide `AuthBloc` (status + sign-in flow),
and tests at every layer under `test/features/auth/`. Follow its shape for new
features.

---

## 18. Multi-host networking (`ApiHost`)

- Every HTTP method of `Networking` takes `ApiHost host`, defaulting to the
  app's main backend (the first value of the enum).
- `BaseApiRepo` holds one `Dio` per host (`dios`), each with its own base
  URL from `Env` and its own timeouts. Hosts that must never receive the
  app's token are listed in `NetworkingService._thirdPartyHosts`.
- One endpoint class per host (`Endpoints`, then e.g. `PaymentsEndpoints`).
- **Host selection is the repository's job**; use cases and blocs never
  see `ApiHost`, endpoints or headers.
- To add a host: a value in `ApiHost`, a `Dio` in `BaseApiRepo`, an
  endpoint class, a base-URL getter on `Env`.

### Use-case params
When a use case needs input that is not an existing entity, create a
params class in the same file, with a `const` constructor and no
`Equatable`. The use case unpacks it and passes primitives or entities to
the repository.

---

## 19. Network images — `AppNetworkImage`

**Every image loaded from a URL uses `AppNetworkImage`**
(`lib/core/widgets/app_network_image.dart`), built on
`cached_network_image`; it is the only file that imports it.

```dart
AppNetworkImage(url: product.thumbnail, width: 56, height: 56)
```

- `null` or `''` shows the placeholder; give it a bounded box.
- Never use `Image.network`, `NetworkImage` or `CachedNetworkImage`
  directly. Missing something? Add an optional parameter.
- Bundled images go through `AppAssets` and `Image.asset`.

---

## 20. Storage

| Data | Store |
|---|---|
| Tokens and sessions | `SecureStorage` (section 7) |
| Small app-owned values (flags, settings) and device-first lists | `PrefUtils` |

- **Keep every storage key the app already uses**, or move the value on
  first read, so no user loses data or is signed out by an update.
- Only local data sources read or write storage. Blocs, use cases and
  repositories never touch it directly.


### Device-first data
For a small user-owned list whose **device copy is the truth** (kept in
`PrefUtils`, with a `pending` flag):

- Writes go to the device only and return at once; the bloc then pushes
  in the background (`unawaited(push…)`). The next tap never waits on the
  network.
- The pending / push / sync decisions live in the repository (`push<X>`,
  `sync<X>`); the bloc only calls the use cases.
- Pushes keep the app's own timing (one per change, or merged and one at a
  time, whichever it had); a change made during a push stays `pending`.
- A sync on start: while `pending` the device wins and is sent; otherwise
  the server's copy replaces the device's.
- Failed pushes are silent and retried by the next push or sync.

### Going local-first
Full local-first (watch streams, an outbox, a sync service) is not used.
**Ask before making any feature local-first**; it is decided per feature.

---

## 21. Shared components catalogue

Every generic UI component lives in `lib/core/widgets/` and is listed here.
**Look here before building any UI**; extend a close match with an optional
parameter whose default keeps every call site unchanged. Whenever you create
or extend one, update its row and give it a widget test under
`test/core/widgets/`.

A component is **generic** when it takes plain values and callbacks and has
no feature logic, feature text or bloc access. A widget that reads a bloc is
a feature widget and stays in the feature.

### Buttons — `lib/core/widgets/buttons/`

| Component | File | Use it for | Options |
|---|---|---|---|
| `PrimaryButton` | `primary_button.dart` | Every primary call-to-action (section 12) | `label`, `onPressed`, `icon`, `leadingIcon`, `isLoading`, `height`, `expand`, `warm` |
| `SecondaryButton` | `secondary_button.dart` | Outline pill for the lesser of two actions | `label`, `onPressed`, `isLoading`, `height`, `expand`, `warm`, `destructive`, `leadingIcon` |
| `ButtonPair` | `button_pair.dart` | Two buttons side by side, stacked when their words would not fit | `children`, `minWidth` |
| `CircleIconButton` | `circle_icon_button.dart` | Round icon button: header actions, back, search | `icon`, `onPressed`, `tooltip`, `size`, `filled`, `accent`, `isLoading`, `badgeCount` |


### Chips, headers, lists and search

| Component | File | Use it for | Options |
|---|---|---|---|
| `InfoChip` | `chips/info_chip.dart` | Small rounded label | `label`, `icon`, `tone` (`outline`, `accent`, `highlight`, `dark` for photos, `neutral`, `success`, `warning`, `danger`) |
| `CategoryChip` | `chips/category_chip.dart` | Icon tile with a caption | `label`, `icon`, `onTap`, `selected`, `width` |
| `FilterChipButton` | `chips/filter_chip_button.dart` | Pill-shaped filter trigger or pickable chip; tabs on a `PageHeader` | `label`, `icon`, `showDropdownArrow`, `selected`, `fillWhenSelected`, `onHeader`, `onPressed` |
| `SectionHeader` | `section_header.dart` | Section title with an optional "See all" | `title`, `actionLabel`, `onAction`, `actionKey` |
| `SectionLabel` | `section_label.dart` | Small caption naming a block | `title`, `padding` |
| `PageHeader` | `page_header.dart` | The app bar of every page with a back button (section 11) | `title`, `onBack`, `subtitle`, `subtitleKey`, `trailing`, `bottom`, `backKey`, `backTooltip` |
| `IconListTile` | `icon_list_tile.dart` | A tappable row in a list of choices or settings | `icon`, `title`, `subtitle`, `overline`, `onTap`, `leading`, `showChevron`, `isLoading`, `filled`, `badgeLabel`, `dense` |
| `FormSectionTitle` | `form_section_title.dart` | Heading of a group of fields | `title`, `icon`, `description`, `topPadding` |
| `AppSearchBar` | `search/app_search_bar.dart` | The search input | `onChanged`, `hintText`, `initialValue`, `autofocus`, `onSubmitted`, `trailingIcon`, `onTrailingPressed`, `trailingTooltip` |
| `SearchTriggerBar` | `search/search_trigger_bar.dart` | A bar that opens a search screen | `onTap`, `hintText`, `onCameraTap`, `cameraTooltip` |

### Surfaces and feedback

| Component | File | Use it for | Options |
|---|---|---|---|
| `AppCard` | `app_card.dart` | A rounded surface grouping one block of a page | `child`, `padding`, `title`, `icon`, `trailing`, `onHeaderTap`, `headerKey`, `accent`, `onTap`; `AppCard.divider(context)` |
| `ReloadWidget` | `reload_widget.dart` | Centred error message with a retry button, for `status == failure` | `errorMessage`, `onReload`, `color`; its button is a refresh icon whose tooltip is "Retry" in the app language |
| `ProgressIndecator` | `progress_indecator.dart` | Spinner for a pane with no skeleton | `color`, `strokeWidth` |
| `AppInfoSheet` | `sheets/app_info_sheet.dart` | A message the user acknowledges (section 22) | `title`, `message`, `tone`, `icon`, `actionLabel`, `extra` (shown under the message, e.g. a QR code); `show` → `bool` |
| `AppPickerSheet` | `sheets/app_picker_sheet.dart` | A bottom sheet to choose something | `title`, `icon`, `child`, `footer`; `show<T>` |
| `OptionTile` | `sheets/option_tile.dart` | One row of a pick-one list | `label`, `selected`, `onTap`, `icon`, `subtitle` |
| `AppNetworkImage` | `app_network_image.dart` | Every image from a URL (section 19) | `url`, `placeholderIcon`, `placeholder`, `fit`, `alignment`, `width`, `height` |
| `AppAvatar` | `app_avatar.dart` | A person's round portrait, or their initial | `name`, `url`, `size`, `ring` |
| `NamePlate` | `name_plate.dart` | In place of a portrait nobody added: the first letter, large, in the brand's wine and pink | `name`, `scale`, `alignment` |
| `RasaMark` | `rasa_mark.dart` | The brand mark (lips and one drop; for dark backgrounds). The launcher icon and the native splash (`res/drawable/ic_splash.xml`, iOS `LaunchImage`) draw the same shape: change them together | `size`, `color` |
| `HeatArt` | `art/heat_art.dart` (outlines in `heat_shapes.dart`) | Rasa's own drawing with waves of heat around it; plays once, still with less motion; needs a bounded box | `scene` (`kiss`, `lips`), `focus` (where the lips are), `zoom` |
| `HeatPattern` | `art/heat_pattern.dart` | Thin waves spreading from lips, as a texture in a bounded box | `color` (low alpha), `focus`, `gap`, `lips` |
| `PageAura` | `art/page_aura.dart` | The warm, waved top of a page without a `PageHeader` | `child`, `height` |
| `PhotoCard` | `photo_card.dart` | A photo that is the whole card, words on it; fills its box | `url`, `asset`, `title`, `caption`, `footer`, `topLeft` (a `PhotoTag`), `topRight` (a button), `placeholderIcon`, `placeholder`, `large`, `shift`, `onTap`, `tapKey` |
| `PhotoTag` | `photo_card.dart` | A small solid tag on a photo | `label`, `icon`, `hot` |
| `PosterDeck` | `poster_deck.dart` | Large posters to swipe, turning in depth | `count`, `height`, `builder(context, index, turn)` |
| `HeatBanner` | `heat_banner.dart` | One wide invitation in wine, or in fire | `title`, `body`, `onTap`, `icon`, `badge`, `hot`, `tapKey` |
| `HeatRibbon` | `heat_ribbon.dart` | A slanted band of words that runs as the page scrolls; places about people only | `text`, `height` |
| `HeatRing` | `heat_ring.dart` | A ring that fills around a portrait or a number | `value` (0 to 1), `size`, `child`, `stroke`, `gap` |
| `TicketBorder` | `ticket_border.dart` | The shape of a paper ticket, for a `Material` or `ShapeDecoration` | `stub`, `radius`, `notch`, `side` |
| `TicketHalfBorder`, `TearLine` | `ticket_border.dart` | The two halves of an upright ticket or pass, and the dashes it tears along | `upper`, `radius`, `notch`, `side`; `color` |
| `WinePanel` | `wine_panel.dart` | A wine surface with a texture, the same in both themes: `WinePanel` (waves), `.fans` (spa, booking, reviews), `.rings` (safety, verification) | `child`, `padding`, `shape`, `focus`, `shadow`; `.fans`: `hot`; `.rings`: `lit` |
| `DecoPattern` | `art/deco_pattern.dart` | Small fans like hotel wallpaper, the texture where the waves would say too much | `color` (low alpha), `radius` |
| `FireTile`, `FireFact`, `FireHeading` | `fire_tile.dart` | An icon or number on a small tile of fire; a fact beside one; the name of a card with one | `icon`, `number`, `size`, `round`; `leading`, `title`, `subtitle`, `onTap` |
| `ChoiceGrid`, `ChoiceTile` | `choice_grid.dart` | A pick-one question as tiles, two in a row | `children`; `icon`, `label`, `selected`, `onTap` |
| `Reveal` | `motion/reveal.dart` | A block that rises and fades in once | `child`, `order` |
| `PressScale` | `motion/press_scale.dart` | Something tappable that gives under the finger; the tap stays with the child | `child`, `enabled` |
| `PhotoScrim` | `photo_scrim.dart` | The neutral shade between a photo and text on it | `top`, `strength` |
| `PhotoGallery` | `photo_gallery.dart` | Swipeable photos of a place, with a counter and a full-screen zoom (`PhotoViewerPage`) | `photos`, `placeholderIcon`, `height`, `overlay` |
| `EmptyState` | `empty_state.dart` | A pane with nothing to show yet (not a failure: that is `ReloadWidget`) | `title`, `message`, `icon`, `photoAsset`, `art`, `actionLabel`, `onAction`, `actionKey`, `padding` |
| `StickyActionBar` | `sticky_action_bar.dart` | The fixed bottom bar with a page's main action and its price | `action`, `title`, `caption` |
| `ValueRow` | `value_row.dart` | One line of a bill or of facts | `label`, `value`, `strong`, `valueColor` |
| `FactRow` | `quiet_rows.dart` | One plain fact with a line icon; tappable with a chevron | `icon`, `title`, `subtitle`, `onTap`, `iconColor`, `titleKey` |
| `QuietInvite` | `quiet_rows.dart` | A line between two hairlines that ends a list and leads somewhere ("Host your own event") | `title`, `body`, `onTap` |
| `AppSkeleton` | `app_skeleton.dart` | Wraps a page's real widgets as a loading skeleton in theme colours; still under reduced motion | `child` |
| `AppErrorFallback` | `app_error_fallback.dart` | Shown (release builds only) by `ErrorWidget.builder` in place of a widget that failed to build; never placed by hand | none |
| `SecureScreen` | `secure_screen.dart` | Wrap a screen that shows other people's photos (Discover, chats, Nearby); blocks screenshots and recording while it is visible | `child`, `active` (for a tab that stays mounted), `guard` |

### The website — `lib/core/widgets/web/`

| Component | File | Use it for | Options |
|---|---|---|---|
| `AppOnly` | `app_only.dart` | What the website leaves to the phone app: `spa`, `stays`, `dating`, `chats`, `verification`, `payment`, `contacts`, each with its words and icon | `words(WebStrings)`, `icon` |
| `AppOnlyPanel` | `app_only.dart` | Says a feature lives in the app, with a photo or drawing, and "Get the app" (a button on a phone, the QR code on a big screen); never wider than 480; put it in a scroll view | `feature`, `padding` |
| `AppOnlyPage` | `app_only.dart` | The page the website opens in place of an app-only page | `feature` |
| `showAppOnlySheet` | `app_only.dart` | An action the website leaves to the app (paying, reading contacts) | `context`, `feature` |
| `GetAppQr` | `get_app_card.dart` | The QR code of the app's download, with "Scan with your phone camera"; nothing without `APP_DOWNLOAD_URL` | `size`, `captionColor` |
| `GetAppCard` | `get_app_card.dart` | A wine card about the app with its QR code, beside the website's column | none |
| `WebGateFrame` | `web_gate_frame.dart` | The welcome screens (sign-in, location) on a big screen: the screen at a phone's width beside a wine welcome panel | `child` |

### Form inputs
Every input goes through `UniversalFormField` (section 13). A chat box that
starts one line tall and grows as the text wraps:
`TextInputConfig(minLines: 1, maxLines: n)` (without `minLines` a field
stays `maxLines` tall, as before).

`form_helper/form_parts.dart` has the ready-made pieces: `LabelledTextField`
(a `UniversalFormField` text input with its name above), `PickerField`
(looks like an input, opens a picker) and `CountStepper` (minus / plus).

### Loading skeletons
Loading placeholders come from `skeletonizer`: put the screen's real
widgets, filled with placeholder values, inside `AppSkeleton`. Never draw bones by hand.

---

## 22. Feedback

| Situation | Use |
|---|---|
| The user must read it, or there is one clear next step | `AppInfoSheet.show(context, …)` |
| A passing note that needs no answer | `SnackBar` |
| A screen has nothing to show (`status == failure`) | `ReloadWidget` |
| An input is wrong | the field's `errorText` |

- Feedback is shown from the UI (a `BlocListener` or a tap handler),
  never from a bloc.
- **Crashes the user never sees as a message** (a widget that fails to
  build, an uncaught async error) go to `ErrorReporter`
  (`core/services/error_reporter.dart` → `POST /client-errors`), wired once
  in `bootstrap.dart`. Release builds show `AppErrorFallback` instead of the
  grey error box. Never swallow an error silently in a widget instead.
- **Release builds turn layout mistakes into grey screens.** `Expanded`,
  `Flexible` and `Spacer` must be direct children of a `Row`/`Column`/`Flex`
  (never inside `Padding`, `Container`…); `Positioned` must be a direct child
  of a `Stack`. Every page gets a widget test that builds it with fake data,
  which catches these in debug.
- **Every text the user sees is kept word for word** when code moves into
  this architecture; only the widget that shows it follows this table. (The
  app's existing Hinglish copy is the Hinglish entry in section 23.)
- Do not add an `AlertDialog` or a hand-built message sheet for a
  message. A confirmation with two choices ("Cancel" / "Delete") that the
  app already had keeps both choices: keep its dialog (listed in section 16)
  until `AppInfoSheet` gains a second action.


---

## 23. Words on screen — `context.l10n` (English and Hinglish)

The app speaks **English (the default) or Hinglish**. The user picks one in
Profile → Language (`LanguageSheet`, `features/language`); it is kept on the
phone and applies at once on every screen. Every word on screen comes from
`lib/core/l10n/`:

```dart
Text(context.l10n.spa.bookNow)               // a fixed text
Text(context.l10n.spa.slotsLeft(count))      // a text with values
PrimaryButton(label: context.l10n.common.retry, onPressed: _retry)
```

- **No text in a widget.** Every string the user can see or hear — labels,
  buttons, hints, tooltips, semantics labels, snackbars, sheet and dialog
  titles, empty and error states, validation messages — is an entry in its
  feature's file, `lib/core/l10n/strings/<feature>_strings.dart`, with both
  languages side by side:

  ```dart
  String get bookNow => pick(en: 'Book now', hinglish: 'Book karo');
  String slotsLeft(int n) => pick(en: '$n slots left', hinglish: '$n slots bache');
  ```

  A missing translation does not compile. `AppStrings` (`app_strings.dart`)
  holds one object per feature (`context.l10n.spa`, `.dating`, …).
- Name entries by meaning (`bookNow`, `emptyTitle`, `slotsLeft`), in
  lowerCamelCase; values go in as method parameters, plurals inside the
  method.
- Shared words (retry, close, back, search, "something broke") live in
  `common`; never repeat them in a feature.
- **Not translated:** data from the API or the user (names, bios, spa and
  event names, city names, prices), brand names (Relaxxify, Relaxxify
  Plus, Relaxxify Dost, UPI, Razorpay), phone and helpline numbers, keys and routes.
- **Blocs never hold display text.** A bloc emits a status, a failure or a
  code, and the widget turns it into words. A server message
  (`failure.message`) is shown as it is unless the feature maps its error
  code to an entry.
- The website's own words (what lives in the app, "Get the app") are in
  `context.l10n.web`.
- `context.l10n` works anywhere under `App`: pages, sheets and dialogs.
  Outside the widget tree, e.g. a test finder, use
  `AppStrings.english.<feature>.<entry>`. Widget tests run in English unless
  they put an `AppStringsScope(strings: AppStrings.hinglish, …)` above the
  widget.
- A widget that now reads `context.l10n` loses its `const`; that is fine.

### Voice (both languages)

Relaxxify talks like a 22-year-old friend from Indore: short, warm, a little
cheeky — Gen-Z. One emoji per line at most, and not on every line.

| | English (default) | Hinglish |
|---|---|---|
| Plans | "What's the plan today? 😎" | "Aaj ka plan kya hai? 😎" |
| Dating | "It's a match! 🔥" · "Set your vibe first 😎" | "Jodi ban gayi! 🔥" · "Pehle apna vibe set kar 😎" |
| Spa | "Self-care era unlocked 🧖" · "Lock your slot 🔒" | "Self-care era unlocked 🧖" · "Slot lock karo 🔒" |
| Errors | "Oops, something broke 😅" · "Try again" | "Arre, kuch gadbad ho gayi 😅" · "Dobara try karo" |

- **English:** natural Gen-Z ("vibe", "lowkey", "no cap", "let's go" —
  sparingly). Never cringe ("slay queen bestieee 💅💅💅").
- **Hinglish:** Hindi in English letters, the way Indore texts ("kya scene
  hai", "chalo", "mast"). The app's existing copy is kept word for word as
  the Hinglish entry; write a Hinglish line only where the app had English.
- **Plain and clear, no slang, in both languages:** safety and SOS, report
  and block, payments (amounts, refunds, confirmations), legal and 18+ text,
  OTP and sign-in, and any error the user must act on.
- Don't assume the user's gender in Hinglish ("tum kamaal ho", "tumne sahi
  kiya"; not "achhi ho" / "ache ho").

---

## 24. The website

The app is also built for browsers (`flutter build web`, in the same CI run as
the APK) and served by the API server at https://jiifto.in/rasa/. The server
repo's `scripts/deploy-web.sh` puts a release's `relaxxify-web.tar.gz` there.

- **Where am I?** `context.inBrowser` and `context.wideWeb` (`WebScope`,
  `lib/core/web/web_scope.dart`, placed by `App`). Widgets never read `kIsWeb`:
  tests can't change it. Start-up and services may (`bootstrap`, Firebase, the
  location data source).
- **What lives only in the phone app** is the `AppOnly` list: spa pages and
  booking, stays (pages, trips, hosting), Discover, people's profiles and
  Nearby, matches and chats (other people's photos, which only the app keeps
  from screenshots), the selfie and ID check, every payment (tickets, Plus,
  the organiser pass) and hiding from contacts. On the website:
  - a page of such a feature starts its `build` with
    `if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.x);`,
    so every way in is covered and nothing loads;
  - a tab shows `AppOnlyPanel` (Discover; Messages keeps the way in to Dost);
  - an action opens `showAppOnlySheet`. A payment is stopped at its button,
    before the bloc's event: the bloc reserves the seat or slot on the server
    before it asks for money.
  A new feature that pays, uses the camera, the contacts or other people's
  photos joins this list.
- **Everything else works in a browser:** Explore (spa and stay lists
  included, their pages ask for the app), events and their pages, Dost,
  bookings, notifications, saved places, the profile and its photos, safety,
  settings, deleting the account, and the organiser's door check-in.
- **"Get the app"** leads to `APP_DOWNLOAD_URL`, the server's `/get` link,
  which sends Android to the app's download (APK now, Google Play later: change
  the server's `APP_DOWNLOAD_URL`, not the app) and an iPhone to a page about
  it. `AppAssets.getAppQr` encodes https://jiifto.in/rasa/get: draw it again if
  the website moves.
- **Layout:** below `AppLayout.wide` (760) the website looks exactly like the
  phone app. From there `HomeShell` has a side bar (`ShellSideNav`; with words
  from `AppLayout.desktop`), the tabs lie in a column `AppLayout.column` (640)
  wide, and a page opened from a tab opens **inside the column** (the shell's
  own `Navigator`), so the side bar stays. Pages see the column's width in
  `MediaQuery`. From `AppLayout.aside` the `GetAppCard` sits on the right. The
  welcome screens use `WebGateFrame`. A mouse drags rows sideways like a finger.
- **Back:** the browser keeps one history entry and its Back closes the open
  page, then the open tab, then leaves (`core/router/web_history.dart`).
- **Off in a browser:** Firebase (push, usage statistics: its keys are the
  Android app's), the screenshot block, the phone's contacts.
- **Check a page on a big screen too:** put `WebScope(inBrowser: true, …)`
  above `MaterialApp` and use `usePhone(tester, width: 1440, height: 900,
  ratio: 1)`; see `test/features/shell/home_shell_test.dart`.

