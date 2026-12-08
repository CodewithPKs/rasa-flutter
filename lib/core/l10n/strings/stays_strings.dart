import '../localized_strings.dart';

/// Words on the home stays screens: search, detail, booking, trips and
/// hosting, in English and Hinglish. Money, refunds, the law, verification
/// and safety are said plainly in both languages (AGENTS.md, section 23).
///
/// Listing titles, names, cities, addresses, prices and the server's own
/// messages are data: they never pass through here.
class StaysStrings extends LocalizedStrings {
  const StaysStrings(super.language);

  // ── Shared by every stays screen ───────────────────────────────────────

  String get pageTitle => pick(en: 'Stays', hinglish: 'Stays');
  String get myTrips => pick(en: 'My trips', hinglish: 'Mere trips');
  String get hostYourHome =>
      pick(en: 'Host your home', hinglish: 'Apna ghar host karo');

  String get entireHome => pick(en: 'Entire home', hinglish: 'Poora ghar');
  String get privateRoom => pick(en: 'Private room', hinglish: 'Private room');
  String get coupleFriendly =>
      pick(en: 'Couple-friendly', hinglish: 'Couple-friendly');
  String get instantBook =>
      pick(en: 'Instant book', hinglish: 'Turant booking');

  /// Follows a price: "₹1,500 / night".
  String get perNight => pick(en: '/ night', hinglish: '/ raat');
  String pricePerNight(String price) => '$price $perNight';

  String guestCount(int n) =>
      pick(en: '$n guest${n == 1 ? '' : 's'}', hinglish: '$n guest');
  String bedroomCount(int n) =>
      pick(en: '$n bedroom${n == 1 ? '' : 's'}', hinglish: '$n bedroom');
  String bedCount(int n) =>
      pick(en: '$n bed${n == 1 ? '' : 's'}', hinglish: '$n bed');
  String bathCount(int n) =>
      pick(en: '$n bath${n == 1 ? '' : 's'}', hinglish: '$n bathroom');
  String nightCount(int n) =>
      pick(en: '$n night${n == 1 ? '' : 's'}', hinglish: '$n raat');

  /// [distance] comes formatted ("1.8 km", "650 m").
  String away(String distance) =>
      pick(en: '$distance away', hinglish: '$distance door');

  String get fewerGuests =>
      pick(en: 'Fewer guests', hinglish: 'Guest kam karo');
  String get moreGuests => pick(en: 'More guests', hinglish: 'Guest badhao');

  String get houseRules => pick(en: 'House rules', hinglish: 'Ghar ke rules');
  String get amenitiesTitle =>
      pick(en: 'What’s there', hinglish: 'Kya kya milega');
  String get cleaningFee =>
      pick(en: 'Cleaning fee', hinglish: 'Cleaning charge');
  String get gst => pick(en: 'GST', hinglish: 'GST');
  String get couplesWelcome =>
      pick(en: 'Couples welcome', hinglish: 'Couples welcome hain');
  String get localIdsAccepted =>
      pick(en: 'Local IDs accepted', hinglish: 'Local ID chalegi');
  String get smokingAllowed =>
      pick(en: 'Smoking allowed', hinglish: 'Smoking allowed hai');
  String get petsWelcome =>
      pick(en: 'Pets welcome', hinglish: 'Pets welcome hain');
  String get cancelThisStay =>
      pick(en: 'Cancel this stay', hinglish: 'Ye stay cancel karo');
  String get publish => pick(en: 'Publish', hinglish: 'Publish karo');
  String get checkIn => pick(en: 'Check in', hinglish: 'Check-in karo');
  String get dialerFailed =>
      pick(en: 'Couldn’t open the dialer', hinglish: 'Dialer nahi khul paya');
  String get reviewsPublic => pick(
    en: 'Thanks! Both reviews are public now',
    hinglish: 'Thanks! Dono reviews ab public hain',
  );

  /// "Check-in from 2 pm · check-out by 11 am".
  String checkInOut(String from, String by) => pick(
    en: 'Check-in from $from · check-out by $by',
    hinglish: 'Check-in $from se · check-out $by tak',
  );

  /// "₹1,500 × 2 nights".
  String nightsTimesPrice(String price, int nights) =>
      '$price × ${nightCount(nights)}';

  // Trip status, as the guest and the host see it.
  String get statusAwaitingPayment =>
      pick(en: 'Awaiting payment', hinglish: 'Payment baaki hai');
  String get statusWaitingForHost =>
      pick(en: 'Waiting for the host', hinglish: 'Host ke jawab ka wait');
  String get statusConfirmed =>
      pick(en: 'Confirmed', hinglish: 'Confirm ho gaya');
  String get statusCheckedIn =>
      pick(en: 'Checked in', hinglish: 'Check-in ho gaya');
  String get statusCompleted => pick(en: 'Completed', hinglish: 'Poora hua');
  String get statusDeclined => pick(
    en: 'Host declined — refunded',
    hinglish: 'Host ne mana kiya — refund ho gaya',
  );
  String get statusExpired => pick(
    en: 'Host didn’t answer — refunded',
    hinglish: 'Host ne jawab nahi diya — refund ho gaya',
  );
  String get statusCancelled =>
      pick(en: 'Cancelled', hinglish: 'Cancel ho gaya');
  String get statusHostCancelled => pick(
    en: 'Host cancelled — refunded',
    hinglish: 'Host ne cancel kiya — refund ho gaya',
  );
  String get statusNotPaid =>
      pick(en: 'Not paid', hinglish: 'Payment nahi hua');

