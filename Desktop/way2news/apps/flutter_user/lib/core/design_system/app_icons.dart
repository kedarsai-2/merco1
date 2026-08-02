import 'package:flutter/material.dart';

/// Semantic icon mapping for the NexVaani platform.
/// Outlined by default; use [active] variants for selected states.
abstract final class AppIcons {
  AppIcons._();

  static const double size = 24;
  static const double chipSize = 12;

  // Navigation
  static const home = Icons.home_outlined;
  static const homeActive = Icons.home_rounded;
  static const search = Icons.search;
  static const bookmarks = Icons.bookmark_border;
  static const bookmarksActive = Icons.bookmark_rounded;
  static const profile = Icons.person_outline;
  static const profileActive = Icons.person_rounded;
  static const notifications = Icons.notifications_none_rounded;
  static const notificationsActive = Icons.notifications_rounded;

  // Article actions
  static const bookmark = Icons.bookmark_add_outlined;
  static const bookmarkFilled = Icons.bookmark;
  static const share = Icons.ios_share_rounded;
  static const comment = Icons.chat_bubble_outline_rounded;
  static const like = Icons.favorite_border_rounded;
  static const likeFilled = Icons.favorite_rounded;
  static const textToSpeech = Icons.volume_up_outlined;
  static const more = Icons.more_horiz_rounded;
  static const notInterested = Icons.visibility_off_rounded;

  // Editorial / reporter
  static const edit = Icons.edit_outlined;
  static const approve = Icons.check_circle_outline_rounded;
  static const reject = Icons.cancel_outlined;
  static const refresh = Icons.refresh_rounded;
  static const schedule = Icons.schedule_rounded;
  static const camera = Icons.photo_camera_outlined;
  static const mic = Icons.mic_outlined;

  // Metadata
  static const location = Icons.location_on_outlined;
  static const trending = Icons.local_fire_department_outlined;
  static const featured = Icons.star_outline_rounded;
  static const breaking = Icons.bolt_rounded;
  static const menu = Icons.menu_rounded;
  static const close = Icons.close_rounded;
  static const back = Icons.arrow_back_rounded;
  static const forward = Icons.arrow_forward_rounded;
  static const language = Icons.translate_rounded;
  static const darkMode = Icons.dark_mode_outlined;
  static const lightMode = Icons.light_mode_outlined;
  static const settings = Icons.settings_outlined;
  static const privacy = Icons.shield_outlined;
  static const info = Icons.info_outline_rounded;

  // Content verticals & utilities
  static const openExternal = Icons.open_in_new_rounded;
  static const time = Icons.schedule_rounded;
  static const filter = Icons.tune_rounded;
  static const jobs = Icons.work_outline_rounded;
  static const magazine = Icons.menu_book_outlined;
  static const buzz = Icons.auto_awesome_outlined;
  static const sports = Icons.sports_cricket_outlined;
  static const horoscope = Icons.brightness_3_outlined;
  static const check = Icons.check_rounded;

  /// Returns outlined or filled icon based on [isActive].
  static IconData navIcon(IconData outlined, IconData filled, bool isActive) =>
      isActive ? filled : outlined;
}
