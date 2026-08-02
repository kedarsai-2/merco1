// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NexVaani';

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
  String get settingsTileAbout => 'About NexVaani';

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
      'Use the email tied to your NexVaani account.';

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
    return 'This opens $host outside NexVaani. External links are not managed by this app.';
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
  String get articleUnavailableMessage =>
      'This story isn\'t available anymore.';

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
      'NexVaani delivers trusted local and regional journalism in your language, for your community.';

  @override
  String get aboutSupportedLanguages => 'Supported languages';

  @override
  String aboutCopyright(String year) {
    return '© $year NexVaani. All rights reserved.';
  }

  @override
  String get settingsClearCacheDialogTitle => 'Clear Cache';

  @override
  String get settingsClearCacheDialogMessage =>
      'This will remove cached articles and images. Your bookmarks and preferences will be kept.';

  @override
  String get settingsClearCacheAction => 'Clear';

  @override
  String get settingsContactEmailValue => 'Email: support@nexvaani.in';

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
  String get settingsLearnMore => 'Learn more about NexVaani';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsAppearanceDescription =>
      'Choose how NexVaani looks on your device.';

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
  String get settingsContactSupportEmail => 'Email support@nexvaani.in';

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
  String get feedNotInterestedAction => 'Not interested';

  @override
  String get feedNotInterestedSubtitle => 'Hide this story from your feed';

  @override
  String get feedStoryHidden => 'Story hidden';

  @override
  String get a11yNotInterested => 'Mark as not interested';

  @override
  String get feedMoreActionsSemantic => 'More actions';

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
  String get trustCard => 'Source & Trust';

  @override
  String get trustVerifiedSource => 'Verified Source';

  @override
  String get trustOfficialSource => 'Official Source';

  @override
  String get trustPartnerSource => 'Partner Source';

  @override
  String get trustCommunityReport => 'Community Report';

  @override
  String get trustDeveloping => 'Developing Story';

  @override
  String get trustDisputed => 'Disputed';

  @override
  String get trustUnverified => 'Unverified';

  @override
  String get trustOriginalPublication => 'Originally published';

  @override
  String get trustLastUpdated => 'Last updated';

  @override
  String get trustPrimarySource => 'Primary Source';

  @override
  String get trustSupportingSources => 'Supporting Sources';

  @override
  String get trustCorrections => 'Corrections';

  @override
  String get trustNoCorrections => 'No corrections recorded';

  @override
  String get trustSponsored => 'Sponsored Content';

  @override
  String get trustSponsorDisclosure => 'Disclosure';

  @override
  String get trustLastVerified => 'Last verified';

  @override
  String get trustOfflineUnavailable =>
      'Full trust details unavailable offline';

  @override
  String get trustReportContent => 'Report this content';

  @override
  String trustShowMoreSources(int count) {
    return 'Show $count more sources';
  }

  @override
  String get trustShowFewerSources => 'Show fewer';

  @override
  String get trustUnknownSource => 'Unknown source';

  @override
  String trustReportedBy(String authorName) {
    return 'Reported by $authorName';
  }

  @override
  String get trustDevelopingBanner =>
      'This story is developing. Details may change.';

  @override
  String trustCorrectionsPending(int count) {
    return 'This article has $count corrections. Open the full story to view them.';
  }

  @override
  String get trustSection => 'Source & Trust';

  @override
  String get verificationExplainVerified =>
      'Our editors verified the primary source of this story';

  @override
  String get verificationExplainOfficial =>
      'This story cites official government or institutional sources';

  @override
  String get verificationExplainPartner =>
      'Published by a NexVaani editorial partner';

  @override
  String get verificationExplainCommunity =>
      'Submitted by a community contributor — independently reviewed';

  @override
  String get verificationExplainDeveloping =>
      'This story is in progress. Check back for updates';

  @override
  String get verificationExplainDisputed =>
      'The accuracy of claims in this story has been questioned. Read with care';

  @override
  String get verificationExplainUnverified =>
      'This story has not yet been independently verified by NexVaani editors';

  @override
  String get trustIndicatorVerified => 'Verified source';

  @override
  String get trustIndicatorOfficial => 'Official source';

  @override
  String get trustIndicatorDisputed => 'Disputed content — read with care';

  @override
  String get trustIndicatorDeveloping => 'Developing story';

  @override
  String get whyThisStory => 'Why you\'re seeing this';

  @override
  String get whyBreakingNews =>
      'This is a breaking news story of public importance';

  @override
  String whySelectedLocality(String localityName) {
    return 'You follow $localityName';
  }

  @override
  String whySelectedMandal(String mandalName) {
    return 'You selected $mandalName as your area';
  }

  @override
  String whySelectedDistrict(String districtName) {
    return 'You selected $districtName as your district';
  }

  @override
  String whySelectedState(String stateName) {
    return 'You selected $stateName as your state';
  }

  @override
  String whyFollowedTopic(String topicName) {
    return 'It matches your interest in $topicName';
  }

  @override
  String get whyChosenLanguage => 'It\'s in your chosen language';

  @override
  String get whyEditoriallyFeatured => 'Our editors highlighted this story';

  @override
  String get whyTrending => 'This story is trending right now';

  @override
  String get whyGeneralFeed => 'This story is part of your general news feed';

  @override
  String get whyAdjustLocation => 'Update my location';

  @override
  String get whyManageTopics => 'Manage my topics';

  @override
  String get whyShowFewer => 'Show fewer like this';

  @override
  String get whyShowFewerDone => 'Preference saved';

  @override
  String get whyUndo => 'Undo';

  @override
  String get whyPublicImportanceNote =>
      'Important public news may appear regardless of your preferences';

  @override
  String get localImpact => 'Local Impact';

  @override
  String get localImpactAnnounced => 'Announced';

  @override
  String get localImpactConfirmed => 'Confirmed';

  @override
  String get localImpactChanged => 'Changed';

  @override
  String get localImpactCancelled => 'Cancelled';

  @override
  String get localImpactExpired => 'Expired';

  @override
  String get localImpactWhoAffected => 'Who is affected';

  @override
  String get localImpactEffectiveAt => 'Effective from';

  @override
  String get localImpactDeadline => 'Deadline';

  @override
  String localImpactVerified(String time) {
    return 'Verified $time ago';
  }

  @override
  String get localImpactOfficialSource => 'Official Source';

  @override
  String get localImpactOfficialContact => 'Contact';

  @override
  String get localImpactTimezoneNote => 'Times shown in your local timezone';

  @override
  String get localImpactPastImpacts => 'Past impacts';

  @override
  String get localImpactOfflineNotice =>
      'Offline — please verify current status at official source';

  @override
  String get localImpactServiceInterruption => 'Service Interruption';

  @override
  String get localImpactRoadClosure => 'Road Closure';

  @override
  String get localImpactWeatherAlert => 'Weather Alert';

  @override
  String get localImpactDeadlineType => 'Deadline';

  @override
  String get localImpactExamSchedule => 'Exam Schedule';

  @override
  String get localImpactSchoolUpdate => 'School Update';

  @override
  String get localImpactTransportChange => 'Transport Change';

  @override
  String get localImpactGovService => 'Government Service';

  @override
  String get localImpactPublicSafety => 'Public Safety';

  @override
  String get localImpactEvent => 'Event';

  @override
  String get localImpactOther => 'Local Update';
}