  // ── Browse ─────────────────────────────────────────────────────────────

  String get whenIsTheTrip =>
      pick(en: 'When’s the trip?', hinglish: 'Kab ka plan hai?');
  String get datesLabel => pick(en: 'Dates', hinglish: 'Dates');
  String get clearDates => pick(en: 'Clear the dates', hinglish: 'Dates hatao');
  String get anyDates => pick(en: 'Any dates', hinglish: 'Koi bhi date');
  String get loadStaysFailed =>
      pick(en: 'Couldn’t load stays', hinglish: 'Stays load nahi hue');
  String get emptyNearby => pick(
    en: 'No homes listed around here yet',
    hinglish: 'Yahan abhi koi ghar listed nahi hai',
  );
  String get emptyForDates => pick(
    en: 'Nothing free on those dates',
    hinglish: 'Un dates pe kuch khaali nahi hai',
  );
  String get emptyHint => pick(
    en: 'Try other dates or another city — or list your own place',
    hinglish:
        'Doosri dates ya koi aur city try karo — ya apni jagah list kar do',
  );
  String get hostCtaBody => pick(
    en: 'Spare room or a whole flat? List it and earn — verified guests only',
    hinglish:
        'Khaali kamra ya poora flat? List karo aur kamao — sirf verified guests',
  );

  // ── One home ───────────────────────────────────────────────────────────

  String get loadStayFailed =>
      pick(en: 'Couldn’t load this home', hinglish: 'Ye ghar load nahi hua');

  /// "Private room in Arera Colony, Bhopal".
  String kindIn(String kind, String place) =>
      pick(en: '$kind in $place', hinglish: '$place mein $kind');

  String hostedBy(String name) =>
      pick(en: 'Hosted by $name', hinglish: 'Host: $name');
  String get selfieIdVerified =>
      pick(en: 'Selfie + ID verified', hinglish: 'Selfie aur ID verified');
  String onRasaSince(int year) =>
      pick(en: 'On Relaxxify since $year', hinglish: '$year se Relaxxify pe');

  String get share =>
      pick(en: 'Share this home', hinglish: 'Ye ghar share karo');

  /// What the share sheet sends. Never the address: only the area.
  String shareText(String title, String place, String price) => pick(
    en: '$title in $place, $price a night. I found it on Relaxxify.',
    hinglish: '$title, $place — $price ek raat ka. Relaxxify pe mila.',
  );

  String get yourStayTitle =>
      pick(en: 'Dates and price', hinglish: 'Dates aur price');

  /// Under the total in the bottom bar: "Total, 2 nights".
  String totalFor(int nights) => pick(
    en: 'Total, ${nightCount(nights)}',
    hinglish: 'Total, ${nightCount(nights)}',
  );
  String get total => pick(en: 'Total', hinglish: 'Total');
  String get aNight => pick(en: 'a night', hinglish: 'ek raat');
  String get request => pick(en: 'Request', hinglish: 'Request bhejo');
  String get howBookingWorks => pick(
    en: 'The host has 24 hours to accept. If they don’t, you get a full refund.',
    hinglish:
        'Host ke paas accept karne ke liye 24 ghante hain. Accept nahi hua to '
        'poora refund milega.',
  );

  String get askAboutCouples => pick(
    en: 'Ask the host about couples',
    hinglish: 'Couples ke liye host se pooch lo',
  );
  String get localIdsMaybeNot => pick(
    en: 'Guests from this city may not be accepted',
    hinglish: 'Isi city ke guests shayad accept na hon',
  );
  String get noSmoking => pick(en: 'No smoking', hinglish: 'Smoking mana hai');
  String get noPets => pick(en: 'No pets', hinglish: 'Pets allowed nahi');
  String get noParties =>
      pick(en: 'No parties or events', hinglish: 'Party ya event allowed nahi');
  String minNightsRule(int n) => pick(
    en: 'At least ${nightCount(n)}',
    hinglish: 'Kam se kam ${nightCount(n)}',
  );
  String get overnightOnly =>
      pick(en: 'Overnight stays only', hinglish: 'Sirf overnight stay');
  String get cancellationPolicy =>
      pick(en: 'Cancellation policy', hinglish: 'Cancellation policy');
  String get reviews => pick(en: 'Reviews', hinglish: 'Reviews');
  String get privacyNote => pick(
    en:
        'You get the exact address and the host’s number after you book. Every '
        'host is selfie + ID verified and has promised there are no cameras '
        'inside rooms or bathrooms.',
    hinglish:
        'Poora address aur host ka number booking ke baad milega. Har host '
        'selfie aur ID se verified hai, aur unhone promise kiya hai ki rooms ya '
        'bathrooms ke andar koi camera nahi hai.',
  );

