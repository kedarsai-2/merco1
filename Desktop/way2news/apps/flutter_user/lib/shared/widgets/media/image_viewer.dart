import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import '../../../core/design_system/design_system.dart';

/// Full-screen pinch-to-zoom image viewer with gallery support.
class AppImageViewer extends StatelessWidget {
  const AppImageViewer({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
    this.heroTag,
  });

  final List<String> imageUrls;
  final int initialIndex;
  final String? heroTag;

  static Future<void> show(
    BuildContext context, {
    required List<String> imageUrls,
    int initialIndex = 0,
    String? heroTag,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: AppImageViewer(
              imageUrls: imageUrls,
              initialIndex: initialIndex,
              heroTag: heroTag,
            ),
          );
        },
        transitionDuration: AppMotion.duration(context, AppDurations.base),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(AppIcons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (imageUrls.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.base),
              child: Center(
                child: Text(
                  '${initialIndex + 1} / ${imageUrls.length}',
                  style: AppTextStyles.caption.copyWith(color: Colors.white70),
                ),
              ),
            ),
        ],
      ),
      body: imageUrls.length == 1
          ? _SingleImage(url: imageUrls.first, heroTag: heroTag)
          : PhotoViewGallery.builder(
              itemCount: imageUrls.length,
              pageController: PageController(initialPage: initialIndex),
              builder: (context, index) {
                return PhotoViewGalleryPageOptions(
                  imageProvider: CachedNetworkImageProvider(imageUrls[index]),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 3,
                  heroAttributes: index == initialIndex && heroTag != null
                      ? PhotoViewHeroAttributes(tag: heroTag!)
                      : null,
                );
              },
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),
    );
  }
}

class _SingleImage extends StatelessWidget {
  const _SingleImage({required this.url, this.heroTag});

  final String url;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (_, __) => const Center(
        child: CircularProgressIndicator(color: Colors.white54),
      ),
      errorWidget: (_, __, ___) => const Icon(
        Icons.broken_image_outlined,
        color: Colors.white54,
        size: 48,
      ),
    );

    if (heroTag != null) {
      return Hero(tag: heroTag!, child: image);
    }
    return PhotoView(
      imageProvider: CachedNetworkImageProvider(url),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 3,
      backgroundDecoration: const BoxDecoration(color: Colors.black),
    );
  }
}

/// Tappable network image that opens the full-screen viewer.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    required this.heroTag,
    this.aspectRatio = 16 / 9,
    this.borderRadius,
  });

  final String imageUrl;
  final String heroTag;
  final double aspectRatio;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AppImageViewer.show(
        context,
        imageUrls: [imageUrl],
        heroTag: heroTag,
      ),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Hero(
          tag: heroTag,
          child: ClipRRect(
            borderRadius: borderRadius ?? AppRadius.card,
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  const AppSkeleton.box(height: double.infinity),
              errorWidget: (_, __, ___) => ColoredBox(
                color: AppColors.surfacePressed,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
