import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('ta'),
    Locale('te')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'NexVaani'**
  String get appName;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Local News, Amplified'**
  String get splashTagline;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search news, topics, regions...'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @breaking.
  ///
  /// In en, this message translates to:
  /// **'Breaking'**
  String get breaking;

  /// No description provided for @trending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trending;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For You'**
  String get forYou;

  /// No description provided for @latestNews.
  ///
  /// In en, this message translates to:
  /// **'Latest News'**
  String get latestNews;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @localNews.
  ///
  /// In en, this message translates to:
  /// **'Local News'**
  String get localNews;

  /// No description provided for @politics.
  ///
  /// In en, this message translates to:
  /// **'Politics'**
  String get politics;

  /// No description provided for @sports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get sports;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @technology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get technology;

  /// No description provided for @entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get entertainment;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @science.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get science;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @systemMode.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// No description provided for @otpVerification.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get otpVerification;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {phone}'**
  String otpSentTo(String phone);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @resendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendOtpIn(int seconds);

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// No description provided for @bookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get bookmarked;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @liked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get liked;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get writeComment;

  /// No description provided for @postComment.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postComment;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read More'**
  String get readMore;

  /// No description provided for @readTime.
  ///
  /// In en, this message translates to:
  /// **'{min} min read'**
  String readTime(int min);

  /// No description provided for @views.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String views(int count);

  /// No description provided for @publishedAt.
  ///
  /// In en, this message translates to:
  /// **'Published {time}'**
  String publishedAt(String time);

  /// No description provided for @byAuthor.
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String byAuthor(String author);

  /// No description provided for @savedArticles.
  ///
  /// In en, this message translates to:
  /// **'Saved Articles'**
  String get savedArticles;

  /// No description provided for @readingHistory.
  ///
  /// In en, this message translates to:
  /// **'Reading History'**
  String get readingHistory;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get clearHistory;

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No saved articles yet'**
  String get noBookmarks;

  /// No description provided for @noBookmarksHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any article to save it here'**
  String get noBookmarksHint;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @noNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Breaking news and updates will appear here'**
  String get noNotificationsHint;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offline;

  /// No description provided for @offlineHint.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again'**
  String get offlineHint;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @errorHint.
  ///
  /// In en, this message translates to:
  /// **'Please try again'**
  String get errorHint;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternet;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @subscribeNow.
  ///
  /// In en, this message translates to:
  /// **'Subscribe Now'**
  String get subscribeNow;

  /// No description provided for @aiSummary.
  ///
  /// In en, this message translates to:
  /// **'AI Summary'**
  String get aiSummary;

  /// No description provided for @factChecked.
  ///
  /// In en, this message translates to:
  /// **'Fact Checked'**
  String get factChecked;

  /// No description provided for @relatedStories.
  ///
  /// In en, this message translates to:
  /// **'Related Stories'**
  String get relatedStories;

  /// No description provided for @moreFrom.
  ///
  /// In en, this message translates to:
  /// **'More from {publisher}'**
  String moreFrom(String publisher);

  /// No description provided for @selectRegion.
  ///
  /// In en, this message translates to:
  /// **'Select Your Region'**
  String get selectRegion;

  /// No description provided for @selectRegionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your city or area for local news'**
  String get selectRegionHint;

  /// No description provided for @selectInterests.
  ///
  /// In en, this message translates to:
  /// **'Select Your Interests'**
  String get selectInterests;

  /// No description provided for @selectInterestsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose topics to save on this device'**
  String get selectInterestsHint;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @notificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Stay Updated'**
  String get notificationPermission;

  /// No description provided for @notificationPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Get notified about breaking news and stories that matter to you'**
  String get notificationPermissionHint;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @dontAllow.
  ///
  /// In en, this message translates to:
  /// **'Don\'t Allow'**
  String get dontAllow;

  /// No description provided for @newsTab.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsTab;

  /// No description provided for @readLater.
  ///
  /// In en, this message translates to:
  /// **'Read Later'**
  String get readLater;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveNow;

  /// No description provided for @readersNow.
  ///
  /// In en, this message translates to:
  /// **'{count} reading now'**
  String readersNow(String count);

  /// No description provided for @secondsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} secs ago'**
  String secondsAgo(int count);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} mins ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hrs ago'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(int count);

  /// No description provided for @pageOfPages.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total} Pages'**
  String pageOfPages(int current, int total);

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  /// No description provided for @telugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get telugu;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @changeDistrict.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeDistrict;

  /// No description provided for @factCheck.
  ///
  /// In en, this message translates to:
  /// **'Fact Check'**
  String get factCheck;

  /// No description provided for @checkNow.
  ///
  /// In en, this message translates to:
  /// **'CHECK NOW'**
  String get checkNow;

  /// No description provided for @referral.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get referral;

  /// No description provided for @referNow.
  ///
  /// In en, this message translates to:
  /// **'REFER NOW'**
  String get referNow;

  /// No description provided for @feedVideos.
  ///
  /// In en, this message translates to:
  /// **'Feed Videos'**
  String get feedVideos;

  /// No description provided for @exclusives.
  ///
  /// In en, this message translates to:
  /// **'Exclusives'**
  String get exclusives;

  /// No description provided for @myStamp.
  ///
  /// In en, this message translates to:
  /// **'My Stamp'**
  String get myStamp;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version {version}'**
  String appVersion(String version);

  /// No description provided for @notificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsOn;

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsOff;

  /// No description provided for @videoAutoplay.
  ///
  /// In en, this message translates to:
  /// **'Video Autoplay'**
  String get videoAutoplay;

  /// No description provided for @nightMode.
  ///
  /// In en, this message translates to:
  /// **'Night Mode'**
  String get nightMode;

  /// No description provided for @locationSharing.
  ///
  /// In en, this message translates to:
  /// **'Location Sharing'**
  String get locationSharing;

  /// No description provided for @parentalControl.
  ///
  /// In en, this message translates to:
  /// **'Parental Control'**
  String get parentalControl;

  /// No description provided for @parentalControlDesc.
  ///
  /// In en, this message translates to:
  /// **'Restrict mature content'**
  String get parentalControlDesc;

  /// No description provided for @bookmarkOption.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmarkOption;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCache;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @contactUsSettings.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUsSettings;

  /// No description provided for @yourSkyStar.
  ///
  /// In en, this message translates to:
  /// **'Your Sky/Star'**
  String get yourSkyStar;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @districtChilakaluripet.
  ///
  /// In en, this message translates to:
  /// **'Chilakaluripet'**
  String get districtChilakaluripet;

  /// No description provided for @unreadComments.
  ///
  /// In en, this message translates to:
  /// **'{count} unread comments'**
  String unreadComments(int count);

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select District'**
  String get selectDistrict;

  /// No description provided for @allNews.
  ///
  /// In en, this message translates to:
  /// **'All News'**
  String get allNews;

  /// No description provided for @readLaterTabBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} Read Later'**
  String readLaterTabBadge(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsSectionProfile;

  /// No description provided for @settingsSectionNewsPreferences.
  ///
  /// In en, this message translates to:
  /// **'News preferences'**
  String get settingsSectionNewsPreferences;

  /// No description provided for @settingsTileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsTileLanguage;

  /// No description provided for @settingsTileDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get settingsTileDistrict;

  /// No description provided for @settingsTileInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get settingsTileInterests;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsTileAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get settingsTileAlerts;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsTileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTileTheme;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsTilePrivacyControls.
  ///
  /// In en, this message translates to:
  /// **'Privacy controls'**
  String get settingsTilePrivacyControls;

  /// No description provided for @settingsTileClearData.
  ///
  /// In en, this message translates to:
  /// **'Clear temporary data'**
  String get settingsTileClearData;

  /// No description provided for @settingsSectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsSectionHelp;

  /// No description provided for @settingsTileContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsTileContactSupport;

  /// No description provided for @settingsTileAbout.
  ///
  /// In en, this message translates to:
  /// **'About NexVaani'**
  String get settingsTileAbout;

  /// No description provided for @settingsTileAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App version and supported languages'**
  String get settingsTileAboutSubtitle;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// No description provided for @settingsTileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsTileSignOut;

  /// No description provided for @settingsTileSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingsTileSignIn;

  /// No description provided for @settingsTileSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use email OTP for account features'**
  String get settingsTileSignInSubtitle;

  /// No description provided for @settingsClearDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear temporary data?'**
  String get settingsClearDataTitle;

  /// No description provided for @settingsClearDataSuccess.
  ///
  /// In en, this message translates to:
  /// **'Temporary data cleared'**
  String get settingsClearDataSuccess;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsDistrictTitle.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get settingsDistrictTitle;

  /// No description provided for @settingsInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get settingsInterestsTitle;

  /// No description provided for @settingsVersionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Version unavailable'**
  String get settingsVersionUnavailable;

  /// No description provided for @settingsVersionFormat.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String settingsVersionFormat(String version, String build);

  /// No description provided for @settingsSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get settingsSignedIn;

  /// No description provided for @settingsGuestReader.
  ///
  /// In en, this message translates to:
  /// **'Guest reader'**
  String get settingsGuestReader;

  /// No description provided for @settingsGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email OTP'**
  String get settingsGuestSubtitle;

  /// No description provided for @settingsEmailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account email unavailable'**
  String get settingsEmailUnavailable;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsDistrictNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get settingsDistrictNotSelected;

  /// No description provided for @settingsInterestsNone.
  ///
  /// In en, this message translates to:
  /// **'No topics selected'**
  String get settingsInterestsNone;

  /// No description provided for @settingsDistrictHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one district. This preference is saved on this device.'**
  String get settingsDistrictHint;

  /// No description provided for @settingsInterestsCountHint.
  ///
  /// In en, this message translates to:
  /// **'{count} selected. Choose up to 8 topics; these are saved locally until backend preference sync is available.'**
  String settingsInterestsCountHint(int count);

  /// No description provided for @settingsDistrictUpdated.
  ///
  /// In en, this message translates to:
  /// **'District updated'**
  String get settingsDistrictUpdated;

  /// No description provided for @settingsInterestsMaxWarning.
  ///
  /// In en, this message translates to:
  /// **'You can select up to 8 interests'**
  String get settingsInterestsMaxWarning;

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// No description provided for @commentsAddComment.
  ///
  /// In en, this message translates to:
  /// **'Add comment'**
  String get commentsAddComment;

  /// No description provided for @commentsPostComment.
  ///
  /// In en, this message translates to:
  /// **'Post comment'**
  String get commentsPostComment;

  /// No description provided for @commentsReportComment.
  ///
  /// In en, this message translates to:
  /// **'Report comment'**
  String get commentsReportComment;

  /// No description provided for @commentsReportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to report this comment?'**
  String get commentsReportConfirm;

  /// No description provided for @commentsReported.
  ///
  /// In en, this message translates to:
  /// **'Comment reported successfully'**
  String get commentsReported;

  /// No description provided for @commentsReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get commentsReport;

  /// No description provided for @commentsBeFirst.
  ///
  /// In en, this message translates to:
  /// **'Be the first to comment.'**
  String get commentsBeFirst;

  /// No description provided for @commentsReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get commentsReply;

  /// No description provided for @commentsAdded.
  ///
  /// In en, this message translates to:
  /// **'Comment added successfully'**
  String get commentsAdded;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Account email'**
  String get loginEmailLabel;

  /// No description provided for @loginSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get loginSendCode;

  /// No description provided for @loginContinueGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get loginContinueGuest;

  /// No description provided for @loginSignInSafely.
  ///
  /// In en, this message translates to:
  /// **'Sign in safely'**
  String get loginSignInSafely;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get loginEmailHint;

  /// No description provided for @loginAccountEmailSemantics.
  ///
  /// In en, this message translates to:
  /// **'Account email for sign in'**
  String get loginAccountEmailSemantics;

  /// No description provided for @otpVerifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get otpVerifyCode;

  /// No description provided for @otpUseDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get otpUseDifferentEmail;

  /// No description provided for @homeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get homeSignIn;

  /// No description provided for @homeCouldNotLoadSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved stories'**
  String get homeCouldNotLoadSaved;

  /// No description provided for @homeRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get homeRetry;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyDataWeCollect.
  ///
  /// In en, this message translates to:
  /// **'Data we collect'**
  String get privacyDataWeCollect;

  /// No description provided for @privacyYourControls.
  ///
  /// In en, this message translates to:
  /// **'Your controls'**
  String get privacyYourControls;

  /// No description provided for @privacyServiceOperation.
  ///
  /// In en, this message translates to:
  /// **'Service operation'**
  String get privacyServiceOperation;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @loginEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get loginEmailRequired;

  /// No description provided for @loginPhoneNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Phone sign-in is not available. Use your account email.'**
  String get loginPhoneNotSupported;

  /// No description provided for @loginInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get loginInvalidEmail;

  /// No description provided for @loginSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not send a sign-in code. Check the email and try again.'**
  String get loginSendFailed;

  /// No description provided for @loginBodyText.
  ///
  /// In en, this message translates to:
  /// **'We ask for your account email to send a one-time sign-in code. It helps protect your saved stories, alerts, and preferences.'**
  String get loginBodyText;

  /// No description provided for @loginEmailHelperText.
  ///
  /// In en, this message translates to:
  /// **'Use the email tied to your NexVaani account.'**
  String get loginEmailHelperText;

  /// No description provided for @loginContractNotice.
  ///
  /// In en, this message translates to:
  /// **'This build supports email OTP. Phone-number OTP is not enabled yet.'**
  String get loginContractNotice;

  /// No description provided for @loginContractNoticeSemantic.
  ///
  /// In en, this message translates to:
  /// **'Email OTP is supported. Phone-number OTP is not enabled in this build.'**
  String get loginContractNoticeSemantic;

  /// No description provided for @loginPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'privacy controls'**
  String get loginPrivacyLink;

  /// No description provided for @loginAboutLink.
  ///
  /// In en, this message translates to:
  /// **'app information'**
  String get loginAboutLink;

  /// No description provided for @loginConsentPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to receive a one-time sign-in code. See '**
  String get loginConsentPrefix;

  /// No description provided for @loginConsentSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get loginConsentSuffix;

  /// No description provided for @otpHeading.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get otpHeading;

  /// No description provided for @otpSentToEmail.
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}'**
  String otpSentToEmail(String email);

  /// No description provided for @otpFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'One-time code'**
  String get otpFieldLabel;

  /// No description provided for @otpFieldHint.
  ///
  /// In en, this message translates to:
  /// **'6 digits'**
  String get otpFieldHint;

  /// No description provided for @otpExpiredPrimary.
  ///
  /// In en, this message translates to:
  /// **'Request a new code'**
  String get otpExpiredPrimary;

  /// No description provided for @otpVerifyPrimary.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otpVerifyPrimary;

  /// No description provided for @otpSendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get otpSendingLabel;

  /// No description provided for @otpResendInLabel.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String otpResendInLabel(int seconds);

  /// No description provided for @otpResendLabel.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResendLabel;

  /// No description provided for @otpCodeHint.
  ///
  /// In en, this message translates to:
  /// **'If the code is not in your inbox, check spam or request a new code after the countdown. We never ask for your password here.'**
  String get otpCodeHint;

  /// No description provided for @otpCodeExpiredStatus.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get otpCodeExpiredStatus;

  /// No description provided for @otpExpiresInStatus.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String otpExpiresInStatus(String time);

  /// No description provided for @otpResendAvailableInStatus.
  ///
  /// In en, this message translates to:
  /// **'Resend available in {seconds}s'**
  String otpResendAvailableInStatus(int seconds);

  /// No description provided for @otpResendAvailableStatus.
  ///
  /// In en, this message translates to:
  /// **'Resend available now'**
  String get otpResendAvailableStatus;

  /// No description provided for @otpAttemptsStatus.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No attempts yet} one{{count} attempt used} other{{count} attempts used}}'**
  String otpAttemptsStatus(num count);

  /// No description provided for @otpCodeExpiredError.
  ///
  /// In en, this message translates to:
  /// **'This code expired. Request a new code to continue.'**
  String get otpCodeExpiredError;

  /// No description provided for @otpCodeLengthError.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get otpCodeLengthError;

  /// No description provided for @otpCodeInvalidError.
  ///
  /// In en, this message translates to:
  /// **'That code did not work. Check the latest code and try again.'**
  String get otpCodeInvalidError;

  /// No description provided for @otpResendFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not resend the code. Keep this email and try again.'**
  String get otpResendFailed;

  /// No description provided for @routerResignIn.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to receive a new code.'**
  String get routerResignIn;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navHomeTab.
  ///
  /// In en, this message translates to:
  /// **'Home tab'**
  String get navHomeTab;

  /// No description provided for @navSearchTab.
  ///
  /// In en, this message translates to:
  /// **'Search tab'**
  String get navSearchTab;

  /// No description provided for @navAlertsTab.
  ///
  /// In en, this message translates to:
  /// **'Alerts tab'**
  String get navAlertsTab;

  /// No description provided for @navSavedTab.
  ///
  /// In en, this message translates to:
  /// **'Saved stories tab'**
  String get navSavedTab;

  /// No description provided for @navProfileTab.
  ///
  /// In en, this message translates to:
  /// **'Profile tab'**
  String get navProfileTab;

  /// No description provided for @navAlertsUnread.
  ///
  /// In en, this message translates to:
  /// **'Alerts tab, {count} unread'**
  String navAlertsUnread(int count);

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing available stories'**
  String get offlineBannerMessage;

  /// No description provided for @offlineBannerSemantic.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing available stories.'**
  String get offlineBannerSemantic;

  /// No description provided for @feedNoStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'No stories yet'**
  String get feedNoStoriesTitle;

  /// No description provided for @feedNoStoriesMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no stories for this feed right now. Refresh or try another topic.'**
  String get feedNoStoriesMessage;

  /// No description provided for @feedRefreshAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get feedRefreshAction;

  /// No description provided for @feedRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get feedRetryAction;

  /// No description provided for @feedOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get feedOfflineTitle;

  /// No description provided for @feedOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to load the latest stories. Cached stories will appear here when available.'**
  String get feedOfflineMessage;

  /// No description provided for @feedTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'The feed timed out'**
  String get feedTimeoutTitle;

  /// No description provided for @feedTimeoutMessage.
  ///
  /// In en, this message translates to:
  /// **'The API did not respond in time. We are not showing demo stories as live news.'**
  String get feedTimeoutMessage;

  /// No description provided for @feedServerErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'News service unavailable'**
  String get feedServerErrorTitle;

  /// No description provided for @feedServerErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error. Try again in a moment.'**
  String get feedServerErrorMessage;

  /// No description provided for @feedErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load stories'**
  String get feedErrorTitle;

  /// No description provided for @feedOfflineCacheNote.
  ///
  /// In en, this message translates to:
  /// **'Offline cache or sample content is clearly marked.'**
  String get feedOfflineCacheNote;

  /// No description provided for @feedApiTimeoutNote.
  ///
  /// In en, this message translates to:
  /// **'API timeout — showing sample stories'**
  String get feedApiTimeoutNote;

  /// No description provided for @feedServerUnavailableNote.
  ///
  /// In en, this message translates to:
  /// **'Server unavailable — showing marked sample stories only.'**
  String get feedServerUnavailableNote;

  /// No description provided for @feedApiUnavailableNote.
  ///
  /// In en, this message translates to:
  /// **'API unavailable — showing marked sample stories only.'**
  String get feedApiUnavailableNote;

  /// No description provided for @emptyBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved stories'**
  String get emptyBookmarksTitle;

  /// No description provided for @emptyBookmarksMessage.
  ///
  /// In en, this message translates to:
  /// **'Bookmark stories to find them here later.'**
  String get emptyBookmarksMessage;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchQueryMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched “{query}”. Try different keywords.'**
  String emptySearchQueryMessage(String query);

  /// No description provided for @emptySearchDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'Try searching for topics, places, or reporters.'**
  String get emptySearchDefaultMessage;

  /// No description provided for @emptyNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get emptyNotificationsTitle;

  /// No description provided for @emptyNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'You have no new notifications.'**
  String get emptyNotificationsMessage;

  /// No description provided for @emptyFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'No stories yet'**
  String get emptyFeedTitle;

  /// No description provided for @emptyFeedMessage.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh or check back soon.'**
  String get emptyFeedMessage;

  /// No description provided for @emptyCommentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation'**
  String get emptyCommentsTitle;

  /// No description provided for @emptyCommentsMessage.
  ///
  /// In en, this message translates to:
  /// **'Be the first to share your thoughts.'**
  String get emptyCommentsMessage;

  /// No description provided for @exploreNewsAction.
  ///
  /// In en, this message translates to:
  /// **'Explore news'**
  String get exploreNewsAction;

  /// No description provided for @addCommentAction.
  ///
  /// In en, this message translates to:
  /// **'Add comment'**
  String get addCommentAction;

  /// No description provided for @bookmarksPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Stories'**
  String get bookmarksPageTitle;

  /// No description provided for @bookmarksLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading saved stories'**
  String get bookmarksLoadingMessage;

  /// No description provided for @bookmarksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved stories'**
  String get bookmarksEmptyTitle;

  /// No description provided for @bookmarksEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Save stories to build a reading list. Offline reading appears only for stories with a cached copy.'**
  String get bookmarksEmptyMessage;

  /// No description provided for @bookmarksBrowseNews.
  ///
  /// In en, this message translates to:
  /// **'Browse news'**
  String get bookmarksBrowseNews;

  /// No description provided for @bookmarksMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved stories unavailable'**
  String get bookmarksMissingTitle;

  /// No description provided for @bookmarksMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Some saved stories may have expired or been removed. They are no longer available from the current content source.'**
  String get bookmarksMissingMessage;

  /// No description provided for @bookmarksRefreshAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get bookmarksRefreshAction;

  /// No description provided for @bookmarksErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved stories unavailable'**
  String get bookmarksErrorTitle;

  /// No description provided for @bookmarksErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not load saved stories. Please try again.'**
  String get bookmarksErrorMessage;

  /// No description provided for @bookmarksRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Removed from Saved'**
  String get bookmarksRemovedMessage;

  /// No description provided for @bookmarksUndoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get bookmarksUndoAction;

  /// No description provided for @bookmarksSyncingMessage.
  ///
  /// In en, this message translates to:
  /// **'Syncing saved stories'**
  String get bookmarksSyncingMessage;

  /// No description provided for @bookmarksRetryMessage.
  ///
  /// In en, this message translates to:
  /// **'Try again to refresh saved story details.'**
  String get bookmarksRetryMessage;

  /// No description provided for @bookmarksSavedStorySemantic.
  ///
  /// In en, this message translates to:
  /// **'Saved story'**
  String get bookmarksSavedStorySemantic;

  /// No description provided for @bookmarksRemoveSemantic.
  ///
  /// In en, this message translates to:
  /// **'Remove from Saved'**
  String get bookmarksRemoveSemantic;

  /// No description provided for @notificationsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get notificationsPageTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in for alerts'**
  String get notificationsSignInTitle;

  /// No description provided for @notificationsSignInMessage.
  ///
  /// In en, this message translates to:
  /// **'Breaking news and digests are available after you sign in.'**
  String get notificationsSignInMessage;

  /// No description provided for @notificationsSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get notificationsSignInAction;

  /// No description provided for @notificationsLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading alerts'**
  String get notificationsLoadingMessage;

  /// No description provided for @notificationsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts unavailable'**
  String get notificationsErrorTitle;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Breaking news and story updates will appear here after they are sent.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsBrowseAction.
  ///
  /// In en, this message translates to:
  /// **'Browse news'**
  String get notificationsBrowseAction;

  /// No description provided for @notificationsUnreadSemantic.
  ///
  /// In en, this message translates to:
  /// **'Unread alert'**
  String get notificationsUnreadSemantic;

  /// No description provided for @notificationsReadSemantic.
  ///
  /// In en, this message translates to:
  /// **'Read alert'**
  String get notificationsReadSemantic;

  /// No description provided for @notificationsOpensSemantic.
  ///
  /// In en, this message translates to:
  /// **'Opens story'**
  String get notificationsOpensSemantic;

  /// No description provided for @notificationsMarkReadSemantic.
  ///
  /// In en, this message translates to:
  /// **'Mark alert as read'**
  String get notificationsMarkReadSemantic;

  /// No description provided for @notificationsTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsTodayLabel;

  /// No description provided for @notificationsYesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsYesterdayLabel;

  /// No description provided for @notificationsUnreadFilter.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsUnreadFilter;

  /// No description provided for @notificationsRetrySyncAction.
  ///
  /// In en, this message translates to:
  /// **'Retry read sync'**
  String get notificationsRetrySyncAction;

  /// No description provided for @notificationsReadSyncUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Read sync unavailable'**
  String get notificationsReadSyncUnavailable;

  /// No description provided for @notificationsSyncingRead.
  ///
  /// In en, this message translates to:
  /// **'Syncing read state'**
  String get notificationsSyncingRead;

  /// No description provided for @profilePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profilePageTitle;

  /// No description provided for @profileSettingsSemantic.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsSemantic;

  /// No description provided for @profileNewsPreferences.
  ///
  /// In en, this message translates to:
  /// **'News preferences'**
  String get profileNewsPreferences;

  /// No description provided for @profileLanguageTile.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguageTile;

  /// No description provided for @profileDistrictTile.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get profileDistrictTile;

  /// No description provided for @profileInterestsTile.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get profileInterestsTile;

  /// No description provided for @profileNotificationsTile.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotificationsTile;

  /// No description provided for @profileAlertsTile.
  ///
  /// In en, this message translates to:
  /// **'Alert preference'**
  String get profileAlertsTile;

  /// No description provided for @profileAlertsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Alerts enabled in this app'**
  String get profileAlertsEnabled;

  /// No description provided for @profileAlertsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Alerts disabled in this app'**
  String get profileAlertsDisabled;

  /// No description provided for @profileAppearanceTile.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearanceTile;

  /// No description provided for @profileThemeTile.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileThemeTile;

  /// No description provided for @profilePrivacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy and help'**
  String get profilePrivacySection;

  /// No description provided for @profilePrivacyTile.
  ///
  /// In en, this message translates to:
  /// **'Privacy controls'**
  String get profilePrivacyTile;

  /// No description provided for @profilePrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Current app controls and support contact'**
  String get profilePrivacySubtitle;

  /// No description provided for @profileHelpTile.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get profileHelpTile;

  /// No description provided for @profileHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact support or review app information'**
  String get profileHelpSubtitle;

  /// No description provided for @profileAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profileSignInTile.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get profileSignInTile;

  /// No description provided for @profileSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use email OTP for saved account features'**
  String get profileSignInSubtitle;

  /// No description provided for @profileSignOutTile.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOutTile;

  /// No description provided for @profileSignOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes active access on this device'**
  String get profileSignOutSubtitle;

  /// No description provided for @profileSignOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutDialogTitle;

  /// No description provided for @profileSignOutDialogContent.
  ///
  /// In en, this message translates to:
  /// **'This removes active account access from this device. Local preferences remain.'**
  String get profileSignOutDialogContent;

  /// No description provided for @profileSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOutConfirm;

  /// No description provided for @profileGuestReader.
  ///
  /// In en, this message translates to:
  /// **'Guest reader'**
  String get profileGuestReader;

  /// No description provided for @profileSignInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync account features.'**
  String get profileSignInPrompt;

  /// No description provided for @profileNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get profileNotSelected;

  /// No description provided for @profileNoTopics.
  ///
  /// In en, this message translates to:
  /// **'No topics selected'**
  String get profileNoTopics;

  /// No description provided for @profileThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// No description provided for @historyPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading history'**
  String get historyPageTitle;

  /// No description provided for @historySignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view history'**
  String get historySignInTitle;

  /// No description provided for @historySignInMessage.
  ///
  /// In en, this message translates to:
  /// **'Your reading history syncs when you sign in.'**
  String get historySignInMessage;

  /// No description provided for @historySignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get historySignInAction;

  /// No description provided for @historyLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load reading history. Try again.'**
  String get historyLoadError;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reading history yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Stories you open will show up here.'**
  String get historyEmptyMessage;

  /// No description provided for @historyExploreAction.
  ///
  /// In en, this message translates to:
  /// **'Explore news'**
  String get historyExploreAction;

  /// No description provided for @historyDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get historyDefaultLabel;

  /// No description provided for @articleLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading story'**
  String get articleLoadingMessage;

  /// No description provided for @articleSavedSemantic.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get articleSavedSemantic;

  /// No description provided for @articleSaveSemantic.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get articleSaveSemantic;

  /// No description provided for @articleMoreActionsSemantic.
  ///
  /// In en, this message translates to:
  /// **'More article actions'**
  String get articleMoreActionsSemantic;

  /// No description provided for @articleShareSemantic.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get articleShareSemantic;

  /// No description provided for @articleSourceSemantic.
  ///
  /// In en, this message translates to:
  /// **'Open source link'**
  String get articleSourceSemantic;

  /// No description provided for @articleReportSemantic.
  ///
  /// In en, this message translates to:
  /// **'Report story'**
  String get articleReportSemantic;

  /// No description provided for @articleReportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Report story'**
  String get articleReportDialogTitle;

  /// No description provided for @articleReportDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Choose why this story should be reviewed by the editorial team.'**
  String get articleReportDialogContent;

  /// No description provided for @articleReportOptionIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect or outdated'**
  String get articleReportOptionIncorrect;

  /// No description provided for @articleReportOptionHarmful.
  ///
  /// In en, this message translates to:
  /// **'Harmful or misleading'**
  String get articleReportOptionHarmful;

  /// No description provided for @articleReportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Report noted: {reason}'**
  String articleReportConfirm(String reason);

  /// No description provided for @articleOpenSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Open external source?'**
  String get articleOpenSourceTitle;

  /// No description provided for @articleOpenSourceContent.
  ///
  /// In en, this message translates to:
  /// **'This opens {host} outside NexVaani. External links are not managed by this app.'**
  String articleOpenSourceContent(String host);

  /// No description provided for @articleOpenSourceAction.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get articleOpenSourceAction;

  /// No description provided for @articleSourceLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the source link.'**
  String get articleSourceLinkError;

  /// No description provided for @articleNoConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get articleNoConnectionTitle;

  /// No description provided for @articleServerErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get articleServerErrorTitle;

  /// No description provided for @articleTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Story timed out'**
  String get articleTimeoutTitle;

  /// No description provided for @articleUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Story unavailable'**
  String get articleUnavailableTitle;

  /// No description provided for @articleUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This story isn\'t available anymore.'**
  String get articleUnavailableMessage;

  /// No description provided for @articleBodySemantic.
  ///
  /// In en, this message translates to:
  /// **'Article body'**
  String get articleBodySemantic;

  /// No description provided for @articleImageSemantic.
  ///
  /// In en, this message translates to:
  /// **'Article image'**
  String get articleImageSemantic;

  /// No description provided for @articleBreakingLabel.
  ///
  /// In en, this message translates to:
  /// **'Breaking'**
  String get articleBreakingLabel;

  /// No description provided for @articleMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Story text is unavailable for this article.'**
  String get articleMissingBody;

  /// No description provided for @articleCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close story'**
  String get articleCloseTooltip;

  /// No description provided for @articleTextSizeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reading text size'**
  String get articleTextSizeTooltip;

  /// No description provided for @searchPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchPageTitle;

  /// No description provided for @searchInputSemantic.
  ///
  /// In en, this message translates to:
  /// **'Search news'**
  String get searchInputSemantic;

  /// No description provided for @searchInputHint.
  ///
  /// In en, this message translates to:
  /// **'Search topics, districts, or headlines'**
  String get searchInputHint;

  /// No description provided for @searchInputSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Search news input'**
  String get searchInputSemanticLabel;

  /// No description provided for @searchTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type in English, Telugu, or both.'**
  String get searchTypeHint;

  /// No description provided for @searchSearchingNow.
  ///
  /// In en, this message translates to:
  /// **'Searching as you type…'**
  String get searchSearchingNow;

  /// No description provided for @searchCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get searchCategoriesTitle;

  /// No description provided for @searchCategoriesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Categories are unavailable right now.'**
  String get searchCategoriesUnavailable;

  /// No description provided for @searchResultsForQuery.
  ///
  /// In en, this message translates to:
  /// **'Searching for “{query}”…'**
  String searchResultsForQuery(String query);

  /// No description provided for @searchSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get searchSuggestionsTitle;

  /// No description provided for @searchSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Press Search to look for “{query}”.'**
  String searchSuggestionsHint(String query);

  /// No description provided for @searchRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentTitle;

  /// No description provided for @searchNoRecentMessage.
  ///
  /// In en, this message translates to:
  /// **'Your searches will appear here after you use Search.'**
  String get searchNoRecentMessage;

  /// No description provided for @searchClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get searchClearAll;

  /// No description provided for @searchRecentItemSemantic.
  ///
  /// In en, this message translates to:
  /// **'Recent search {query}'**
  String searchRecentItemSemantic(String query);

  /// No description provided for @searchRemoveRecentSemantic.
  ///
  /// In en, this message translates to:
  /// **'Remove recent search'**
  String get searchRemoveRecentSemantic;

  /// No description provided for @searchDistrictTitle.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get searchDistrictTitle;

  /// No description provided for @searchDistrictHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a district in onboarding or profile to search it here.'**
  String get searchDistrictHint;

  /// No description provided for @searchResultsUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Search unavailable'**
  String get searchResultsUnavailableTitle;

  /// No description provided for @searchResultsUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not load search results. Please try again.'**
  String get searchResultsUnavailableMessage;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String searchNoResultsTitle(String query);

  /// No description provided for @searchNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter phrase, check spelling, or search for a district, category, or broader topic.'**
  String get searchNoResultsMessage;

  /// No description provided for @searchNoResultsSemantic.
  ///
  /// In en, this message translates to:
  /// **'No search results for {query}'**
  String searchNoResultsSemantic(String query);

  /// No description provided for @commentInputReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply…'**
  String get commentInputReplyHint;

  /// No description provided for @commentInputHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment…'**
  String get commentInputHint;

  /// No description provided for @commentAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add comment. Please try again.'**
  String get commentAddFailed;

  /// No description provided for @commentAnonymousAuthor.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get commentAnonymousAuthor;

  /// No description provided for @commentAuthorBadge.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get commentAuthorBadge;

  /// No description provided for @commentModeratedBadge.
  ///
  /// In en, this message translates to:
  /// **'Moderated'**
  String get commentModeratedBadge;

  /// No description provided for @commentModeratedMessage.
  ///
  /// In en, this message translates to:
  /// **'This comment is under review'**
  String get commentModeratedMessage;

  /// No description provided for @commentReplyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get commentReplyAction;

  /// No description provided for @commentReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {user}'**
  String commentReplyingTo(String user);

  /// No description provided for @aboutVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersionLabel(String version);

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Regional news, built for you'**
  String get aboutTagline;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'NexVaani delivers trusted local and regional journalism in your language, for your community.'**
  String get aboutDescription;

  /// No description provided for @aboutSupportedLanguages.
  ///
  /// In en, this message translates to:
  /// **'Supported languages'**
  String get aboutSupportedLanguages;

  /// No description provided for @aboutCopyright.
  ///
  /// In en, this message translates to:
  /// **'© {year} NexVaani. All rights reserved.'**
  String aboutCopyright(String year);

  /// No description provided for @settingsClearCacheDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get settingsClearCacheDialogTitle;

  /// No description provided for @settingsClearCacheDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove cached articles and images. Your bookmarks and preferences will be kept.'**
  String get settingsClearCacheDialogMessage;

  /// No description provided for @settingsClearCacheAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClearCacheAction;

  /// No description provided for @settingsContactEmailValue.
  ///
  /// In en, this message translates to:
  /// **'Email: support@nexvaani.in'**
  String get settingsContactEmailValue;

  /// No description provided for @settingsAutoplayTile.
  ///
  /// In en, this message translates to:
  /// **'Auto-play'**
  String get settingsAutoplayTile;

  /// No description provided for @settingsParentalControlTile.
  ///
  /// In en, this message translates to:
  /// **'Parental Control'**
  String get settingsParentalControlTile;

  /// No description provided for @settingsParentalControlDesc.
  ///
  /// In en, this message translates to:
  /// **'Enabling parental controls blocks abusive content from your view.'**
  String get settingsParentalControlDesc;

  /// No description provided for @settingsTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get settingsTermsAndConditions;

  /// No description provided for @settingsLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more about NexVaani'**
  String get settingsLearnMore;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsAppearanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how NexVaani looks on your device.'**
  String get settingsAppearanceDescription;

  /// No description provided for @settingsLanguagePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguagePageTitle;

  /// No description provided for @settingsLanguageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get settingsLanguageUpdated;

  /// No description provided for @settingsNotificationInfo.
  ///
  /// In en, this message translates to:
  /// **'If you think you are missing notifications, follow these steps to receive all updates instantly.'**
  String get settingsNotificationInfo;

  /// No description provided for @settingsNotificationInfoControl.
  ///
  /// In en, this message translates to:
  /// **'Controls this app preference. System permission is managed by the OS.'**
  String get settingsNotificationInfoControl;

  /// No description provided for @settingsClearDataControlInfo.
  ///
  /// In en, this message translates to:
  /// **'Destructive: clears cache status, not account or preferences'**
  String get settingsClearDataControlInfo;

  /// No description provided for @settingsPrivacySummary.
  ///
  /// In en, this message translates to:
  /// **'Current in-app summary; contact support for policy requests'**
  String get settingsPrivacySummary;

  /// No description provided for @settingsSignOutDestructiveInfo.
  ///
  /// In en, this message translates to:
  /// **'Destructive: removes active access on this device'**
  String get settingsSignOutDestructiveInfo;

  /// No description provided for @settingsSignOutDialogContent.
  ///
  /// In en, this message translates to:
  /// **'This removes active account access from this device. Local preferences remain.'**
  String get settingsSignOutDialogContent;

  /// No description provided for @settingsClearDataDialogContent.
  ///
  /// In en, this message translates to:
  /// **'This clears cache status and in-memory images. Account data and preferences are not affected.'**
  String get settingsClearDataDialogContent;

  /// No description provided for @settingsContactSupportEmail.
  ///
  /// In en, this message translates to:
  /// **'Email support@nexvaani.in'**
  String get settingsContactSupportEmail;

  /// No description provided for @feedShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share this story.'**
  String get feedShareFailed;

  /// No description provided for @feedStorySaved.
  ///
  /// In en, this message translates to:
  /// **'Story saved'**
  String get feedStorySaved;

  /// No description provided for @feedStoryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Story removed from Saved'**
  String get feedStoryRemoved;

  /// No description provided for @feedSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not update saved story.'**
  String get feedSaveError;

  /// No description provided for @feedReactionAdded.
  ///
  /// In en, this message translates to:
  /// **'Reaction added'**
  String get feedReactionAdded;

  /// No description provided for @feedReactionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reaction removed'**
  String get feedReactionRemoved;

  /// No description provided for @feedActionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get feedActionClose;

  /// No description provided for @feedActionBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get feedActionBookmark;

  /// No description provided for @feedNotInterestedAction.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get feedNotInterestedAction;

  /// No description provided for @feedNotInterestedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide this story from your feed'**
  String get feedNotInterestedSubtitle;

  /// No description provided for @feedStoryHidden.
  ///
  /// In en, this message translates to:
  /// **'Story hidden'**
  String get feedStoryHidden;

  /// No description provided for @a11yNotInterested.
  ///
  /// In en, this message translates to:
  /// **'Mark as not interested'**
  String get a11yNotInterested;

  /// No description provided for @feedMoreActionsSemantic.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get feedMoreActionsSemantic;

  /// No description provided for @feedActionRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove Bookmark'**
  String get feedActionRemoveBookmark;

  /// No description provided for @feedActionSaveOffline.
  ///
  /// In en, this message translates to:
  /// **'Save to read offline'**
  String get feedActionSaveOffline;

  /// No description provided for @feedActionRemoveSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get feedActionRemoveSaved;

  /// No description provided for @feedSaveSemantic.
  ///
  /// In en, this message translates to:
  /// **'Save story'**
  String get feedSaveSemantic;

  /// No description provided for @feedRemoveSemantic.
  ///
  /// In en, this message translates to:
  /// **'Remove saved story'**
  String get feedRemoveSemantic;

  /// No description provided for @feedReadMoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get feedReadMoreLabel;

  /// No description provided for @feedReadMoreHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Read more for the full story.'**
  String get feedReadMoreHint;

  /// No description provided for @feedLoadingSummary.
  ///
  /// In en, this message translates to:
  /// **'Loading story summary'**
  String get feedLoadingSummary;

  /// No description provided for @feedStoryCount.
  ///
  /// In en, this message translates to:
  /// **'Story {current} of {total}. Swipe up for next story.'**
  String feedStoryCount(int current, int total);

  /// No description provided for @feedSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe up for next story'**
  String get feedSwipeHint;

  /// No description provided for @feedGestureCoach.
  ///
  /// In en, this message translates to:
  /// **'Swipe up for the next story. Use the top bar for feed controls.'**
  String get feedGestureCoach;

  /// No description provided for @feedImageUnavailableFor.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable for {title}'**
  String feedImageUnavailableFor(String title);

  /// No description provided for @feedStoryImageFor.
  ///
  /// In en, this message translates to:
  /// **'Story image for {title}'**
  String feedStoryImageFor(String title);

  /// No description provided for @feedNoImageLabel.
  ///
  /// In en, this message translates to:
  /// **'No image available'**
  String get feedNoImageLabel;

  /// No description provided for @feedLoadingStory.
  ///
  /// In en, this message translates to:
  /// **'Loading story'**
  String get feedLoadingStory;

  /// No description provided for @feedLoadingStories.
  ///
  /// In en, this message translates to:
  /// **'Loading stories'**
  String get feedLoadingStories;

  /// No description provided for @feedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get feedJustNow;

  /// No description provided for @feedSourceVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified story'**
  String get feedSourceVerified;

  /// No description provided for @feedDismissTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get feedDismissTooltip;

  /// No description provided for @feedRegenerateSummary.
  ///
  /// In en, this message translates to:
  /// **'Regenerate summary'**
  String get feedRegenerateSummary;

  /// No description provided for @feedBreakingLabel.
  ///
  /// In en, this message translates to:
  /// **'Breaking'**
  String get feedBreakingLabel;

  /// No description provided for @feedChangeLanguageSemantic.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get feedChangeLanguageSemantic;

  /// No description provided for @feedRefreshStoriesSemantic.
  ///
  /// In en, this message translates to:
  /// **'Refresh stories'**
  String get feedRefreshStoriesSemantic;

  /// No description provided for @feedAlertsUnreadSemantic.
  ///
  /// In en, this message translates to:
  /// **'Alerts, {count} unread'**
  String feedAlertsUnreadSemantic(int count);

  /// No description provided for @feedAlertsSemantic.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get feedAlertsSemantic;

  /// No description provided for @a11yDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get a11yDismiss;

  /// No description provided for @a11yLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get a11yLoading;

  /// No description provided for @a11yBookmarkSave.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get a11yBookmarkSave;

  /// No description provided for @a11yBookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get a11yBookmarkRemove;

  /// No description provided for @a11yLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get a11yLike;

  /// No description provided for @a11yUnlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get a11yUnlike;

  /// No description provided for @a11yCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category: {label}'**
  String a11yCategoryLabel(String label);

  /// No description provided for @a11yVideoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video unavailable'**
  String get a11yVideoUnavailable;

  /// No description provided for @a11yBreakingNewsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open breaking story'**
  String get a11yBreakingNewsOpen;

  /// No description provided for @a11yBreakingNewsDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss breaking story'**
  String get a11yBreakingNewsDismiss;

  /// No description provided for @a11yClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get a11yClearSearch;

  /// No description provided for @a11ySearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get a11ySearch;

  /// No description provided for @a11yPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get a11yPasswordShow;

  /// No description provided for @a11yPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get a11yPasswordHide;

  /// No description provided for @a11yButtonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get a11yButtonLoading;

  /// No description provided for @a11yVerifiedSource.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get a11yVerifiedSource;

  /// No description provided for @a11ySourceMeta.
  ///
  /// In en, this message translates to:
  /// **'Source {source}'**
  String a11ySourceMeta(String source);

  /// No description provided for @a11yLocationMeta.
  ///
  /// In en, this message translates to:
  /// **'Location {location}'**
  String a11yLocationMeta(String location);

  /// No description provided for @a11yPublishedMeta.
  ///
  /// In en, this message translates to:
  /// **'Published {time}'**
  String a11yPublishedMeta(String time);

  /// No description provided for @a11yCommentShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get a11yCommentShare;

  /// No description provided for @a11yCommentListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get a11yCommentListen;

  /// No description provided for @a11yCommentMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get a11yCommentMore;

  /// No description provided for @a11yStoryComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get a11yStoryComment;

  /// No description provided for @jobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs & Exams'**
  String get jobsTitle;

  /// No description provided for @jobsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get jobsFilterAll;

  /// No description provided for @jobsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load jobs. Try again.'**
  String get jobsLoadError;

  /// No description provided for @jobsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No jobs right now'**
  String get jobsEmptyTitle;

  /// No description provided for @jobsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Check back soon for new government jobs and exam alerts.'**
  String get jobsEmptyMessage;

  /// No description provided for @jobsOpenOfficialSource.
  ///
  /// In en, this message translates to:
  /// **'Official source'**
  String get jobsOpenOfficialSource;

  /// No description provided for @jobsOpenSourceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the official source'**
  String get jobsOpenSourceFailed;

  /// No description provided for @jobsDeadlineToday.
  ///
  /// In en, this message translates to:
  /// **'Closes today'**
  String get jobsDeadlineToday;

  /// No description provided for @jobsDeadlineInDays.
  ///
  /// In en, this message translates to:
  /// **'Closes in {days} days'**
  String jobsDeadlineInDays(int days);

  /// No description provided for @jobsPostsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} posts'**
  String jobsPostsCount(int count);

  /// No description provided for @horoscopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Horoscope'**
  String get horoscopeTitle;

  /// No description provided for @horoscopeChooseSign.
  ///
  /// In en, this message translates to:
  /// **'Choose your sign'**
  String get horoscopeChooseSign;

  /// No description provided for @horoscopeDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'For entertainment purposes only.'**
  String get horoscopeDisclaimer;

  /// No description provided for @horoscopePickPrompt.
  ///
  /// In en, this message translates to:
  /// **'Pick a sign to begin'**
  String get horoscopePickPrompt;

  /// No description provided for @horoscopePickPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Select your zodiac sign above to see today\'s reading.'**
  String get horoscopePickPromptMessage;

  /// No description provided for @horoscopeUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get horoscopeUnavailableTitle;

  /// No description provided for @horoscopeUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Today\'s reading isn\'t published yet. Check back soon.'**
  String get horoscopeUnavailableMessage;

  /// No description provided for @horoscopeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load today\'s horoscope. Try again.'**
  String get horoscopeLoadError;

  /// No description provided for @magazinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Magazines'**
  String get magazinesTitle;

  /// No description provided for @magazinesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load magazines. Try again.'**
  String get magazinesLoadError;

  /// No description provided for @magazinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No magazines yet'**
  String get magazinesEmptyTitle;

  /// No description provided for @magazinesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New digital editions will appear here.'**
  String get magazinesEmptyMessage;

  /// No description provided for @magazinesContents.
  ///
  /// In en, this message translates to:
  /// **'In this edition'**
  String get magazinesContents;

  /// No description provided for @magazinesEmptyEditionTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get magazinesEmptyEditionTitle;

  /// No description provided for @magazinesEmptyEditionMessage.
  ///
  /// In en, this message translates to:
  /// **'This edition has no articles yet.'**
  String get magazinesEmptyEditionMessage;

  /// No description provided for @buzzTitle.
  ///
  /// In en, this message translates to:
  /// **'Buzz'**
  String get buzzTitle;

  /// No description provided for @buzzLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load Buzz. Try again.'**
  String get buzzLoadError;

  /// No description provided for @buzzEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No buzz right now'**
  String get buzzEmptyTitle;

  /// No description provided for @buzzEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Fresh entertainment and viral stories will show up here.'**
  String get buzzEmptyMessage;

  /// No description provided for @buzzEntertainmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get buzzEntertainmentLabel;

  /// No description provided for @cricketTitle.
  ///
  /// In en, this message translates to:
  /// **'Cricket Scores'**
  String get cricketTitle;

  /// No description provided for @cricketTabLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get cricketTabLive;

  /// No description provided for @cricketTabRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get cricketTabRecent;

  /// No description provided for @cricketTabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get cricketTabUpcoming;

  /// No description provided for @cricketLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load matches. Try again.'**
  String get cricketLoadError;

  /// No description provided for @cricketEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get cricketEmptyTitle;

  /// No description provided for @cricketEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no matches to show right now.'**
  String get cricketEmptyMessage;

  /// No description provided for @cricketSampleDataBanner.
  ///
  /// In en, this message translates to:
  /// **'Sample data — live scores require a licensed provider.'**
  String get cricketSampleDataBanner;

  /// No description provided for @cricketScorecardTitle.
  ///
  /// In en, this message translates to:
  /// **'Scorecard'**
  String get cricketScorecardTitle;

  /// No description provided for @cricketScorecardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A detailed scorecard for this match will be available once a licensed cricket data provider is connected.'**
  String get cricketScorecardUnavailable;

  /// No description provided for @locationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationSettingsTitle;

  /// No description provided for @locationMandalLabel.
  ///
  /// In en, this message translates to:
  /// **'Mandal'**
  String get locationMandalLabel;

  /// No description provided for @locationLocalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Locality'**
  String get locationLocalityLabel;

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get locationNotSet;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverTitle;

  /// No description provided for @discoverJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs & Exams'**
  String get discoverJobs;

  /// No description provided for @discoverHoroscope.
  ///
  /// In en, this message translates to:
  /// **'Horoscope'**
  String get discoverHoroscope;

  /// No description provided for @discoverMagazines.
  ///
  /// In en, this message translates to:
  /// **'Magazines'**
  String get discoverMagazines;

  /// No description provided for @discoverBuzz.
  ///
  /// In en, this message translates to:
  /// **'Buzz'**
  String get discoverBuzz;

  /// No description provided for @discoverCricket.
  ///
  /// In en, this message translates to:
  /// **'Cricket'**
  String get discoverCricket;

  /// No description provided for @trustCard.
  ///
  /// In en, this message translates to:
  /// **'Source & Trust'**
  String get trustCard;

  /// No description provided for @trustVerifiedSource.
  ///
  /// In en, this message translates to:
  /// **'Verified Source'**
  String get trustVerifiedSource;

  /// No description provided for @trustOfficialSource.
  ///
  /// In en, this message translates to:
  /// **'Official Source'**
  String get trustOfficialSource;

  /// No description provided for @trustPartnerSource.
  ///
  /// In en, this message translates to:
  /// **'Partner Source'**
  String get trustPartnerSource;

  /// No description provided for @trustCommunityReport.
  ///
  /// In en, this message translates to:
  /// **'Community Report'**
  String get trustCommunityReport;

  /// No description provided for @trustDeveloping.
  ///
  /// In en, this message translates to:
  /// **'Developing Story'**
  String get trustDeveloping;

  /// No description provided for @trustDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get trustDisputed;

  /// No description provided for @trustUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get trustUnverified;

  /// No description provided for @trustOriginalPublication.
  ///
  /// In en, this message translates to:
  /// **'Originally published'**
  String get trustOriginalPublication;

  /// No description provided for @trustLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get trustLastUpdated;

  /// No description provided for @trustPrimarySource.
  ///
  /// In en, this message translates to:
  /// **'Primary Source'**
  String get trustPrimarySource;

  /// No description provided for @trustSupportingSources.
  ///
  /// In en, this message translates to:
  /// **'Supporting Sources'**
  String get trustSupportingSources;

  /// No description provided for @trustCorrections.
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get trustCorrections;

  /// No description provided for @trustNoCorrections.
  ///
  /// In en, this message translates to:
  /// **'No corrections recorded'**
  String get trustNoCorrections;

  /// No description provided for @trustSponsored.
  ///
  /// In en, this message translates to:
  /// **'Sponsored Content'**
  String get trustSponsored;

  /// No description provided for @trustSponsorDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Disclosure'**
  String get trustSponsorDisclosure;

  /// No description provided for @trustLastVerified.
  ///
  /// In en, this message translates to:
  /// **'Last verified'**
  String get trustLastVerified;

  /// No description provided for @trustOfflineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Full trust details unavailable offline'**
  String get trustOfflineUnavailable;

  /// No description provided for @trustReportContent.
  ///
  /// In en, this message translates to:
  /// **'Report this content'**
  String get trustReportContent;

  /// No description provided for @trustShowMoreSources.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more sources'**
  String trustShowMoreSources(int count);

  /// No description provided for @trustShowFewerSources.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get trustShowFewerSources;

  /// No description provided for @trustUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'Unknown source'**
  String get trustUnknownSource;

  /// No description provided for @trustReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by {authorName}'**
  String trustReportedBy(String authorName);

  /// No description provided for @trustDevelopingBanner.
  ///
  /// In en, this message translates to:
  /// **'This story is developing. Details may change.'**
  String get trustDevelopingBanner;

  /// No description provided for @trustCorrectionsPending.
  ///
  /// In en, this message translates to:
  /// **'This article has {count} corrections. Open the full story to view them.'**
  String trustCorrectionsPending(int count);

  /// No description provided for @trustSection.
  ///
  /// In en, this message translates to:
  /// **'Source & Trust'**
  String get trustSection;

  /// No description provided for @verificationExplainVerified.
  ///
  /// In en, this message translates to:
  /// **'Our editors verified the primary source of this story'**
  String get verificationExplainVerified;

  /// No description provided for @verificationExplainOfficial.
  ///
  /// In en, this message translates to:
  /// **'This story cites official government or institutional sources'**
  String get verificationExplainOfficial;

  /// No description provided for @verificationExplainPartner.
  ///
  /// In en, this message translates to:
  /// **'Published by a NexVaani editorial partner'**
  String get verificationExplainPartner;

  /// No description provided for @verificationExplainCommunity.
  ///
  /// In en, this message translates to:
  /// **'Submitted by a community contributor — independently reviewed'**
  String get verificationExplainCommunity;

  /// No description provided for @verificationExplainDeveloping.
  ///
  /// In en, this message translates to:
  /// **'This story is in progress. Check back for updates'**
  String get verificationExplainDeveloping;

  /// No description provided for @verificationExplainDisputed.
  ///
  /// In en, this message translates to:
  /// **'The accuracy of claims in this story has been questioned. Read with care'**
  String get verificationExplainDisputed;

  /// No description provided for @verificationExplainUnverified.
  ///
  /// In en, this message translates to:
  /// **'This story has not yet been independently verified by NexVaani editors'**
  String get verificationExplainUnverified;

  /// No description provided for @trustIndicatorVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified source'**
  String get trustIndicatorVerified;

  /// No description provided for @trustIndicatorOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official source'**
  String get trustIndicatorOfficial;

  /// No description provided for @trustIndicatorDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed content — read with care'**
  String get trustIndicatorDisputed;

  /// No description provided for @trustIndicatorDeveloping.
  ///
  /// In en, this message translates to:
  /// **'Developing story'**
  String get trustIndicatorDeveloping;

  /// No description provided for @whyThisStory.
  ///
  /// In en, this message translates to:
  /// **'Why you\'re seeing this'**
  String get whyThisStory;

  /// No description provided for @whyBreakingNews.
  ///
  /// In en, this message translates to:
  /// **'This is a breaking news story of public importance'**
  String get whyBreakingNews;

  /// No description provided for @whySelectedLocality.
  ///
  /// In en, this message translates to:
  /// **'You follow {localityName}'**
  String whySelectedLocality(String localityName);

  /// No description provided for @whySelectedMandal.
  ///
  /// In en, this message translates to:
  /// **'You selected {mandalName} as your area'**
  String whySelectedMandal(String mandalName);

  /// No description provided for @whySelectedDistrict.
  ///
  /// In en, this message translates to:
  /// **'You selected {districtName} as your district'**
  String whySelectedDistrict(String districtName);

  /// No description provided for @whySelectedState.
  ///
  /// In en, this message translates to:
  /// **'You selected {stateName} as your state'**
  String whySelectedState(String stateName);

  /// No description provided for @whyFollowedTopic.
  ///
  /// In en, this message translates to:
  /// **'It matches your interest in {topicName}'**
  String whyFollowedTopic(String topicName);

  /// No description provided for @whyChosenLanguage.
  ///
  /// In en, this message translates to:
  /// **'It\'s in your chosen language'**
  String get whyChosenLanguage;

  /// No description provided for @whyEditoriallyFeatured.
  ///
  /// In en, this message translates to:
  /// **'Our editors highlighted this story'**
  String get whyEditoriallyFeatured;

  /// No description provided for @whyTrending.
  ///
  /// In en, this message translates to:
  /// **'This story is trending right now'**
  String get whyTrending;

  /// No description provided for @whyGeneralFeed.
  ///
  /// In en, this message translates to:
  /// **'This story is part of your general news feed'**
  String get whyGeneralFeed;

  /// No description provided for @whyAdjustLocation.
  ///
  /// In en, this message translates to:
  /// **'Update my location'**
  String get whyAdjustLocation;

  /// No description provided for @whyManageTopics.
  ///
  /// In en, this message translates to:
  /// **'Manage my topics'**
  String get whyManageTopics;

  /// No description provided for @whyShowFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer like this'**
  String get whyShowFewer;

  /// No description provided for @whyShowFewerDone.
  ///
  /// In en, this message translates to:
  /// **'Preference saved'**
  String get whyShowFewerDone;

  /// No description provided for @whyUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get whyUndo;

  /// No description provided for @whyPublicImportanceNote.
  ///
  /// In en, this message translates to:
  /// **'Important public news may appear regardless of your preferences'**
  String get whyPublicImportanceNote;

  /// No description provided for @localImpact.
  ///
  /// In en, this message translates to:
  /// **'Local Impact'**
  String get localImpact;

  /// No description provided for @localImpactAnnounced.
  ///
  /// In en, this message translates to:
  /// **'Announced'**
  String get localImpactAnnounced;

  /// No description provided for @localImpactConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get localImpactConfirmed;

  /// No description provided for @localImpactChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get localImpactChanged;

  /// No description provided for @localImpactCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get localImpactCancelled;

  /// No description provided for @localImpactExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get localImpactExpired;

  /// No description provided for @localImpactWhoAffected.
  ///
  /// In en, this message translates to:
  /// **'Who is affected'**
  String get localImpactWhoAffected;

  /// No description provided for @localImpactEffectiveAt.
  ///
  /// In en, this message translates to:
  /// **'Effective from'**
  String get localImpactEffectiveAt;

  /// No description provided for @localImpactDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get localImpactDeadline;

  /// No description provided for @localImpactVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified {time} ago'**
  String localImpactVerified(String time);

  /// No description provided for @localImpactOfficialSource.
  ///
  /// In en, this message translates to:
  /// **'Official Source'**
  String get localImpactOfficialSource;

  /// No description provided for @localImpactOfficialContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get localImpactOfficialContact;

  /// No description provided for @localImpactTimezoneNote.
  ///
  /// In en, this message translates to:
  /// **'Times shown in your local timezone'**
  String get localImpactTimezoneNote;

  /// No description provided for @localImpactPastImpacts.
  ///
  /// In en, this message translates to:
  /// **'Past impacts'**
  String get localImpactPastImpacts;

  /// No description provided for @localImpactOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline — please verify current status at official source'**
  String get localImpactOfflineNotice;

  /// No description provided for @localImpactServiceInterruption.
  ///
  /// In en, this message translates to:
  /// **'Service Interruption'**
  String get localImpactServiceInterruption;

  /// No description provided for @localImpactRoadClosure.
  ///
  /// In en, this message translates to:
  /// **'Road Closure'**
  String get localImpactRoadClosure;

  /// No description provided for @localImpactWeatherAlert.
  ///
  /// In en, this message translates to:
  /// **'Weather Alert'**
  String get localImpactWeatherAlert;

  /// No description provided for @localImpactDeadlineType.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get localImpactDeadlineType;

  /// No description provided for @localImpactExamSchedule.
  ///
  /// In en, this message translates to:
  /// **'Exam Schedule'**
  String get localImpactExamSchedule;

  /// No description provided for @localImpactSchoolUpdate.
  ///
  /// In en, this message translates to:
  /// **'School Update'**
  String get localImpactSchoolUpdate;

  /// No description provided for @localImpactTransportChange.
  ///
  /// In en, this message translates to:
  /// **'Transport Change'**
  String get localImpactTransportChange;

  /// No description provided for @localImpactGovService.
  ///
  /// In en, this message translates to:
  /// **'Government Service'**
  String get localImpactGovService;

  /// No description provided for @localImpactPublicSafety.
  ///
  /// In en, this message translates to:
  /// **'Public Safety'**
  String get localImpactPublicSafety;

  /// No description provided for @localImpactEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get localImpactEvent;

  /// No description provided for @localImpactOther.
  ///
  /// In en, this message translates to:
  /// **'Local Update'**
  String get localImpactOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'bn',
        'en',
        'gu',
        'hi',
        'kn',
        'ml',
        'mr',
        'ta',
        'te'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