  String get pickYourNights =>
      pick(en: 'Pick your nights', hinglish: 'Apni dates chuno');
  String get pickDates => pick(en: 'Pick dates', hinglish: 'Dates chuno');
  String get datesTaken => pick(
    en: 'Those dates are taken — try other dates',
    hinglish: 'Ye dates booked hain — doosri dates try karo',
  );
  String get yourListing =>
      pick(en: 'Your listing', hinglish: 'Tumhari listing');
  String get reserve => pick(en: 'Reserve', hinglish: 'Reserve karo');

  String get verifyFirstTitle =>
      pick(en: 'One quick check first', hinglish: 'Pehle ek chhota sa check');
  String get verifyFirstBody => pick(
    en:
        'Hosts are letting you into their home, so guests need a verified '
        'selfie. It takes 30 seconds and a person at Relaxxify checks it.',
    hinglish:
        'Host tumhe apne ghar mein rehne de rahe hain, isliye guests ka selfie '
        'verified hona zaroori hai. Bas 30 second lagte hain, aur Relaxxify ki team '
        'ise khud check karti hai.',
  );
  String get verifySelfie =>
      pick(en: 'Verify my selfie', hinglish: 'Selfie verify karo');

  /// What the payment sheet says it is for: "Stay · Sunny room".
  String paymentDescription(String title) =>
      pick(en: 'Stay · $title', hinglish: 'Stay · $title');
  String get paymentCancelledHeld => pick(
    en:
        'Payment cancelled. Your dates are held for 15 minutes — tap Reserve to '
        'try again.',
    hinglish:
        'Payment cancel ho gaya. Tumhari dates 15 minute ke liye hold hain — '
        'dobara try karne ke liye Reserve pe tap karo.',
  );
  String get paymentFailedHeld => pick(
    en:
        'Payment didn’t go through. Your dates are held for 15 minutes — try '
        'again.',
    hinglish:
        'Payment nahi hua. Tumhari dates 15 minute ke liye hold hain — dobara '
        'try karo.',
  );
  String get paidSeeTrips => pick(
    en: 'Paid ✅ You’ll find it in My trips.',
    hinglish: 'Payment ho gaya ✅ Mere trips mein mil jaayega.',
  );

  // ── My trips ───────────────────────────────────────────────────────────

  String get loadTripsFailed =>
      pick(en: 'Couldn’t load your trips', hinglish: 'Trips load nahi hue');
  String get noTrips =>
      pick(en: 'No trips yet', hinglish: 'Abhi tak koi trip nahi');
  String get noTripsHint => pick(
    en: 'Your next getaway is in Stays.',
    hinglish: 'Stays mein apna agla ghar dhoondo.',
  );
  String get findStay => pick(en: 'Find a stay', hinglish: 'Stay dhoondo');
  String get upcoming => pick(en: 'Upcoming', hinglish: 'Aane wale');
  String get pastAndCancelled =>
      pick(en: 'Past & cancelled', hinglish: 'Purane aur cancelled');

  // ── One trip ───────────────────────────────────────────────────────────

  String get yourStay => pick(en: 'Your stay', hinglish: 'Tumhara stay');
  String get safetySos => pick(en: 'Safety & SOS', hinglish: 'Safety aur SOS');
  String get loadTripFailed =>
      pick(en: 'Couldn’t load this trip', hinglish: 'Ye trip load nahi hua');
  String bookingCode(String code) =>
      pick(en: 'Booking $code', hinglish: 'Booking no. $code');
  String get paidWaitingForHost => pick(
    en:
        'Paid ✅ The host has 24 hours to accept. If they don’t, you get a full '
        'refund automatically.',
    hinglish:
        'Payment ho gaya ✅ Host ke paas accept karne ke liye 24 ghante hain. '
        'Accept nahi hua to tumhe poora refund apne aap mil jaayega.',
  );
  String get checkInDay => pick(en: 'Check-in', hinglish: 'Check-in');
  String get checkOutDay => pick(en: 'Check-out', hinglish: 'Check-out');

  /// Under a day: "from 2 pm", "by 11 am".
  String fromTime(String time) => pick(en: 'from $time', hinglish: '$time se');
  String byTime(String time) => pick(en: 'by $time', hinglish: '$time tak');
  String get addressTitle => pick(en: 'Address', hinglish: 'Address');
  String get paymentTitle => pick(en: 'Payment', hinglish: 'Payment');

  String get yourCheckInCode =>
      pick(en: 'Your check-in code', hinglish: 'Tumhara check-in code');
  String get showCodeOnArrival => pick(
    en: 'Show this to the host when you arrive.',
    hinglish: 'Pahunch kar ye code host ko dikhana.',
  );
  String nearLandmark(String landmark) =>
      pick(en: 'Near $landmark', hinglish: '$landmark ke paas');
  String get directions => pick(en: 'Directions', hinglish: 'Rasta dekho');
  String callName(String name) =>
      pick(en: 'Call $name', hinglish: '$name ko call karo');
  String get totalPaid => pick(en: 'Total paid', hinglish: 'Kul payment');
  String get refunded => pick(en: 'Refunded', hinglish: 'Refund hua');

  String get cancelStayQuestion =>
      pick(en: 'Cancel this stay?', hinglish: 'Ye stay cancel karna hai?');

