import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/worker_portfolio_item.dart';

class PortfolioGallery extends StatelessWidget {
  const PortfolioGallery({
    super.key,
    required this.items,
    this.onAdd,
    this.onDelete,
    this.editable = false,
  });

  final List<WorkerPortfolioItem> items;
  final VoidCallback? onAdd;
  final void Function(WorkerPortfolioItem item)? onDelete;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && !editable) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length + (editable ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (editable && index == items.length) {
            return _AddTile(onTap: onAdd);
          }
          final item = items[index];
          return _PhotoTile(
            item: item,
            onDelete: editable && onDelete != null
                ? () => onDelete!(item)
                : null,
          );
        },
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.item, this.onDelete});

  final WorkerPortfolioItem item;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: CachedNetworkImage(
            imageUrl: item.imageUrl,
            width: 120,
            height: 120,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              color: AppColors.surfaceMuted,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              color: AppColors.surfaceMuted,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        if (onDelete != null)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onDelete,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          width: 120,
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColors.primary,
            size: 32,
          ),
        ),
      ),
    );
  }
}
