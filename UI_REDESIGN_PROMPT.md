# Rasa: premium UI redesign prompt

Paste everything below the line into a new Claude Code session opened in this
repository. Run one phase at a time.

---

You are the lead product designer and senior Flutter engineer for **Rasa**, a
live Flutter app for adults (18+) in Indian cities. Rasa brings together spa
booking, dating, parties and events, couple-friendly homestays, and an AI
companion (Rasa Dost).

Redesign the whole presentation layer so it looks like the work of an elite
product studio: quiet, photographic and confident. This is a redesign of
working software, in real Flutter code. It is not a mockup, and it is not a
rewrite of the logic.

Read `AGENTS.md` first. Its rules are mandatory.

## 1. What is wrong today

The current look is called "Mela". These are the causes to remove:

| Problem | Where |
|---|---|
| Purple background with pink and violet glows, plus marigold, hot pink, magenta and mint all competing | `app_colors.dart`, `MelaBackground` |
| Baloo 2, a rounded playful font, at weight 700-800 almost everywhere, so nothing stands out | `app_theme.dart`, `MelaText` |
| Hard offset "3D" shadows under tiles, buttons and the tab bar, like a casual game | `home_tab.dart`, `mela_tab_bar.dart`, `mela_button.dart` |
| A solid marigold tab bar with a raised pink heart, the loudest thing on every screen | `mela_tab_bar.dart` |
| Random coloured gradients with an icon wherever a photo is missing | `ArtImage`, `MelaAvatar` |
| Emoji used as icons (🛏️ 🎤 👀 👑) | Home, Discover gate, Plus |
| Every block is the same bordered, 20 px rounded card; about 18 different radii across the app | everywhere |
| Home opens with three flat coloured tiles and no photography | `home_tab.dart` |
| Spa detail puts photos, team, reviews, service, place, therapist, day, time and price in one long scroll | `spa_detail_page.dart` |
| Me is one flat list of ten identical rows | `me_tab.dart` |
| Discover has buttons only: the card cannot be dragged, and only the first photo and first prompt show | `discover_page.dart` |
| Bare spinners for loading, almost no motion or haptics | everywhere |
| Dark only: `AppTheme.light` returns `dark` and `themeMode` is fixed | `app_theme.dart`, `app.dart` |
| About 760 direct uses of `AppColors`, `MelaText` or `GoogleFonts` in 52 feature files, so a theme switch cannot work yet | `lib/features/**` |

## 2. Design direction: "After hours, in good taste"

Think of a small, beautiful hotel at dusk: warm stone, low light, brass used
once, fresh linen. Photography and typography carry the screen; the interface
stays out of the way.

Five principles:

1. **One hero per screen.** One dominant photo, headline or action. Everything
   else is clearly quieter.
2. **Space before boxes.** Group with spacing and hairlines. Use a card only
   when the whole block is tappable or truly floats.
3. **Brass is rare.** The accent marks the primary action, the selected state
   and small moments of delight. Aim for under 5% of any screen.
4. **Each area has its own rhythm.** Spa is calm and spacious, Discover is
   full-bleed portrait, Events is typographic like a printed poster, Stays is
   landscape photography, Messages is dense and fast. Tokens stay the same.
5. **Trust is designed in.** Licence checks, verification, exact prices,
   refunds and safety are always easy to find and never decorative.

Never use: glows, coloured gradients, hard offset shadows, glassmorphism, emoji
as icons, gold text on gold, thick borders, stock dashboard grids, the same card
rail repeated down a page, or fake data. The only gradient allowed is a neutral
black scrim that keeps text readable on a photo.

## 3. Tokens

### Colour

Both themes are first-class. Values live only in `AppColors`, are mapped in
`AppTheme`, and are read through `ColorScheme` or `AppTones`.

| Role | Dark "Obsidian" | Light "Serenity" |
|---|---|---|
| Background | `#101110` | `#F7F5F0` |
| Secondary background | `#1D211E` | `#EEEAE2` |
| Elevated surface | `#252823` | `#FFFFFF` |
| Text | `#F7F5F0` | `#252823` |
| Secondary text | `#AAA99F` | `#64645C` |
| Accent fill (buttons, selected) | `#C5A477` | `#AE895B` |
| Text and icons on accent fill | `#101110` | `#101110` |
| Accent as text or icon | `#C5A477` | `#7F5F36` |
| Sage fill | `#829486` | `#829486` |
| Sage as text or icon | `#A3B5A7` | `#54665A` |
| Hairline (decorative only) | `#343630` | `#E5E0D7` |
| Success | `#8FB79A` | `#3F6B4F` |
| Warning | `#D9B45F` | `#7A5A12` |
| Danger, SOS | `#E5877A` | `#A63D32` |

In the light theme `#AE895B` and `#829486` reach only about 3:1 on the
background, so never use them for text; use the "as text" rows. Hairlines are
too faint to be the only edge of an input or a selected state: use a stronger
outline or a fill there.

