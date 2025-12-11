import 'package:car_fixer/utils/text_style.dart';
import '../model/workshop.dart';
import 'package:flutter/material.dart';
import 'app_color.dart';

class WorkshopCard extends StatelessWidget {
  final Workshop workshop;
  final VoidCallback? onTap;

  const WorkshopCard({
    super.key,
    required this.workshop,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(12),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _Thumb(imageUrl: workshop.imageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: _Texts(workshop: workshop),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatefulWidget {
  final String imageUrl;
  const _Thumb({required this.imageUrl});

  @override
  State<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends State<_Thumb> {
  static const _w = 120.0;
  static const _h = 120.0;
  static const _timeout = Duration(seconds: 5);
  static const _fallbackAsset = 'assets/images/carFixer_logo.png';

  bool _loaded = false;
  bool _timedOut = false;

  @override
  void initState() {
    super.initState();
    _armTimeout();
  }

  @override
  void didUpdateWidget(covariant _Thumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      setState(() {
        _loaded = false;
        _timedOut = false;
      });
      _armTimeout();
    }
  }

  void _armTimeout() {
    Future.delayed(_timeout, () {
      if (mounted && !_loaded) setState(() => _timedOut = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(8);

    final placeholder = Container(
      width: _w,
      height: _h,
      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: radius),
      child: const Center(
        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
    );

    Widget fallback() => ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        _fallbackAsset,
        width: _w,
        height: _h,
        fit: BoxFit.contain,
      ),
    );

    // Removed the timeout -> fallback branch so the placeholder stays visible.

    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        widget.imageUrl,
        width: _w,
        height: _h,
        fit: BoxFit.cover,
        // Keep showing the loading spinner until the first frame arrives
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            if (!_loaded && mounted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _loaded = true);
              });
            }
            return child;
          }
          return placeholder;
        },
        // Only on error -> show fallback
        errorBuilder: (context, error, stack) {
          if (!_loaded && mounted) setState(() => _loaded = true);
          return fallback();
        },
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  final Workshop workshop;
  const _Texts({required this.workshop});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          workshop.name,
          style: AppTextStyles.subheading.copyWith(fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            StarRating(rating: workshop.rating, size: 16),
            const SizedBox(width: 6),
            Text(workshop.rating.toStringAsFixed(1), style: AppTextStyles.caption),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          workshop.location,
          style: AppTextStyles.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text('📞 ${workshop.phone ?? "N/A"}', style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text('📅 ${workshop.operatingDay ?? "-"}', style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text('🕐 ${workshop.startTime} - ${workshop.endTime}', style: AppTextStyles.caption),
      ],
    );
  }
}

/// Simple rating widgets (0.0 - 5.0) with halves
class StarRating extends StatelessWidget {
  final double rating; // 0..5
  final double size;
  final Color color;
  final Color? backgroundColor;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 18,
    this.color = Colors.amber,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final stars = <Widget>[];
    for (int i = 1; i <= 5; i++) {
      IconData icon;
      if (rating >= i) {
        icon = Icons.star; // full
      } else if (rating >= i - 0.5) {
        icon = Icons.star_half; // half
      } else {
        icon = Icons.star_border; // empty
      }
      stars.add(Icon(icon, size: size, color: color));
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: stars),
    );
  }
}