  /// [policyLine] is the server's line for this booking's cancellation rule.
  String cancelConfirmedBody(String policyLine) => pick(
    en:
        '$policyLine. Any refund goes back to how you paid within 5–7 working '
        'days.',
    hinglish:
        '$policyLine. Jo bhi refund banta hai, wo 5–7 working days mein usi '
        'tareeke se wapas aayega jisse payment kiya tha.',
  );
  String get cancelRequestedBody => pick(
    en: 'You get everything back — the host hasn’t accepted yet.',
    hinglish:
        'Tumhe poora paisa wapas milega — host ne abhi accept nahi kiya hai.',
  );
  String get yesCancel =>
      pick(en: 'Yes, cancel', hinglish: 'Haan, cancel karo');

  String get howWasYourStay =>
      pick(en: 'How was your stay?', hinglish: 'Stay kaisa raha?');

  /// [date] is the last day to review, e.g. "14 Dec".
  String reviewBy(String date) => pick(
    en:
        'Review by $date. It stays hidden until your host reviews you too — so '
        'nobody writes back in reply.',
    hinglish:
        '$date tak review do. Jab tak host ka review nahi aata, ye hidden '
        'rahega — taaki koi badle mein review na likhe.',
  );
  String get rateYourStay =>
      pick(en: 'Rate your stay', hinglish: 'Stay ko rate karo');
  String howWasPlace(String title) =>
      pick(en: 'How was “$title”?', hinglish: '“$title” kaisa raha?');
  String reviewShowsAfterHost(String date) => pick(
    en: 'Thanks! It shows once your host reviews too, or after $date.',
    hinglish: 'Thanks! Host ka review aane pe ya $date ke baad ye dikhega.',
  );
  String get yourReview => pick(en: 'Your review', hinglish: 'Tumhara review');
  String hiddenUntilHost(String date) => pick(
    en: 'Hidden until your host reviews you, or after $date.',
    hinglish: 'Host ka review aane tak ya $date tak ye hidden hai.',
  );
  String get whatYourHostSaid =>
      pick(en: 'What your host said', hinglish: 'Host ne kya kaha');
  String get reviewWindowClosed => pick(
    en: 'The review window for this stay has closed.',
    hinglish: 'Is stay ka review time khatam ho gaya.',
  );

  String get mapsFailed =>
      pick(en: 'Couldn’t open maps', hinglish: 'Maps nahi khul paya');

  /// [amount] is the refund, formatted: "Cancelled. ₹3,360 is on its way…".
  String cancelledWithRefund(String amount) => pick(
    en: 'Cancelled. $amount is on its way back to you.',
    hinglish: 'Cancel ho gaya. $amount tumhe wapas bheje ja rahe hain.',
  );
  String get cancelledNoRefund =>
      pick(en: 'Cancelled.', hinglish: 'Cancel ho gaya.');

  // ── Hosting: dashboard ─────────────────────────────────────────────────

  String get loadHostingFailed => pick(
    en: 'Couldn’t load your hosting page',
    hinglish: 'Hosting page load nahi hua',
  );
  String get requestsTitle =>
      pick(en: 'New requests', hinglish: 'Naye requests');
  String get answerIn24Hours =>
      pick(en: 'Answer within 24 hours', hinglish: '24 ghante mein jawab do');
  String get upcomingGuests =>
      pick(en: 'Upcoming guests', hinglish: 'Aane wale guests');
  String get pastGuestsReviews =>
      pick(en: 'Past guests', hinglish: 'Purane guests');
  String get yourListings =>
      pick(en: 'Your listings', hinglish: 'Tumhari listings');
  String get noListingsYet => pick(
    en:
        'List a spare room or your whole place. Overnight stays only; you set '
        'the price, rules and dates.',
    hinglish:
        'Khaali kamra ya poori jagah list karo. Sirf overnight stays; price, '
        'rules aur dates tum decide karo.',
  );
  String get addListing =>
      pick(en: 'Add a listing', hinglish: 'Listing add karo');

  /// Relaxxify's cut, payouts and the homestay rules (Form C).
  String hostTerms(int percent) => pick(
    en:
        'Relaxxify keeps $percent% of each stay. Your share is paid after the guest '
        'checks out. Some states ask homestays to register and to report '
        'guests (foreign guests need Form C within 24 hours) — check your '
        'local rules.',
    hinglish:
        'Relaxxify har stay ka $percent% rakhta hai. Tumhara hissa guest ke '
        'check-out ke baad diya jaata hai. Kuch states mein homestays ko '
        'registration karwana aur guests ki reporting karni padti hai (foreign '
        'guests ke liye 24 ghante mein Form C) — apne local rules check kar lo.',
  );

