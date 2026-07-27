import 'package:flutter/material.dart';
import 'app_banner.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.semanticLabel,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return AppBanner(
      message: message,
      semanticLabel: semanticLabel ?? message,
      tone: AppBannerTone.offline,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}
