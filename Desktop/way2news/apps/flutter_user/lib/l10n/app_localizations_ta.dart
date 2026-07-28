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
  String get loginEmailRequired => 'Email is required';

  @override
  String get loginPhoneNotSupported =>
      'Phone sign-in is not available. Use your account email.';

  @override
  String get loginInvalidEmail => 'Enter a valid email address';

  @override
  String get loginSendFailed =>
      'We could not send a sign-in code. Check the email and try again.';

  @override
  String get loginBodyText =>
      'We ask for your account email to send a one-time sign-in code. It helps protect your saved stories, alerts, and preferences.';

  @override
  String get loginEmailHelperText =>
      'Use the email tied to your Way2News account.';

  @override
  String get loginContractNotice =>
      'This build supports email OTP. Phone-number OTP is not enabled yet.';

  @override
  String get loginContractNoticeSemantic =>
      'Email OTP is supported. Phone-number OTP is not enabled in this build.';

  @override
  String get loginPrivacyLink => 'privacy controls';

  @override
  String get loginAboutLink => 'app information';

  @override
  String get loginConsentPrefix =>
      'By continuing, you agree to receive a one-time sign-in code. See ';

  @override
  String get loginConsentSuffix => '.';

  @override
  String get otpHeading => 'Enter the 6-digit code';

  @override
  String otpSentToEmail(String email) {
    return 'Sent to $email';
  }

  @override
  String get otpFieldLabel => 'One-time code';

  @override
  String get otpFieldHint => '6 digits';

  @override
  String get otpExpiredPrimary => 'Request a new code';

  @override
  String get otpVerifyPrimary => 'Verify';

  @override
  String get otpSendingLabel => 'Sending…';

  @override
  String otpResendInLabel(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get otpResendLabel => 'Resend code';

  @override
  String get otpCodeHint =>
      'If the code is not in your inbox, check spam or request a new code after the countdown. We never ask for your password here.';

  @override
  String get otpCodeExpiredStatus => 'Code expired';

  @override
  String otpExpiresInStatus(String time) {
    return 'Expires in $time';
  }

  @override
  String otpResendAvailableInStatus(int seconds) {
    return 'Resend available in ${seconds}s';
  }

  @override
  String get otpResendAvailableStatus => 'Resend available now';

  @override
  String otpAttemptsStatus(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString attempts used',
      one: '$countString attempt used',
      zero: 'No attempts yet',
    );
    return '$_temp0';
  }

  @override
  String get otpCodeExpiredError =>
      'This code expired. Request a new code to continue.';

  @override
  String get otpCodeLengthError => 'Enter the 6-digit code';

  @override
  String get otpCodeInvalidError =>
      'That code did not work. Check the latest code and try again.';

  @override
  String get otpResendFailed =>
      'We could not resend the code. Keep this email and try again.';

  @override
  String get routerResignIn => 'Please sign in again to receive a new code.';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get navHomeTab => 'Home tab';

  @override
  String get navSearchTab => 'Search tab';

  @override
  String get navAlertsTab => 'Alerts tab';

  @override
  String get navSavedTab => 'Saved stories tab';

  @override
  String get navProfileTab => 'Profile tab';

  @override
  String navAlertsUnread(int count) {
    return 'Alerts tab, $count unread';
  }

  @override
  String get offlineBannerMessage => 'Offline — showing available stories';

  @override
  String get offlineBannerSemantic => 'Offline. Showing available stories.';

  @override
  String get feedNoStoriesTitle => 'No stories yet';

  @override
  String get feedNoStoriesMessage =>
      'There are no stories for this feed right now. Refresh or try another topic.';

  @override
  String get feedRefreshAction => 'Refresh';

  @override
  String get feedRetryAction => 'Retry';

  @override
  String get feedOfflineTitle => 'You are offline';

  @override
  String get feedOfflineMessage =>
      'Connect to the internet to load the latest stories. Cached stories will appear here when available.';

  @override
  String get feedTimeoutTitle => 'The feed timed out';

  @override
  String get feedTimeoutMessage =>
      'The API did not respond in time. We are not showing demo stories as live news.';

  @override
  String get feedServerErrorTitle => 'News service unavailable';

  @override
  String get feedServerErrorMessage =>
      'The server returned an error. Try again in a moment.';

  @override
  String get feedErrorTitle => 'Could not load stories';

  @override
  String get feedOfflineCacheNote =>
      'Offline cache or sample content is clearly marked.';

  @override
  String get feedApiTimeoutNote => 'API timeout — showing sample stories';

  @override
  String get feedServerUnavailableNote =>
      'Server unavailable — showing marked sample stories only.';

  @override
  String get feedApiUnavailableNote =>
      'API unavailable — showing marked sample stories only.';

  @override
  String get emptyBookmarksTitle => 'No saved stories';

  @override
  String get emptyBookmarksMessage =>
      'Bookmark stories to find them here later.';

  @override
  String get emptySearchTitle => 'No results found';

  @override
  String emptySearchQueryMessage(String query) {
    return 'Nothing matched “$query”. Try different keywords.';
  }

  @override
  String get emptySearchDefaultMessage =>
      'Try searching for topics, places, or reporters.';

  @override
  String get emptyNotificationsTitle => 'All caught up';

  @override
  String get emptyNotificationsMessage => 'You have no new notifications.';

  @override
  String get emptyFeedTitle => 'No stories yet';

  @override
  String get emptyFeedMessage => 'Pull down to refresh or check back soon.';

  @override
  String get emptyCommentsTitle => 'Start the conversation';

  @override
  String get emptyCommentsMessage => 'Be the first to share your thoughts.';

  @override
  String get exploreNewsAction => 'Explore news';

  @override
  String get addCommentAction => 'Add comment';

  @override
  String get bookmarksPageTitle => 'Saved Stories';

  @override
  String get bookmarksLoadingMessage => 'Loading saved stories';

  @override
  String get bookmarksEmptyTitle => 'No saved stories';

  @override
  String get bookmarksEmptyMessage =>
      'Save stories to build a reading list. Offline reading appears only for stories with a cached copy.';

  @override
  String get bookmarksBrowseNews => 'Browse news';

  @override
  String get bookmarksMissingTitle => 'Saved stories unavailable';

  @override
  String get bookmarksMissingMessage =>
      'Some saved stories may have expired or been removed. They are no longer available from the current content source.';

  @override
  String get bookmarksRefreshAction => 'Refresh';

  @override
  String get bookmarksErrorTitle => 'Saved stories unavailable';

  @override
  String get bookmarksErrorMessage =>
      'We could not load saved stories. Please try again.';

  @override
  String get bookmarksRemovedMessage => 'Removed from Saved';

  @override
  String get bookmarksUndoAction => 'Undo';

  @override
  String get bookmarksSyncingMessage => 'Syncing saved stories';

  @override
  String get bookmarksRetryMessage =>
      'Try again to refresh saved story details.';

  @override
  String get bookmarksSavedStorySemantic => 'Saved story';

  @override
  String get bookmarksRemoveSemantic => 'Remove from Saved';

  @override
  String get notificationsPageTitle => 'Alerts';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsSignInTitle => 'Sign in for alerts';

  @override
  String get notificationsSignInMessage =>
      'Breaking news and digests are available after you sign in.';

  @override
  String get notificationsSignInAction => 'Sign in';

  @override
  String get notificationsLoadingMessage => 'Loading alerts';

  @override
  String get notificationsErrorTitle => 'Alerts unavailable';

  @override
  String get notificationsEmptyTitle => 'No alerts yet';

  @override
  String get notificationsEmptyMessage =>
      'Breaking news and story updates will appear here after they are sent.';

  @override
  String get notificationsBrowseAction => 'Browse news';

  @override
  String get notificationsUnreadSemantic => 'Unread alert';

  @override
  String get notificationsReadSemantic => 'Read alert';

  @override
  String get notificationsOpensSemantic => 'Opens story';

  @override
  String get notificationsMarkReadSemantic => 'Mark alert as read';

  @override
  String get notificationsTodayLabel => 'Today';

  @override
  String get notificationsYesterdayLabel => 'Yesterday';

  @override
  String get notificationsUnreadFilter => 'Unread';

  @override
  String get notificationsRetrySyncAction => 'Retry read sync';

  @override
  String get notificationsReadSyncUnavailable => 'Read sync unavailable';

  @override
  String get notificationsSyncingRead => 'Syncing read state';

  @override
  String get profilePageTitle => 'Profile';

  @override
  String get profileSettingsSemantic => 'Settings';

  @override
  String get profileNewsPreferences => 'News preferences';

  @override
  String get profileLanguageTile => 'Language';

  @override
  String get profileDistrictTile => 'District';

  @override
  String get profileInterestsTile => 'Interests';

  @override
  String get profileNotificationsTile => 'Notifications';

  @override
  String get profileAlertsTile => 'Alert preference';

  @override
  String get profileAlertsEnabled => 'Alerts enabled in this app';

  @override
  String get profileAlertsDisabled => 'Alerts disabled in this app';

  @override
  String get profileAppearanceTile => 'Appearance';

  @override
  String get profileThemeTile => 'Theme';

  @override
  String get profilePrivacySection => 'Privacy and help';

  @override
  String get profilePrivacyTile => 'Privacy controls';

  @override
  String get profilePrivacySubtitle =>
      'Current app controls and support contact';

  @override
  String get profileHelpTile => 'Help';

  @override
  String get profileHelpSubtitle => 'Contact support or review app information';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileSignInTile => 'Sign in';

  @override
  String get profileSignInSubtitle =>
      'Use email OTP for saved account features';

  @override
  String get profileSignOutTile => 'Sign out';

  @override
  String get profileSignOutSubtitle => 'Removes active access on this device';

  @override
  String get profileSignOutDialogTitle => 'Sign out?';

  @override
  String get profileSignOutDialogContent =>
      'This removes active account access from this device. Local preferences remain.';

  @override
  String get profileSignOutConfirm => 'Sign out';

  @override
  String get profileGuestReader => 'Guest reader';

  @override
  String get profileSignInPrompt => 'Sign in to sync account features.';

  @override
  String get profileNotSelected => 'Not selected';

  @override
  String get profileNoTopics => 'No topics selected';

  @override
  String get profileThemeSystem => 'System default';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get historyPageTitle => 'Reading history';

  @override
  String get historySignInTitle => 'Sign in to view history';

  @override
  String get historySignInMessage =>
      'Your reading history syncs when you sign in.';

  @override
  String get historySignInAction => 'Sign in';

  @override
  String get historyLoadError => 'Could not load reading history. Try again.';

  @override
  String get historyEmptyTitle => 'No reading history yet';

  @override
  String get historyEmptyMessage => 'Stories you open will show up here.';

  @override
  String get historyExploreAction => 'Explore news';

  @override
  String get historyDefaultLabel => 'Story';

  @override
  String get articleLoadingMessage => 'Loading story';

  @override
  String get articleSavedSemantic => 'Saved';

  @override
  String get articleSaveSemantic => 'Save';

  @override
  String get articleMoreActionsSemantic => 'More article actions';

  @override
  String get articleShareSemantic => 'Share';

  @override
  String get articleSourceSemantic => 'Open source link';

  @override
  String get articleReportSemantic => 'Report story';

  @override
  String get articleReportDialogTitle => 'Report story';

  @override
  String get articleReportDialogContent =>
      'Choose why this story should be reviewed by the editorial team.';

  @override
  String get articleReportOptionIncorrect => 'Incorrect or outdated';

  @override
  String get articleReportOptionHarmful => 'Harmful or misleading';

  @override
  String articleReportConfirm(String reason) {
    return 'Report noted: $reason';
  }

  @override
  String get articleOpenSourceTitle => 'Open external source?';

  @override
  String articleOpenSourceContent(String host) {
    return 'This opens $host outside Way2News. External links are not managed by this app.';
  }

  @override
  String get articleOpenSourceAction => 'Open source';

  @override
  String get articleSourceLinkError => 'Could not open the source link.';

  @override
  String get articleNoConnectionTitle => 'No connection';

  @override
  String get articleServerErrorTitle => 'Server error';

  @override
  String get articleTimeoutTitle => 'Story timed out';

  @override
  String get articleUnavailableTitle => 'Story unavailable';

  @override
  String get articleUnavailableMessage => 'This story isn’t available anymore.';

  @override
  String get articleBodySemantic => 'Article body';

  @override
  String get articleImageSemantic => 'Article image';

  @override
  String get articleBreakingLabel => 'Breaking';

  @override
  String get articleMissingBody =>
      'Story text is unavailable for this article.';

  @override
  String get articleCloseTooltip => 'Close story';

  @override
  String get articleTextSizeTooltip => 'Reading text size';

  @override
  String get searchPageTitle => 'Search';

  @override
  String get searchInputSemantic => 'Search news';

  @override
  String get searchInputHint => 'Search topics, districts, or headlines';

  @override
  String get searchInputSemanticLabel => 'Search news input';

  @override
  String get searchTypeHint => 'Type in English, Telugu, or both.';

  @override
  String get searchSearchingNow => 'Searching as you type…';

  @override
  String get searchCategoriesTitle => 'Categories';

  @override
  String get searchCategoriesUnavailable =>
      'Categories are unavailable right now.';

  @override
  String searchResultsForQuery(String query) {
    return 'Searching for “$query”…';
  }

  @override
  String get searchSuggestionsTitle => 'Suggestions';

  @override
  String searchSuggestionsHint(String query) {
    return 'Press Search to look for “$query”.';
  }

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchNoRecentMessage =>
      'Your searches will appear here after you use Search.';

  @override
  String get searchClearAll => 'Clear all';

  @override
  String searchRecentItemSemantic(String query) {
    return 'Recent search $query';
  }

  @override
  String get searchRemoveRecentSemantic => 'Remove recent search';

  @override
  String get searchDistrictTitle => 'District';

  @override
  String get searchDistrictHint =>
      'Choose a district in onboarding or profile to search it here.';

  @override
  String get searchResultsUnavailableTitle => 'Search unavailable';

  @override
  String get searchResultsUnavailableMessage =>
      'We could not load search results. Please try again.';

  @override
  String searchNoResultsTitle(String query) {
    return 'No results for “$query”';
  }

  @override
  String get searchNoResultsMessage =>
      'Try a shorter phrase, check spelling, or search for a district, category, or broader topic.';

  @override
  String searchNoResultsSemantic(String query) {
    return 'No search results for $query';
  }

  @override
  String get commentInputReplyHint => 'Write a reply…';

  @override
  String get commentInputHint => 'Add a comment…';

  @override
  String get commentAddFailed => 'Failed to add comment. Please try again.';

  @override
  String get commentAnonymousAuthor => 'Anonymous';

  @override
  String get commentAuthorBadge => 'Author';

  @override
  String get commentModeratedBadge => 'Moderated';

  @override
  String get commentModeratedMessage => 'This comment is under review';

  @override
  String get commentReplyAction => 'Reply';

  @override
  String commentReplyingTo(String user) {
    return 'Replying to $user';
  }

  @override
  String aboutVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aboutTagline => 'Regional news, built for you';

  @override
  String get aboutDescription =>
      'Way2News delivers trusted local and regional journalism in your language, for your community.';

  @override
  String get aboutSupportedLanguages => 'Supported languages';

  @override
  String aboutCopyright(String year) {
    return '© $year Way2News. All rights reserved.';
  }

  @override
  String get settingsClearCacheDialogTitle => 'Clear Cache';

  @override
  String get settingsClearCacheDialogMessage =>
      'This will remove cached articles and images. Your bookmarks and preferences will be kept.';

  @override
  String get settingsClearCacheAction => 'Clear';

  @override
  String get settingsContactEmailValue => 'Email: support@way2news.com';

  @override
  String get settingsAutoplayTile => 'Auto-play';

  @override
  String get settingsParentalControlTile => 'Parental Control';

  @override
  String get settingsParentalControlDesc =>
      'Enabling parental controls blocks abusive content from your view.';

  @override
  String get settingsTermsAndConditions => 'Terms & Conditions';

  @override
  String get settingsLearnMore => 'Learn more about Way2News';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsAppearanceDescription =>
      'Choose how Way2News looks on your device.';

  @override
  String get settingsLanguagePageTitle => 'Language';

  @override
  String get settingsLanguageUpdated => 'Language updated';

  @override
  String get settingsNotificationInfo =>
      'If you think you are missing notifications, follow these steps to receive all updates instantly.';

  @override
  String get settingsNotificationInfoControl =>
      'Controls this app preference. System permission is managed by the OS.';

  @override
  String get settingsClearDataControlInfo =>
      'Destructive: clears cache status, not account or preferences';

  @override
  String get settingsPrivacySummary =>
      'Current in-app summary; contact support for policy requests';

  @override
  String get settingsSignOutDestructiveInfo =>
      'Destructive: removes active access on this device';

  @override
  String get settingsSignOutDialogContent =>
      'This removes active account access from this device. Local preferences remain.';

  @override
  String get settingsClearDataDialogContent =>
      'This clears cache status and in-memory images. Account data and preferences are not affected.';

  @override
  String get settingsContactSupportEmail => 'Email support@way2news.com';

  @override
  String get feedShareFailed => 'Could not share this story.';

  @override
  String get feedStorySaved => 'Story saved';

  @override
  String get feedStoryRemoved => 'Story removed from Saved';

  @override
  String get feedSaveError => 'Could not update saved story.';

  @override
  String get feedReactionAdded => 'Reaction added';

  @override
  String get feedReactionRemoved => 'Reaction removed';

  @override
  String get feedActionClose => 'Close';

  @override
  String get feedActionBookmark => 'Bookmark';

  @override
  String get feedActionRemoveBookmark => 'Remove Bookmark';

  @override
  String get feedActionSaveOffline => 'Save to read offline';

  @override
  String get feedActionRemoveSaved => 'Remove from saved';

  @override
  String get feedSaveSemantic => 'Save story';

  @override
  String get feedRemoveSemantic => 'Remove saved story';

  @override
  String get feedReadMoreLabel => 'Read more';

  @override
  String get feedReadMoreHint => 'Tap Read more for the full story.';

  @override
  String get feedLoadingSummary => 'Loading story summary';

  @override
  String feedStoryCount(int current, int total) {
    return 'Story $current of $total. Swipe up for next story.';
  }

  @override
  String get feedSwipeHint => 'Swipe up for next story';

  @override
  String get feedGestureCoach =>
      'Swipe up for the next story. Use the top bar for feed controls.';

  @override
  String feedImageUnavailableFor(String title) {
    return 'Image unavailable for $title';
  }

  @override
  String feedStoryImageFor(String title) {
    return 'Story image for $title';
  }

  @override
  String get feedNoImageLabel => 'No image available';

  @override
  String get feedLoadingStory => 'Loading story';

  @override
  String get feedLoadingStories => 'Loading stories';

  @override
  String get feedJustNow => 'Just now';

  @override
  String get feedSourceVerified => 'Verified story';

  @override
  String get feedDismissTooltip => 'Dismiss';

  @override
  String get feedRegenerateSummary => 'Regenerate summary';

  @override
  String get feedBreakingLabel => 'Breaking';

  @override
  String get feedChangeLanguageSemantic => 'Change language';

  @override
  String get feedRefreshStoriesSemantic => 'Refresh stories';

  @override
  String feedAlertsUnreadSemantic(int count) {
    return 'Alerts, $count unread';
  }

  @override
  String get feedAlertsSemantic => 'Alerts';

  @override
  String get a11yDismiss => 'Dismiss';

  @override
  String get a11yLoading => 'Loading';

  @override
  String get a11yBookmarkSave => 'Bookmark';

  @override
  String get a11yBookmarkRemove => 'Remove bookmark';

  @override
  String get a11yLike => 'Like';

  @override
  String get a11yUnlike => 'Unlike';

  @override
  String a11yCategoryLabel(String label) {
    return 'Category: $label';
  }

  @override
  String get a11yVideoUnavailable => 'Video unavailable';

  @override
  String get a11yBreakingNewsOpen => 'Open breaking story';

  @override
  String get a11yBreakingNewsDismiss => 'Dismiss breaking story';

  @override
  String get a11yClearSearch => 'Clear search';

  @override
  String get a11ySearch => 'Search';

  @override
  String get a11yPasswordShow => 'Show';

  @override
  String get a11yPasswordHide => 'Hide';

  @override
  String get a11yButtonLoading => 'Loading';

  @override
  String get a11yVerifiedSource => 'Verified';

  @override
  String a11ySourceMeta(String source) {
    return 'Source $source';
  }

  @override
  String a11yLocationMeta(String location) {
    return 'Location $location';
  }

  @override
  String a11yPublishedMeta(String time) {
    return 'Published $time';
  }

  @override
  String get a11yCommentShare => 'Share';

  @override
  String get a11yCommentListen => 'Listen';

  @override
  String get a11yCommentMore => 'More';

  @override
  String get a11yStoryComment => 'Comment';
}