### Type

Two families, both through the existing `google_fonts` package:

- **Manrope** for all interface text, weights 400, 500, 600, and 700 sparingly.
- **Playfair Display** for editorial moments only: the Home greeting, place and
  event names on detail pages, the match screen, confirmations, Plus. Never for
  buttons, labels, prices, forms or chat.

| Style | Font | Size / line | Weight |
|---|---|---|---|
| Display | Playfair | 36 / 42 | 500 |
| Headline | Playfair | 28 / 34 | 500 |
| Title | Manrope | 20 / 26 | 600 |
| Subtitle | Manrope | 16 / 22 | 600 |
| Body | Manrope | 15 / 23 | 400 |
| Label | Manrope | 14 / 20 | 600 |
| Caption | Manrope | 12 / 16 | 500 |

Nothing smaller than 12. Sentence case everywhere; no all-caps section labels.
Use tabular figures for prices and times, and check that ₹ renders well. Put
these in the `TextTheme`; widgets never set a font family or raw size.

### Shape, space, depth, motion

- Spacing: 4, 8, 12, 16, 24, 32, 48. Page margin 20. Between sections 32-40.
- Radius: 8 for small items, 12 for inputs, buttons and photos, 20 for the top
  of sheets, full for avatars and chips. No other values.
- Depth: tonal surfaces in dark; one soft, wide, low-opacity shadow in light,
  only on things that float.
- Motion: 150 ms for feedback, 250 ms for state changes, 350 ms for page and
  photo transitions, ease-out curves, no bounce. Respect reduced motion.
- Haptics: selection, like, match, booking confirmed. Nothing else.
- Icons: one outlined Material set with one stroke weight; filled only when
  selected.

Put spacing, radius and motion in token classes under `lib/core/theme/`.

### When there is no photo

Many listings will have none. Show a calm tonal surface with a small line icon
or, for people, an initial in Playfair. It must look deliberate, not broken. Do
not add stock photos of people or places as if they were real listings.

## 4. Navigation

Five tabs: **Explore, Discover, Bookings, Messages, Profile.**

- The bar sits on an elevated surface with a hairline top edge, outlined icons
  and labels. The selected tab uses a filled icon and the primary text colour
  with a small brass mark. No raised centre button.
- Spa, Events and Stays move into Explore as a segmented switch under the
  search bar: For you, Spa, Events, Stays. Every existing screen stays
  reachable in at most two taps from a tab.
- Bookings opens the existing My bookings, with Trips included.
- Messages opens the existing chats, with Rasa Dost as a clearly labelled AI
  entry at the top when the server has it enabled.
- Notifications and Safety stay in the Explore header.
- Update every `onGoTab(n)` index. Keep `SecureScreen` active on Discover,
  Messages, chats and Nearby.

## 5. Screens

Every screen needs loading, empty, error and full states in both themes.

**Splash, login, OTP, location.** A wordmark set in Playfair on a plain
background, one field, one action. 18+ and legal text stays plain and readable.

**Explore, For you.** Quiet header with the location, bell and safety. Greeting
in Display. A search entry that filters what is already loaded. Then, in this
order, each with a different layout:
1. A full-width lead story: the best nearby spa, event or stay, 4:5 photo.
2. Spas: a large card with the next one peeking in.
3. Events: a typographic list with a large date on the left, no cards.
4. Stays: wide 3:2 photos with price and area below the image. Load these from
   the real `/stays` feature. Today Home reads `kRasaStays`, which is an empty
   constant, so real homes never appear.
5. Host an event: one quiet line of text with an action.
The profile nudge is a slim row that disappears when the profile is complete.

**Spa list.** Large photos, name, area, distance, rating, "licence checked".
Filters in a sheet, using only fields the API returns.

**Spa detail.** Immersive gallery with a page counter and a collapsing header.
Then name, rating, licence, about, services with duration and price, team,
reviews, hours, address and directions. A sticky bar shows the price and "Book".

**Spa booking.** Move selection out of the detail page into a focused flow with
a progress line: service, place (spa or home), therapist preference, day and
time, review and pay. Keep the same `SpaDetailBloc`, events and payment path.
Show the full price breakdown before payment: base, home visit, discount, coins,
GST, total. Confirmation is calm: a drawn check, the code, date and place.

**Events.** Poster-like list, then a detail page with date, venue, spots left,
price, age range and house rules. Organise becomes a short guided form. Restyle
the Nearby radar with thin lines and no neon.

**Stays.** Wide photo browse, detail with gallery, facts, amenities, rules,
host with verification, availability, and a sticky price bar. Date and guest
selection open in sheets. Trip detail reads like a boarding card: dates,
check-in code, address, host, cancellation. Host screens are clear tools with
earnings, requests and listings separated.