  String get verifyOnceToGoLive => pick(
    en: 'Verify once to go live',
    hinglish: 'Live jaane ke liye ek baar verify karo',
  );
  String get verifyWhy => pick(
    en:
        'Guests are trusting your home and you’re trusting them. A person at '
        'Relaxxify checks both — it’s free.',
    hinglish:
        'Guests tumhare ghar pe bharosa kar rahe hain, aur tum unpe. Relaxxify ki '
        'team dono ko check karti hai — bilkul free.',
  );
  String get stepSelfie =>
      pick(en: '1. Selfie check', hinglish: '1. Selfie verify karo');
  String get stepSelfieHint => pick(
    en: '30 seconds — copy a pose',
    hinglish: '30 second — bas ek pose copy karo',
  );
  String get stepId => pick(en: '2. Government ID', hinglish: '2. Sarkari ID');
  String get stepIdHint => pick(
    en: 'Photo deleted after the check',
    hinglish: 'Check ke baad photo delete ho jaati hai',
  );
  String get verifyThenPublish => pick(
    en: 'You can fill in your listing now and publish once both are done.',
    hinglish: 'Listing abhi bhar lo — dono check hote hi ye publish ho sakegi.',
  );

  // Earnings.
  String get earningsTitle => pick(en: 'Earnings', hinglish: 'Kamai');
  String get earningsUpcoming => pick(en: 'Upcoming', hinglish: 'Aane wala');
  String get earningsDue => pick(en: 'Due to you', hinglish: 'Tumhe milna hai');
  String get earningsPaid => pick(en: 'Paid', hinglish: 'Mil gaya');

  // Payout.
  String paidTo(String upiId) =>
      pick(en: 'Paid to $upiId', hinglish: 'Payment $upiId pe aayega');
  String get addUpiToGetPaid => pick(
    en: 'Add your UPI ID to get paid',
    hinglish: 'Payment ke liye apni UPI ID add karo',
  );
  String get payoutAfterCheckout => pick(
    en: 'Your share is sent here after each checkout.',
    hinglish: 'Har checkout ke baad tumhara hissa yahin aayega.',
  );
  String get change => pick(en: 'Change', hinglish: 'Badlo');
  String get add => pick(en: 'Add', hinglish: 'Add karo');
  String get payoutTitle => pick(
    en: 'Where should we pay you?',
    hinglish: 'Tumhe payment kahan bhejein?',
  );
  String get payoutBody => pick(
    en:
        'Your share of each stay is sent to this UPI ID after the guest checks '
        'out. Check it twice — money sent to a wrong ID is hard to get back.',
    hinglish:
        'Har stay ka tumhara hissa guest ke check-out ke baad is UPI ID pe '
        'bheja jaayega. Do baar check kar lo — galat ID pe gaya paisa wapas '
        'laana mushkil hai.',
  );
  String get upiId => pick(en: 'UPI ID', hinglish: 'UPI ID');
  String get upiIdHint => pick(en: 'name@okaxis', hinglish: 'naam@okaxis');
  String get upiIdInvalid => pick(
    en: 'That doesn’t look like a UPI ID (name@bank)',
    hinglish: 'Ye UPI ID sahi nahi lag rahi (naam@bank)',
  );
  String get accountName =>
      pick(en: 'Name on the account', hinglish: 'Account pe naam');
  String get accountNameHint =>
      pick(en: 'As your bank shows it', hinglish: 'Jaisa bank mein likha hai');

  // Listings.
  String get untitled => pick(en: 'Untitled', hinglish: 'Bina naam');
  String bookingCount(int n) =>
      pick(en: '$n booking${n == 1 ? '' : 's'}', hinglish: '$n booking');
  String get listingDraft => pick(en: 'Draft', hinglish: 'Draft');
  String get listingLive => pick(en: 'Live', hinglish: 'Live');
  String get listingBeingChecked =>
      pick(en: 'Being checked', hinglish: 'Check ho rahi hai');
  String get listingPaused => pick(en: 'Paused', hinglish: 'Pause hai');
  String get listingTakenDown =>
      pick(en: 'Taken down', hinglish: 'Hata di gayi');
  String get edit => pick(en: 'Edit', hinglish: 'Edit karo');
  String get pause => pick(en: 'Pause', hinglish: 'Pause karo');
  String get resume => pick(en: 'Resume', hinglish: 'Phir se chalu karo');

  // Guests.
  String reviewGuest(String name) =>
      pick(en: 'Review $name', hinglish: '$name ko review karo');
  String howWasGuest(String name) =>
      pick(en: 'How was $name?', hinglish: '$name ke saath kaisa raha?');
  String get reviewShowsAfterGuest => pick(
    en: 'Thanks! It shows once the guest reviews too, or in 14 days.',
    hinglish: 'Thanks! Guest ka review aane pe ya 14 din mein ye dikhega.',
  );

  /// [stars] is the rating drawn as stars: "★★★★".
  String youRated(String name, String stars) => pick(
    en: 'You rated $name $stars',
    hinglish: 'Tumne $name ko $stars diye',
  );
  String youRatedHidden(String name, String stars) => pick(
    en: 'You rated $name $stars — hidden until they review too',
    hinglish: 'Tumne $name ko $stars diye — unka review aane tak hidden',
  );
  String guestSaidAboutHome(String name) => pick(
    en: 'What $name said about your home',
    hinglish: '$name ne tumhare ghar ke baare mein kya kaha',
  );

