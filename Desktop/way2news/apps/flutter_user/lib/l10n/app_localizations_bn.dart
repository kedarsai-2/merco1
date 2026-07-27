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
  String get settingsTileAbout => 'Way2News সম্পর্কে';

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
}
