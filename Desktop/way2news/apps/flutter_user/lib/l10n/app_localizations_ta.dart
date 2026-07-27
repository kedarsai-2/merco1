// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'வே2நியூஸ்';

  @override
  String get splashTagline => 'உங்கள் உள்ளூர் செய்திகள், உடனுக்குடன்';

  @override
  String get selectLanguage => 'மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get continueBtn => 'தொடரவும்';

  @override
  String get skip => 'தவிர்க்கவும்';

  @override
  String get next => 'அடுத்து';

  @override
  String get done => 'முடிந்தது';

  @override
  String get save => 'சேமிக்க';

  @override
  String get cancel => 'ரத்துசெய்';

  @override
  String get delete => 'நீக்கு';

  @override
  String get edit => 'திருத்து';

  @override
  String get retry => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get search => 'தேடுக';

  @override
  String get searchHint => 'செய்திகள், தலைப்புகள், பகுதிகளைத் தேடுக...';

  @override
  String get noResults => 'முடிவுகள் எதுவும் இல்லை';

  @override
  String get seeAll => 'அனைத்தையும் காண்க';

  @override
  String get breaking => 'பிரேக்கிங்';

  @override
  String get trending => 'டிரெண்டிங்';

  @override
  String get forYou => 'உங்களுக்காக';

  @override
  String get latestNews => 'சமீபத்திய செய்திகள்';

  @override
  String get categories => 'பிரிவுகள்';

  @override
  String get localNews => 'உள்ளூர் செய்திகள்';

  @override
  String get politics => 'அரசியல்';

  @override
  String get sports => 'விளையாட்டு';

  @override
  String get business => 'வணிகம்';

  @override
  String get technology => 'தொழில்நுட்பம்';

  @override
  String get entertainment => 'சொழுதுபோக்கு';

  @override
  String get health => 'சுகாதாரம்';

  @override
  String get science => 'அறிவியல்';

  @override
  String get home => 'முகப்பு';

  @override
  String get bookmarks => 'புத்தகக்குறிகள்';

  @override
  String get notifications => 'அறிவிப்புகள்';

  @override
  String get profile => 'சுயவிவரம்';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get darkMode => 'இருண்ட பயன்முறை';

  @override
  String get lightMode => 'ஒளி பயன்முறை';

  @override
  String get systemMode => 'அமைப்பு';

  @override
  String get language => 'மொழி';

  @override
  String get privacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get termsOfService => 'சேவை விதிமுறைகள்';

  @override
  String get about => 'பற்றி';

  @override
  String get version => 'பதிப்பு';

  @override
  String get logout => 'வெளியேறு';

  @override
  String get login => 'உள்நுழைய';

  @override
  String get register => 'பதிவு செய்ய';

  @override
  String get email => 'மின்னஞ்சல்';

  @override
  String get password => 'கடவுச்சொல்';

  @override
  String get confirmPassword => 'கடவுச்சொல்லை உறுதிப்படுத்தவும்';

  @override
  String get forgotPassword => 'கடவுச்சொல் மறந்துவிட்டதா?';

  @override
  String get dontHaveAccount => 'கணக்கு இல்லையா?';

  @override
  String get alreadyHaveAccount => 'ஏற்கனவே கணக்கு உள்ளதா?';

  @override
  String get signUp => 'பதிவு செய்';

  @override
  String get signIn => 'உள்நுழை';

  @override
  String get fullName => 'முழு பெயர்';

  @override
  String get phone => 'தொலைபேசி எண்';

  @override
  String get otpVerification => 'OTP சரிபார்ப்பு';

  @override
  String otpSentTo(String phone) {
    return '$phone எண்ணிற்கு குறியீடு அனுப்பப்பட்டது';
  }

  @override
  String get resendOtp => 'OTP மீண்டும் அனுப்பு';

  @override
  String resendOtpIn(int seconds) {
    return '$seconds வினாடிகளில் மீண்டும் அனுப்பு';
  }

  @override
  String get verify => 'சரிபார்';

  @override
  String get share => 'பகிர்';

  @override
  String get bookmark => 'புத்தகக்குறி';

  @override
  String get bookmarked => 'சேமிக்கப்பட்டது';

  @override
  String get like => 'விருப்பம்';

  @override
  String get liked => 'விரும்பப்பட்டது';

  @override
  String get comment => 'கருத்து';

  @override
  String get comments => 'கருத்துகள்';

  @override
  String get writeComment => 'கருத்து எழுதுங்கள்...';

  @override
  String get postComment => 'பதிவிடு';

  @override
  String get readMore => 'மேலும் படிக்க';

  @override
  String readTime(int min) {
    return '$min நிமிடம் வாசிப்பு';
  }

  @override
  String views(int count) {
    return '$count பார்வைகள்';
  }

  @override
  String publishedAt(String time) {
    return '$time வெளியிடப்பட்டது';
  }

  @override
  String byAuthor(String author) {
    return '$author எழுதியது';
  }

  @override
  String get savedArticles => 'சேமிக்கப்பட்ட செய்திகள்';

  @override
  String get readingHistory => 'வாசிப்பு வரலாறு';

  @override
  String get clearHistory => 'வரலாற்றை அழி';

  @override
  String get noBookmarks => 'சேமிக்கப்பட்ட செய்திகள் இல்லை';

  @override
  String get noBookmarksHint =>
      'செய்தியை சேமிக்க புத்தகக்குறி ஐகானை அழுத்தவும்';

  @override
  String get noNotifications => 'அறிவிப்புகள் எதுவும் இல்லை';

  @override
  String get noNotificationsHint => 'பிரேக்கிங் செய்திகள் இங்கு தோன்றும்';

  @override
  String get offline => 'நீங்கள் ஆஃப்லைனில் உள்ளீர்கள்';

  @override
  String get offlineHint => 'இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்';

  @override
  String get error => 'ஏதோ தவறு நடந்துவிட்டது';

  @override
  String get errorHint => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get loading => 'ஏற்றப்படுகிறது...';

  @override
  String get noInternet => 'இணைய இணைப்பு இல்லை';

  @override
  String get premium => 'பிரிமியம்';

  @override
  String get subscribeNow => 'இப்போதே சந்தா சேருங்கள்';

  @override
  String get aiSummary => 'AI சுருக்கம்';

  @override
  String get factChecked => 'உண்மை சரிபார்க்கப்பட்டது';

  @override
  String get relatedStories => 'தொடர்புடைய செய்திகள்';

  @override
  String moreFrom(String publisher) {
    return '$publisher வழங்கும் மேலும் செய்திகள்';
  }

  @override
  String get selectRegion => 'உங்கள் பகுதியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get selectRegionHint =>
      'உள்ளூர் செய்திகளுக்கு உங்கள் நகரத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get selectInterests => 'உங்கள் ஆர்வங்களைத் தேர்ந்தெடுக்கவும்';

  @override
  String get selectInterestsHint => 'தலைப்புகளைத் தேர்ந்தெடுக்கவும்';

  @override
  String get welcomeBack => 'மீண்டும் வருக!';

  @override
  String get getStarted => 'தொடங்கவும்';

  @override
  String get notificationPermission => 'தகவலுடன் இருங்கள்';

  @override
  String get notificationPermissionHint =>
      'முக்கிய செய்திகள் பற்றிய அறிவிப்புகளைப் பெறுங்கள்';

  @override
  String get allow => 'அனுமதி';

  @override
  String get dontAllow => 'அனுமதிக்காதே';

  @override
  String get newsTab => 'செய்திகள்';

  @override
  String get readLater => 'பின்னர் படிக்க';

  @override
  String get liveNow => 'நேரலை';

  @override
  String readersNow(String count) {
    return '$count பேர் படிக்கிறார்கள்';
  }

  @override
  String secondsAgo(int count) {
    return '$count வினாடிகளுக்கு முன்';
  }

  @override
  String minutesAgo(int count) {
    return '$count நிமிடங்களுக்கு முன்';
  }

  @override
  String hoursAgo(int count) {
    return '$count மணிநேரத்திற்கு முன்';
  }

  @override
  String daysAgo(int count) {
    return '$count நாட்களுக்கு முன்';
  }

  @override
  String pageOfPages(int current, int total) {
    return '$total பக்கங்களில் $current பக்கம்';
  }

  @override
  String get reload => 'மீண்டும் ஏற்று';

  @override
  String get enterName => 'உங்கள் பெயரை உள்ளிடவும்';

  @override
  String get telugu => 'தமிழ்';

  @override
  String get locationLabel => 'இருப்பிடம்';

  @override
  String get changeDistrict => 'மாற்று';

  @override
  String get factCheck => 'உண்மை சரிபார்ப்பு';

  @override
  String get checkNow => 'சரிபார்';

  @override
  String get referral => 'பரிந்துரை';

  @override
  String get referNow => 'பரிந்துரை செய்';

  @override
  String get feedVideos => 'வீடியோக்கள்';

  @override
  String get exclusives => 'சிறப்புச் செய்திகள்';

  @override
  String get myStamp => 'என் முத்திரை';

  @override
  String get contactUs => 'தொடர்பு கொள்ள';

  @override
  String appVersion(String version) {
    return 'செயலி பதிப்பு $version';
  }

  @override
  String get notificationsOn => 'அறிவிப்புகள்';

  @override
  String get notificationsOff => 'அறிவிப்புகள்';

  @override
  String get videoAutoplay => 'வீடியோ தானியங்கி இயக்கம்';

  @override
  String get nightMode => 'இரவு முறை';

  @override
  String get locationSharing => 'இருப்பிடப் பகிர்வு';

  @override
  String get parentalControl => 'பெற்றோர் கட்டுப்பாடு';

  @override
  String get parentalControlDesc => 'கட்டுப்படுத்தப்பட்ட உள்ளடக்கம்';

  @override
  String get bookmarkOption => 'புத்தகக்குறி';

  @override
  String get clearCache => 'கேச் அழி';

  @override
  String get aboutUs => 'எங்களைப் பற்றி';

  @override
  String get contactUsSettings => 'தொடர்பு கொள்ள';

  @override
  String get yourSkyStar => 'ராசி பலன்';

  @override
  String get feedback => 'கருத்துகள்';

  @override
  String get on => 'ஆன்';

  @override
  String get off => 'ஆஃப்';

  @override
  String get districtChilakaluripet => 'சிலகலூரிபேட்டை';

  @override
  String unreadComments(int count) {
    return '$count படிக்காத கருத்துகள்';
  }

  @override
  String get selectCategory => 'பிரிவைத் தேர்ந்தெடுக்கவும்';

  @override
  String get selectDistrict => 'மாவட்டத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get allNews => 'அனைத்து செய்திகளும்';

  @override
  String readLaterTabBadge(int count) {
    return '$count பின்னர் படிக்க';
  }

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get settingsSectionProfile => 'சுயவிவரம்';

  @override
  String get settingsSectionNewsPreferences => 'செய்தி விருப்பங்கள்';

  @override
  String get settingsTileLanguage => 'மொழி';

  @override
  String get settingsTileDistrict => 'மாவட்டம்';

  @override
  String get settingsTileInterests => 'ஆர்வங்கள்';

  @override
  String get settingsSectionNotifications => 'அறிவிப்புகள்';

  @override
  String get settingsTileAlerts => 'எச்சரிக்கைகள்';

  @override
  String get settingsSectionAppearance => 'தோற்றம்';

  @override
  String get settingsTileTheme => 'தீம்';

  @override
  String get settingsSectionPrivacy => 'தனியுரிமை';

  @override
  String get settingsTilePrivacyControls => 'தனியுரிமை கட்டுப்பாடுகள்';

  @override
  String get settingsTileClearData => 'தற்காலிக தரவை அழிக்கவும்';

  @override
  String get settingsSectionHelp => 'உதவி';

  @override
  String get settingsTileContactSupport => 'ஆதரவை தொடர்பு கொள்ளுங்கள்';

  @override
  String get settingsTileAbout => 'Way2News பற்றி';

  @override
  String get settingsTileAboutSubtitle =>
      'பயன்பாட்டு பதிப்பு மற்றும் ஆதரிக்கப்படும் மொழிகள்';

  @override
  String get settingsSectionAccount => 'கணக்கு';

  @override
  String get settingsTileSignOut => 'வெளியேறு';

  @override
  String get settingsTileSignIn => 'உள்நுழைக';

  @override
  String get settingsTileSignInSubtitle =>
      'கணக்கு அம்சங்களுக்கு மின்னஞ்சல் OTP பயன்படுத்தவும்';

  @override
  String get settingsClearDataTitle => 'தற்காலிக தரவை அழிக்கவும்?';

  @override
  String get settingsClearDataSuccess => 'தற்காலிக தரவு அழிக்கப்பட்டது';

  @override
  String get settingsSignOutTitle => 'வெளியேறவும்?';

  @override
  String get settingsDistrictTitle => 'மாவட்டம்';

  @override
  String get settingsInterestsTitle => 'ஆர்வங்கள்';

  @override
  String get settingsVersionUnavailable => 'பதிப்பு கிடைக்கவில்லை';

  @override
  String settingsVersionFormat(String version, String build) {
    return 'பதிப்பு $version ($build)';
  }

  @override
  String get settingsSignedIn => 'உள்நுழைந்துள்ளீர்கள்';

  @override
  String get settingsGuestReader => 'விருந்தினர் வாசகர்';

  @override
  String get settingsGuestSubtitle => 'மின்னஞ்சல் OTP மூலம் உள்நுழைக';

  @override
  String get settingsEmailUnavailable => 'கணக்கு மின்னஞ்சல் கிடைக்கவில்லை';

  @override
  String get settingsThemeSystem => 'கணினி இயல்புநிலை';

  @override
  String get settingsThemeLight => 'வெளிர்';

  @override
  String get settingsThemeDark => 'இருண்ட';

  @override
  String get settingsDistrictNotSelected => 'தேர்வு செய்யப்படவில்லை';

  @override
  String get settingsInterestsNone => 'எந்த தலைப்பும் தேர்வு செய்யப்படவில்லை';

  @override
  String get settingsDistrictHint =>
      'ஒரு மாவட்டத்தை தேர்வு செய்யுங்கள். இந்த விருப்பம் இந்த சாதனத்தில் சேமிக்கப்படும்.';

  @override
  String settingsInterestsCountHint(int count) {
    return '$count தேர்வு செய்யப்பட்டது. அதிகபட்சம் 8 தலைப்புகள் தேர்வு செய்யுங்கள்.';
  }

  @override
  String get settingsDistrictUpdated => 'மாவட்டம் புதுப்பிக்கப்பட்டது';

  @override
  String get settingsInterestsMaxWarning =>
      'நீங்கள் அதிகபட்சம் 8 ஆர்வங்களை தேர்வு செய்யலாம்';

  @override
  String get commentsTitle => 'கருத்துகள்';

  @override
  String get commentsAddComment => 'கருத்து சேர்க்கவும்';

  @override
  String get commentsPostComment => 'கருத்தை இடுகையிடவும்';

  @override
  String get commentsReportComment => 'கருத்தை புகாரளிக்கவும்';

  @override
  String get commentsReportConfirm =>
      'இந்த கருத்தை புகாரளிக்க விரும்புகிறீர்களா?';

  @override
  String get commentsReported => 'கருத்து வெற்றிகரமாக புகாரளிக்கப்பட்டது';

  @override
  String get commentsReport => 'புகாரளி';

  @override
  String get commentsBeFirst => 'முதல் கருத்தை இடுங்கள்.';

  @override
  String get commentsReply => 'பதிலளிக்கவும்';

  @override
  String get commentsAdded => 'கருத்து வெற்றிகரமாக சேர்க்கப்பட்டது';

  @override
  String get loginTitle => 'உள்நுழைக';

  @override
  String get loginEmailLabel => 'கணக்கு மின்னஞ்சல்';

  @override
  String get loginSendCode => 'குறியீடு அனுப்பவும்';

  @override
  String get loginContinueGuest => 'விருந்தினராக தொடரவும்';

  @override
  String get loginSignInSafely => 'பாதுகாப்பாக உள்நுழைக';

  @override
  String get loginEmailHint => 'name@example.com';

  @override
  String get loginAccountEmailSemantics => 'உள்நுழைவுக்கான கணக்கு மின்னஞ்சல்';

  @override
  String get otpVerifyCode => 'குறியீட்டை சரிபார்க்கவும்';

  @override
  String get otpUseDifferentEmail => 'வேறு மின்னஞ்சல் பயன்படுத்தவும்';

  @override
  String get homeSignIn => 'உள்நுழைக';

  @override
  String get homeCouldNotLoadSaved => 'சேமிக்கப்பட்ட கதைகளை ஏற்ற முடியவில்லை';

  @override
  String get homeRetry => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get privacyTitle => 'தனியுரிமை';

  @override
  String get privacyDataWeCollect => 'நாங்கள் சேகரிக்கும் தரவு';

  @override
  String get privacyYourControls => 'உங்கள் கட்டுப்பாடுகள்';

  @override
  String get privacyServiceOperation => 'சேவை செயல்பாடு';

  @override
  String get aboutTitle => 'பற்றி';
}