**Discover.** One full-height portrait. Swiping left or right follows the finger
and dispatches the existing pass and like events; the buttons stay for
accessibility. Tap the sides to move through photos. Drag up to read bio,
prompts and interests as an editorial page. Pass, like, super like and rewind
are restrained, with like the only brass one. Report and block are always
visible. The photos-hidden state looks respectful. The profile gate explains
what is missing without nagging.

**Match.** A full-screen moment with the photo, one Playfair line and a "Say
hello" action. No confetti.

**Messages.** New matches as a row of portraits, then conversations with the
name, last message and unread count. In chat, use compact bubbles: a tonal
surface for them, a soft accent tint for me, grouped when consecutive. A
composer that grows to five lines. The first-meeting safety tip stays.

**Rasa Dost.** Related to chat but clearly an AI: its own sage tint and a
permanent label. Keep consent, limits, report and the crisis card exactly as
they behave now; the crisis card must be the clearest element on screen.

**Profile.** Large portrait, name, verification and a preview of how others see
you. Group the rows: Your profile, Hosting, Privacy and safety, Settings, Plus.
Sign out sits alone at the end. Add **Appearance: System, Light, Dark**.

**Profile builder.** One question per step, large type, a slim progress line,
and a clear photo grid.

**Verification, privacy, trusted contacts, blocked users, safety centre, SOS.**
Plain, high contrast and calm. SOS is the strongest element on its page, uses
the danger colour, and is never hidden behind an animation.

**Plus, reviews, rate sheet, notifications.** Plus is editorial: a short list of
real benefits and clear prices, with no pressure tactics.

## 6. Do not invent data or features

Design only with what the app has. These do **not** exist in the current app
code, so do not draw them, stub them or fake them:

- Chat: photos, voice notes, typing, online status, read receipts, reactions,
  replies, message times, real-time updates
- Compatibility scores, connection requests
- Wishlist, saved places, recently viewed, trending destinations
- Interactive maps, saved payment methods

When the redesign is finished, list them in order of user value, with the API
each one would need. Build one only when I ask for it.

## 7. Engineering rules

- Change presentation, theme and shared widgets only. Do not change domain,
  data, API calls, payment logic, storage keys or data strategies. The one new
  feature is `appearance`: device-only, stored in `PrefUtils`, with an app-wide
  bloc, built like `features/language`. Default to System. Add its row to
  `AGENTS.md` section 0.
- Add no packages. Use `google_fonts`, `skeletonizer`, `cached_network_image`
  and Flutter's own animation and `Hero`.
- Replace the Mela widgets. Extend the shared kit in `lib/core/widgets/`
  (`PrimaryButton`, `SecondaryButton`, `AppCard`, `InfoChip`, `SectionHeader`,
  `PageHeader`, `AppNetworkImage`, `AppInfoSheet`, `AppPickerSheet`) and delete
  `lib/core/widgets/mela/` once nothing uses it. Never keep two kits.
- No `AppColors`, `Color(0x…)`, `Colors.*`, `GoogleFonts` or raw font sizes in
  `lib/features`.
- All inputs use `UniversalFormField`, all network images `AppNetworkImage`.
- Every visible word goes through `context.l10n` in English **and** Hinglish.
  Keep existing copy unless a layout needs a new line. Remove emoji only where
  they stand in for icons.
- Keep existing widget `Key`s, so tests keep their meaning.
- Split any page over about 400 lines into widgets in its feature folder.
- Accessibility: 4.5:1 text contrast, 48 px touch targets, semantics labels on
  icon buttons, no overflow at 360 px width or 1.3 text scale.
- Performance: size image decoding to the display size, build lists lazily, and
  avoid blur and large opacity layers.
- Update the shared components catalogue in `AGENTS.md` in the same change.

## 8. Phases

Stop after each phase, show me the result and wait for my approval.

1. **Foundation.** Tokens, both themes, type, appearance setting, shared kit.
2. **Shell and Explore.** New navigation and the For you page. This sets the
   quality bar; refine it until it is excellent before moving on.
3. **Spa**, including the booking flow.
4. **Discover, match, messages, Dost.**
5. **Events and stays**, including the host side.
6. **Profile, builder, verification, safety, Plus, reviews, notifications,
   sign-in.**
7. **Finish.** Motion pass, accessibility pass, removal of all Mela code, and
   the list from section 6.

A phase is done when:

- `dart format`, `flutter analyze` and the full `flutter test` pass.
- Each redesigned page has a widget test in light and dark, at 360 px width and
  at 1.3 text scale.
- You ran the app on a device or emulator and looked at screenshots of every
  changed screen in both themes. `SecureScreen` pages block screenshots by
  design: do not disable that; use golden or widget renders with fake data.
- You critiqued your own screenshots against section 2 and fixed what failed:
  Is there one hero? Is brass rare? Could any box be removed? Would this look at
  home beside the best hospitality apps?
- You told me plainly what is unfinished or untested.

Start with Phase 1. First reply with a short plan: the files you will touch and
any conflict you found with `AGENTS.md`. Then build it.
