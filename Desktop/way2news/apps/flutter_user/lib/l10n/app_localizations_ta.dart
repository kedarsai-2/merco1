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

  @override
  String get loginEmailRequired => 'மின்னஞ்சல் தேவை';

  @override
  String get loginPhoneNotSupported =>
      'தொலைபேசி உள்நுழைவு கிடைக்கவில்லை. உங்கள் கணக்கு மின்னஞ்சலை பயன்படுத்துங்கள்.';

  @override
  String get loginInvalidEmail => 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடுங்கள்';

  @override
  String get loginSendFailed =>
      'உள்நுழைவு குறியீட்டை அனுப்ப முடியவில்லை. மின்னஞ்சலை சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get loginBodyText =>
      'ஒரு முறை உள்நுழைவு குறியீட்டை அனுப்ப நாங்கள் உங்கள் கணக்கு மின்னஞ்சலை கேட்கிறோம். இது உங்கள் கணக்கை பாதுகாக்கவும் வாசிப்பு வரலாற்றை தனிப்பட்டதாக வைக்கவும் உதவுகிறது.';

  @override
  String get loginEmailHelperText =>
      'உங்கள் Way2News கணக்குடன் இணைக்கப்பட்ட மின்னஞ்சலை பயன்படுத்துங்கள்.';

  @override
  String get loginContractNotice =>
      'இந்த பிரிவு மின்னஞ்சல் OTP ஐ ஆதரிக்கிறது. தொலைபேசி எண் OTP இன்னும் செயல்படுத்தப்படவில்லை.';

  @override
  String get loginContractNoticeSemantic =>
      'மின்னஞ்சல் OTP ஆதரிக்கப்படுகிறது. இந்த பிரிவில் தொலைபேசி எண் OTP செயல்படுத்தப்படவில்லை.';

  @override
  String get loginPrivacyLink => 'தனியுரிமை கட்டுப்பாடுகள்';

  @override
  String get loginAboutLink => 'பயன்பாட்டு தகவல்';

  @override
  String get loginConsentPrefix =>
      'தொடர்வதன் மூலம், ஒரு முறை உள்நுழைவு குறியீட்டை பெற நீங்கள் ஒப்புக்கொள்கிறீர்கள். பார்க்கவும் ';

  @override
  String get loginConsentSuffix => '.';

  @override
  String get otpHeading => '6 இலக்க குறியீட்டை உள்ளிடுங்கள்';

  @override
  String otpSentToEmail(String email) {
    return '$email க்கு அனுப்பப்பட்டது';
  }

  @override
  String get otpFieldLabel => 'ஒரு முறை குறியீடு';

  @override
  String get otpFieldHint => '6 இலக்கங்கள்';

  @override
  String get otpExpiredPrimary => 'புதிய குறியீட்டை கோருங்கள்';

  @override
  String get otpVerifyPrimary => 'சரிபார்க்கவும்';

  @override
  String get otpSendingLabel => 'அனுப்புகிறது…';

  @override
  String otpResendInLabel(int seconds) {
    return '$secondsவி. இல் மீண்டும் அனுப்பு';
  }

  @override
  String get otpResendLabel => 'குறியீட்டை மீண்டும் அனுப்பு';

  @override
  String get otpCodeHint =>
      'குறியீடு இன்பாக்ஸில் இல்லையென்றால், ஸ்பேமை சரிபார்க்கவும் அல்லது கவுண்ட்டவுனுக்கு பிறகு புதிய குறியீட்டை கோருங்கள்.';

  @override
  String get otpCodeExpiredStatus => 'குறியீடு காலாவதி';

  @override
  String otpExpiresInStatus(String time) {
    return '$time இல் காலாவதியாகும்';
  }

  @override
  String otpResendAvailableInStatus(int seconds) {
    return '$secondsவி. இல் மீண்டும் அனுப்ப கிடைக்கும்';
  }

  @override
  String get otpResendAvailableStatus => 'இப்போது மீண்டும் அனுப்ப கிடைக்கும்';

  @override
  String otpAttemptsStatus(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString முயற்சிகள் பயன்படுத்தப்பட்டன',
      one: '$countString முயற்சி பயன்படுத்தப்பட்டது',
      zero: 'இன்னும் எந்த முயற்சியும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get otpCodeExpiredError =>
      'இந்த குறியீடு காலாவதியானது. தொடர புதிய குறியீட்டை கோருங்கள்.';

  @override
  String get otpCodeLengthError => '6 இலக்க குறியீட்டை உள்ளிடுங்கள்';

  @override
  String get otpCodeInvalidError =>
      'அந்த குறியீடு வேலை செய்யவில்லை. சமீபத்திய குறியீட்டை சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get otpResendFailed =>
      'குறியீட்டை மீண்டும் அனுப்ப முடியவில்லை. இந்த மின்னஞ்சலை வைத்திருங்கள் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get routerResignIn => 'புதிய குறியீட்டை பெற மீண்டும் உள்நுழையுங்கள்.';

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navSearch => 'தேடு';

  @override
  String get navAlerts => 'எச்சரிக்கைகள்';

  @override
  String get navSaved => 'சேமித்தவை';

  @override
  String get navProfile => 'சுயவிவரம்';

  @override
  String get navHomeTab => 'முகப்பு தாவல்';

  @override
  String get navSearchTab => 'தேடல் தாவல்';

  @override
  String get navAlertsTab => 'எச்சரிக்கைகள் தாவல்';

  @override
  String get navSavedTab => 'சேமித்த கதைகள் தாவல்';

  @override
  String get navProfileTab => 'சுயவிவரம் தாவல்';

  @override
  String navAlertsUnread(int count) {
    return 'எச்சரிக்கைகள் தாவல், $count படிக்காதவை';
  }

  @override
  String get offlineBannerMessage =>
      'ஆஃப்லைன் — கிடைக்கக்கூடிய கதைகளை காட்டுகிறது';

  @override
  String get offlineBannerSemantic =>
      'ஆஃப்லைன். கிடைக்கக்கூடிய கதைகளை காட்டுகிறது.';

  @override
  String get feedNoStoriesTitle => 'இன்னும் கதைகள் இல்லை';

  @override
  String get feedNoStoriesMessage =>
      'இந்த ஊட்டத்தில் இப்போது கதைகள் இல்லை. புதுப்பிக்கவும் அல்லது வேறொரு தலைப்பை முயற்சிக்கவும்.';

  @override
  String get feedRefreshAction => 'புதுப்பி';

  @override
  String get feedRetryAction => 'மீண்டும் முயற்சி';

  @override
  String get feedOfflineTitle => 'நீங்கள் ஆஃப்லைனில் இருக்கிறீர்கள்';

  @override
  String get feedOfflineMessage =>
      'சமீபத்திய கதைகளை ஏற்ற இணையத்துடன் இணைக்கவும். கேஷ் கதைகள் இங்கே தோன்றும்.';

  @override
  String get feedTimeoutTitle => 'ஊட்ட நேர வரம்பு கடந்தது';

  @override
  String get feedTimeoutMessage =>
      'API சரியான நேரத்தில் பதிலளிக்கவில்லை. டெமோ கதைகள் நேரடி செய்தியாக காட்டப்படவில்லை.';

  @override
  String get feedServerErrorTitle => 'செய்தி சேவை கிடைக்கவில்லை';

  @override
  String get feedServerErrorMessage =>
      'சேவையகம் பிழை திருப்பியது. சிறிது நேரத்தில் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get feedErrorTitle => 'கதைகளை ஏற்ற முடியவில்லை';

  @override
  String get feedOfflineCacheNote =>
      'ஆஃப்லைன் கேஷ் அல்லது மாதிரி உள்ளடக்கம் தெளிவாக குறிக்கப்பட்டுள்ளது.';

  @override
  String get feedApiTimeoutNote =>
      'API நேர வரம்பு கடந்தது — மாதிரி கதைகள் காட்டப்படுகின்றன';

  @override
  String get feedServerUnavailableNote =>
      'சேவையகம் கிடைக்கவில்லை — குறிக்கப்பட்ட மாதிரி கதைகள் மட்டுமே.';

  @override
  String get feedApiUnavailableNote =>
      'API கிடைக்கவில்லை — குறிக்கப்பட்ட மாதிரி கதைகள் மட்டுமே.';

  @override
  String get emptyBookmarksTitle => 'சேமித்த கதைகள் இல்லை';

  @override
  String get emptyBookmarksMessage =>
      'பிறகு இங்கே கண்டுபிடிக்க கதைகளை புக்மார்க் செய்யுங்கள்.';

  @override
  String get emptySearchTitle => 'முடிவுகள் எதுவும் இல்லை';

  @override
  String emptySearchQueryMessage(String query) {
    return '“$query” க்கு எதுவும் பொருந்தவில்லை. வேறு முக்கிய வார்த்தைகளை முயற்சிக்கவும்.';
  }

  @override
  String get emptySearchDefaultMessage =>
      'தலைப்புகள், இடங்கள் அல்லது நிருபர்களை தேட முயற்சிக்கவும்.';

  @override
  String get emptyNotificationsTitle => 'அனைத்தும் படிக்கப்பட்டன';

  @override
  String get emptyNotificationsMessage =>
      'உங்களுக்கு புதிய அறிவிப்புகள் இல்லை.';

  @override
  String get emptyFeedTitle => 'இன்னும் கதைகள் இல்லை';

  @override
  String get emptyFeedMessage =>
      'புதுப்பிக்க கீழே இழுக்கவும் அல்லது விரைவில் மீண்டும் வரவும்.';

  @override
  String get emptyCommentsTitle => 'உரையாடலை தொடங்குங்கள்';

  @override
  String get emptyCommentsMessage => 'உங்கள் எண்ணங்களை முதலில் பகிருங்கள்.';

  @override
  String get exploreNewsAction => 'செய்திகளை ஆராயுங்கள்';

  @override
  String get addCommentAction => 'கருத்தை சேர்';

  @override
  String get bookmarksPageTitle => 'சேமித்த கதைகள்';

  @override
  String get bookmarksLoadingMessage => 'சேமித்த கதைகள் ஏற்றப்படுகின்றன';

  @override
  String get bookmarksEmptyTitle => 'சேமித்த கதைகள் இல்லை';

  @override
  String get bookmarksEmptyMessage =>
      'படிக்கும் பட்டியல் உருவாக்க கதைகளை சேமியுங்கள். ஆஃப்லைன் வாசிப்பு கேஷ் கதைகளுக்கு மட்டுமே.';

  @override
  String get bookmarksBrowseNews => 'செய்திகளை பார்க்கவும்';

  @override
  String get bookmarksMissingTitle => 'சேமித்த கதைகள் கிடைக்கவில்லை';

  @override
  String get bookmarksMissingMessage =>
      'சில சேமித்த கதைகள் காலாவதியாகியிருக்கலாம் அல்லது அகற்றப்பட்டிருக்கலாம். அவை இனி கிடைக்கவில்லை.';

  @override
  String get bookmarksRefreshAction => 'புதுப்பி';

  @override
  String get bookmarksErrorTitle => 'சேமித்த கதைகள் கிடைக்கவில்லை';

  @override
  String get bookmarksErrorMessage =>
      'சேமித்த கதைகளை ஏற்ற முடியவில்லை. தயவுசெய்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get bookmarksRemovedMessage => 'சேமித்தவற்றிலிருந்து அகற்றப்பட்டது';

  @override
  String get bookmarksUndoAction => 'செயல்தவிர்';

  @override
  String get bookmarksSyncingMessage => 'சேமித்த கதைகள் ஒத்திசைக்கப்படுகின்றன';

  @override
  String get bookmarksRetryMessage =>
      'சேமித்த கதை விவரங்களை புதுப்பிக்க மீண்டும் முயற்சிக்கவும்.';

  @override
  String get bookmarksSavedStorySemantic => 'சேமித்த கதை';

  @override
  String get bookmarksRemoveSemantic => 'சேமித்தவற்றிலிருந்து அகற்று';

  @override
  String get notificationsPageTitle => 'எச்சரிக்கைகள்';

  @override
  String get notificationsMarkAllRead => 'அனைத்தையும் படித்ததாக குறி';

  @override
  String get notificationsSignInTitle => 'எச்சரிக்கைகளுக்கு உள்நுழையுங்கள்';

  @override
  String get notificationsSignInMessage =>
      'உள்நுழைந்த பிறகு முக்கிய செய்திகள் மற்றும் டைஜஸ்ட் கிடைக்கும்.';

  @override
  String get notificationsSignInAction => 'உள்நுழைக';

  @override
  String get notificationsLoadingMessage => 'எச்சரிக்கைகள் ஏற்றப்படுகின்றன';

  @override
  String get notificationsErrorTitle => 'எச்சரிக்கைகள் கிடைக்கவில்லை';

  @override
  String get notificationsEmptyTitle => 'இன்னும் எச்சரிக்கைகள் இல்லை';

  @override
  String get notificationsEmptyMessage =>
      'அனுப்பப்பட்ட பிறகு முக்கிய செய்திகள் மற்றும் புதுப்பிப்புகள் இங்கே தோன்றும்.';

  @override
  String get notificationsBrowseAction => 'செய்திகளை பார்க்கவும்';

  @override
  String get notificationsUnreadSemantic => 'படிக்காத எச்சரிக்கை';

  @override
  String get notificationsReadSemantic => 'படிக்கப்பட்ட எச்சரிக்கை';

  @override
  String get notificationsOpensSemantic => 'கதையை திறக்கிறது';

  @override
  String get notificationsMarkReadSemantic => 'எச்சரிக்கையை படித்ததாக குறி';

  @override
  String get notificationsTodayLabel => 'இன்று';

  @override
  String get notificationsYesterdayLabel => 'நேற்று';

  @override
  String get notificationsUnreadFilter => 'படிக்காதவை';

  @override
  String get notificationsRetrySyncAction =>
      'வாசிப்பு ஒத்திசைவை மீண்டும் முயற்சி';

  @override
  String get notificationsReadSyncUnavailable => 'வாசிப்பு ஒத்திசைவு இல்லை';

  @override
  String get notificationsSyncingRead => 'வாசிப்பு நிலை ஒத்திசைக்கிறது';

  @override
  String get profilePageTitle => 'சுயவிவரம்';

  @override
  String get profileSettingsSemantic => 'அமைப்புகள்';

  @override
  String get profileNewsPreferences => 'செய்தி விருப்பங்கள்';

  @override
  String get profileLanguageTile => 'மொழி';

  @override
  String get profileDistrictTile => 'மாவட்டம்';

  @override
  String get profileInterestsTile => 'ஆர்வங்கள்';

  @override
  String get profileNotificationsTile => 'அறிவிப்புகள்';

  @override
  String get profileAlertsTile => 'எச்சரிக்கை விருப்பம்';

  @override
  String get profileAlertsEnabled =>
      'இந்த பயன்பாட்டில் எச்சரிக்கைகள் இயக்கப்பட்டன';

  @override
  String get profileAlertsDisabled =>
      'இந்த பயன்பாட்டில் எச்சரிக்கைகள் முடக்கப்பட்டன';

  @override
  String get profileAppearanceTile => 'தோற்றம்';

  @override
  String get profileThemeTile => 'தீம்';

  @override
  String get profilePrivacySection => 'தனியுரிமை மற்றும் உதவி';

  @override
  String get profilePrivacyTile => 'தனியுரிமை கட்டுப்பாடுகள்';

  @override
  String get profilePrivacySubtitle =>
      'தற்போதைய பயன்பாட்டு கட்டுப்பாடுகள் மற்றும் ஆதரவு தொடர்பு';

  @override
  String get profileHelpTile => 'உதவி';

  @override
  String get profileHelpSubtitle =>
      'ஆதரவை தொடர்பு கொள்ளுங்கள் அல்லது பயன்பாட்டு தகவலை பார்க்கவும்';

  @override
  String get profileAccountSection => 'கணக்கு';

  @override
  String get profileSignInTile => 'உள்நுழைக';

  @override
  String get profileSignInSubtitle =>
      'சேமித்த கணக்கு அம்சங்களுக்கு மின்னஞ்சல் OTP பயன்படுத்துங்கள்';

  @override
  String get profileSignOutTile => 'வெளியேறு';

  @override
  String get profileSignOutSubtitle =>
      'இந்த சாதனத்திலிருந்து செயலில் உள்ள அணுகலை அகற்றுகிறது';

  @override
  String get profileSignOutDialogTitle => 'வெளியேறவுமா?';

  @override
  String get profileSignOutDialogContent =>
      'இந்த சாதனத்திலிருந்து செயலில் உள்ள கணக்கு அணுகல் அகற்றப்படும். உள்ளூர் விருப்பங்கள் இருக்கும்.';

  @override
  String get profileSignOutConfirm => 'வெளியேறு';

  @override
  String get profileGuestReader => 'விருந்தாளி வாசகர்';

  @override
  String get profileSignInPrompt =>
      'கணக்கு அம்சங்களை ஒத்திசைக்க உள்நுழையுங்கள்.';

  @override
  String get profileNotSelected => 'தேர்ந்தெடுக்கப்படவில்லை';

  @override
  String get profileNoTopics => 'தலைப்புகள் எதுவும் தேர்ந்தெடுக்கப்படவில்லை';

  @override
  String get profileThemeSystem => 'கணினி இயல்புநிலை';

  @override
  String get profileThemeLight => 'வெளிர்';

  @override
  String get profileThemeDark => 'இருண்ட';

  @override
  String get historyPageTitle => 'வாசிப்பு வரலாறு';

  @override
  String get historySignInTitle => 'வரலாற்றை பார்க்க உள்நுழையுங்கள்';

  @override
  String get historySignInMessage =>
      'உள்நுழையும்போது உங்கள் வாசிப்பு வரலாறு ஒத்திசைக்கிறது.';

  @override
  String get historySignInAction => 'உள்நுழைக';

  @override
  String get historyLoadError =>
      'வாசிப்பு வரலாற்றை ஏற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get historyEmptyTitle => 'இன்னும் வாசிப்பு வரலாறு இல்லை';

  @override
  String get historyEmptyMessage => 'நீங்கள் திறந்த கதைகள் இங்கே தோன்றும்.';

  @override
  String get historyExploreAction => 'செய்திகளை ஆராயுங்கள்';

  @override
  String get historyDefaultLabel => 'கதை';

  @override
  String get articleLoadingMessage => 'கதை ஏற்றப்படுகிறது';

  @override
  String get articleSavedSemantic => 'சேமிக்கப்பட்டது';

  @override
  String get articleSaveSemantic => 'சேமி';

  @override
  String get articleMoreActionsSemantic => 'மேலும் கட்டுரை செயல்கள்';

  @override
  String get articleShareSemantic => 'பகிர்';

  @override
  String get articleSourceSemantic => 'ஆதார இணைப்பை திறக்கவும்';

  @override
  String get articleReportSemantic => 'கதையை புகாரளி';

  @override
  String get articleReportDialogTitle => 'கதையை புகாரளி';

  @override
  String get articleReportDialogContent =>
      'ஆசிரியர் குழு இந்த கதையை ஏன் மதிப்பாய்வு செய்ய வேண்டும் என்பதை தேர்ந்தெடுங்கள்.';

  @override
  String get articleReportOptionIncorrect => 'தவறான அல்லது பழைய';

  @override
  String get articleReportOptionHarmful => 'தீங்கான அல்லது தவறான';

  @override
  String articleReportConfirm(String reason) {
    return 'புகார் குறிக்கப்பட்டது: $reason';
  }

  @override
  String get articleOpenSourceTitle => 'வெளிப்புற ஆதாரத்தை திறக்கவுமா?';

  @override
  String articleOpenSourceContent(String host) {
    return 'இது Way2News க்கு வெளியே $host ஐ திறக்கிறது. வெளிப்புற இணைப்புகள் இந்த பயன்பாட்டால் நிர்வகிக்கப்படவில்லை.';
  }

  @override
  String get articleOpenSourceAction => 'ஆதாரத்தை திறக்கவும்';

  @override
  String get articleSourceLinkError => 'ஆதார இணைப்பை திறக்க முடியவில்லை.';

  @override
  String get articleNoConnectionTitle => 'இணைப்பு இல்லை';

  @override
  String get articleServerErrorTitle => 'சேவையக பிழை';

  @override
  String get articleTimeoutTitle => 'கதை நேர வரம்பு கடந்தது';

  @override
  String get articleUnavailableTitle => 'கதை கிடைக்கவில்லை';

  @override
  String get articleUnavailableMessage => 'இந்த கதை இனி கிடைக்கவில்லை.';

  @override
  String get articleBodySemantic => 'கட்டுரை உடல்';

  @override
  String get articleImageSemantic => 'கட்டுரை படம்';

  @override
  String get articleBreakingLabel => 'முக்கிய செய்தி';

  @override
  String get articleMissingBody => 'இந்த கட்டுரைக்கான கதை உரை கிடைக்கவில்லை.';

  @override
  String get articleCloseTooltip => 'கதையை மூடு';

  @override
  String get articleTextSizeTooltip => 'வாசிப்பு உரை அளவு';

  @override
  String get searchPageTitle => 'தேடு';

  @override
  String get searchInputSemantic => 'செய்தி தேடு';

  @override
  String get searchInputHint =>
      'தலைப்புகள், மாவட்டங்கள் அல்லது தலைப்புகளை தேடுங்கள்';

  @override
  String get searchInputSemanticLabel => 'செய்தி தேடல் உள்ளீடு';

  @override
  String get searchTypeHint =>
      'தமிழ், ஆங்கிலம் அல்லது இரண்டிலும் தட்டச்சு செய்யுங்கள்.';

  @override
  String get searchSearchingNow => 'தட்டச்சு செய்யும்போது தேடுகிறது…';

  @override
  String get searchCategoriesTitle => 'வகைகள்';

  @override
  String get searchCategoriesUnavailable => 'வகைகள் இப்போது கிடைக்கவில்லை.';

  @override
  String searchResultsForQuery(String query) {
    return '“$query” தேடுகிறது…';
  }

  @override
  String get searchSuggestionsTitle => 'பரிந்துரைகள்';

  @override
  String searchSuggestionsHint(String query) {
    return '“$query” தேட தேடு அழுத்தவும்.';
  }

  @override
  String get searchRecentTitle => 'சமீபத்திய தேடல்கள்';

  @override
  String get searchNoRecentMessage =>
      'தேடலை பயன்படுத்திய பிறகு உங்கள் தேடல்கள் இங்கே தோன்றும்.';

  @override
  String get searchClearAll => 'அனைத்தையும் அழி';

  @override
  String searchRecentItemSemantic(String query) {
    return 'சமீபத்திய தேடல் $query';
  }

  @override
  String get searchRemoveRecentSemantic => 'சமீபத்திய தேடலை அகற்று';

  @override
  String get searchDistrictTitle => 'மாவட்டம்';

  @override
  String get searchDistrictHint =>
      'இங்கே தேட ஆன்போர்டிங் அல்லது சுயவிவரத்தில் மாவட்டத்தை தேர்ந்தெடுங்கள்.';

  @override
  String get searchResultsUnavailableTitle => 'தேடல் கிடைக்கவில்லை';

  @override
  String get searchResultsUnavailableMessage =>
      'தேடல் முடிவுகளை ஏற்ற முடியவில்லை. தயவுசெய்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String searchNoResultsTitle(String query) {
    return '“$query” க்கு முடிவுகள் இல்லை';
  }

  @override
  String get searchNoResultsMessage =>
      'சிறிய சொற்றொடரை முயற்சிக்கவும், எழுத்துப்பிழையை சரிபார்க்கவும், அல்லது மாவட்டம், வகை அல்லது பரந்த தலைப்பை தேடுங்கள்.';

  @override
  String searchNoResultsSemantic(String query) {
    return '$query க்கு தேடல் முடிவுகள் இல்லை';
  }

  @override
  String get commentInputReplyHint => 'பதில் எழுதுங்கள்…';

  @override
  String get commentInputHint => 'கருத்தை சேர்க்கவும்…';

  @override
  String get commentAddFailed =>
      'கருத்தை சேர்க்க முடியவில்லை. தயவுசெய்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get commentAnonymousAuthor => 'அநாமதேயம்';

  @override
  String get commentAuthorBadge => 'ஆசிரியர்';

  @override
  String get commentModeratedBadge => 'கட்டுப்படுத்தப்பட்டது';

  @override
  String get commentModeratedMessage => 'இந்த கருத்து மதிப்பாய்வில் உள்ளது';

  @override
  String get commentReplyAction => 'பதில்';

  @override
  String commentReplyingTo(String user) {
    return '$user க்கு பதில் சொல்கிறது';
  }

  @override
  String aboutVersionLabel(String version) {
    return 'பதிப்பு $version';
  }

  @override
  String get aboutTagline => 'பிராந்திய செய்திகள், உங்களுக்காக';

  @override
  String get aboutDescription =>
      'Way2News உங்கள் மொழியில், உங்கள் சமூகத்திற்காக நம்பகமான உள்ளூர் மற்றும் பிராந்திய இதழியலை வழங்குகிறது.';

  @override
  String get aboutSupportedLanguages => 'ஆதரிக்கப்படும் மொழிகள்';

  @override
  String aboutCopyright(String year) {
    return '© $year Way2News. அனைத்து உரிமைகளும் பாதுகாக்கப்பட்டவை.';
  }

  @override
  String get settingsClearCacheDialogTitle => 'கேஷை அழி';

  @override
  String get settingsClearCacheDialogMessage =>
      'இது கேஷ் கட்டுரைகள் மற்றும் படங்களை அகற்றும். உங்கள் புக்மார்க்குகள் மற்றும் விருப்பங்கள் பாதிக்கப்படாது.';

  @override
  String get settingsClearCacheAction => 'அழி';

  @override
  String get settingsContactEmailValue => 'Email: support@way2news.com';

  @override
  String get settingsAutoplayTile => 'தானியங்கி-இயக்கம்';

  @override
  String get settingsParentalControlTile => 'பெற்றோர் கட்டுப்பாடு';

  @override
  String get settingsParentalControlDesc =>
      'பெற்றோர் கட்டுப்பாட்டை இயக்கினால் அருவருப்பான உள்ளடக்கம் தடுக்கப்படும்.';

  @override
  String get settingsTermsAndConditions => 'விதிமுறைகள் & நிபந்தனைகள்';

  @override
  String get settingsLearnMore => 'Way2News பற்றி மேலும் அறியுங்கள்';

  @override
  String get settingsAppearanceTitle => 'தோற்றம்';

  @override
  String get settingsAppearanceDescription =>
      'Way2News உங்கள் சாதனத்தில் எப்படி தோற்றமளிக்க வேண்டும் என்பதை தேர்ந்தெடுங்கள்.';

  @override
  String get settingsLanguagePageTitle => 'மொழி';

  @override
  String get settingsLanguageUpdated => 'மொழி புதுப்பிக்கப்பட்டது';

  @override
  String get settingsNotificationInfo =>
      'அறிவிப்புகள் தவறுகின்றன என்று நீங்கள் நினைத்தால், அனைத்து புதுப்பிப்புகளையும் பெற இந்த படிகளை பின்பற்றுங்கள்.';

  @override
  String get settingsNotificationInfoControl =>
      'இந்த பயன்பாட்டு விருப்பத்தை கட்டுப்படுத்துகிறது. கணினி அனுமதி OS ஆல் நிர்வகிக்கப்படுகிறது.';

  @override
  String get settingsClearDataControlInfo =>
      'அழிவுகரமானது: கேஷ் நிலையை அழிக்கிறது, கணக்கு அல்லது விருப்பங்கள் அல்ல';

  @override
  String get settingsPrivacySummary =>
      'தற்போதைய இன்-ஆப் சுருக்கம்; கொள்கை கோரிக்கைகளுக்கு ஆதரவை தொடர்பு கொள்ளுங்கள்';

  @override
  String get settingsSignOutDestructiveInfo =>
      'அழிவுகரமானது: இந்த சாதனத்தில் செயலில் உள்ள அணுகலை அகற்றுகிறது';

  @override
  String get settingsSignOutDialogContent =>
      'இந்த சாதனத்திலிருந்து செயலில் உள்ள கணக்கு அணுகல் அகற்றப்படும். உள்ளூர் விருப்பங்கள் இருக்கும்.';

  @override
  String get settingsClearDataDialogContent =>
      'இது கேஷ் நிலை மற்றும் நினைவகத்தில் உள்ள படங்களை அழிக்கிறது. கணக்கு தரவு மற்றும் விருப்பங்கள் பாதிக்கப்படாது.';

  @override
  String get settingsContactSupportEmail => 'Email support@way2news.com';

  @override
  String get feedShareFailed => 'இந்த கதையை பகிர முடியவில்லை.';

  @override
  String get feedStorySaved => 'கதை சேமிக்கப்பட்டது';

  @override
  String get feedStoryRemoved => 'சேமித்தவற்றிலிருந்து கதை அகற்றப்பட்டது';

  @override
  String get feedSaveError => 'சேமித்த கதையை புதுப்பிக்க முடியவில்லை.';

  @override
  String get feedReactionAdded => 'எதிர்வினை சேர்க்கப்பட்டது';

  @override
  String get feedReactionRemoved => 'எதிர்வினை அகற்றப்பட்டது';

  @override
  String get feedActionClose => 'மூடு';

  @override
  String get feedActionBookmark => 'புக்மார்க்';

  @override
  String get feedActionRemoveBookmark => 'புக்மார்க்கை அகற்று';

  @override
  String get feedActionSaveOffline => 'ஆஃப்லைனில் படிக்க சேமி';

  @override
  String get feedActionRemoveSaved => 'சேமித்தவற்றிலிருந்து அகற்று';

  @override
  String get feedSaveSemantic => 'கதையை சேமி';

  @override
  String get feedRemoveSemantic => 'சேமித்த கதையை அகற்று';

  @override
  String get feedReadMoreLabel => 'மேலும் படிக்கவும்';

  @override
  String get feedReadMoreHint => 'முழு கதைக்கு \'மேலும் படிக்கவும்\' தட்டவும்.';

  @override
  String get feedLoadingSummary => 'கதை சுருக்கம் ஏற்றப்படுகிறது';

  @override
  String feedStoryCount(int current, int total) {
    return 'கதை $total இல் $current. அடுத்த கதைக்கு மேலே ஸ்வைப் செய்யுங்கள்.';
  }

  @override
  String get feedSwipeHint => 'அடுத்த கதைக்கு மேலே ஸ்வைப் செய்யுங்கள்';

  @override
  String get feedGestureCoach =>
      'அடுத்த கதைக்கு மேலே ஸ்வைப் செய்யுங்கள். ஊட்ட கட்டுப்பாடுகளுக்கு மேல் பட்டியை பயன்படுத்துங்கள்.';

  @override
  String feedImageUnavailableFor(String title) {
    return '$title க்கு படம் இல்லை';
  }

  @override
  String feedStoryImageFor(String title) {
    return '$title க்கான கதை படம்';
  }

  @override
  String get feedNoImageLabel => 'படம் எதுவும் இல்லை';

  @override
  String get feedLoadingStory => 'கதை ஏற்றப்படுகிறது';

  @override
  String get feedLoadingStories => 'கதைகள் ஏற்றப்படுகின்றன';

  @override
  String get feedJustNow => 'இப்போதே';

  @override
  String get feedSourceVerified => 'சரிபார்க்கப்பட்ட கதை';

  @override
  String get feedDismissTooltip => 'நிராகரி';

  @override
  String get feedRegenerateSummary => 'சுருக்கத்தை மீண்டும் உருவாக்கு';

  @override
  String get feedBreakingLabel => 'முக்கிய செய்தி';

  @override
  String get feedChangeLanguageSemantic => 'மொழியை மாற்று';

  @override
  String get feedRefreshStoriesSemantic => 'கதைகளை புதுப்பி';

  @override
  String feedAlertsUnreadSemantic(int count) {
    return 'எச்சரிக்கைகள், $count படிக்காதவை';
  }

  @override
  String get feedAlertsSemantic => 'எச்சரிக்கைகள்';

  @override
  String get a11yDismiss => 'நிராகரி';

  @override
  String get a11yLoading => 'ஏற்றுகிறது';

  @override
  String get a11yBookmarkSave => 'புக்மார்க்';

  @override
  String get a11yBookmarkRemove => 'புக்மார்க்கை அகற்று';

  @override
  String get a11yLike => 'விரும்பு';

  @override
  String get a11yUnlike => 'விரும்பவில்லை';

  @override
  String a11yCategoryLabel(String label) {
    return 'வகை: $label';
  }

  @override
  String get a11yVideoUnavailable => 'வீடியோ இல்லை';

  @override
  String get a11yBreakingNewsOpen => 'முக்கிய கதையை திறக்கவும்';

  @override
  String get a11yBreakingNewsDismiss => 'முக்கிய கதையை நிராகரி';

  @override
  String get a11yClearSearch => 'தேடலை அழி';

  @override
  String get a11ySearch => 'தேடு';

  @override
  String get a11yPasswordShow => 'காட்டு';

  @override
  String get a11yPasswordHide => 'மறை';

  @override
  String get a11yButtonLoading => 'ஏற்றுகிறது';

  @override
  String get a11yVerifiedSource => 'சரிபார்க்கப்பட்டது';

  @override
  String a11ySourceMeta(String source) {
    return 'ஆதாரம் $source';
  }

  @override
  String a11yLocationMeta(String location) {
    return 'இடம் $location';
  }

  @override
  String a11yPublishedMeta(String time) {
    return 'வெளியிடப்பட்டது $time';
  }

  @override
  String get a11yCommentShare => 'பகிர்';

  @override
  String get a11yCommentListen => 'கேளுங்கள்';

  @override
  String get a11yCommentMore => 'மேலும்';

  @override
  String get a11yStoryComment => 'கருத்து';

  @override
  String get feedNotInterestedAction => 'ஆர்வமில்லை';

  @override
  String get feedNotInterestedSubtitle => 'இந்த கதையை உங்கள் ஃபீடிலிருந்து மறை';

  @override
  String get feedStoryHidden => 'கதை மறைக்கப்பட்டது';

  @override
  String get a11yNotInterested => 'ஆர்வமில்லை என்று குறிக்கவும்';

  @override
  String get feedMoreActionsSemantic => 'மேலும் செயல்கள்';
}
