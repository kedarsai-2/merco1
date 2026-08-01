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
  String get selectRegionHint => 'स्थानीय खबरों के लिए अपना शहर या क्षेत्र चुनें';

  @override
  String get selectInterests => 'अपनी रुचियाँ चुनें';

  @override
  String get selectInterestsHint => 'हम आपकी पसंद के आधार पर आपकी फ़ीड बनाएँगे';

  @override
  String get welcomeBack => 'वापसी पर स्वागत है!';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get notificationPermission => 'अपडेटेड रहें';

  @override
  String get notificationPermissionHint => 'ब्रेकिंग न्यूज़ और आपके लिए महत्वपूर्ण खबरों की सूचना पाएं';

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
    return '$current of $total Pages';
  }

  @override
  String get reload => 'रीलोड';

  @override
  String get enterName => 'अपना नाम बताएं';

  @override
  String get telugu => 'तमिल Telugu';

  @override
  String get locationLabel => 'स्थान';

  @override
  String get changeDistrict => 'बदलें';

  @override
  String get factCheck => 'फैक्ट चेक';

  @override
  String get checkNow => 'CHECK NOW';

  @override
  String get referral => 'रेफरल';

  @override
  String get referNow => 'REFER NOW';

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
    return 'App Version $version';
  }

  @override
  String get notificationsOn => 'Notifications';

  @override
  String get notificationsOff => 'Notifications';

  @override
  String get videoAutoplay => 'Video Autoplay';

  @override
  String get nightMode => 'Night Mode';

  @override
  String get locationSharing => 'Location Sharing';

  @override
  String get parentalControl => 'Parental Control';

  @override
  String get parentalControlDesc => 'Restrict mature content';

  @override
  String get bookmarkOption => 'Bookmark';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String get aboutUs => 'About Us';

  @override
  String get contactUsSettings => 'Contact Us';

  @override
  String get yourSkyStar => 'Your Sky/Star';

  @override
  String get feedback => 'Feedback';

  @override
  String get on => 'ON';

  @override
  String get off => 'OFF';

  @override
  String get districtChilakaluripet => 'Chilakaluripet';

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
}
