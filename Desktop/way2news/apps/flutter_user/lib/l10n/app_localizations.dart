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
  /// **'Way2News'**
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
  /// **'About Way2News'**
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
