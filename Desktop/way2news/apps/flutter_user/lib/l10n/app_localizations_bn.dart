// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'ওয়ে২নিউজ';

  @override
  String get splashTagline => 'আপনার স্থানীয় খবর, আপনার সাথে';

  @override
  String get selectLanguage => 'ভাষা নির্বাচন করুন';

  @override
  String get continueBtn => 'এগিয়ে যান';

  @override
  String get skip => 'এড়িয়ে যান';

  @override
  String get next => 'পরবর্তী';

  @override
  String get done => 'সম্পন্ন';

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get delete => 'মুছে ফেলুন';

  @override
  String get edit => 'সম্পাদনা করুন';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get search => 'খুঁজুন';

  @override
  String get searchHint => 'সংবাদ, বিষয়, এলাকা খুঁজুন...';

  @override
  String get noResults => 'কোন ফলাফল পাওয়া যায়নি';

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get breaking => 'ব্রেকিং';

  @override
  String get trending => 'ট্রেন্ডিং';

  @override
  String get forYou => 'আপনার জন্য';

  @override
  String get latestNews => 'সর্বশেষ সংবাদ';

  @override
  String get categories => 'বিভাগ';

  @override
  String get localNews => 'স্থানীয় খবর';

  @override
  String get politics => 'রাজনীতি';

  @override
  String get sports => 'খেলাধুলা';

  @override
  String get business => 'ব্যবসা';

  @override
  String get technology => 'প্রযুক্তি';

  @override
  String get entertainment => 'বিনোদন';

  @override
  String get health => 'স্বাস্থ্য';

  @override
  String get science => 'বিজ্ঞান';

  @override
  String get home => 'হোম';

  @override
  String get bookmarks => 'বুকমার্ক';

  @override
  String get notifications => 'বিজ্ঞপ্তি';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get settings => 'সেটিংস';

  @override
  String get darkMode => 'ডার্ক মোড';

  @override
  String get lightMode => 'লাইট মোড';

  @override
  String get systemMode => 'সিস্টেম';

  @override
  String get language => 'ভাষা';

  @override
  String get privacyPolicy => 'গোপনীয়তা নীতি';

  @override
  String get termsOfService => 'সেবার শর্তাবলী';

  @override
  String get about => 'আমাদের সম্পর্কে';

  @override
  String get version => 'সংস্করণ';

  @override
  String get logout => 'লগ আউট';

  @override
  String get login => 'লগ ইন';

  @override
  String get register => 'নিবন্ধন করুন';

  @override
  String get email => 'ইমেল';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get confirmPassword => 'পাসওয়ার্ড নিশ্চিত করুন';

  @override
  String get forgotPassword => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get dontHaveAccount => 'অ্যাকাউন্ট নেই?';

  @override
  String get alreadyHaveAccount => 'ইতিমধ্যেই অ্যাকাউন্ট আছে?';

  @override
  String get signUp => 'সাইন আপ';

  @override
  String get signIn => 'সাইন ইন';

  @override
  String get fullName => 'সম্পূর্ণ নাম';

  @override
  String get phone => 'ফোন নম্বর';

  @override
  String get otpVerification => 'OTP যাচাইকরণ';

  @override
  String otpSentTo(String phone) {
    return 'আমরা $phone এ কোড পাঠিয়েছি';
  }

  @override
  String get resendOtp => 'OTP পুনরায় পাঠান';

  @override
  String resendOtpIn(int seconds) {
    return '$seconds সেকেন্ডে পুনরায় পাঠান';
  }

  @override
  String get verify => 'যাচাই করুন';

  @override
  String get share => 'শেয়ার করুন';

  @override
  String get bookmark => 'বুকমার্ক';

  @override
  String get bookmarked => 'সংরক্ষিত';

  @override
  String get like => 'পছন্দ';

  @override
  String get liked => 'পছন্দ করা হয়েছে';

  @override
  String get comment => 'মন্তব্য';

  @override
  String get comments => 'মন্তব্যসমূহ';

  @override
  String get writeComment => 'মন্তব্য লিখুন...';

  @override
  String get postComment => 'পোস্ট করুন';

  @override
  String get readMore => 'আরো পড়ুন';

  @override
  String readTime(int min) {
    return '$min মিনিট পাঠ';
  }

  @override
  String views(int count) {
    return '$count বার দেখা হয়েছে';
  }

  @override
  String publishedAt(String time) {
    return '$time প্রকাশিত';
  }

  @override
  String byAuthor(String author) {
    return '$author দ্বারা';
  }

  @override
  String get savedArticles => 'সংরক্ষিত সংবাদ';

  @override
  String get readingHistory => 'পড়ার ইতিহাস';

  @override
  String get clearHistory => 'ইতিহাস মুছুন';

  @override
  String get noBookmarks => 'কোন সংরক্ষিত সংবাদ নেই';

  @override
  String get noBookmarksHint => 'সংবাদ সংরক্ষণ করতে বুকমার্ক আইকন চাপুন';

  @override
  String get noNotifications => 'কোন বিজ্ঞপ্তি নেই';

  @override
  String get noNotificationsHint => 'ব্রেকিং নিউজ এখানে দেখতে পাবেন';

  @override
  String get offline => 'আপনি অফলাইনে আছেন';

  @override
  String get offlineHint => 'সংযোগ পরীক্ষা করে আবার চেষ্টা করুন';

  @override
  String get error => 'কিছু ভুল হয়েছে';

  @override
  String get errorHint => 'অনুগ্রহ করে আবার চেষ্টা করুন';

  @override
  String get loading => 'লোড হচ্ছে...';

  @override
  String get noInternet => 'ইন্টারনেট সংযোগ নেই';

  @override
  String get premium => 'প্রিমিয়াম';

  @override
  String get subscribeNow => 'এখনই সাবস্ক্রাইব করুন';

  @override
  String get aiSummary => 'AI সারসংক্ষেপ';

  @override
  String get factChecked => 'তথ্য যাচাইকৃত';

  @override
  String get relatedStories => 'সম্পর্কিত খবর';

  @override
  String moreFrom(String publisher) {
    return '$publisher থেকে আরও';
  }

  @override
  String get selectRegion => 'আপনার অঞ্চল নির্বাচন করুন';

  @override
  String get selectRegionHint => 'স্থানীয় খবরের জন্য আপনার শহর নির্বাচন করুন';

  @override
  String get selectInterests => 'আপনার আগ্রহ নির্বাচন করুন';

  @override
  String get selectInterestsHint => 'বিষয় নির্বাচন করুন';

  @override
  String get welcomeBack => 'স্বাগতম!';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get notificationPermission => 'আপডেট থাকুন';

  @override
  String get notificationPermissionHint => 'গুরুত্বপূর্ণ খবরের বিজ্ঞপ্তি পান';

  @override
  String get allow => 'অনুমতি দিন';

  @override
  String get dontAllow => 'অনুমতি দেবেন না';

  @override
  String get newsTab => 'নিউজ';

  @override
  String get readLater => 'পরে পড়ুন';

  @override
  String get liveNow => 'লাইভ';

  @override
  String readersNow(String count) {
    return '$count জন এখন পড়ছেন';
  }

  @override
  String secondsAgo(int count) {
    return '$count সেকেন্ড আগে';
  }

  @override
  String minutesAgo(int count) {
    return '$count মিনিট আগে';
  }

  @override
  String hoursAgo(int count) {
    return '$count ঘণ্টা আগে';
  }

  @override
  String daysAgo(int count) {
    return '$count দিন আগে';
  }

  @override
  String pageOfPages(int current, int total) {
    return '$total পৃষ্ঠার মধ্যে $current পৃষ্ঠা';
  }

  @override
  String get reload => 'রিলোড করুন';

  @override
  String get enterName => 'আপনার নাম লিখুন';

  @override
  String get telugu => 'বাংলা';

  @override
  String get locationLabel => 'অবস্থান';

  @override
  String get changeDistrict => 'পরিবর্তন';

  @override
  String get factCheck => 'ফ্যাক্ট চেক';

  @override
  String get checkNow => 'যাচাই করুন';

  @override
  String get referral => 'রেফারেল';

  @override
  String get referNow => 'রেফার করুন';

  @override
  String get feedVideos => 'ভিডিও';

  @override
  String get exclusives => 'বিশেষ সংবাদ';

  @override
  String get myStamp => 'আমার স্ট্যাম্প';

  @override
  String get contactUs => 'যোগাযোগ করুন';

  @override
  String appVersion(String version) {
    return 'অ্যাপ সংস্করণ $version';
  }

  @override
  String get notificationsOn => 'বিজ্ঞপ্তি';

  @override
  String get notificationsOff => 'বিজ্ঞপ্তি';

  @override
  String get videoAutoplay => 'ভিডিও অটোপ্লে';

  @override
  String get nightMode => 'নাইট মোড';

  @override
  String get locationSharing => 'লোকেশন শেয়ারিং';

  @override
  String get parentalControl => 'প্যারেন্টাল কন্ট্রোল';

  @override
  String get parentalControlDesc => 'সীমিত উপাদান';

  @override
  String get bookmarkOption => 'বুকমার্ক';

  @override
  String get clearCache => 'ক্যাশে মুছুন';

  @override
  String get aboutUs => 'আমাদের সম্পর্কে';

  @override
  String get contactUsSettings => 'যোগাযোগ করুন';

  @override
  String get yourSkyStar => 'রাশিফল';

  @override
  String get feedback => 'মতামত';

  @override
  String get on => 'চালু';

  @override
  String get off => 'বন্ধ';

  @override
  String get districtChilakaluripet => 'চিলকালুরিপেট';

  @override
  String unreadComments(int count) {
    return '$count অপঠিত মন্তব্য';
  }

  @override
  String get selectCategory => 'বিভাগ নির্বাচন করুন';

  @override
  String get selectDistrict => 'জেলা নির্বাচন করুন';

  @override
  String get allNews => 'সমস্ত সংবাদ';

  @override
  String readLaterTabBadge(int count) {
    return '$count পরে পড়ুন';
  }

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsSectionProfile => 'প্রোফাইল';

  @override
  String get settingsSectionNewsPreferences => 'সংবাদ পছন্দ';

  @override
  String get settingsTileLanguage => 'ভাষা';

  @override
  String get settingsTileDistrict => 'জেলা';

  @override
  String get settingsTileInterests => 'আগ্রহ';

  @override
  String get settingsSectionNotifications => 'বিজ্ঞপ্তি';

  @override
  String get settingsTileAlerts => 'সতর্কতা';

  @override
  String get settingsSectionAppearance => 'চেহারা';

  @override
  String get settingsTileTheme => 'থিম';

  @override
  String get settingsSectionPrivacy => 'গোপনীয়তা';

  @override
  String get settingsTilePrivacyControls => 'গোপনীয়তা নিয়ন্ত্রণ';

  @override
  String get settingsTileClearData => 'অস্থায়ী ডেটা সাফ করুন';

  @override
  String get settingsSectionHelp => 'সহায়তা';

  @override
  String get settingsTileContactSupport => 'সাপোর্টে যোগাযোগ করুন';

  @override
  String get settingsTileAbout => 'NexVaani সম্পর্কে';

  @override
  String get settingsTileAboutSubtitle => 'অ্যাপ সংস্করণ এবং সমর্থিত ভাষা';

  @override
  String get settingsSectionAccount => 'অ্যাকাউন্ট';

  @override
  String get settingsTileSignOut => 'সাইন আউট';

  @override
  String get settingsTileSignIn => 'সাইন ইন';

  @override
  String get settingsTileSignInSubtitle =>
      'অ্যাকাউন্ট বৈশিষ্ট্যের জন্য ইমেইল OTP ব্যবহার করুন';

  @override
  String get settingsClearDataTitle => 'অস্থায়ী ডেটা সাফ করবেন?';

  @override
  String get settingsClearDataSuccess => 'অস্থায়ী ডেটা সাফ হয়েছে';

  @override
  String get settingsSignOutTitle => 'সাইন আউট করবেন?';

  @override
  String get settingsDistrictTitle => 'জেলা';

  @override
  String get settingsInterestsTitle => 'আগ্রহ';

  @override
  String get settingsVersionUnavailable => 'সংস্করণ পাওয়া যাচ্ছে না';

  @override
  String settingsVersionFormat(String version, String build) {
    return 'সংস্করণ $version ($build)';
  }

  @override
  String get settingsSignedIn => 'সাইন ইন করা হয়েছে';

  @override
  String get settingsGuestReader => 'অতিথি পাঠক';

  @override
  String get settingsGuestSubtitle => 'ইমেইল OTP দিয়ে সাইন ইন করুন';

  @override
  String get settingsEmailUnavailable => 'অ্যাকাউন্ট ইমেইল পাওয়া যাচ্ছে না';

  @override
  String get settingsThemeSystem => 'সিস্টেম ডিফল্ট';

  @override
  String get settingsThemeLight => 'লাইট';

  @override
  String get settingsThemeDark => 'ডার্ক';

  @override
  String get settingsDistrictNotSelected => 'নির্বাচিত নয়';

  @override
  String get settingsInterestsNone => 'কোনো বিষয় নির্বাচিত নয়';

  @override
  String get settingsDistrictHint =>
      'একটি জেলা নির্বাচন করুন। এই পছন্দ এই ডিভাইসে সংরক্ষিত হবে।';

  @override
  String settingsInterestsCountHint(int count) {
    return '$count নির্বাচিত। সর্বোচ্চ ৮টি বিষয় নির্বাচন করুন।';
  }

  @override
  String get settingsDistrictUpdated => 'জেলা আপডেট হয়েছে';

  @override
  String get settingsInterestsMaxWarning =>
      'আপনি সর্বোচ্চ ৮টি আগ্রহ নির্বাচন করতে পারবেন';

  @override
  String get commentsTitle => 'মন্তব্য';

  @override
  String get commentsAddComment => 'মন্তব্য যোগ করুন';

  @override
  String get commentsPostComment => 'মন্তব্য পোস্ট করুন';

  @override
  String get commentsReportComment => 'মন্তব্য রিপোর্ট করুন';

  @override
  String get commentsReportConfirm => 'আপনি কি এই মন্তব্যটি রিপোর্ট করতে চান?';

  @override
  String get commentsReported => 'মন্তব্য সফলভাবে রিপোর্ট করা হয়েছে';

  @override
  String get commentsReport => 'রিপোর্ট';

  @override
  String get commentsBeFirst => 'প্রথম মন্তব্য করুন।';

  @override
  String get commentsReply => 'উত্তর দিন';

  @override
  String get commentsAdded => 'মন্তব্য সফলভাবে যোগ হয়েছে';

  @override
  String get loginTitle => 'সাইন ইন';

  @override
  String get loginEmailLabel => 'অ্যাকাউন্ট ইমেইল';

  @override
  String get loginSendCode => 'কোড পাঠান';

  @override
  String get loginContinueGuest => 'অতিথি হিসেবে চালিয়ে যান';

  @override
  String get loginSignInSafely => 'নিরাপদে সাইন ইন';

  @override
  String get loginEmailHint => 'name@example.com';

  @override
  String get loginAccountEmailSemantics => 'সাইন ইনের জন্য অ্যাকাউন্ট ইমেইল';

  @override
  String get otpVerifyCode => 'কোড যাচাই করুন';

  @override
  String get otpUseDifferentEmail => 'ভিন্ন ইমেইল ব্যবহার করুন';

  @override
  String get homeSignIn => 'সাইন ইন';

  @override
  String get homeCouldNotLoadSaved => 'সংরক্ষিত সংবাদ লোড করা যায়নি';

  @override
  String get homeRetry => 'আবার চেষ্টা করুন';

  @override
  String get privacyTitle => 'গোপনীয়তা';

  @override
  String get privacyDataWeCollect => 'আমরা যে তথ্য সংগ্রহ করি';

  @override
  String get privacyYourControls => 'আপনার নিয়ন্ত্রণ';

  @override
  String get privacyServiceOperation => 'সেবা পরিচালনা';

  @override
  String get aboutTitle => 'সম্পর্কে';

  @override
  String get loginEmailRequired => 'ইমেইল প্রয়োজন';

  @override
  String get loginPhoneNotSupported =>
      'ফোনে সাইন-ইন উপলব্ধ নয়। আপনার অ্যাকাউন্ট ইমেইল ব্যবহার করুন।';

  @override
  String get loginInvalidEmail => 'একটি বৈধ ইমেইল ঠিকানা লিখুন';

  @override
  String get loginSendFailed =>
      'সাইন-ইন কোড পাঠানো যায়নি। ইমেইল যাচাই করুন এবং আবার চেষ্টা করুন।';

  @override
  String get loginBodyText =>
      'এককালীন সাইন-ইন কোড পাঠাতে আমরা আপনার অ্যাকাউন্ট ইমেইল চাই। এটি আপনার অ্যাকাউন্ট সুরক্ষিত রাখে এবং পড়ার ইতিহাস ব্যক্তিগত রাখে।';

  @override
  String get loginEmailHelperText =>
      'আপনার NexVaani অ্যাকাউন্টের সাথে যুক্ত ইমেইল ব্যবহার করুন।';

  @override
  String get loginContractNotice =>
      'এই বিল্ড ইমেইল OTP সমর্থন করে। ফোন-নম্বর OTP এখনো সক্রিয় নয়।';

  @override
  String get loginContractNoticeSemantic =>
      'ইমেইল OTP সমর্থিত। ফোন-নম্বর OTP এই বিল্ডে সক্রিয় নয়।';

  @override
  String get loginPrivacyLink => 'গোপনীয়তা নিয়ন্ত্রণ';

  @override
  String get loginAboutLink => 'অ্যাপ তথ্য';

  @override
  String get loginConsentPrefix =>
      'চালিয়ে যাওয়ার মাধ্যমে আপনি এককালীন সাইন-ইন কোড পেতে সম্মত হচ্ছেন। দেখুন ';

  @override
  String get loginConsentSuffix => '।';

  @override
  String get otpHeading => '৬-সংখ্যার কোড লিখুন';

  @override
  String otpSentToEmail(String email) {
    return '$email-এ পাঠানো হয়েছে';
  }

  @override
  String get otpFieldLabel => 'একবারের কোড';

  @override
  String get otpFieldHint => '৬ সংখ্যা';

  @override
  String get otpExpiredPrimary => 'নতুন কোড চাইউন';

  @override
  String get otpVerifyPrimary => 'যাচাই করুন';

  @override
  String get otpSendingLabel => 'পাঠানো হচ্ছে…';

  @override
  String otpResendInLabel(int seconds) {
    return '$secondsসে.-এ পুনরায় পাঠান';
  }

  @override
  String get otpResendLabel => 'কোড পুনরায় পাঠান';

  @override
  String get otpCodeHint =>
      'কোড ইনবক্সে না থাকলে স্প্যাম চেক করুন অথবা কাউন্টডাউন শেষে নতুন কোড চাইউন।';

  @override
  String get otpCodeExpiredStatus => 'কোডের মেয়াদ শেষ';

  @override
  String otpExpiresInStatus(String time) {
    return '$time-এ মেয়াদ শেষ';
  }

  @override
  String otpResendAvailableInStatus(int seconds) {
    return '$secondsসে.-এ পুনরায় পাঠানো যাবে';
  }

  @override
  String get otpResendAvailableStatus => 'এখনই পুনরায় পাঠানো যাবে';

  @override
  String otpAttemptsStatus(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি প্রচেষ্টা ব্যবহৃত',
      one: '$countStringটি প্রচেষ্টা ব্যবহৃত',
      zero: 'এখনো কোনো প্রচেষ্টা নেই',
    );
    return '$_temp0';
  }

  @override
  String get otpCodeExpiredError =>
      'কোডটির মেয়াদ শেষ। চালিয়ে যেতে নতুন কোড চাইউন।';

  @override
  String get otpCodeLengthError => '৬-সংখ্যার কোড লিখুন';

  @override
  String get otpCodeInvalidError =>
      'কোডটি কাজ করেনি। সর্বশেষ কোড যাচাই করুন এবং আবার চেষ্টা করুন।';

  @override
  String get otpResendFailed =>
      'কোড পুনরায় পাঠানো যায়নি। এই ইমেইল রাখুন এবং আবার জেষ্টা করুন।';

  @override
  String get routerResignIn => 'নতুন কোড পেতে আবার সাইন ইন করুন।';

  @override
  String get navHome => 'হোম';

  @override
  String get navSearch => 'অনুসন্ধান';

  @override
  String get navAlerts => 'সতর্কতা';

  @override
  String get navSaved => 'সংরক্ষিত';

  @override
  String get navProfile => 'প্রোফাইল';

  @override
  String get navHomeTab => 'হোম ট্যাব';

  @override
  String get navSearchTab => 'অনুসন্ধান ট্যাব';

  @override
  String get navAlertsTab => 'সতর্কতা ট্যাব';

  @override
  String get navSavedTab => 'সংরক্ষিত খবর ট্যাব';

  @override
  String get navProfileTab => 'প্রোফাইল ট্যাব';

  @override
  String navAlertsUnread(int count) {
    return 'সতর্কতা ট্যাব, $countটি অপঠিত';
  }

  @override
  String get offlineBannerMessage => 'অফলাইন — উপলব্ধ খবর দেখানো হচ্ছে';

  @override
  String get offlineBannerSemantic => 'অফলাইন। উপলব্ধ খবর দেখানো হচ্ছে।';

  @override
  String get feedNoStoriesTitle => 'এখনো কোনো খবর নেই';

  @override
  String get feedNoStoriesMessage =>
      'এই ফিডে এখন কোনো খবর নেই। রিফ্রেশ করুন বা অন্য বিষয় চেষ্টা করুন।';

  @override
  String get feedRefreshAction => 'রিফ্রেশ';

  @override
  String get feedRetryAction => 'পুনরায় চেষ্টা করুন';

  @override
  String get feedOfflineTitle => 'আপনি অফলাইনে আছেন';

  @override
  String get feedOfflineMessage =>
      'সর্বশেষ খবর লোড করতে ইন্টারনেটে সংযুক্ত হন। ক্যাশ করা খবর এখানে দেখা যাবে।';

  @override
  String get feedTimeoutTitle => 'ফিড সময়সীমা শেষ';

  @override
  String get feedTimeoutMessage =>
      'API সময়মতো সাড়া দেয়নি। ডেমো খবর লাইভ সংবাদ হিসেবে দেখানো হচ্ছে না।';

  @override
  String get feedServerErrorTitle => 'সংবাদ সেবা অনুপলব্ধ';

  @override
  String get feedServerErrorMessage =>
      'সার্ভার একটি ত্রুটি দিয়েছে। একটু পরে আবার চেষ্টা করুন।';

  @override
  String get feedErrorTitle => 'খবর লোড করা যায়নি';

  @override
  String get feedOfflineCacheNote =>
      'অফলাইন ক্যাশ বা নমুনা বিষয়বস্তু স্পষ্টভাবে চিহ্নিত।';

  @override
  String get feedApiTimeoutNote => 'API সময়সীমা শেষ — নমুনা খবর দেখানো হচ্ছে';

  @override
  String get feedServerUnavailableNote =>
      'সার্ভার অনুপলব্ধ — শুধুমাত্র চিহ্নিত নমুনা খবর।';

  @override
  String get feedApiUnavailableNote =>
      'API অনুপলব্ধ — শুধুমাত্র চিহ্নিত নমুনা খবর।';

  @override
  String get emptyBookmarksTitle => 'কোনো সংরক্ষিত খবর নেই';

  @override
  String get emptyBookmarksMessage =>
      'পরে এখানে খুঁজে পেতে খবরে বুকমার্ক করুন।';

  @override
  String get emptySearchTitle => 'কোনো ফলাফল পাওয়া যায়নি';

  @override
  String emptySearchQueryMessage(String query) {
    return '“$query”-এর সাথে কিছু মেলেনি। ভিন্ন কীওয়ার্ড চেষ্টা করুন।';
  }

  @override
  String get emptySearchDefaultMessage =>
      'বিষয়, স্থান বা সাংবাদিক অনুসন্ধান করুন।';

  @override
  String get emptyNotificationsTitle => 'সব পড়া হয়েছে';

  @override
  String get emptyNotificationsMessage => 'আপনার কোনো নতুন বিজ্ঞপ্তি নেই।';

  @override
  String get emptyFeedTitle => 'এখনো কোনো খবর নেই';

  @override
  String get emptyFeedMessage => 'রিফ্রেশ করতে নিচে টানুন বা একটু পরে দেখুন।';

  @override
  String get emptyCommentsTitle => 'আলোচনা শুরু করুন';

  @override
  String get emptyCommentsMessage => 'আপনার মতামত প্রথমে শেয়ার করুন।';

  @override
  String get exploreNewsAction => 'খবর অন্বেষণ করুন';

  @override
  String get addCommentAction => 'মন্তব্য যোগ করুন';

  @override
  String get bookmarksPageTitle => 'সংরক্ষিত খবর';

  @override
  String get bookmarksLoadingMessage => 'সংরক্ষিত খবর লোড হচ্ছে';

  @override
  String get bookmarksEmptyTitle => 'কোনো সংরক্ষিত খবর নেই';

  @override
  String get bookmarksEmptyMessage =>
      'পড়ার তালিকা তৈরি করতে খবর সংরক্ষণ করুন। অফলাইন পঠন কেবল ক্যাশড খবরের জন্য।';

  @override
  String get bookmarksBrowseNews => 'সংবাদ ব্রাউজ করুন';

  @override
  String get bookmarksMissingTitle => 'সংরক্ষিত খবর অনুপলব্ধ';

  @override
  String get bookmarksMissingMessage =>
      'কিছু সংরক্ষিত খবরের মেয়াদ শেষ হতে পারে বা সরানো হয়েছে।';

  @override
  String get bookmarksRefreshAction => 'রিফ্রেশ';

  @override
  String get bookmarksErrorTitle => 'সংরক্ষিত খবর অনুপলব্ধ';

  @override
  String get bookmarksErrorMessage =>
      'সংরক্ষিত খবর লোড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get bookmarksRemovedMessage => 'সংরক্ষিত থ৅কে সরানো হয়েছে';

  @override
  String get bookmarksUndoAction => 'পূর্বাবস্থায় ফিরুন';

  @override
  String get bookmarksSyncingMessage => 'সংরক্ষিত খবর সিঙ্ক হচ্ছে';

  @override
  String get bookmarksRetryMessage =>
      'সংরক্ষিত খবরের বিবরণ রিফ্রেশ করতে আবার চেষ্টা করুন।';

  @override
  String get bookmarksSavedStorySemantic => 'সংরক্ষিত খবর';

  @override
  String get bookmarksRemoveSemantic => 'সংরক্ষিত থেকে সরান';

  @override
  String get notificationsPageTitle => 'সতর্কতা';

  @override
  String get notificationsMarkAllRead => 'সব পঠিত চিহ্নিত করুন';

  @override
  String get notificationsSignInTitle => 'সতর্কতার জন্য সাইন ইন করুন';

  @override
  String get notificationsSignInMessage =>
      'সাইন ইন করার পরে ব্রেকিং সংবাদ ও ডাইজেস্ট পাওয়া যাবে।';

  @override
  String get notificationsSignInAction => 'সাইন ইন';

  @override
  String get notificationsLoadingMessage => 'সতর্কতা লোড হচ্ছে';

  @override
  String get notificationsErrorTitle => 'সতর্কতা অনুপলব্ধ';

  @override
  String get notificationsEmptyTitle => 'এখনো কোনো সতর্কতা নেই';

  @override
  String get notificationsEmptyMessage =>
      'ব্রেকিং সংবাদ ও খবর আপডেট পাঠানোর পরে এখানে দেখা যাবে।';

  @override
  String get notificationsBrowseAction => 'সংবাদ ব্রাউজ করুন';

  @override
  String get notificationsUnreadSemantic => 'অপঠিত সতর্কতা';

  @override
  String get notificationsReadSemantic => 'পঠিত সতর্কতা';

  @override
  String get notificationsOpensSemantic => 'খবর খুলবে';

  @override
  String get notificationsMarkReadSemantic => 'সতর্কতা পঠিত চিহ্নিত করুন';

  @override
  String get notificationsTodayLabel => 'আজ';

  @override
  String get notificationsYesterdayLabel => 'গতকাল';

  @override
  String get notificationsUnreadFilter => 'অপঠিত';

  @override
  String get notificationsRetrySyncAction => 'পঠন সিঙ্ক পুনরায় চেষ্টা করুন';

  @override
  String get notificationsReadSyncUnavailable => 'পঠন সিঙ্ক অনুপলব্ধ';

  @override
  String get notificationsSyncingRead => 'পঠিত অবস্থা সিঙ্ক হচ্ছে';

  @override
  String get profilePageTitle => 'প্রোফাইল';

  @override
  String get profileSettingsSemantic => 'সেটিংস';

  @override
  String get profileNewsPreferences => 'সংবাদ পছন্দ';

  @override
  String get profileLanguageTile => 'ভাষা';

  @override
  String get profileDistrictTile => 'জেলা';

  @override
  String get profileInterestsTile => 'আগ্রহ';

  @override
  String get profileNotificationsTile => 'বিজ্ঞপ্তি';

  @override
  String get profileAlertsTile => 'সতর্কতার পছন্দ';

  @override
  String get profileAlertsEnabled => 'এই অ্যাপে সতর্কতা সক্রিয়';

  @override
  String get profileAlertsDisabled => 'এই অ্যাপে সতর্কতা নিষ্ক্রিয়';

  @override
  String get profileAppearanceTile => 'উপস্থাপনা';

  @override
  String get profileThemeTile => 'থিম';

  @override
  String get profilePrivacySection => 'গোপনীয়তা ও সাহায্য';

  @override
  String get profilePrivacyTile => 'গোপনীয়তা নিয়ন্ত্রণ';

  @override
  String get profilePrivacySubtitle =>
      'বর্তমান অ্যাপ নিয়ন্ত্রণ ও সাপোর্ট যোগাযোগ';

  @override
  String get profileHelpTile => 'সাহায্য';

  @override
  String get profileHelpSubtitle => 'সাপোর্টে যোগাযোগ করুন বা অ্যাপ তথ্য দেখুন';

  @override
  String get profileAccountSection => 'অ্যাকাউন্ট';

  @override
  String get profileSignInTile => 'সাইন ইন';

  @override
  String get profileSignInSubtitle =>
      'সংরক্ষিত অ্যাকাউন্ট ফিচারের জন্য ইমেইল OTP ব্যবহার করুন';

  @override
  String get profileSignOutTile => 'সাইন আউট';

  @override
  String get profileSignOutSubtitle => 'এই ডিভাইস থেকে সক্রিয় অ্যাক্সেস সরায়';

  @override
  String get profileSignOutDialogTitle => 'সাইন আউট করবেন?';

  @override
  String get profileSignOutDialogContent =>
      'এটি এই ডিভাইস থেকে সক্রিয় অ্যাকাউন্ট অ্যাক্সেস সরায়। স্থানীয় পছন্দগুলি থাকবে।';

  @override
  String get profileSignOutConfirm => 'সাইন আউট';

  @override
  String get profileGuestReader => 'অতিথি পাঠক';

  @override
  String get profileSignInPrompt => 'অ্যাকাউন্ট ফিচার সিঙ্ক করতে সাইন ইন করুন।';

  @override
  String get profileNotSelected => 'নির্বাচিত নয়';

  @override
  String get profileNoTopics => 'কোনো বিষয় নির্বাচিত নয়';

  @override
  String get profileThemeSystem => 'সিস্টেম ডিফল্ট';

  @override
  String get profileThemeLight => 'হালকা';

  @override
  String get profileThemeDark => 'গাড়';

  @override
  String get historyPageTitle => 'পড়ার ইতিহাস';

  @override
  String get historySignInTitle => 'ইতিহাস দেখতে সাইন ইন করুন';

  @override
  String get historySignInMessage =>
      'সাইন ইন করলে আপনার পড়ার ইতিহাস সিঙ্ক হয়।';

  @override
  String get historySignInAction => 'সাইন ইন';

  @override
  String get historyLoadError => 'পড়ার ইতিহাস লোড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get historyEmptyTitle => 'এখনো কোনো পড়ার ইতিহাস নেই';

  @override
  String get historyEmptyMessage =>
      'আপনি যে খবরগুলি খুলবেন সেগুলি এখানে দেখা যাবে।';

  @override
  String get historyExploreAction => 'খবর অন্বেষণ করুন';

  @override
  String get historyDefaultLabel => 'খবর';

  @override
  String get articleLoadingMessage => 'খবর লোড হচ্ছে';

  @override
  String get articleSavedSemantic => 'সংরক্ষিত';

  @override
  String get articleSaveSemantic => 'সংরক্ষণ করুন';

  @override
  String get articleMoreActionsSemantic => 'আরো অ্যাকশন';

  @override
  String get articleShareSemantic => 'শেয়ার করুন';

  @override
  String get articleSourceSemantic => 'উৎস লিঙ্ক খুলুন';

  @override
  String get articleReportSemantic => 'খবর রিপোর্ট করুন';

  @override
  String get articleReportDialogTitle => 'খবর রিপোর্ট করুন';

  @override
  String get articleReportDialogContent =>
      'সম্পাদকীয় দল কেন এই খবর পর্যালোচনা করবে তা বেছে নিন।';

  @override
  String get articleReportOptionIncorrect => 'ভুল বা পুরানো';

  @override
  String get articleReportOptionHarmful => 'ক্ষতিকর বা বিভ্রান্তিকর';

  @override
  String articleReportConfirm(String reason) {
    return 'রিপোর্ট নোট করা হয়েছে: $reason';
  }

  @override
  String get articleOpenSourceTitle => 'বাহ্যিক উৎস খুলবেন?';

  @override
  String articleOpenSourceContent(String host) {
    return 'এটি NexVaani-এর বাইরে $host খুলবে। বাহ্যিক লিঙ্ক এই অ্যাপ দ্বারা পরিচালিত নয়।';
  }

  @override
  String get articleOpenSourceAction => 'উৎস খুলুন';

  @override
  String get articleSourceLinkError => 'উৎস লিঙ্ক খুলতে পারেনি।';

  @override
  String get articleNoConnectionTitle => 'কোনো সংযোগ নেই';

  @override
  String get articleServerErrorTitle => 'সার্ভার ত্রুটি';

  @override
  String get articleTimeoutTitle => 'খবর সময়সীমা শেষ';

  @override
  String get articleUnavailableTitle => 'খবর অনুপলব্ধ';

  @override
  String get articleUnavailableMessage => 'এই খবর আর পাওয়া যাচ্ছে না।';

  @override
  String get articleBodySemantic => 'নিবন্ধ মূলভাগ';

  @override
  String get articleImageSemantic => 'নিবন্ধ ছবি';

  @override
  String get articleBreakingLabel => 'ব্রেকিং';

  @override
  String get articleMissingBody => 'এই নিবন্ধের পাঠ্য অনুপলব্ধ।';

  @override
  String get articleCloseTooltip => 'খবর বন্ধ করুন';

  @override
  String get articleTextSizeTooltip => 'পাঠ্যের আকার';

  @override
  String get searchPageTitle => 'অনুসন্ধান';

  @override
  String get searchInputSemantic => 'সংবাদ অনুসন্ধান';

  @override
  String get searchInputHint => 'বিষয়, জেলা বা শিরোনাম অনুসন্ধান করুন';

  @override
  String get searchInputSemanticLabel => 'সংবাদ অনুসন্ধান ইনপুট';

  @override
  String get searchTypeHint => 'ইংরেজি, বাংলা বা উভয়ে লিখুন।';

  @override
  String get searchSearchingNow => 'টাইপ করার সাথে সাথে অনুসন্ধান হচ্ছে…';

  @override
  String get searchCategoriesTitle => 'বিভাগসমূহ';

  @override
  String get searchCategoriesUnavailable => 'বিভাগগুলি এখন অনুপলব্ধ।';

  @override
  String searchResultsForQuery(String query) {
    return '“$query” অনুসন্ধান করা হচ্ছে…';
  }

  @override
  String get searchSuggestionsTitle => 'পরামর্শ';

  @override
  String searchSuggestionsHint(String query) {
    return '“$query” খুঁজতে সার্চ চাপুন।';
  }

  @override
  String get searchRecentTitle => 'সাম্প্রতিক অনুসন্ধান';

  @override
  String get searchNoRecentMessage =>
      'অনুসন্ধান ব্যবহারের পরে আপনার অনুসন্ধানগুলি এখানে দেখা যাবে।';

  @override
  String get searchClearAll => 'সব মুছুন';

  @override
  String searchRecentItemSemantic(String query) {
    return 'সাম্প্রতিক অনুসন্ধান $query';
  }

  @override
  String get searchRemoveRecentSemantic => 'সাম্প্রতিক অনুসন্ধান সরান';

  @override
  String get searchDistrictTitle => 'জেলা';

  @override
  String get searchDistrictHint =>
      'এখানে অনুসন্ধান করতে অনবোর্ডিং বা প্রোফাইলে একটি জেলা বেছে নিন।';

  @override
  String get searchResultsUnavailableTitle => 'অনুসন্ধান অনুপলব্ধ';

  @override
  String get searchResultsUnavailableMessage =>
      'অনুসন্ধানের ফলাফল লোড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String searchNoResultsTitle(String query) {
    return '“$query”-এর কোনো ফলাফল নেই';
  }

  @override
  String get searchNoResultsMessage =>
      'ছোট বাক্যাংশ চেষ্টা করুন, বানান পরীক্ষা করুন, বা জেলা বা বিভাগ খুঁজুন।';

  @override
  String searchNoResultsSemantic(String query) {
    return '$query-এর জন্য কোনো ফলাফল নেই';
  }

  @override
  String get commentInputReplyHint => 'একটি উত্তর লিখুন…';

  @override
  String get commentInputHint => 'একটি মন্তব্য যোগ করুন…';

  @override
  String get commentAddFailed => 'মন্তব্য যোগ করতে ব্যর্থ। আবার চেষ্টা করুন।';

  @override
  String get commentAnonymousAuthor => 'অজ্ঞাতনামা';

  @override
  String get commentAuthorBadge => 'লেখক';

  @override
  String get commentModeratedBadge => 'পর্যালোচনাধীন';

  @override
  String get commentModeratedMessage => 'এই মন্তব্যটি পর্যালোচনাধীন';

  @override
  String get commentReplyAction => 'উত্তর দিন';

  @override
  String commentReplyingTo(String user) {
    return '$user-কে উত্তর দেওয়া হচ্ছে';
  }

  @override
  String aboutVersionLabel(String version) {
    return 'সংস্করণ $version';
  }

  @override
  String get aboutTagline => 'আঞ্চলিক সংবাদ, আপনার জন্য তৈরি';

  @override
  String get aboutDescription =>
      'NexVaani আপনার ভাষায়, আপনার সম্প্রদায়ের জন্য বিশ্বস্ত স্থানীয় ও আঞ্চলিক সাংবাদিকতা পরিবেশন করে।';

  @override
  String get aboutSupportedLanguages => 'সমর্থিত ভাষা';

  @override
  String aboutCopyright(String year) {
    return '© $year NexVaani। সর্বস্বত্ব সংরক্ষিত।';
  }

  @override
  String get settingsClearCacheDialogTitle => 'ক্যাশ মুছুন';

  @override
  String get settingsClearCacheDialogMessage =>
      'এটি ক্যাশ করা নিবন্ধ ও ছবি সরাবে। আপনার বুকমার্ক ও পছন্দগুলি প্রভাবিত হবে না।';

  @override
  String get settingsClearCacheAction => 'মুছুন';

  @override
  String get settingsContactEmailValue => 'ইমেইল: support@nexvaani.in';

  @override
  String get settingsAutoplayTile => 'স্বয়ংক্রিয় প্লে';

  @override
  String get settingsParentalControlTile => 'অভিভাবকীয় নিয়ন্ত্রণ';

  @override
  String get settingsParentalControlDesc =>
      'অভিভাবকীয় নিয়ন্ত্রণ চালু করলে আপত্তিজনক বিষয়বস্তু ব্লক হয়।';

  @override
  String get settingsTermsAndConditions => 'শর্তাবলী ও নিয়মকানুন';

  @override
  String get settingsLearnMore => 'NexVaani সম্পর্কে আরো জানুন';

  @override
  String get settingsAppearanceTitle => 'উপস্থাপনা';

  @override
  String get settingsAppearanceDescription =>
      'আপনার ডিভাইসে NexVaani কীভাবে দেখাবে তা বেছে নিন।';

  @override
  String get settingsLanguagePageTitle => 'ভাষা';

  @override
  String get settingsLanguageUpdated => 'ভাষা আপডেট হয়েছে';

  @override
  String get settingsNotificationInfo =>
      'বিজ্ঞপ্তি মিস হলে সব আপডেট পেতে এই পদক্ষেপগুলি অনুসরণ করুন।';

  @override
  String get settingsNotificationInfoControl =>
      'এই অ্যাপ পছন্দ নিয়ন্ত্রণ করে। সিস্টেম অনুমতি OS দ্বারা পরিচালিত।';

  @override
  String get settingsClearDataControlInfo =>
      'ধ্বংসাত্মক: ক্যাশ অবস্থা মুছে, অ্যাকাউন্ট বা পছন্দ নয়';

  @override
  String get settingsPrivacySummary =>
      'বর্তমান ইন-অ্যাপ সারাংশ; নীতি অনুরোধের জন্য সাপোর্টে যোগাযোগ করুন';

  @override
  String get settingsSignOutDestructiveInfo =>
      'ধ্বংসাত্মক: এই ডিভাইসে সক্রিয় অ্যাক্সেস সরায়';

  @override
  String get settingsSignOutDialogContent =>
      'এটি এই ডিভাইস থেকে সক্রিয় অ্যাকাউন্ট অ্যাক্সেস সরায়। স্থানীয় পছন্দগুলি থাকবে।';

  @override
  String get settingsClearDataDialogContent =>
      'এটি ক্যাশ অবস্থা ও ইন-মেমরি ছবি মুছে। অ্যাকাউন্ট ডেটা ও পছন্দ প্রভাবিত হয় না।';

  @override
  String get settingsContactSupportEmail => 'ইমেইল support@nexvaani.in';

  @override
  String get feedShareFailed => 'এই খবর শেয়ার করা যায়নি।';

  @override
  String get feedStorySaved => 'খবর সংরক্ষিত হয়েছে';

  @override
  String get feedStoryRemoved => 'খবর সংরক্ষিত থেকে সরানো হয়েছে';

  @override
  String get feedSaveError => 'সংরক্ষিত খবর আপডেট করা যায়নি।';

  @override
  String get feedReactionAdded => 'প্রতিক্রিয়া যোগ হয়েছে';

  @override
  String get feedReactionRemoved => 'প্রতিক্রিয়া সরানো হয়েছে';

  @override
  String get feedActionClose => 'বন্ধ করুন';

  @override
  String get feedActionBookmark => 'বুকমার্ক';

  @override
  String get feedNotInterestedAction => 'আগ্রহী নই';

  @override
  String get feedNotInterestedSubtitle => 'এই খবরটি আপনার ফিড থেকে লুকান';

  @override
  String get feedStoryHidden => 'খবর লুকানো হয়েছে';

  @override
  String get a11yNotInterested => 'আগ্রহী নই হিসেবে চিহ্নিত করুন';

  @override
  String get feedMoreActionsSemantic => 'আরও বিকল্প';

  @override
  String get feedActionRemoveBookmark => 'বুকমার্ক সরান';

  @override
  String get feedActionSaveOffline => 'অফলাইনে পড়তে সংরক্ষণ করুন';

  @override
  String get feedActionRemoveSaved => 'সংরক্ষিত থেকে সরান';

  @override
  String get feedSaveSemantic => 'খবর সংরক্ষণ করুন';

  @override
  String get feedRemoveSemantic => 'সংরক্ষিত খবর সরান';

  @override
  String get feedReadMoreLabel => 'আরো পড়ুন';

  @override
  String get feedReadMoreHint => 'সম্পূর্ণ খবরের জন্য \'আরো পড়ুন\' ট্যাপ করুন।';

  @override
  String get feedLoadingSummary => 'খবরের সারাংশ লোড হচ্ছে';

  @override
  String feedStoryCount(int current, int total) {
    return 'খবর $current এর মধ্যে $total। পরবর্তী খবরের জন্য উপরে সোয়াইপ করুন।';
  }

  @override
  String get feedSwipeHint => 'পরবর্তী খবরের জন্য উপরে সোয়াইপ করুন';

  @override
  String get feedGestureCoach =>
      'পরবর্তী খবরের জন্য উপরে সোয়াইপ করুন। ফিড নিয়ন্ত্রণের জন্য শীর্ষ বার ব্যবহার করুন।';

  @override
  String feedImageUnavailableFor(String title) {
    return '$title-এর ছবি নেই';
  }

  @override
  String feedStoryImageFor(String title) {
    return '$title-এর খবরের ছবি';
  }

  @override
  String get feedNoImageLabel => 'কোনো ছবি নেই';

  @override
  String get feedLoadingStory => 'খবর লোড হচ্ছে';

  @override
  String get feedLoadingStories => 'খবর লোড হচ্ছে';

  @override
  String get feedJustNow => 'এইমাত্র';

  @override
  String get feedSourceVerified => 'যাচাইকৃত খবর';

  @override
  String get feedDismissTooltip => 'বাতিল করুন';

  @override
  String get feedRegenerateSummary => 'সারাংশ পুনরায় তৈরি করুন';

  @override
  String get feedBreakingLabel => 'ব্রেকিং';

  @override
  String get feedChangeLanguageSemantic => 'ভাষা পরিবর্তন করুন';

  @override
  String get feedRefreshStoriesSemantic => 'খবর রিফ্রেশ করুন';

  @override
  String feedAlertsUnreadSemantic(int count) {
    return 'সতর্কতা, $countটি অপঠিত';
  }

  @override
  String get feedAlertsSemantic => 'সতর্কতা';

  @override
  String get a11yDismiss => 'বাতিল করুন';

  @override
  String get a11yLoading => 'লোড হচ্ছে';

  @override
  String get a11yBookmarkSave => 'বুকমার্ক';

  @override
  String get a11yBookmarkRemove => 'বুকমার্ক সরান';

  @override
  String get a11yLike => 'পছন্দ';

  @override
  String get a11yUnlike => 'অপছন্দ';

  @override
  String a11yCategoryLabel(String label) {
    return 'বিভাগ: $label';
  }

  @override
  String get a11yVideoUnavailable => 'ভিডিও অনুপলব্ধ';

  @override
  String get a11yBreakingNewsOpen => 'ব্রেকিং খবর খুলুন';

  @override
  String get a11yBreakingNewsDismiss => 'ব্রেকিং খবর বাতিল করুন';

  @override
  String get a11yClearSearch => 'অনুসন্ধান মুছুন';

  @override
  String get a11ySearch => 'অনুসন্ধান';

  @override
  String get a11yPasswordShow => 'দেখান';

  @override
  String get a11yPasswordHide => 'লুকান';

  @override
  String get a11yButtonLoading => 'লোড হচ্ছে';

  @override
  String get a11yVerifiedSource => 'যাচাইকৃত';

  @override
  String a11ySourceMeta(String source) {
    return 'উৎস $source';
  }

  @override
  String a11yLocationMeta(String location) {
    return 'অবস্থান $location';
  }

  @override
  String a11yPublishedMeta(String time) {
    return 'প্রকাশিত $time';
  }

  @override
  String get a11yCommentShare => 'শেয়ার';

  @override
  String get a11yCommentListen => 'শুনুন';

  @override
  String get a11yCommentMore => 'আরো';

  @override
  String get a11yStoryComment => 'মন্তব্য';

  @override
  String get jobsTitle => 'Jobs & Exams';

  @override
  String get jobsFilterAll => 'All';

  @override
  String get jobsLoadError => 'Could not load jobs. Try again.';

  @override
  String get jobsEmptyTitle => 'No jobs right now';

  @override
  String get jobsEmptyMessage =>
      'Check back soon for new government jobs and exam alerts.';

  @override
  String get jobsOpenOfficialSource => 'Official source';

  @override
  String get jobsOpenSourceFailed => 'Could not open the official source';

  @override
  String get jobsDeadlineToday => 'Closes today';

  @override
  String jobsDeadlineInDays(int days) {
    return 'Closes in $days days';
  }

  @override
  String jobsPostsCount(int count) {
    return '$count posts';
  }

  @override
  String get horoscopeTitle => 'Daily Horoscope';

  @override
  String get horoscopeChooseSign => 'Choose your sign';

  @override
  String get horoscopeDisclaimer => 'For entertainment purposes only.';

  @override
  String get horoscopePickPrompt => 'Pick a sign to begin';

  @override
  String get horoscopePickPromptMessage =>
      'Select your zodiac sign above to see today\'s reading.';

  @override
  String get horoscopeUnavailableTitle => 'Not available yet';

  @override
  String get horoscopeUnavailableMessage =>
      'Today\'s reading isn\'t published yet. Check back soon.';

  @override
  String get horoscopeLoadError =>
      'Could not load today\'s horoscope. Try again.';

  @override
  String get magazinesTitle => 'Magazines';

  @override
  String get magazinesLoadError => 'Could not load magazines. Try again.';

  @override
  String get magazinesEmptyTitle => 'No magazines yet';

  @override
  String get magazinesEmptyMessage => 'New digital editions will appear here.';

  @override
  String get magazinesContents => 'In this edition';

  @override
  String get magazinesEmptyEditionTitle => 'Nothing here yet';

  @override
  String get magazinesEmptyEditionMessage =>
      'This edition has no articles yet.';

  @override
  String get buzzTitle => 'Buzz';

  @override
  String get buzzLoadError => 'Could not load Buzz. Try again.';

  @override
  String get buzzEmptyTitle => 'No buzz right now';

  @override
  String get buzzEmptyMessage =>
      'Fresh entertainment and viral stories will show up here.';

  @override
  String get buzzEntertainmentLabel => 'Entertainment';

  @override
  String get cricketTitle => 'Cricket Scores';

  @override
  String get cricketTabLive => 'Live';

  @override
  String get cricketTabRecent => 'Recent';

  @override
  String get cricketTabUpcoming => 'Upcoming';

  @override
  String get cricketLoadError => 'Could not load matches. Try again.';

  @override
  String get cricketEmptyTitle => 'No matches';

  @override
  String get cricketEmptyMessage => 'There are no matches to show right now.';

  @override
  String get cricketSampleDataBanner =>
      'Sample data — live scores require a licensed provider.';

  @override
  String get cricketScorecardTitle => 'Scorecard';

  @override
  String get cricketScorecardUnavailable =>
      'A detailed scorecard for this match will be available once a licensed cricket data provider is connected.';

  @override
  String get locationSettingsTitle => 'Location';

  @override
  String get locationMandalLabel => 'Mandal';

  @override
  String get locationLocalityLabel => 'Locality';

  @override
  String get locationNotSet => 'Not set';

  @override
  String get discoverTitle => 'Discover';

  @override
  String get discoverJobs => 'Jobs & Exams';

  @override
  String get discoverHoroscope => 'Horoscope';

  @override
  String get discoverMagazines => 'Magazines';

  @override
  String get discoverBuzz => 'Buzz';

  @override
  String get discoverCricket => 'Cricket';

  @override
  String get trustCard => 'উৎস ও নির্ভরযোগ্যতা';

  @override
  String get trustVerifiedSource => 'যাচাইকৃত উৎস';

  @override
  String get trustOfficialSource => 'অফিসিয়াল উৎস';

  @override
  String get trustPartnerSource => 'অংশীদার উৎস';

  @override
  String get trustCommunityReport => 'সম্প্রদায় প্রতিবেদন';

  @override
  String get trustDeveloping => 'বিকাশমান খবর';

  @override
  String get trustDisputed => 'বিতর্কিত';

  @override
  String get trustUnverified => 'যাচাই করা হয়নি';

  @override
  String get trustOriginalPublication => 'মূলত প্রকাশিত';

  @override
  String get trustLastUpdated => 'সর্বশেষ আপডেট';

  @override
  String get trustPrimarySource => 'প্রাথমিক উৎস';

  @override
  String get trustSupportingSources => 'সহায়ক উৎস';

  @override
  String get trustCorrections => 'সংশোধন';

  @override
  String get trustNoCorrections => 'কোনো সংশোধন নথিভুক্ত নেই';

  @override
  String get trustSponsored => 'স্পন্সরকৃত বিষয়বস্তু';

  @override
  String get trustSponsorDisclosure => 'প্রকাশ';

  @override
  String get trustLastVerified => 'সর্বশেষ যাচাইকৃত';

  @override
  String get trustOfflineUnavailable =>
      'সম্পূর্ণ নির্ভরযোগ্যতার বিবরণ অফলাইনে অনুপলব্ধ';

  @override
  String get trustReportContent => 'এই বিষয়বস্তু রিপোর্ট করুন';

  @override
  String trustShowMoreSources(int count) {
    return 'আরও $countটি উৎস দেখান';
  }

  @override
  String get trustShowFewerSources => 'কম দেখান';

  @override
  String get trustUnknownSource => 'অজানা উৎস';

  @override
  String trustReportedBy(String authorName) {
    return '$authorName রিপোর্ট করেছেন';
  }

  @override
  String get trustDevelopingBanner =>
      'এই খবরটি বিকশিত হচ্ছে। বিবরণ পরিবর্তিত হতে পারে।';

  @override
  String trustCorrectionsPending(int count) {
    return 'এই নিবন্ধে $countটি সংশোধন রয়েছে। সেগুলি দেখতে সম্পূর্ণ খবর খুলুন।';
  }

  @override
  String get trustSection => 'উৎস ও বিশ্বাস';

  @override
  String get verificationExplainVerified =>
      'আমাদের সম্পাদকরা এই খবরের প্রাথমিক উৎস যাচাই করেছেন';

  @override
  String get verificationExplainOfficial =>
      'এই খবর সরকারি বা প্রাতিষ্ঠানিক উৎসের উদ্ধৃতি দেয়';

  @override
  String get verificationExplainPartner =>
      'একটি NexVaani সম্পাদকীয় অংশীদার দ্বারা প্রকাশিত';

  @override
  String get verificationExplainCommunity =>
      'একজন সম্প্রদায় অবদানকারী জমা দিয়েছেন — স্বাধীনভাবে পর্যালোচিত';

  @override
  String get verificationExplainDeveloping =>
      'এই খবরটি চলমান। আপডেটের জন্য আবার দেখুন';

  @override
  String get verificationExplainDisputed =>
      'এই খবরের দাবির যথার্থতা প্রশ্নবিদ্ধ হয়েছে। সাবধানে পড়ুন';

  @override
  String get verificationExplainUnverified =>
      'এই খবরটি NexVaani সম্পাদকদের দ্বারা এখনও স্বাধীনভাবে যাচাই করা হয়নি';

  @override
  String get trustIndicatorVerified => 'যাচাইকৃত উৎস';

  @override
  String get trustIndicatorOfficial => 'অফিসিয়াল উৎস';

  @override
  String get trustIndicatorDisputed => 'বিতর্কিত বিষয়বস্তু — সাবধানে পড়ুন';

  @override
  String get trustIndicatorDeveloping => 'বিকাশমান খবর';

  @override
  String get whyThisStory => 'আপনি কেন এটি দেখছেন';

  @override
  String get whyBreakingNews => 'এটি জনগুরুত্বপূর্ণ একটি তাজা খবর';

  @override
  String whySelectedLocality(String localityName) {
    return 'আপনি $localityName অনুসরণ করেন';
  }

  @override
  String whySelectedMandal(String mandalName) {
    return 'আপনি $mandalName আপনার এলাকা হিসেবে নির্বাচন করেছেন';
  }

  @override
  String whySelectedDistrict(String districtName) {
    return 'আপনি $districtName আপনার জেলা হিসেবে নির্বাচন করেছেন';
  }

  @override
  String whySelectedState(String stateName) {
    return 'আপনি $stateName আপনার রাজ্য হিসেবে নির্বাচন করেছেন';
  }

  @override
  String whyFollowedTopic(String topicName) {
    return 'এটি $topicName এ আপনার আগ্রহের সাথে মেলে';
  }

  @override
  String get whyChosenLanguage => 'এটি আপনার নির্বাচিত ভাষায়';

  @override
  String get whyEditoriallyFeatured => 'আমাদের সম্পাদকরা এই খবরটি তুলে ধরেছেন';

  @override
  String get whyTrending => 'এই খবরটি এখন ট্রেন্ডিং';

  @override
  String get whyGeneralFeed => 'এই খবরটি আপনার সাধারণ সংবাদ ফিডের অংশ';

  @override
  String get whyAdjustLocation => 'আমার অবস্থান আপডেট করুন';

  @override
  String get whyManageTopics => 'আমার বিষয় পরিচালনা করুন';

  @override
  String get whyShowFewer => 'এমন কম দেখান';

  @override
  String get whyShowFewerDone => 'পছন্দ সংরক্ষিত';

  @override
  String get whyUndo => 'পূর্বাবস্থায় ফেরান';

  @override
  String get whyPublicImportanceNote =>
      'গুরুত্বপূর্ণ জনসংবাদ আপনার পছন্দ নির্বিশেষে দেখা দিতে পারে';

  @override
  String get localImpact => 'স্থানীয় প্রভাব';

  @override
  String get localImpactAnnounced => 'ঘোষিত';

  @override
  String get localImpactConfirmed => 'নিশ্চিত';

  @override
  String get localImpactChanged => 'পরিবর্তিত';

  @override
  String get localImpactCancelled => 'বাতিল';

  @override
  String get localImpactExpired => 'মেয়াদোত্তীর্ণ';

  @override
  String get localImpactWhoAffected => 'কারা প্রভাবিত';

  @override
  String get localImpactEffectiveAt => 'থেকে কার্যকর';

  @override
  String get localImpactDeadline => 'সময়সীমা';

  @override
  String localImpactVerified(String time) {
    return '$time আগে যাচাইকৃত';
  }

  @override
  String get localImpactOfficialSource => 'অফিসিয়াল উৎস';

  @override
  String get localImpactOfficialContact => 'যোগাযোগ';

  @override
  String get localImpactTimezoneNote => 'সময় আপনার স্থানীয় সময় অঞ্চলে';

  @override
  String get localImpactPastImpacts => 'অতীত প্রভাব';

  @override
  String get localImpactOfflineNotice =>
      'অফলাইন — অফিসিয়াল উৎসে বর্তমান অবস্থা যাচাই করুন';

  @override
  String get localImpactServiceInterruption => 'পরিষেবা বিঘ্ন';

  @override
  String get localImpactRoadClosure => 'রাস্তা বন্ধ';

  @override
  String get localImpactWeatherAlert => 'আবহাওয়া সতর্কতা';

  @override
  String get localImpactDeadlineType => 'সময়সীমা';

  @override
  String get localImpactExamSchedule => 'পরীক্ষার সময়সূচী';

  @override
  String get localImpactSchoolUpdate => 'স্কুল আপডেট';

  @override
  String get localImpactTransportChange => 'পরিবহন পরিবর্তন';

  @override
  String get localImpactGovService => 'সরকারি পরিষেবা';

  @override
  String get localImpactPublicSafety => 'জননিরাপত্তা';

  @override
  String get localImpactEvent => 'অনুষ্ঠান';

  @override
  String get localImpactOther => 'স্থানীয় আপডেট';
}
