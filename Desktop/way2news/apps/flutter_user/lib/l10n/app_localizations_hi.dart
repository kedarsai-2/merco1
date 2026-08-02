// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'वे2न्यूज़';

  @override
  String get splashTagline => 'आपके शहर की खबर, आपके साथ';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get continueBtn => 'जारी रखें';

  @override
  String get skip => 'छोड़ें';

  @override
  String get next => 'आगे';

  @override
  String get done => 'हो गया';

  @override
  String get save => 'सेव करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'हटाएं';

  @override
  String get edit => 'संपादित करें';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get search => 'खोजें';

  @override
  String get searchHint => 'खबर, विषय, शहर खोजें...';

  @override
  String get noResults => 'कोई परिणाम नहीं मिला';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get breaking => 'ब्रेकिंग';

  @override
  String get trending => 'ट्रेंडिंग';

  @override
  String get forYou => 'आपके लिए';

  @override
  String get latestNews => 'ताज़ा खबरें';

  @override
  String get categories => 'श्रेणियाँ';

  @override
  String get localNews => 'स्थानीय खबरें';

  @override
  String get politics => 'राजनीति';

  @override
  String get sports => 'खेल';

  @override
  String get business => 'व्यापार';

  @override
  String get technology => 'तकनीक';

  @override
  String get entertainment => 'मनोरंजन';

  @override
  String get health => 'स्वास्थ्य';

  @override
  String get science => 'विज्ञान';

  @override
  String get home => 'होम';

  @override
  String get bookmarks => 'बुकमार्क';

  @override
  String get notifications => 'सूचनाएं';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get darkMode => 'डार्क मोड';

  @override
  String get lightMode => 'लाइट मोड';

  @override
  String get systemMode => 'सिस्टम';

  @override
  String get language => 'भाषा';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get termsOfService => 'सेवा की शर्तें';

  @override
  String get about => 'हमारे बारे में';

  @override
  String get version => 'संस्करण';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get login => 'लॉग इन';

  @override
  String get register => 'रजिस्टर करें';

  @override
  String get email => 'ईमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get confirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get dontHaveAccount => 'खाता नहीं है?';

  @override
  String get alreadyHaveAccount => 'पहले से खाता है?';

  @override
  String get signUp => 'साइन अप';

  @override
  String get signIn => 'साइन इन';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get phone => 'फ़ोन नंबर';

  @override
  String get otpVerification => 'OTP सत्यापन';

  @override
  String otpSentTo(String phone) {
    return 'हमने $phone पर कोड भेजा है';
  }

  @override
  String get resendOtp => 'OTP पुनः भेजें';

  @override
  String resendOtpIn(int seconds) {
    return '$seconds सेकंड में पुनः भेजें';
  }

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get share => 'शेयर करें';

  @override
  String get bookmark => 'बुकमार्क करें';

  @override
  String get bookmarked => 'बुकमार्क किया';

  @override
  String get like => 'पसंद करें';

  @override
  String get liked => 'पसंद किया';

  @override
  String get comment => 'टिप्पणी';

  @override
  String get comments => 'टिप्पणियाँ';

  @override
  String get writeComment => 'टिप्पणी लिखें...';

  @override
  String get postComment => 'पोस्ट करें';

  @override
  String get readMore => 'और पढ़ें';

  @override
  String readTime(int min) {
    return '$min मिनट पढ़ने का समय';
  }

  @override
  String views(int count) {
    return '$count बार देखा गया';
  }

  @override
  String publishedAt(String time) {
    return '$time को प्रकाशित';
  }

  @override
  String byAuthor(String author) {
    return '$author द्वारा';
  }

  @override
  String get savedArticles => 'सेव की गई खबरें';

  @override
  String get readingHistory => 'पढ़ने का इतिहास';

  @override
  String get clearHistory => 'इतिहास साफ़ करें';

  @override
  String get noBookmarks => 'कोई सेव की गई खबर नहीं';

  @override
  String get noBookmarksHint => 'किसी भी खबर पर बुकमार्क आइकन टैप करें';

  @override
  String get noNotifications => 'कोई सूचना नहीं';

  @override
  String get noNotificationsHint => 'ब्रेकिंग न्यूज़ यहाँ दिखेगा';

  @override
  String get offline => 'आप ऑफ़लाइन हैं';

  @override
  String get offlineHint => 'कनेक्शन जाँचें और फिर कोशिश करें';

  @override
  String get error => 'कुछ गलत हो गया';

  @override
  String get errorHint => 'कृपया फिर कोशिश करें';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get noInternet => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get premium => 'प्रीमियम';

  @override
  String get subscribeNow => 'अभी सदस्यता लें';

  @override
  String get aiSummary => 'AI सारांश';

  @override
  String get factChecked => 'तथ्य-जाँचित';

  @override
  String get relatedStories => 'संबंधित खबरें';

  @override
  String moreFrom(String publisher) {
    return '$publisher से और';
  }

  @override
  String get selectRegion => 'अपना क्षेत्र चुनें';

  @override
  String get selectRegionHint =>
      'स्थानीय खबरों के लिए अपना शहर या क्षेत्र चुनें';

  @override
  String get selectInterests => 'अपनी रुचियाँ चुनें';

  @override
  String get selectInterestsHint => 'इस डिवाइस पर सहेजने के लिए विषय चुनें';

  @override
  String get welcomeBack => 'वापसी पर स्वागत है!';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get notificationPermission => 'अपडेटेड रहें';

  @override
  String get notificationPermissionHint =>
      'ब्रेकिंग न्यूज़ और आपके लिए महत्वपूर्ण खबरों की सूचना पाएं';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get dontAllow => 'अनुमति न दें';

  @override
  String get newsTab => 'न्यूज़';

  @override
  String get readLater => 'बाद में पढ़ें';

  @override
  String get liveNow => 'लाइव';

  @override
  String readersNow(String count) {
    return '$count लोग अभी पढ़ रहे हैं';
  }

  @override
  String secondsAgo(int count) {
    return '$count सेकंड पहले';
  }

  @override
  String minutesAgo(int count) {
    return '$count मिनट पहले';
  }

  @override
  String hoursAgo(int count) {
    return '$count घंटे पहले';
  }

  @override
  String daysAgo(int count) {
    return '$count दिन पहले';
  }

  @override
  String pageOfPages(int current, int total) {
    return '$total में से $current पृष्ठ';
  }

  @override
  String get reload => 'रीलोड';

  @override
  String get enterName => 'अपना नाम बताएं';

  @override
  String get telugu => 'हिन्दी';

  @override
  String get locationLabel => 'स्थान';

  @override
  String get changeDistrict => 'बदलें';

  @override
  String get factCheck => 'फैक्ट चेक';

  @override
  String get checkNow => 'जाँचें';

  @override
  String get referral => 'रेफरल';

  @override
  String get referNow => 'रेफर करें';

  @override
  String get feedVideos => 'फीड वीडियो';

  @override
  String get exclusives => 'एक्सक्लूसिव';

  @override
  String get myStamp => 'मेरा स्टैम्प';

  @override
  String get contactUs => 'संपर्क करें';

  @override
  String appVersion(String version) {
    return 'ऐप संस्करण $version';
  }

  @override
  String get notificationsOn => 'सूचनाएं';

  @override
  String get notificationsOff => 'सूचनाएं';

  @override
  String get videoAutoplay => 'वीडियो ऑटोप्ले';

  @override
  String get nightMode => 'नाइट मोड';

  @override
  String get locationSharing => 'लोकेशन शेयरिंग';

  @override
  String get parentalControl => 'पैरेंटल कंट्रोल';

  @override
  String get parentalControlDesc => 'वयस्क सामग्री सीमित करें';

  @override
  String get bookmarkOption => 'बुकमार्क';

  @override
  String get clearCache => 'कैश साफ़ करें';

  @override
  String get aboutUs => 'हमारे बारे में';

  @override
  String get contactUsSettings => 'संपर्क करें';

  @override
  String get yourSkyStar => 'राशिफल';

  @override
  String get feedback => 'प्रतिक्रिया';

  @override
  String get on => 'चालू';

  @override
  String get off => 'बंद';

  @override
  String get districtChilakaluripet => 'चिलकलूरीपेट';

  @override
  String unreadComments(int count) {
    return '$count अब तक की टिप्पणियाँ';
  }

  @override
  String get selectCategory => 'श्रेणी चुनें';

  @override
  String get selectDistrict => 'जिला चुनें';

  @override
  String get allNews => 'सभी न्यूज़';

  @override
  String readLaterTabBadge(int count) {
    return '$count बाद में पढ़ें';
  }

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsSectionProfile => 'प्रोफ़ाइल';

  @override
  String get settingsSectionNewsPreferences => 'समाचार प्राथमिकताएं';

  @override
  String get settingsTileLanguage => 'भाषा';

  @override
  String get settingsTileDistrict => 'जिला';

  @override
  String get settingsTileInterests => 'रुचियां';

  @override
  String get settingsSectionNotifications => 'सूचनाएं';

  @override
  String get settingsTileAlerts => 'अलर्ट';

  @override
  String get settingsSectionAppearance => 'रूप';

  @override
  String get settingsTileTheme => 'थीम';

  @override
  String get settingsSectionPrivacy => 'गोपनीयता';

  @override
  String get settingsTilePrivacyControls => 'गोपनीयता नियंत्रण';

  @override
  String get settingsTileClearData => 'अस्थायी डेटा साफ करें';

  @override
  String get settingsSectionHelp => 'सहायता';

  @override
  String get settingsTileContactSupport => 'सहायता से संपर्क करें';

  @override
  String get settingsTileAbout => 'NexVaani के बारे में';

  @override
  String get settingsTileAboutSubtitle => 'ऐप संस्करण और समर्थित भाषाएं';

  @override
  String get settingsSectionAccount => 'खाता';

  @override
  String get settingsTileSignOut => 'साइन आउट';

  @override
  String get settingsTileSignIn => 'साइन इन';

  @override
  String get settingsTileSignInSubtitle =>
      'खाता सुविधाओं के लिए ईमेल OTP का उपयोग करें';

  @override
  String get settingsClearDataTitle => 'अस्थायी डेटा साफ करें?';

  @override
  String get settingsClearDataSuccess => 'अस्थायी डेटा साफ हो गया';

  @override
  String get settingsSignOutTitle => 'साइन आउट करें?';

  @override
  String get settingsDistrictTitle => 'जिला';

  @override
  String get settingsInterestsTitle => 'रुचियां';

  @override
  String get settingsVersionUnavailable => 'संस्करण अनुपलब्ध';

  @override
  String settingsVersionFormat(String version, String build) {
    return 'संस्करण $version ($build)';
  }

  @override
  String get settingsSignedIn => 'साइन इन हो गया';

  @override
  String get settingsGuestReader => 'अतिथि पाठक';

  @override
  String get settingsGuestSubtitle => 'ईमेल OTP से साइन इन करें';

  @override
  String get settingsEmailUnavailable => 'खाता ईमेल अनुपलब्ध';

  @override
  String get settingsThemeSystem => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get settingsThemeLight => 'हल्का';

  @override
  String get settingsThemeDark => 'गहरा';

  @override
  String get settingsDistrictNotSelected => 'चुना नहीं गया';

  @override
  String get settingsInterestsNone => 'कोई विषय नहीं चुना गया';

  @override
  String get settingsDistrictHint =>
      'एक जिला चुनें। यह प्राथमिकता इस डिवाइस पर सहेजी जाती है।';

  @override
  String settingsInterestsCountHint(int count) {
    return '$count चुना गया। अधिकतम 8 विषय चुनें; ये स्थानीय रूप से सहेजे जाते हैं।';
  }

  @override
  String get settingsDistrictUpdated => 'जिला अपडेट हो गया';

  @override
  String get settingsInterestsMaxWarning => 'आप अधिकतम 8 रुचियां चुन सकते हैं';

  @override
  String get commentsTitle => 'टिप्पणियां';

  @override
  String get commentsAddComment => 'टिप्पणी जोड़ें';

  @override
  String get commentsPostComment => 'टिप्पणी पोस्ट करें';

  @override
  String get commentsReportComment => 'टिप्पणी रिपोर्ट करें';

  @override
  String get commentsReportConfirm =>
      'क्या आप इस टिप्पणी को रिपोर्ट करना चाहते हैं?';

  @override
  String get commentsReported => 'टिप्पणी सफलतापूर्वक रिपोर्ट की गई';

  @override
  String get commentsReport => 'रिपोर्ट';

  @override
  String get commentsBeFirst => 'पहली टिप्पणी करें।';

  @override
  String get commentsReply => 'जवाब दें';

  @override
  String get commentsAdded => 'टिप्पणी सफलतापूर्वक जोड़ी गई';

  @override
  String get loginTitle => 'साइन इन';

  @override
  String get loginEmailLabel => 'खाता ईमेल';

  @override
  String get loginSendCode => 'कोड भेजें';

  @override
  String get loginContinueGuest => 'अतिथि के रूप में जारी रखें';

  @override
  String get loginSignInSafely => 'सुरक्षित साइन इन';

  @override
  String get loginEmailHint => 'name@example.com';

  @override
  String get loginAccountEmailSemantics => 'साइन इन के लिए खाता ईमेल';

  @override
  String get otpVerifyCode => 'कोड सत्यापित करें';

  @override
  String get otpUseDifferentEmail => 'अलग ईमेल का उपयोग करें';

  @override
  String get homeSignIn => 'साइन इन';

  @override
  String get homeCouldNotLoadSaved => 'सहेजी गई खबरें लोड नहीं हो सकीं';

  @override
  String get homeRetry => 'पुनः प्रयास करें';

  @override
  String get privacyTitle => 'गोपनीयता';

  @override
  String get privacyDataWeCollect => 'हम जो डेटा एकत्र करते हैं';

  @override
  String get privacyYourControls => 'आपके नियंत्रण';

  @override
  String get privacyServiceOperation => 'सेवा संचालन';

  @override
  String get aboutTitle => 'के बारे में';

  @override
  String get loginEmailRequired => 'ईमेल आवश्यक है';

  @override
  String get loginPhoneNotSupported =>
      'फ़ोन साइन-इन उपलब्ध नहीं है। अपना खाता ईमेल उपयोग करें।';

  @override
  String get loginInvalidEmail => 'मान्य ईमेल पता दर्ज करें';

  @override
  String get loginSendFailed =>
      'साइन-इन कोड नहीं भेजा जा सका। ईमेल जाँचें और फिर कोशिश करें।';

  @override
  String get loginBodyText =>
      'एक बार का साइन-इन कोड भेजने के लिए हम आपका ईमेल माँगते हैं। इससे आपकी सहेजी गई खबरें, अलर्ट और प्राथमिकताएँ सुरक्षित रहती हैं।';

  @override
  String get loginEmailHelperText =>
      'अपने NexVaani खाते से जुड़ा ईमेल उपयोग करें।';

  @override
  String get loginContractNotice =>
      'यह बिल्ड ईमेल OTP का समर्थन करता है। फ़ोन-नंबर OTP अभी उपलब्ध नहीं है।';

  @override
  String get loginContractNoticeSemantic =>
      'ईमेल OTP समर्थित है। फ़ोन-नंबर OTP इस बिल्ड में उपलब्ध नहीं है।';

  @override
  String get loginPrivacyLink => 'गोपनीयता नियंत्रण';

  @override
  String get loginAboutLink => 'ऐप जानकारी';

  @override
  String get loginConsentPrefix =>
      'जारी रखने पर आप एक बार का साइन-इन कोड प्राप्त करने के लिए सहमत होते हैं। देखें ';

  @override
  String get loginConsentSuffix => '।';

  @override
  String get otpHeading => '6-अंकीय कोड दर्ज करें';

  @override
  String otpSentToEmail(String email) {
    return '$email पर भेजा गया';
  }

  @override
  String get otpFieldLabel => 'एक बार का कोड';

  @override
  String get otpFieldHint => '6 अंक';

  @override
  String get otpExpiredPrimary => 'नया कोड माँगें';

  @override
  String get otpVerifyPrimary => 'सत्यापित करें';

  @override
  String get otpSendingLabel => 'भेजा जा रहा है…';

  @override
  String otpResendInLabel(int seconds) {
    return '${seconds}s में पुनः भेजें';
  }

  @override
  String get otpResendLabel => 'कोड पुनः भेजें';

  @override
  String get otpCodeHint =>
      'यदि कोड इनबॉक्स में नहीं है, स्पैम जाँचें या काउंटडाउन के बाद नया कोड माँगें। हम यहाँ पासवर्ड नहीं माँगते।';

  @override
  String get otpCodeExpiredStatus => 'कोड समाप्त हो गया';

  @override
  String otpExpiresInStatus(String time) {
    return '$time में समाप्त होगा';
  }

  @override
  String otpResendAvailableInStatus(int seconds) {
    return '${seconds}s में पुनः भेजें';
  }

  @override
  String get otpResendAvailableStatus => 'अभी पुनः भेज सकते हैं';

  @override
  String otpAttemptsStatus(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString प्रयास उपयोग किए',
      one: '$countString प्रयास उपयोग किया',
      zero: 'कोई प्रयास नहीं',
    );
    return '$_temp0';
  }

  @override
  String get otpCodeExpiredError =>
      'यह कोड समाप्त हो गया। जारी रखने के लिए नया कोड माँगें।';

  @override
  String get otpCodeLengthError => '6-अंकीय कोड दर्ज करें';

  @override
  String get otpCodeInvalidError =>
      'वह कोड काम नहीं किया। नवीनतम कोड जाँचें और फिर कोशिश करें।';

  @override
  String get otpResendFailed =>
      'कोड पुनः नहीं भेजा जा सका। यह ईमेल रखें और फिर कोशिश करें।';

  @override
  String get routerResignIn =>
      'नया कोड प्राप्त करने के लिए फिर से साइन इन करें।';

  @override
  String get navHome => 'होम';

  @override
  String get navSearch => 'खोज';

  @override
  String get navAlerts => 'अलर्ट';

  @override
  String get navSaved => 'सहेजा';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get navHomeTab => 'होम टैब';

  @override
  String get navSearchTab => 'खोज टैब';

  @override
  String get navAlertsTab => 'अलर्ट टैब';

  @override
  String get navSavedTab => 'सहेजी खबरें टैब';

  @override
  String get navProfileTab => 'प्रोफ़ाइल टैब';

  @override
  String navAlertsUnread(int count) {
    return 'अलर्ट टैब, $count अपठित';
  }

  @override
  String get offlineBannerMessage => 'ऑफ़लाइन — उपलब्ध खबरें दिखाई जा रही हैं';

  @override
  String get offlineBannerSemantic => 'ऑफ़लाइन। उपलब्ध खबरें दिखाई जा रही हैं।';

  @override
  String get feedNoStoriesTitle => 'अभी कोई खबर नहीं';

  @override
  String get feedNoStoriesMessage =>
      'इस फ़ीड में अभी कोई खबर नहीं है। रिफ्रेश करें या दूसरा विषय आजमाएं।';

  @override
  String get feedRefreshAction => 'रिफ्रेश';

  @override
  String get feedRetryAction => 'फिर कोशिश करें';

  @override
  String get feedOfflineTitle => 'आप ऑफ़लाइन हैं';

  @override
  String get feedOfflineMessage =>
      'नवीनतम खबरें लोड करने के लिए इंटरनेट से जुड़ें। कैश्ड खबरें उपलब्ध होने पर यहाँ दिखेंगी।';

  @override
  String get feedTimeoutTitle => 'फ़ीड समय-सीमा समाप्त';

  @override
  String get feedTimeoutMessage =>
      'API ने समय पर जवाब नहीं दिया। हम डेमो खबरें नहीं दिखा रहे।';

  @override
  String get feedServerErrorTitle => 'समाचार सेवा उपलब्ध नहीं';

  @override
  String get feedServerErrorMessage =>
      'सर्वर ने गलती लौटाई। कुछ देर बाद फिर कोशिश करें।';

  @override
  String get feedErrorTitle => 'खबरें लोड नहीं हो सकीं';

  @override
  String get feedOfflineCacheNote =>
      'ऑफ़लाइन कैश या नमूना सामग्री स्पष्ट रूप से चिह्नित है।';

  @override
  String get feedApiTimeoutNote =>
      'API समय-सीमा — नमूना खबरें दिखाई जा रही हैं';

  @override
  String get feedServerUnavailableNote =>
      'सर्वर उपलब्ध नहीं — केवल चिह्नित नमूना खबरें।';

  @override
  String get feedApiUnavailableNote =>
      'API उपलब्ध नहीं — केवल चिह्नित नमूना खबरें।';

  @override
  String get emptyBookmarksTitle => 'कोई सहेजी खबर नहीं';

  @override
  String get emptyBookmarksMessage =>
      'खबरों को बुकमार्क करें, बाद में यहाँ देखें।';

  @override
  String get emptySearchTitle => 'कोई परिणाम नहीं मिला';

  @override
  String emptySearchQueryMessage(String query) {
    return '“$query” से कुछ नहीं मिला। अलग शब्द आजमाएं।';
  }

  @override
  String get emptySearchDefaultMessage => 'विषय, जगह या पत्रकार खोजें।';

  @override
  String get emptyNotificationsTitle => 'सब पढ़ लिया';

  @override
  String get emptyNotificationsMessage => 'कोई नई सूचना नहीं है।';

  @override
  String get emptyFeedTitle => 'अभी कोई खबर नहीं';

  @override
  String get emptyFeedMessage =>
      'रिफ्रेश करने के लिए नीचे खींचें या बाद में देखें।';

  @override
  String get emptyCommentsTitle => 'बातचीत शुरू करें';

  @override
  String get emptyCommentsMessage => 'अपने विचार पहले साझा करें।';

  @override
  String get exploreNewsAction => 'खबरें देखें';

  @override
  String get addCommentAction => 'टिप्पणी जोड़ें';

  @override
  String get bookmarksPageTitle => 'सहेजी खबरें';

  @override
  String get bookmarksLoadingMessage => 'सहेजी खबरें लोड हो रही हैं';

  @override
  String get bookmarksEmptyTitle => 'कोई सहेजी खबर नहीं';

  @override
  String get bookmarksEmptyMessage =>
      'पढ़ने की सूची बनाने के लिए खबरें सहेजें। ऑफ़लाइन पढ़ना केवल कैश्ड खबरों के लिए।';

  @override
  String get bookmarksBrowseNews => 'खबरें ब्राउज़ करें';

  @override
  String get bookmarksMissingTitle => 'सहेजी खबरें उपलब्ध नहीं';

  @override
  String get bookmarksMissingMessage =>
      'कुछ सहेजी खबरें समाप्त या हटाई जा सकती हैं। वे वर्तमान स्रोत से उपलब्ध नहीं हैं।';

  @override
  String get bookmarksRefreshAction => 'रिफ्रेश';

  @override
  String get bookmarksErrorTitle => 'सहेजी खबरें उपलब्ध नहीं';

  @override
  String get bookmarksErrorMessage =>
      'सहेजी खबरें लोड नहीं हो सकीं। कृपया फिर कोशिश करें।';

  @override
  String get bookmarksRemovedMessage => 'सहेजे से हटाया गया';

  @override
  String get bookmarksUndoAction => 'पूर्ववत करें';

  @override
  String get bookmarksSyncingMessage => 'सहेजी खबरें सिंक हो रही हैं';

  @override
  String get bookmarksRetryMessage =>
      'सहेजी खबर विवरण रिफ्रेश करने के लिए फिर कोशिश करें।';

  @override
  String get bookmarksSavedStorySemantic => 'सहेजी खबर';

  @override
  String get bookmarksRemoveSemantic => 'सहेजे से हटाएं';

  @override
  String get notificationsPageTitle => 'अलर्ट';

  @override
  String get notificationsMarkAllRead => 'सभी पढ़ा हुआ चिह्नित करें';

  @override
  String get notificationsSignInTitle => 'अलर्ट के लिए साइन इन करें';

  @override
  String get notificationsSignInMessage =>
      'साइन इन के बाद ब्रेकिंग न्यूज़ और डाइजेस्ट उपलब्ध होंगे।';

  @override
  String get notificationsSignInAction => 'साइन इन';

  @override
  String get notificationsLoadingMessage => 'अलर्ट लोड हो रहे हैं';

  @override
  String get notificationsErrorTitle => 'अलर्ट उपलब्ध नहीं';

  @override
  String get notificationsEmptyTitle => 'अभी कोई अलर्ट नहीं';

  @override
  String get notificationsEmptyMessage =>
      'ब्रेकिंग न्यूज़ और अपडेट भेजे जाने के बाद यहाँ दिखेंगे।';

  @override
  String get notificationsBrowseAction => 'खबरें ब्राउज़ करें';

  @override
  String get notificationsUnreadSemantic => 'अपठित अलर्ट';

  @override
  String get notificationsReadSemantic => 'पढ़ा हुआ अलर्ट';

  @override
  String get notificationsOpensSemantic => 'खबर खोलता है';

  @override
  String get notificationsMarkReadSemantic => 'अलर्ट पढ़ा हुआ चिह्नित करें';

  @override
  String get notificationsTodayLabel => 'आज';

  @override
  String get notificationsYesterdayLabel => 'कल';

  @override
  String get notificationsUnreadFilter => 'अपठित';

  @override
  String get notificationsRetrySyncAction => 'रीड सिंक फिर कोशिश करें';

  @override
  String get notificationsReadSyncUnavailable => 'रीड सिंक उपलब्ध नहीं';

  @override
  String get notificationsSyncingRead => 'पठन सिंक हो रहा है';

  @override
  String get profilePageTitle => 'प्रोफ़ाइल';

  @override
  String get profileSettingsSemantic => 'सेटिंग्स';

  @override
  String get profileNewsPreferences => 'खबर प्राथमिकताएँ';

  @override
  String get profileLanguageTile => 'भाषा';

  @override
  String get profileDistrictTile => 'जिला';

  @override
  String get profileInterestsTile => 'रुचियाँ';

  @override
  String get profileNotificationsTile => 'सूचनाएं';

  @override
  String get profileAlertsTile => 'अलर्ट प्राथमिकता';

  @override
  String get profileAlertsEnabled => 'इस ऐप में अलर्ट चालू हैं';

  @override
  String get profileAlertsDisabled => 'इस ऐप में अलर्ट बंद हैं';

  @override
  String get profileAppearanceTile => 'दिखावट';

  @override
  String get profileThemeTile => 'थीम';

  @override
  String get profilePrivacySection => 'गोपनीयता और सहायता';

  @override
  String get profilePrivacyTile => 'गोपनीयता नियंत्रण';

  @override
  String get profilePrivacySubtitle => 'वर्तमान ऐप नियंत्रण और सहायता संपर्क';

  @override
  String get profileHelpTile => 'सहायता';

  @override
  String get profileHelpSubtitle => 'सहायता से संपर्क करें या ऐप जानकारी देखें';

  @override
  String get profileAccountSection => 'खाता';

  @override
  String get profileSignInTile => 'साइन इन';

  @override
  String get profileSignInSubtitle =>
      'सहेजी सुविधाओं के लिए ईमेल OTP उपयोग करें';

  @override
  String get profileSignOutTile => 'साइन आउट';

  @override
  String get profileSignOutSubtitle => 'इस डिवाइस से सक्रिय पहुँच हटाता है';

  @override
  String get profileSignOutDialogTitle => 'साइन आउट करें?';

  @override
  String get profileSignOutDialogContent =>
      'यह इस डिवाइस से सक्रिय खाता पहुँच हटाता है। स्थानीय प्राथमिकताएँ रहती हैं।';

  @override
  String get profileSignOutConfirm => 'साइन आउट';

  @override
  String get profileGuestReader => 'अतिथि पाठक';

  @override
  String get profileSignInPrompt =>
      'खाता सुविधाएं सिंक करने के लिए साइन इन करें।';

  @override
  String get profileNotSelected => 'चुना नहीं गया';

  @override
  String get profileNoTopics => 'कोई विषय नहीं चुना';

  @override
  String get profileThemeSystem => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get profileThemeLight => 'हल्का';

  @override
  String get profileThemeDark => 'गहरा';

  @override
  String get historyPageTitle => 'पढ़ने का इतिहास';

  @override
  String get historySignInTitle => 'इतिहास देखने के लिए साइन इन';

  @override
  String get historySignInMessage =>
      'साइन इन करने पर आपका पढ़ने का इतिहास सिंक होता है।';

  @override
  String get historySignInAction => 'साइन इन';

  @override
  String get historyLoadError =>
      'पढ़ने का इतिहास लोड नहीं हो सका। फिर कोशिश करें।';

  @override
  String get historyEmptyTitle => 'अभी कोई इतिहास नहीं';

  @override
  String get historyEmptyMessage => 'आप जो खबरें खोलेंगे वे यहाँ दिखेंगी।';

  @override
  String get historyExploreAction => 'खबरें देखें';

  @override
  String get historyDefaultLabel => 'खबर';

  @override
  String get articleLoadingMessage => 'खबर लोड हो रही है';

  @override
  String get articleSavedSemantic => 'सहेजा';

  @override
  String get articleSaveSemantic => 'सहेजें';

  @override
  String get articleMoreActionsSemantic => 'और विकल्प';

  @override
  String get articleShareSemantic => 'साझा करें';

  @override
  String get articleSourceSemantic => 'स्रोत लिंक खोलें';

  @override
  String get articleReportSemantic => 'खबर रिपोर्ट करें';

  @override
  String get articleReportDialogTitle => 'खबर रिपोर्ट करें';

  @override
  String get articleReportDialogContent =>
      'बताएं इस खबर की संपादकीय समीक्षा क्यों होनी चाहिए।';

  @override
  String get articleReportOptionIncorrect => 'गलत या पुराना';

  @override
  String get articleReportOptionHarmful => 'हानिकारक या भ्रामक';

  @override
  String articleReportConfirm(String reason) {
    return 'रिपोर्ट दर्ज: $reason';
  }

  @override
  String get articleOpenSourceTitle => 'बाहरी स्रोत खोलें?';

  @override
  String articleOpenSourceContent(String host) {
    return 'यह $host को NexVaani के बाहर खोलता है। बाहरी लिंक इस ऐप द्वारा प्रबंधित नहीं हैं।';
  }

  @override
  String get articleOpenSourceAction => 'स्रोत खोलें';

  @override
  String get articleSourceLinkError => 'स्रोत लिंक नहीं खुल सका।';

  @override
  String get articleNoConnectionTitle => 'कनेक्शन नहीं';

  @override
  String get articleServerErrorTitle => 'सर्वर त्रुटि';

  @override
  String get articleTimeoutTitle => 'खबर समय-सीमा समाप्त';

  @override
  String get articleUnavailableTitle => 'खबर उपलब्ध नहीं';

  @override
  String get articleUnavailableMessage => 'यह खबर अब उपलब्ध नहीं है।';

  @override
  String get articleBodySemantic => 'लेख सामग्री';

  @override
  String get articleImageSemantic => 'लेख छवि';

  @override
  String get articleBreakingLabel => 'ब्रेकिंग';

  @override
  String get articleMissingBody => 'इस लेख के लिए पाठ उपलब्ध नहीं है।';

  @override
  String get articleCloseTooltip => 'खबर बंद करें';

  @override
  String get articleTextSizeTooltip => 'पाठ आकार';

  @override
  String get searchPageTitle => 'खोज';

  @override
  String get searchInputSemantic => 'खबरें खोजें';

  @override
  String get searchInputHint => 'विषय, जिले या शीर्षक खोजें';

  @override
  String get searchInputSemanticLabel => 'खबर खोज इनपुट';

  @override
  String get searchTypeHint => 'हिंदी, तेलुगु या दोनों में टाइप करें।';

  @override
  String get searchSearchingNow => 'टाइप करते हुए खोज रहा है…';

  @override
  String get searchCategoriesTitle => 'श्रेणियाँ';

  @override
  String get searchCategoriesUnavailable => 'श्रेणियाँ अभी उपलब्ध नहीं हैं।';

  @override
  String searchResultsForQuery(String query) {
    return '“$query” खोजा जा रहा है…';
  }

  @override
  String get searchSuggestionsTitle => 'सुझाव';

  @override
  String searchSuggestionsHint(String query) {
    return '“$query” खोजने के लिए खोज दबाएं।';
  }

  @override
  String get searchRecentTitle => 'हाल की खोजें';

  @override
  String get searchNoRecentMessage => 'खोज उपयोग के बाद यहाँ दिखेंगी।';

  @override
  String get searchClearAll => 'सभी साफ़ करें';

  @override
  String searchRecentItemSemantic(String query) {
    return 'हाल की खोज $query';
  }

  @override
  String get searchRemoveRecentSemantic => 'हाल की खोज हटाएं';

  @override
  String get searchDistrictTitle => 'जिला';

  @override
  String get searchDistrictHint =>
      'ऑनबोर्डिंग या प्रोफ़ाइल में जिला चुनें, फिर यहाँ खोजें।';

  @override
  String get searchResultsUnavailableTitle => 'खोज उपलब्ध नहीं';

  @override
  String get searchResultsUnavailableMessage =>
      'खोज परिणाम लोड नहीं हो सके। कृपया फिर कोशिश करें।';

  @override
  String searchNoResultsTitle(String query) {
    return '“$query” के लिए कोई परिणाम नहीं';
  }

  @override
  String get searchNoResultsMessage =>
      'छोटा वाक्यांश आजमाएं, वर्तनी जाँचें, या जिला, श्रेणी खोजें।';

  @override
  String searchNoResultsSemantic(String query) {
    return '$query के लिए कोई खोज परिणाम नहीं';
  }

  @override
  String get commentInputReplyHint => 'जवाब लिखें…';

  @override
  String get commentInputHint => 'टिप्पणी जोड़ें…';

  @override
  String get commentAddFailed =>
      'टिप्पणी जोड़ने में विफल। कृपया फिर कोशिश करें।';

  @override
  String get commentAnonymousAuthor => 'अनाम';

  @override
  String get commentAuthorBadge => 'लेखक';

  @override
  String get commentModeratedBadge => 'संचालित';

  @override
  String get commentModeratedMessage => 'यह टिप्पणी समीक्षाधीन है';

  @override
  String get commentReplyAction => 'जवाब दें';

  @override
  String commentReplyingTo(String user) {
    return '$user को जवाब दे रहे हैं';
  }

  @override
  String aboutVersionLabel(String version) {
    return 'संस्करण $version';
  }

  @override
  String get aboutTagline => 'क्षेत्रीय खबरें, आपके लिए';

  @override
  String get aboutDescription =>
      'NexVaani आपकी भाषा में आपके समुदाय के लिए भरोसेमंद स्थानीय और क्षेत्रीय पत्रकारिता लाता है।';

  @override
  String get aboutSupportedLanguages => 'समर्थित भाषाएँ';

  @override
  String aboutCopyright(String year) {
    return '© $year NexVaani. सर्वाधिकार सुरक्षित।';
  }

  @override
  String get settingsClearCacheDialogTitle => 'कैश साफ़ करें';

  @override
  String get settingsClearCacheDialogMessage =>
      'इससे कैश्ड लेख और चित्र हटेंगे। आपके बुकमार्क और प्राथमिकताएँ सुरक्षित रहेंगी।';

  @override
  String get settingsClearCacheAction => 'साफ़ करें';

  @override
  String get settingsContactEmailValue => 'ईमेल: support@nexvaani.in';

  @override
  String get settingsAutoplayTile => 'ऑटो-प्ले';

  @override
  String get settingsParentalControlTile => 'अभिभावकीय नियंत्रण';

  @override
  String get settingsParentalControlDesc =>
      'अभिभावकीय नियंत्रण चालू करने पर आपत्तिजनक सामग्री ब्लॉक होती है।';

  @override
  String get settingsTermsAndConditions => 'नियम और शर्तें';

  @override
  String get settingsLearnMore => 'NexVaani के बारे में जानें';

  @override
  String get settingsAppearanceTitle => 'दिखावट';

  @override
  String get settingsAppearanceDescription =>
      'चुनें NexVaani आपके डिवाइस पर कैसा दिखे।';

  @override
  String get settingsLanguagePageTitle => 'भाषा';

  @override
  String get settingsLanguageUpdated => 'भाषा अपडेट हुई';

  @override
  String get settingsNotificationInfo =>
      'यदि आपको सूचनाएं नहीं मिल रहीं, सभी अपडेट तुरंत पाने के लिए ये चरण अपनाएं।';

  @override
  String get settingsNotificationInfoControl =>
      'यह ऐप प्राथमिकता नियंत्रित करता है। सिस्टम अनुमति OS द्वारा प्रबंधित होती है।';

  @override
  String get settingsClearDataControlInfo =>
      'विनाशकारी: केवल कैश स्थिति साफ होती है, खाता या प्राथमिकताएँ नहीं';

  @override
  String get settingsPrivacySummary =>
      'वर्तमान इन-ऐप सारांश; नीति अनुरोधों के लिए सहायता से संपर्क करें';

  @override
  String get settingsSignOutDestructiveInfo =>
      'विनाशकारी: इस डिवाइस से सक्रिय पहुँच हटाता है';

  @override
  String get settingsSignOutDialogContent =>
      'यह इस डिवाइस से सक्रिय खाता पहुँच हटाता है। स्थानीय प्राथमिकताएँ रहती हैं।';

  @override
  String get settingsClearDataDialogContent =>
      'यह कैश स्थिति और मेमोरी में छवियाँ साफ करता है। खाता डेटा और प्राथमिकताएँ प्रभावित नहीं होतीं।';

  @override
  String get settingsContactSupportEmail =>
      'सहायता को ईमेल support@nexvaani.in';

  @override
  String get feedShareFailed => 'यह खबर साझा नहीं हो सकी।';

  @override
  String get feedStorySaved => 'खबर सहेजी';

  @override
  String get feedStoryRemoved => 'खबर सहेजे से हटाई गई';

  @override
  String get feedSaveError => 'सहेजी खबर अपडेट नहीं हो सकी।';

  @override
  String get feedReactionAdded => 'प्रतिक्रिया जोड़ी';

  @override
  String get feedReactionRemoved => 'प्रतिक्रिया हटाई';

  @override
  String get feedActionClose => 'बंद करें';

  @override
  String get feedActionBookmark => 'बुकमार्क';

  @override
  String get feedNotInterestedAction => 'रुचि नहीं';

  @override
  String get feedNotInterestedSubtitle => 'इस समाचार को अपने फ़ीड से हटाएं';

  @override
  String get feedStoryHidden => 'समाचार छुपाया गया';

  @override
  String get a11yNotInterested => 'रुचि नहीं के रूप में चिह्नित करें';

  @override
  String get feedMoreActionsSemantic => 'अधिक विकल्प';

  @override
  String get feedActionRemoveBookmark => 'बुकमार्क हटाएं';

  @override
  String get feedActionSaveOffline => 'ऑफ़लाइन पढ़ने के लिए सहेजें';

  @override
  String get feedActionRemoveSaved => 'सहेजे से हटाएं';

  @override
  String get feedSaveSemantic => 'खबर सहेजें';

  @override
  String get feedRemoveSemantic => 'सहेजी खबर हटाएं';

  @override
  String get feedReadMoreLabel => 'और पढ़ें';

  @override
  String get feedReadMoreHint => 'पूरी खबर के लिए और पढ़ें दबाएं।';

  @override
  String get feedLoadingSummary => 'खबर सारांश लोड हो रहा है';

  @override
  String feedStoryCount(int current, int total) {
    return 'खबर $current of $total. अगली के लिए ऊपर स्वाइप करें।';
  }

  @override
  String get feedSwipeHint => 'अगली खबर के लिए ऊपर स्वाइप करें';

  @override
  String get feedGestureCoach =>
      'अगली खबर के लिए ऊपर स्वाइप करें। फ़ीड नियंत्रण के लिए ऊपरी बार उपयोग करें।';

  @override
  String feedImageUnavailableFor(String title) {
    return '$title की छवि उपलब्ध नहीं';
  }

  @override
  String feedStoryImageFor(String title) {
    return '$title की खबर छवि';
  }

  @override
  String get feedNoImageLabel => 'कोई छवि उपलब्ध नहीं';

  @override
  String get feedLoadingStory => 'खबर लोड हो रही है';

  @override
  String get feedLoadingStories => 'खबरें लोड हो रही हैं';

  @override
  String get feedJustNow => 'अभी';

  @override
  String get feedSourceVerified => 'सत्यापित खबर';

  @override
  String get feedDismissTooltip => 'हटाएं';

  @override
  String get feedRegenerateSummary => 'सारांश पुनः बनाएं';

  @override
  String get feedBreakingLabel => 'ब्रेकिंग';

  @override
  String get feedChangeLanguageSemantic => 'भाषा बदलें';

  @override
  String get feedRefreshStoriesSemantic => 'खबरें रिफ्रेश करें';

  @override
  String feedAlertsUnreadSemantic(int count) {
    return 'अलर्ट, $count अपठित';
  }

  @override
  String get feedAlertsSemantic => 'अलर्ट';

  @override
  String get a11yDismiss => 'हटाएं';

  @override
  String get a11yLoading => 'लोड हो रहा है';

  @override
  String get a11yBookmarkSave => 'बुकमार्क';

  @override
  String get a11yBookmarkRemove => 'बुकमार्क हटाएं';

  @override
  String get a11yLike => 'पसंद करें';

  @override
  String get a11yUnlike => 'पसंद हटाएं';

  @override
  String a11yCategoryLabel(String label) {
    return 'श्रेणी: $label';
  }

  @override
  String get a11yVideoUnavailable => 'वीडियो उपलब्ध नहीं';

  @override
  String get a11yBreakingNewsOpen => 'ब्रेकिंग खबर खोलें';

  @override
  String get a11yBreakingNewsDismiss => 'ब्रेकिंग खबर हटाएं';

  @override
  String get a11yClearSearch => 'खोज साफ़ करें';

  @override
  String get a11ySearch => 'खोज';

  @override
  String get a11yPasswordShow => 'दिखाएं';

  @override
  String get a11yPasswordHide => 'छुपाएं';

  @override
  String get a11yButtonLoading => 'लोड हो रहा है';

  @override
  String get a11yVerifiedSource => 'सत्यापित';

  @override
  String a11ySourceMeta(String source) {
    return 'स्रोत $source';
  }

  @override
  String a11yLocationMeta(String location) {
    return 'स्थान $location';
  }

  @override
  String a11yPublishedMeta(String time) {
    return 'प्रकाशित $time';
  }

  @override
  String get a11yCommentShare => 'साझा करें';

  @override
  String get a11yCommentListen => 'सुनें';

  @override
  String get a11yCommentMore => 'और';

  @override
  String get a11yStoryComment => 'टिप्पणी';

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
  String get trustCard => 'स्रोत और विश्वसनीयता';

  @override
  String get trustVerifiedSource => 'सत्यापित स्रोत';

  @override
  String get trustOfficialSource => 'आधिकारिक स्रोत';

  @override
  String get trustPartnerSource => 'साझेदार स्रोत';

  @override
  String get trustCommunityReport => 'सामुदायिक रिपोर्ट';

  @override
  String get trustDeveloping => 'विकसित होती खबर';

  @override
  String get trustDisputed => 'विवादित';

  @override
  String get trustUnverified => 'असत्यापित';

  @override
  String get trustOriginalPublication => 'मूल रूप से प्रकाशित';

  @override
  String get trustLastUpdated => 'अंतिम अद्यतन';

  @override
  String get trustPrimarySource => 'प्राथमिक स्रोत';

  @override
  String get trustSupportingSources => 'सहायक स्रोत';

  @override
  String get trustCorrections => 'सुधार';

  @override
  String get trustNoCorrections => 'कोई सुधार दर्ज नहीं';

  @override
  String get trustSponsored => 'प्रायोजित सामग्री';

  @override
  String get trustSponsorDisclosure => 'प्रकटीकरण';

  @override
  String get trustLastVerified => 'अंतिम सत्यापन';

  @override
  String get trustOfflineUnavailable =>
      'पूर्ण विश्वसनीयता विवरण ऑफ़लाइन उपलब्ध नहीं';

  @override
  String get trustReportContent => 'इस सामग्री की रिपोर्ट करें';

  @override
  String trustShowMoreSources(int count) {
    return '$count और स्रोत दिखाएं';
  }

  @override
  String get trustShowFewerSources => 'कम दिखाएं';

  @override
  String get trustUnknownSource => 'अज्ञात स्रोत';

  @override
  String trustReportedBy(String authorName) {
    return '$authorName द्वारा रिपोर्ट किया गया';
  }

  @override
  String get trustDevelopingBanner =>
      'यह खबर विकसित हो रही है। विवरण बदल सकते हैं।';

  @override
  String trustCorrectionsPending(int count) {
    return 'इस लेख में $count सुधार हैं। इन्हें देखने के लिए पूरी खबर खोलें।';
  }

  @override
  String get trustSection => 'स्रोत और विश्वास';

  @override
  String get verificationExplainVerified =>
      'हमारे संपादकों ने इस खबर के प्राथमिक स्रोत को सत्यापित किया है';

  @override
  String get verificationExplainOfficial =>
      'यह खबर आधिकारिक सरकारी या संस्थागत स्रोतों का हवाला देती है';

  @override
  String get verificationExplainPartner =>
      'NexVaani संपादकीय भागीदार द्वारा प्रकाशित';

  @override
  String get verificationExplainCommunity =>
      'एक समुदाय योगदानकर्ता द्वारा प्रस्तुत — स्वतंत्र रूप से समीक्षित';

  @override
  String get verificationExplainDeveloping =>
      'यह खबर जारी है। अपडेट के लिए दोबारा देखें';

  @override
  String get verificationExplainDisputed =>
      'इस खबर के दावों की सटीकता पर सवाल उठाया गया है। सावधानी से पढ़ें';

  @override
  String get verificationExplainUnverified =>
      'इस खबर को NexVaani संपादकों द्वारा अभी तक स्वतंत्र रूप से सत्यापित नहीं किया गया है';

  @override
  String get trustIndicatorVerified => 'सत्यापित स्रोत';

  @override
  String get trustIndicatorOfficial => 'आधिकारिक स्रोत';

  @override
  String get trustIndicatorDisputed => 'विवादित सामग्री — सावधानी से पढ़ें';

  @override
  String get trustIndicatorDeveloping => 'विकसित होती खबर';

  @override
  String get whyThisStory => 'आप यह क्यों देख रहे हैं';

  @override
  String get whyBreakingNews => 'यह जनहित की एक ताज़ा खबर है';

  @override
  String whySelectedLocality(String localityName) {
    return 'आप $localityName को फ़ॉलो करते हैं';
  }

  @override
  String whySelectedMandal(String mandalName) {
    return 'आपने $mandalName को अपना क्षेत्र चुना है';
  }

  @override
  String whySelectedDistrict(String districtName) {
    return 'आपने $districtName को अपना ज़िला चुना है';
  }

  @override
  String whySelectedState(String stateName) {
    return 'आपने $stateName को अपना राज्य चुना है';
  }

  @override
  String whyFollowedTopic(String topicName) {
    return 'यह $topicName में आपकी रुचि से मेल खाता है';
  }

  @override
  String get whyChosenLanguage => 'यह आपकी चुनी हुई भाषा में है';

  @override
  String get whyEditoriallyFeatured =>
      'हमारे संपादकों ने इस खबर को प्रमुखता दी';

  @override
  String get whyTrending => 'यह खबर अभी ट्रेंड कर रही है';

  @override
  String get whyGeneralFeed => 'यह खबर आपकी सामान्य समाचार फ़ीड का हिस्सा है';

  @override
  String get whyAdjustLocation => 'मेरा स्थान अपडेट करें';

  @override
  String get whyManageTopics => 'मेरे विषय प्रबंधित करें';

  @override
  String get whyShowFewer => 'ऐसी कम दिखाएं';

  @override
  String get whyShowFewerDone => 'प्राथमिकता सहेजी गई';

  @override
  String get whyUndo => 'पूर्ववत करें';

  @override
  String get whyPublicImportanceNote =>
      'महत्वपूर्ण जनहित समाचार आपकी प्राथमिकताओं के बावजूद दिख सकते हैं';

  @override
  String get localImpact => 'स्थानीय प्रभाव';

  @override
  String get localImpactAnnounced => 'घोषित';

  @override
  String get localImpactConfirmed => 'पुष्ट';

  @override
  String get localImpactChanged => 'बदला गया';

  @override
  String get localImpactCancelled => 'रद्द';

  @override
  String get localImpactExpired => 'समाप्त';

  @override
  String get localImpactWhoAffected => 'कौन प्रभावित';

  @override
  String get localImpactEffectiveAt => 'से प्रभावी';

  @override
  String get localImpactDeadline => 'अंतिम तिथि';

  @override
  String localImpactVerified(String time) {
    return '$time पहले सत्यापित';
  }

  @override
  String get localImpactOfficialSource => 'आधिकारिक स्रोत';

  @override
  String get localImpactOfficialContact => 'संपर्क';

  @override
  String get localImpactTimezoneNote => 'समय आपके स्थानीय समयक्षेत्र में';

  @override
  String get localImpactPastImpacts => 'पिछले प्रभाव';

  @override
  String get localImpactOfflineNotice =>
      'ऑफ़लाइन — कृपया आधिकारिक स्रोत पर वर्तमान स्थिति सत्यापित करें';

  @override
  String get localImpactServiceInterruption => 'सेवा बाधा';

  @override
  String get localImpactRoadClosure => 'सड़क बंद';

  @override
  String get localImpactWeatherAlert => 'मौसम चेतावनी';

  @override
  String get localImpactDeadlineType => 'अंतिम तिथि';

  @override
  String get localImpactExamSchedule => 'परीक्षा कार्यक्रम';

  @override
  String get localImpactSchoolUpdate => 'स्कूल अपडेट';

  @override
  String get localImpactTransportChange => 'परिवहन परिवर्तन';

  @override
  String get localImpactGovService => 'सरकारी सेवा';

  @override
  String get localImpactPublicSafety => 'सार्वजनिक सुरक्षा';

  @override
  String get localImpactEvent => 'कार्यक्रम';

  @override
  String get localImpactOther => 'स्थानीय अपडेट';
}