  /// What other hosts said about a guest: "★ 4.5 from 2 hosts".
  String guestRating(String average, int hosts) => pick(
    en: '★ $average from $hosts host${hosts == 1 ? '' : 's'}',
    hinglish: '★ $average · $hosts host ke review',
  );
  String get newGuestNoReviews => pick(
    en: 'New guest — no host reviews yet',
    hinglish: 'New guest — abhi koi host review nahi',
  );
  String get youEarnLabel => pick(en: 'You earn', hinglish: 'Tumhari kamai');
  String get guestVerified =>
      pick(en: 'Verified guest', hinglish: 'Verified guest');

  String get decline => pick(en: 'Decline', hinglish: 'Mana karo');
  String get declineQuestion =>
      pick(en: 'Decline this request?', hinglish: 'Ye request mana karni hai?');
  String get declineReasonHint => pick(
    en: 'Optional: tell the guest why',
    hinglish: 'Optional: guest ko wajah batao',
  );
  String get declineFullRefund => pick(
    en: 'Decline — full refund',
    hinglish: 'Mana karo — guest ko poora refund',
  );
  String get accept => pick(en: 'Accept', hinglish: 'Accept karo');
  String get call => pick(en: 'Call', hinglish: 'Call karo');
  String get hostCancelQuestion => pick(
    en: 'Cancel this confirmed stay?',
    hinglish: 'Ye confirmed stay cancel karna hai?',
  );
  String get hostCancelReasonHint => pick(
    en: 'Tell the guest why (required)',
    hinglish: 'Guest ko wajah batao (zaroori)',
  );
  String get hostCancelFullRefund => pick(
    en: 'Cancel — guest fully refunded',
    hinglish: 'Cancel karo — guest ko poora refund',
  );
  String get reason => pick(en: 'Reason', hinglish: 'Wajah');

  String get guestCodeTitle =>
      pick(en: 'Guest’s check-in code', hinglish: 'Guest ka check-in code');
  String get guestCodeBody => pick(
    en: 'Ask the guest for the 4 digits on their trip screen.',
    hinglish: 'Guest se unki trip screen wale 4 digit poochho.',
  );
  String get codeLabel => pick(en: 'Code', hinglish: 'Code');

  // What just happened, after a host's tap.
  String get payoutSaved => pick(
    en: 'Payout details saved ✅',
    hinglish: 'Payout details save ho gayi ✅',
  );
  String get listingPausedNotice => pick(
    en: 'Paused — guests can’t book it',
    hinglish: 'Pause ho gaya — abhi koi book nahi kar sakta',
  );
  String get liveAgain => pick(en: 'Live again ✅', hinglish: 'Phir se live ✅');
  String get liveNow => pick(
    en: 'Live ✅ Guests can book it now',
    hinglish: 'Live ✅ Ab guests book kar sakte hain',
  );
  String get inReview => pick(
    en: 'A person at Relaxxify will check it before it goes live',
    hinglish: 'Live hone se pehle Relaxxify ki team ise check karegi',
  );
  String get bookingAccepted => pick(
    en: 'Accepted — the guest has your address now',
    hinglish: 'Accept ho gaya — guest ko ab tumhara address mil gaya',
  );
  String get bookingDeclined => pick(
    en: 'Declined — the guest gets a full refund',
    hinglish: 'Mana kar diya — guest ko poora refund milega',
  );
  String get guestCheckedIn => pick(
    en: 'Checked in ✅ Have a good stay!',
    hinglish: 'Check-in ho gaya ✅ Stay mast rahe!',
  );
  String get bookingCancelledByHost => pick(
    en: 'Cancelled — the guest gets a full refund',
    hinglish: 'Cancel ho gaya — guest ko poora refund milega',
  );

  // ── Hosting: the listing editor ────────────────────────────────────────

  String get newListing => pick(en: 'New listing', hinglish: 'Nayi listing');
  String get editListing =>
      pick(en: 'Edit listing', hinglish: 'Listing edit karo');
  String get less => pick(en: 'Less', hinglish: 'Kam karo');
  String get more => pick(en: 'More', hinglish: 'Zyada karo');
  String get notHostingNights => pick(
    en: 'Nights you’re not hosting',
    hinglish: 'Jin raaton hosting band hai',
  );
  String get block => pick(en: 'Block', hinglish: 'Block karo');

  String get verifyToGoLive =>
      pick(en: 'Verify to go live', hinglish: 'Live jaane ke liye verify karo');
  String get verifyToGoLiveBody => pick(
    en:
        'Your listing is saved as a draft. Publish it once your selfie and '
        'government ID are verified (Host your home → Verify once).',
    hinglish:
        'Tumhari listing draft mein save ho gayi hai. Selfie aur sarkari ID '
        'verify hote hi ise publish kar dena (Apna ghar host karo → verify '
        'wale steps).',
  );
  String get startWithSelfie =>
      pick(en: 'Start with the selfie', hinglish: 'Selfie se shuru karo');

  String get photosTitle => pick(en: 'Photos', hinglish: 'Photos');
  String get photosHint => pick(
    en: 'Real photos of the place — rooms, bathroom, entrance. No people.',
    hinglish:
        'Jagah ki asli photos — rooms, bathroom, entrance. Photo mein koi insaan '
        'nahi.',
  );

