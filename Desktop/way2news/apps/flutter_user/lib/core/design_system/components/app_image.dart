import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../design_tokens.dart';

/// Design-system image widget.
///
/// Wraps [CachedNetworkImage] with the project's defaults so callers can't
/// forget the placeholder, error widget, or cache tuning. Use this in
/// preference to `Image.network` everywhere in the app.
///
/// Defaults are tuned for the feed:
/// * `memCacheWidth` clamps to the device pixel width to avoid wasting RAM.
/// * `fadeInDuration` is 200ms — fast enough to feel instant, slow enough
///   to mask HTTP jitter.
/// * `placeholder` is a neutral surface so layout doesn't jump.
/// * `errorWidget` shows a muted image-not-supported icon.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.semanticLabel,
    this.maxCacheWidth = 1400,
    this.minCacheWidth = 320,
  });

  /// Convenience: square thumbnail.
  const AppImage.thumb({
    super.key,
    required this.url,
    required double size,
    this.borderRadius,
    this.semanticLabel,
  })  : width = size,
        height = size,
        fit = BoxFit.cover,
        maxCacheWidth = 800,
        minCacheWidth = 80;

  /// Network URL to load. Pass `null` to render a placeholder (used when the
  /// caller doesn't know yet whether the URL is set).
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final int maxCacheWidth;
  final int minCacheWidth;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null || url.isEmpty) {
      return _placeholder(context);
    }

    final cacheWidth = width == null
        ? null
        : (width! * MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(minCacheWidth, maxCacheWidth)
            .toInt();

    Widget image = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: cacheWidth,
      maxWidthDiskCache: cacheWidth,
      fadeInDuration: AppDurations.fast,
      placeholder: (_, __) => _placeholder(context),
      errorWidget: (_, __, ___) => _errorWidget(context),
    );

    if (semanticLabel != null) {
      image = Semantics(
        label: semanticLabel,
        image: true,
        child: image,
      );
    }

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.surfacePressedOf(context),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _errorWidget(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.surfacePressedOf(context),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: (height ?? 32) / 2,
        color: AppColors.onSurfaceMutedOf(context),
      ),
    );
  }
}
