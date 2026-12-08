import '../localized_strings.dart';

/// Words on the selfie and ID verification screens, in English and Hinglish.
///
/// Plain and clear in both languages, with no slang: people hand over a
/// selfie or a government ID here.
class VerificationStrings extends LocalizedStrings {
  const VerificationStrings(super.language);

  String get loadFailed =>
      pick(en: 'Could not load', hinglish: 'Load nahi ho paaya');

  // Selfie check

  String get selfieTitle => pick(en: 'Get verified', hinglish: 'Verified bano');

  String get verifiedTitle =>
      pick(en: 'You’re verified', hinglish: 'Tum verified ho');

  String get verifiedBody => pick(
    en: 'The badge shows on your profile, in Discover and in chat.',
    hinglish: 'Badge tumhari profile, Discover aur chat mein dikhta hai.',
  );

  String get pendingTitle =>
      pick(en: 'Being checked', hinglish: 'Check ho raha hai');

  String get pendingBody => pick(
    en:
        'A person at Relaxxify is comparing your selfie with your photos. The badge '
        'appears once it’s approved.',
    hinglish:
        'Relaxxify ki team ka ek insaan tumhari selfie ko tumhari photos se mila '
        'raha hai. Approve hote hi badge dikh jaayega.',
  );

  String get notApproved =>
      pick(en: 'Not approved', hinglish: 'Approve nahi hua');

  /// Why a selfie was turned down and what to do next. [reason] is head
  /// office's own words, shown as they are; empty when none was given.
  String selfieRejected(String reason) => reason.isEmpty
      ? pick(
          en: 'Try again with a clear, well-lit selfie.',
          hinglish:
              'Saaf aur achhi roshni wali selfie ke saath dobara try karo.',
        )
      : pick(
          en: '$reason. Try again with a clear, well-lit selfie.',
          hinglish:
              '$reason. Saaf aur achhi roshni wali selfie ke saath dobara try '
              'karo.',
        );

  String get start => pick(
    en: 'Start — takes 30 seconds',
    hinglish: 'Shuru karo — 30 second lagenge',
  );

  String get introTitle => pick(
    en: 'Show people you’re real',
    hinglish: 'Logon ko dikhao ki tum real ho',
  );

  /// How the selfie check works, one line each.
  List<String> get introSteps => [
    pick(
      en: 'We show you a pose. Copy it in a selfie.',
      hinglish: 'Hum ek pose dikhayenge. Selfie mein wahi pose copy karo.',
    ),
    pick(
      en: 'A person at Relaxxify checks it matches your profile photos.',
      hinglish:
          'Relaxxify ki team ka ek insaan check karta hai ki selfie tumhari profile '
          'photos se milti hai.',
    ),
    pick(
      en: 'Verified profiles get more matches — and it’s free.',
      hinglish:
          'Verified profiles ko zyada matches milte hain — aur ye free hai.',
    ),
    pick(
      en: 'Your selfie is deleted as soon as it’s checked.',
      hinglish: 'Check hote hi tumhari selfie delete ho jaati hai.',
    ),
  ];

  String get copyThisPose =>
      pick(en: 'Copy this pose', hinglish: 'Ye pose copy karo');

  String get retake => pick(en: 'Retake', hinglish: 'Dobara lo');

  String get send => pick(en: 'Send', hinglish: 'Bhejo');

  String get takeSelfie => pick(en: 'Take selfie', hinglish: 'Selfie lo');

  // Government ID

  String get idTitle =>
      pick(en: 'Verify your ID', hinglish: 'Apni ID verify karo');

  String get idVerified =>
      pick(en: 'Your ID is verified', hinglish: 'Tumhari ID verified hai');

  String get idPending => pick(
    en:
        'A person at Relaxxify is checking your ID. The photo is deleted after the '
        'check.',
    hinglish:
        'Relaxxify ki team ka ek insaan tumhari ID check kar raha hai. Check ke baad '
        'photo delete ho jaati hai.',
  );

  /// The ID was turned down. [reason] is head office's own words, shown as
  /// they are; empty when none was given.
  String idRejected(String reason) => reason.isEmpty
      ? pick(
          en: 'Not approved. Please try again.',
          hinglish: 'Approve nahi hua. Please dobara try karo.',
        )
      : pick(
          en: 'Not approved: $reason. Please try again.',
          hinglish: 'Approve nahi hua: $reason. Please dobara try karo.',
        );

  String get idWhy => pick(
    en:
        'Hosts must verify a government ID once. A person at Relaxxify checks it, '
        'then the photo is deleted — we keep only the document type and its '
        'last 4 characters.',
    hinglish:
        'Host ke liye ek baar government ID verify karna zaroori hai. Relaxxify ki '
        'team ka ek insaan ise check karta hai, phir photo delete ho jaati hai '
        '— hum sirf document ka type aur uske last 4 characters rakhte hain.',
  );

  String get whichId => pick(en: 'Which ID?', hinglish: 'Kaunsi ID?');

  String get docDrivingLicence =>
      pick(en: 'Driving licence', hinglish: 'Driving licence');

  String get docVoterId => pick(en: 'Voter ID', hinglish: 'Voter ID');

  String get docPassport => pick(en: 'Passport', hinglish: 'Passport');

  String get docPanCard => pick(en: 'PAN card', hinglish: 'PAN card');

  String get docAadhaarMasked => pick(
    en: 'Masked Aadhaar (only last 4 digits showing)',
    hinglish: 'Masked Aadhaar (sirf last 4 digit dikhte hain)',
  );

  String get aadhaarMaskedTip => pick(
    en:
        'Download the masked Aadhaar from the UIDAI site or app — never send '
        'the full Aadhaar number.',
    hinglish:
        'Masked Aadhaar UIDAI ki site ya app se download karo — poora Aadhaar '
        'number kabhi mat bhejo.',
  );

  String get last4Label => pick(
    en: 'Last 4 characters of the ID number',
    hinglish: 'ID number ke last 4 characters',
  );

  String get last4DigitsOnly => pick(
    en: 'An Aadhaar number has only digits.',
    hinglish: 'Aadhaar number mein sirf digits hote hain.',
  );

  String get last4Hint => pick(en: 'e.g. 4F2K', hinglish: 'jaise 4F2K');

  String get takePhoto => pick(en: 'Take photo', hinglish: 'Photo lo');

  String get fromGallery => pick(en: 'From gallery', hinglish: 'Gallery se');

  String get sendForChecking =>
      pick(en: 'Send for checking', hinglish: 'Check ke liye bhejo');
}