  String get basicsTitle => pick(en: 'Basics', hinglish: 'Basic details');
  String get titleLabel => pick(en: 'Title', hinglish: 'Listing ka naam');
  String get titleHint => pick(
    en: 'e.g. Sunny room near the lake',
    hinglish: 'jaise: Jheel ke paas dhoop wala kamra',
  );
  String get describeLabel =>
      pick(en: 'Describe the place', hinglish: 'Jagah ke baare mein batao');
  String get describeHint => pick(
    en: 'What guests will love; what’s nearby',
    hinglish: 'Guests ko kya pasand aayega; aas-paas kya hai',
  );

  String get whereTitle => pick(en: 'Where', hinglish: 'Kahan hai');
  String get whereHint => pick(
    en: 'Guests see only the area until their booking is confirmed.',
    hinglish: 'Booking confirm hone tak guests ko sirf area dikhta hai.',
  );
  String get pickTheCity => pick(en: 'Pick the city', hinglish: 'City chuno');
  String get areaLabel =>
      pick(en: 'Area / locality', hinglish: 'Area / mohalla');
  String get areaHint =>
      pick(en: 'e.g. Arera Colony', hinglish: 'jaise: Arera Colony');
  String get addressLabel =>
      pick(en: 'Full address (private)', hinglish: 'Poora address (private)');
  String get addressHint =>
      pick(en: 'House no., street', hinglish: 'Ghar no., gali');
  String get landmarkLabel =>
      pick(en: 'Landmark (private)', hinglish: 'Landmark (private)');
  String get pinnedWithGps =>
      pick(en: 'Pinned with GPS.', hinglish: 'GPS se pin ho gaya.');
  String get pinAgain => pick(en: 'Pin it again', hinglish: 'Dobara pin karo');
  String get pinWithGps => pick(
    en: 'I’m here, pin it with GPS',
    hinglish: 'Yahin hoon, GPS se pin karo',
  );
  String get usingCityCentre => pick(
    en: 'Using the city centre for distance until you pin it.',
    hinglish: 'Pin karne tak distance city centre se naapi jaayegi.',
  );

  String get spaceTitle => pick(en: 'Space', hinglish: 'Jagah');
  String get guestsLabel => pick(en: 'Guests', hinglish: 'Kitne guests');
  String get bedroomsLabel => pick(en: 'Bedrooms', hinglish: 'Kitne bedroom');
  String get bedsLabel => pick(en: 'Beds', hinglish: 'Kitne bed');
  String get bathroomsLabel =>
      pick(en: 'Bathrooms', hinglish: 'Kitne bathroom');

  String get priceTitle => pick(en: 'Price', hinglish: 'Price');
  String get priceLabel =>
      pick(en: 'Price per night (₹)', hinglish: 'Ek raat ka price (₹)');
  String get priceHint => pick(en: 'e.g. 1500', hinglish: 'jaise: 1500');
  String get cleaningFeeLabel => pick(
    en: 'Cleaning fee per stay (₹, optional)',
    hinglish: 'Har stay ki cleaning fee (₹, optional)',
  );

  /// The host's share of a night after Relaxxify's 15%.
  String youEarnAbout(String amount) => pick(
    en: 'You earn about $amount a night after Relaxxify’s 15%. Guests also pay 5% GST.',
    hinglish:
        'Relaxxify ke 15% ke baad tumhe ek raat ke lagbhag $amount milenge. Guests '
        '5% GST alag se dete hain.',
  );

  // Amenities a host can tick (`StayAmenity`).
  String get amenityWifi => pick(en: 'Wi-Fi', hinglish: 'Wi-Fi');
  String get amenityAc => pick(en: 'AC', hinglish: 'AC');
  String get amenityKitchen => pick(en: 'Kitchen', hinglish: 'Kitchen');
  String get amenityParking => pick(en: 'Parking', hinglish: 'Parking');
  String get amenityTv => pick(en: 'TV', hinglish: 'TV');
  String get amenityWashingMachine =>
      pick(en: 'Washing machine', hinglish: 'Washing machine');
  String get amenityHotWater => pick(en: 'Hot water', hinglish: 'Garam paani');
  String get amenityPowerBackup =>
      pick(en: 'Power backup', hinglish: 'Power backup');
  String get amenityWorkspace =>
      pick(en: 'Workspace', hinglish: 'Kaam karne ki jagah');
  String get amenityBalcony => pick(en: 'Balcony', hinglish: 'Balcony');
  String get amenityFridge => pick(en: 'Fridge', hinglish: 'Fridge');
  String get amenityLift => pick(en: 'Lift', hinglish: 'Lift');

  String get couplesWelcomeHint => pick(
    en: 'Unmarried adult couples can stay (it’s legal; your choice).',
    hinglish:
        'Unmarried adult couples ruk sakte hain (ye legal hai; marzi tumhari).',
  );
  String get checkInFrom =>
      pick(en: 'Check-in from', hinglish: 'Check-in kab se');
  String get checkOutBy =>
      pick(en: 'Check-out by', hinglish: 'Check-out kab tak');
  String get extraRulesLabel =>
      pick(en: 'Anything else? (optional)', hinglish: 'Aur kuch? (optional)');
  String get extraRulesHint => pick(
    en: 'e.g. Quiet after 10 pm',
    hinglish: 'jaise: Raat 10 baje ke baad shor nahi',
  );
  String get alwaysRules => pick(
    en: 'Always: overnight stays only, no parties, no hourly bookings.',
    hinglish:
        'Hamesha: sirf overnight stays, koi party nahi, koi hourly booking nahi.',
  );

