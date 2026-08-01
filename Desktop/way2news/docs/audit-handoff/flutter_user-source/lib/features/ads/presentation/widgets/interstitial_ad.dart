import 'package:flutter/material.dart';
import 'dart:async';
import '../../../../core/design_system/design_system.dart';
import '../utils/ad_launcher.dart';

class InterstitialAd extends StatefulWidget {
  final String imageUrl;
  final String title;
  final String description;
  final String targetUrl;
  final String brandName;
  final int adDuration;
  final VoidCallback onAdDismissed;

  /// H10: optional tap callback. If `null`, the widget launches
  /// [targetUrl] via [AdLauncher].
  final VoidCallback? onAdTapped;

  const InterstitialAd({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.targetUrl,
    required this.brandName,
    required this.adDuration,
    required this.onAdDismissed,
    this.onAdTapped,
  });

  @override
  State<InterstitialAd> createState() => _InterstitialAdState();
}

class _InterstitialAdState extends State<InterstitialAd> {
  Timer? _timer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.adDuration;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      // B1: guard the async gap. The timer keeps firing every second
      // even after the user has manually dismissed the ad (e.g. via the
      // Skip button) or after the parent route was popped. Calling
      // setState on a disposed widget throws "Looking up a deactivated
      // widget's ancestor"; invoking `onAdDismissed` against a dead
      // BuildContext can also show a SnackBar on a disposed screen.
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _remainingSeconds--;
        if (_remainingSeconds <= 0) {
          timer.cancel();
          _timer = null;
          widget.onAdDismissed();
        }
      });
    });
  }

  void _handleSkip() {
    _timer?.cancel();
    _timer = null;
    // B1: gate the manual skip path on mounted state too.
    if (!mounted) return;
    widget.onAdDismissed();
  }

  void _handleAdTapped() {
    // B1: tap should also noop if the widget was disposed mid-animation.
    if (!mounted) return;
    final override = widget.onAdTapped;
    if (override != null) {
      override();
    } else {
      // H10: open the URL by default.
      AdLauncher.open(context, widget.targetUrl);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent back navigation
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: GestureDetector(
                    onTap: _handleSkip,
                    behavior: HitTestBehavior.opaque,
                    child: _buildSkipButton(),
                  ),
                ),
              ),
              // Ad content
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Ad image
                    Container(
                      width: double.infinity,
                      height: 200,
                      margin: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfacePressed,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        // B2: use AppImage (CachedNetworkImage + placeholder +
                        // errorWidget) rather than bare Image.network.
                        child: AppImage(
                          url: widget.imageUrl,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    // Brand name
                    Text(
                      widget.brandName,
                      style: AppTextStyles.heroHeadline.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.md),
                    // Title
                    Text(
                      widget.title,
                      style: AppTextStyles.feedHeadline.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    // Description
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Text(
                        widget.description,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    // CTA Button
                    ElevatedButton(
                      onPressed: _handleAdTapped,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        minimumSize: Size(200, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        'Learn More',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.md),
                    // Skip text
                    Text(
                      'Ad will skip in ${_remainingSeconds} seconds',
                      style: AppTextStyles.bodyXSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkipButton() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.skip_next,
            color: Colors.white,
            size: 18,
          ),
          SizedBox(width: 4),
          Text(
            'Skip Ad',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}