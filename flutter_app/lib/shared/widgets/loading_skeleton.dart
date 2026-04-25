import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/theme/app_colors.dart';

class _ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _ShimmerBox({
    this.width = double.infinity,
    required this.height,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor:  isDark ? AppColors.darkSurfaceAlt  : AppColors.surfaceAlt,
      highlightColor: isDark ? AppColors.darkBorder  : AppColors.border,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class BankrollSkeleton extends StatelessWidget {
  const BankrollSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Hero card skeleton
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _ShimmerBox(width: 100, height: 14),
          const SizedBox(height: 10),
          const _ShimmerBox(width: 200, height: 36),
          const SizedBox(height: 14),
          Row(children: const [
            _ShimmerBox(width: 80, height: 14),
            SizedBox(width: 20),
            _ShimmerBox(width: 80, height: 14),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      // Status card skeleton
      const _ShimmerBox(height: 68),
      const SizedBox(height: 12),
      // Metrics row
      Row(children: const [
        Expanded(child: _ShimmerBox(height: 76)),
        SizedBox(width: 10),
        Expanded(child: _ShimmerBox(height: 76)),
        SizedBox(width: 10),
        Expanded(child: _ShimmerBox(height: 76)),
      ]),
      const SizedBox(height: 20),
      const _ShimmerBox(width: 160, height: 16),
      const SizedBox(height: 12),
      const _ShimmerBox(height: 200),
    ]),
  );
}

class TournamentsSkeleton extends StatelessWidget {
  const TournamentsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(16),
    itemCount: 6,
    separatorBuilder: (_, __) => const SizedBox(height: 8),
    itemBuilder: (_, __) => Container(
      height: 80,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: const [
        _ShimmerBox(width: 44, height: 44, radius: 10),
        SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _ShimmerBox(width: 140, height: 14),
          SizedBox(height: 6),
          _ShimmerBox(width: 100, height: 11),
        ])),
        _ShimmerBox(width: 60, height: 18),
      ]),
    ),
  );
}