  String get bookingTitle => pick(en: 'Booking', hinglish: 'Booking');
  String get minNights =>
      pick(en: 'Minimum nights', hinglish: 'Kam se kam raatein');
  String get maxNights =>
      pick(en: 'Maximum nights', hinglish: 'Zyada se zyada raatein');
  String get instantBookOn => pick(
    en: 'Paid bookings confirm at once.',
    hinglish: 'Paid bookings turant confirm ho jaati hain.',
  );
  String get instantBookOff => pick(
    en: 'You accept each request within 24 hours.',
    hinglish: 'Har request 24 ghante ke andar accept karni hogi.',
  );

  // Cancellation policies a host can pick (`CancellationPolicyKind`).
  String get policyFlexible => pick(en: 'Flexible', hinglish: 'Flexible');
  String get policyFlexibleLine => pick(
    en: 'Full refund up to 24 hours before check-in',
    hinglish: 'Check-in se 24 ghante pehle tak poora refund',
  );
  String get policyModerate => pick(en: 'Moderate', hinglish: 'Moderate');
  String get policyModerateLine => pick(
    en: 'Full refund up to 5 days before, 50% up to 24 hours before',
    hinglish: '5 din pehle tak poora refund, 24 ghante pehle tak 50%',
  );
  String get policyStrict => pick(en: 'Strict', hinglish: 'Strict');
  String get policyStrictLine => pick(
    en: '50% refund up to 7 days before; none after',
    hinglish: '7 din pehle tak 50% refund; uske baad kuch nahi',
  );

  String get registrationTitle =>
      pick(en: 'Registration (optional)', hinglish: 'Registration (optional)');
  String get registrationHint => pick(
    en: 'If your state registers homestays, add the number.',
    hinglish:
        'Agar tumhare state mein homestays ka registration hota hai, to number '
        'daal do.',
  );
  String get registrationNumber =>
      pick(en: 'Registration number', hinglish: 'Registration number');

  String get blockedNightsTitle =>
      pick(en: 'Blocked nights', hinglish: 'Blocked raatein');
  String get blockedNightsHint => pick(
    en: 'Nights you’re not hosting (guests can’t book them).',
    hinglish: 'Jin raaton hosting band hai (guests unhe book nahi kar sakte).',
  );
  String get removePhoto => pick(en: 'Remove photo', hinglish: 'Photo hatao');
  String get addPhotos => pick(en: 'Add photos', hinglish: 'Photos add karo');
  String get kindTitle =>
      pick(en: 'What guests get', hinglish: 'Guests ko kya milega');
  String get cityLabel => pick(en: 'City', hinglish: 'City');
  String get unblock => pick(en: 'Unblock', hinglish: 'Unblock karo');
  String get blockNights =>
      pick(en: 'Block nights', hinglish: 'Raatein block karo');

  String get noCameras => pick(
    en: 'There are no cameras inside rooms or bathrooms',
    hinglish: 'Rooms ya bathrooms ke andar koi camera nahi hai',
  );
  String get noCamerasHint => pick(
    en: 'Needed to publish. Hidden cameras get the listing removed and reported.',
    hinglish:
        'Publish karne ke liye zaroori. Chhupa camera mila to listing hata di '
        'jaayegi aur report hogi.',
  );

  String get saveChanges =>
      pick(en: 'Save changes', hinglish: 'Changes save karo');
  String get saveDraft => pick(en: 'Save draft', hinglish: 'Draft save karo');

  // What just happened, in the editor.
  String photoUploadFailed(String reason) => pick(
    en: 'Photo didn’t upload: $reason',
    hinglish: 'Photo upload nahi hui: $reason',
  );
  String get noLocation => pick(
    en: 'Couldn’t get your location — turn on GPS and try again',
    hinglish: 'Location nahi mili — GPS on karke dobara try karo',
  );
  String get calendarUpdated =>
      pick(en: 'Calendar updated', hinglish: 'Calendar update ho gaya');
  String get saved => pick(en: 'Saved ✅', hinglish: 'Save ho gaya ✅');
  String get savedInReview => pick(
    en: 'Saved — a person at Relaxxify will check it before it goes live',
    hinglish:
        'Save ho gaya — live hone se pehle Relaxxify ki team ise check karegi',
  );

  /// [missing] lists what to fill in: "Add a title, the city first".
  String addFirst(String missing) =>
      pick(en: 'Add $missing first', hinglish: 'Pehle $missing add karo');

  // What a draft can still be missing (`StayDraftGap`).
  String get gapTitle => pick(en: 'a title', hinglish: 'title');
  String get gapCity => pick(en: 'the city', hinglish: 'city');
  String get gapArea => pick(en: 'the area', hinglish: 'area');
  String get gapAddress => pick(en: 'the address', hinglish: 'address');
  String get gapLocation => pick(en: 'the location', hinglish: 'location');
  String get gapPrice =>
      pick(en: 'a price (₹100 or more)', hinglish: 'price (₹100 ya zyada)');
}
