// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Way2News';

  @override
  String get splashTagline => 'Your Local News, Amplified';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get continueBtn => 'Continue';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get retry => 'Retry';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search news, topics, regions...';

  @override
  String get noResults => 'No results found';

  @override
  String get seeAll => 'See all';

  @override
  String get breaking => 'Breaking';

  @override
  String get trending => 'Trending';

  @override
  String get forYou => 'For You';

  @override
  String get latestNews => 'Latest News';

  @override
  String get categories => 'Categories';

  @override
  String get localNews => 'Local News';

  @override
  String get politics => 'Politics';

  @override
  String get sports => 'Sports';

  @override
  String get business => 'Business';

  @override
  String get technology => 'Technology';

  @override
  String get entertainment => 'Entertainment';

  @override
  String get health => 'Health';

  @override
  String get science => 'Science';

  @override
  String get home => 'Home';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get notifications => 'Notifications';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemMode => 'System';

  @override
  String get language => 'Language';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get logout => 'Log Out';

  @override
  String get login => 'Log In';

  @override
  String get register => 'Register';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signIn => 'Sign In';

  @override
  String get fullName => 'Full Name';

  @override
  String get phone => 'Phone Number';

  @override
  String get otpVerification => 'OTP Verification';

  @override
  String otpSentTo(String phone) {
    return 'We sent a code to $phone';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String resendOtpIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get verify => 'Verify';

  @override
  String get share => 'Share';

  @override
  String get bookmark => 'Bookmark';

  @override
  String get bookmarked => 'Bookmarked';

  @override
  String get like => 'Like';

  @override
  String get liked => 'Liked';

  @override
  String get comment => 'Comment';

  @override
  String get comments => 'Comments';

  @override
  String get writeComment => 'Write a comment...';

  @override
  String get postComment => 'Post';

  @override
  String get readMore => 'Read More';

  @override
  String readTime(int min) {
    return '$min min read';
  }

  @override
  String views(int count) {
    return '$count views';
  }

  @override
  String publishedAt(String time) {
    return 'Published $time';
  }

  @override
  String byAuthor(String author) {
    return 'By $author';
  }

  @override
  String get savedArticles => 'Saved Articles';

  @override
  String get readingHistory => 'Reading History';

  @override
  String get clearHistory => 'Clear History';

  @override
  String get noBookmarks => 'No saved articles yet';

  @override
  String get noBookmarksHint =>
      'Tap the bookmark icon on any article to save it here';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get noNotificationsHint =>
      'Breaking news and updates will appear here';

  @override
  String get offline => 'You are offline';

  @override
  String get offlineHint => 'Check your connection and try again';

  @override
  String get error => 'Something went wrong';

  @override
  String get errorHint => 'Please try again';

  @override
  String get loading => 'Loading...';

  @override
  String get noInternet => 'No Internet Connection';

  @override
  String get premium => 'Premium';

  @override
  String get subscribeNow => 'Subscribe Now';

  @override
  String get aiSummary => 'AI Summary';

  @override
  String get factChecked => 'Fact Checked';

  @override
  String get relatedStories => 'Related Stories';

  @override
  String moreFrom(String publisher) {
    return 'More from $publisher';
  }

  @override
  String get selectRegion => 'Select Your Region';

  @override
  String get selectRegionHint => 'Choose your city or area for local news';

  @override
  String get selectInterests => 'Select Your Interests';

  @override
  String get selectInterestsHint => 'Choose topics to save on this device';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get getStarted => 'Get Started';

  @override
  String get notificationPermission => 'Stay Updated';

  @override
  String get notificationPermissionHint =>
      'Get notified about breaking news and stories that matter to you';

  @override
  String get allow => 'Allow';

  @override
  String get dontAllow => 'Don\'t Allow';

  @override
  String get newsTab => 'News';

  @override
  String get readLater => 'Read Later';

  @override
  String get liveNow => 'Live';

  @override
  String readersNow(String count) {
    return '$count reading now';
  }

  @override
  String secondsAgo(int count) {
    return '$count secs ago';
  }

  @override
  String minutesAgo(int count) {
    return '$count mins ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count hrs ago';
  }

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String pageOfPages(int current, int total) {
    return '$current of $total Pages';
  }

  @override
  String get reload => 'Reload';

  @override
  String get enterName => 'Enter your name';

  @override
  String get telugu => 'Telugu';

  @override
  String get locationLabel => 'Location';

  @override
  String get changeDistrict => 'Change';

  @override
  String get factCheck => 'Fact Check';

  @override
  String get checkNow => 'CHECK NOW';

  @override
  String get referral => 'Referral';

  @override
  String get referNow => 'REFER NOW';

  @override
  String get feedVideos => 'Feed Videos';

  @override
  String get exclusives => 'Exclusives';

  @override
  String get myStamp => 'My Stamp';

  @override
  String get contactUs => 'Contact Us';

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
    return '$count unread comments';
  }

  @override
  String get selectCategory => 'Select Category';

  @override
  String get selectDistrict => 'Select District';

  @override
  String get allNews => 'All News';

  @override
  String readLaterTabBadge(int count) {
    return '$count Read Later';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionProfile => 'Profile';

  @override
  String get settingsSectionNewsPreferences => 'News preferences';

  @override
  String get settingsTileLanguage => 'Language';

  @override
  String get settingsTileDistrict => 'District';

  @override
  String get settingsTileInterests => 'Interests';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsTileAlerts => 'Alerts';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsTileTheme => 'Theme';

  @override
  String get settingsSectionPrivacy => 'Privacy';

  @override
  String get settingsTilePrivacyControls => 'Privacy controls';

  @override
  String get settingsTileClearData => 'Clear temporary data';

  @override
  String get settingsSectionHelp => 'Help';

  @override
  String get settingsTileContactSupport => 'Contact support';

  @override
  String get settingsTileAbout => 'About Way2News';

  @override
  String get settingsTileAboutSubtitle => 'App version and supported languages';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsTileSignOut => 'Sign out';

  @override
  String get settingsTileSignIn => 'Sign in';

  @override
  String get settingsTileSignInSubtitle => 'Use email OTP for account features';

  @override
  String get settingsClearDataTitle => 'Clear temporary data?';

  @override
  String get settingsClearDataSuccess => 'Temporary data cleared';

  @override
  String get settingsSignOutTitle => 'Sign out?';

  @override
  String get settingsDistrictTitle => 'District';

  @override
  String get settingsInterestsTitle => 'Interests';

  @override
  String get settingsVersionUnavailable => 'Version unavailable';

  @override
  String settingsVersionFormat(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get settingsSignedIn => 'Signed in';

  @override
  String get settingsGuestReader => 'Guest reader';

  @override
  String get settingsGuestSubtitle => 'Sign in with email OTP';

  @override
  String get settingsEmailUnavailable => 'Account email unavailable';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsDistrictNotSelected => 'Not selected';

  @override
  String get settingsInterestsNone => 'No topics selected';

  @override
  String get settingsDistrictHint =>
      'Choose one district. This preference is saved on this device.';

  @override
  String settingsInterestsCountHint(int count) {
    return '$count selected. Choose up to 8 topics; these are saved locally until backend preference sync is available.';
  }

  @override
  String get settingsDistrictUpdated => 'District updated';

  @override
  String get settingsInterestsMaxWarning => 'You can select up to 8 interests';

  @override
  String get commentsTitle => 'Comments';

  @override
  String get commentsAddComment => 'Add comment';

  @override
  String get commentsPostComment => 'Post comment';

  @override
  String get commentsReportComment => 'Report comment';

  @override
  String get commentsReportConfirm =>
      'Are you sure you want to report this comment?';

  @override
  String get commentsReported => 'Comment reported successfully';

  @override
  String get commentsReport => 'Report';

  @override
  String get commentsBeFirst => 'Be the first to comment.';

  @override
  String get commentsReply => 'Reply';

  @override
  String get commentsAdded => 'Comment added successfully';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginEmailLabel => 'Account email';

  @override
  String get loginSendCode => 'Send code';

  @override
  String get loginContinueGuest => 'Continue as guest';

  @override
  String get loginSignInSafely => 'Sign in safely';

  @override
  String get loginEmailHint => 'name@example.com';

  @override
  String get loginAccountEmailSemantics => 'Account email for sign in';

  @override
  String get otpVerifyCode => 'Verify code';

  @override
  String get otpUseDifferentEmail => 'Use a different email';

  @override
  String get homeSignIn => 'Sign in';

  @override
  String get homeCouldNotLoadSaved => 'Could not load saved stories';

  @override
  String get homeRetry => 'Retry';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyDataWeCollect => 'Data we collect';

  @override
  String get privacyYourControls => 'Your controls';

  @override
  String get privacyServiceOperation => 'Service operation';

  @override
  String get aboutTitle => 'About';
}
