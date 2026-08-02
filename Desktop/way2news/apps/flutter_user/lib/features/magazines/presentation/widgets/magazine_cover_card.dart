import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/models/magazine.dart';

class MagazineCoverCard extends StatelessWidget {
  const MagazineCoverCard({
    super.key,
    required this.edition,
    required this.onTap,
  });

  final MagazineEdition edition;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: edition.title,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: ClipRRect(
                borderRadius: AppRadius.card,
                child: edition.coverImageUrl != null
                    ? AppImage(url: edition.coverImageUrl!)
                    : Container(
                        color: AppColors.surfaceRaisedOf(context),
                        alignment: Alignment.center,
                        child: Icon(
                          AppIcons.magazine,
                          size: 40,
                          color: AppColors.onSurfaceMutedOf(context),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              edition.title,
              style: AppTextStyles.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
