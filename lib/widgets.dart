import 'package:flutter/material.dart';

import 'models.dart';
import 'theme.dart';

class BrandMark extends StatelessWidget {
  final double size;
  final bool onDark;
  const BrandMark({super.key, this.size = 44, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final bg = onDark ? Colors.white : YColors.primary;
    final bar = onDark ? YColors.primary : Colors.white;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: onDark ? null : YShadow.soft,
      ),
      child: Stack(
        children: [
          Positioned(
            left: size * 0.30,
            top: size * 0.20,
            child: Container(
              width: size * 0.40,
              height: size * 0.40,
              decoration: const BoxDecoration(
                  color: YColors.accent, shape: BoxShape.circle),
            ),
          ),
          Positioned(
            left: size * 0.27,
            bottom: size * 0.26,
            child: Container(
              width: size * 0.46,
              height: size * 0.075,
              decoration: BoxDecoration(
                color: bar,
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Positioned(
            left: size * 0.37,
            bottom: size * 0.16,
            child: Container(
              width: size * 0.26,
              height: size * 0.045,
              decoration: BoxDecoration(
                color: bar.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  const Avatar({super.key, required this.name, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().isEmpty ? 'ي' : name.trim().characters.first;
    final tinted = name.hashCode.abs() % 2 == 0;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tinted ? YColors.primarySoft : YColors.accentSoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
          color: tinted ? YColors.primary : const Color(0xFF9A6412),
        ),
      ),
    );
  }
}

class Stars extends StatelessWidget {
  final double rating;
  final double size;
  final bool showEmpty;
  const Stars({super.key, required this.rating, this.size = 14, this.showEmpty = false});

  @override
  Widget build(BuildContext context) {
    if (rating <= 0 && !showEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = rating >= i + 0.75;
        final half = rating >= i + 0.25 && rating < i + 0.75;
        return Icon(
          filled
              ? Icons.star_rounded
              : half
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
          size: size,
          color: YColors.accent,
        );
      }),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color? background;
  final Color? foreground;
  final IconData? icon;
  const Pill(this.text,
      {super.key, this.background, this.foreground, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? YColors.primarySoft,
        borderRadius: BorderRadius.circular(YRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground ?? YColors.primary),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: YText.micro.copyWith(
              color: foreground ?? YColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: YText.h2),
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(action!),
          ),
      ],
    );
  }
}

class JobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;
  final bool showStatus;

  const JobCard(
      {super.key, required this.job, required this.onTap, this.showStatus = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: YSpace.m),
      child: Material(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(YRadius.card),
          child: Ink(
            decoration: BoxDecoration(
              color: YColors.card,
              borderRadius: BorderRadius.circular(YRadius.card),
              border: Border.all(color: YColors.border.withValues(alpha: 0.7)),
              boxShadow: YShadow.soft,
            ),
            padding: const EdgeInsets.all(YSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: YColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(tradeIcon(job.trade),
                          size: 22, color: YColors.primary),
                    ),
                    const SizedBox(width: YSpace.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(job.trade,
                              style: YText.bodyStrong
                                  .copyWith(color: YColors.primary)),
                          Text(timeAgo(job.createdAt), style: YText.micro),
                        ],
                      ),
                    ),
                    if (job.isExample)
                      const Pill('مثال',
                          background: YColors.accentSoft,
                          foreground: Color(0xFF8A5A0B)),
                    if (showStatus)
                      Pill(
                        job.status == 'done' ? 'خلصت' : 'منزّلة',
                        background: job.status == 'done'
                            ? YColors.successSoft
                            : YColors.primarySoft,
                        foreground: job.status == 'done'
                            ? YColors.success
                            : YColors.primary,
                      ),
                  ],
                ),
                const SizedBox(height: YSpace.m),
                Text(
                  job.displayTitle,
                  style: YText.h2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: YSpace.s),
                Wrap(
                  spacing: YSpace.m,
                  runSpacing: YSpace.xs,
                  children: [
                    _meta(Icons.place_rounded,
                        [job.area, if (job.distanceKm != null) formatDistanceShort(job.distanceKm)].join(' • ')),
                    _meta(Icons.event_rounded, job.dateLabel),
                    if (job.workersNeeded > 1)
                      _meta(Icons.groups_rounded,
                          job.workersNeeded == 1 ? 'محتاج عامل' : 'محتاج ${job.workersNeeded} عمال'),
                  ],
                ),
                const SizedBox(height: YSpace.m),
                const Divider(height: 1),
                const SizedBox(height: YSpace.m),
                Row(
                  children: [
                    Text(
                      job.payLabel,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: YColors.primary,
                      ),
                    ),
                    const Spacer(),
                    if (job.employer != null && job.employer!.ratingCount > 0) ...[
                      Stars(rating: job.employer!.rating, size: 13),
                      const SizedBox(width: 4),
                      Text(job.employer!.rating.toStringAsFixed(1),
                          style: YText.micro),
                    ],
                    const SizedBox(width: YSpace.s),
                    Icon(Icons.chevron_left_rounded,
                        size: 18, color: YColors.muted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _meta(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: YColors.muted),
          const SizedBox(width: 3),
          Text(text,
              style: YText.micro.copyWith(fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      );
}

String formatDistanceShort(double? km) {
  if (km == null) return '';
  if (km < 1) return '${(km * 1000).round()} م';
  if (km < 10) return '${km.toStringAsFixed(1)} كم';
  return '${km.round()} كم';
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: YSpace.xl, vertical: YSpace.xxl),
      decoration: BoxDecoration(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.card),
        border: Border.all(color: YColors.border.withValues(alpha: 0.8)),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
                color: YColors.primarySoft, shape: BoxShape.circle),
            child: Icon(icon, color: YColors.primary, size: 30),
          ),
          const SizedBox(height: YSpace.l),
          Text(title, style: YText.h2, textAlign: TextAlign.center),
          const SizedBox(height: YSpace.s),
          Text(body,
              style: YText.body.copyWith(color: YColors.muted),
              textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: YSpace.l),
            FilledButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(YSpace.xl),
      decoration: BoxDecoration(
        color: YColors.dangerSoft,
        borderRadius: BorderRadius.circular(YRadius.card),
        border: Border.all(color: YColors.danger.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, color: YColors.danger, size: 30),
          const SizedBox(height: YSpace.m),
          Text('مش عارفين نوصل',
              style: YText.h2.copyWith(color: YColors.danger),
              textAlign: TextAlign.center),
          const SizedBox(height: YSpace.xs),
          Text(message,
              style: YText.body.copyWith(color: YColors.ink),
              textAlign: TextAlign.center),
          const SizedBox(height: YSpace.m),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('جرّب تاني'),
          ),
        ],
      ),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: YSpace.m),
      padding: const EdgeInsets.all(YSpace.l),
      decoration: BoxDecoration(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.card),
        border: Border.all(color: YColors.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _block(42, 42, radius: 12),
              const SizedBox(width: YSpace.m),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_block(90, 12), const SizedBox(height: 6), _block(60, 10)],
              ),
            ],
          ),
          const SizedBox(height: YSpace.l),
          _block(double.infinity, 16),
          const SizedBox(height: 8),
          _block(180, 12),
          const SizedBox(height: YSpace.l),
          Row(
            children: [
              _block(110, 18),
              const Spacer(),
              _block(70, 12),
            ],
          ),
        ],
      ),
    );
  }

  Widget _block(double w, double h, {double radius = 8}) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: const Color(0xFFEFECE4),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

void showYSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? YColors.danger : YColors.ink,
      duration: const Duration(seconds: 3),
    ));
}
