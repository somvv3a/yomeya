import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class ReviewsScreen extends StatefulWidget {
  final String profileId;
  const ReviewsScreen({super.key, required this.profileId});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  List<Rating>? _rows;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.of(context);
    try {
      final rows = await state.ratingsFor(widget.profileId);
      if (!mounted) return;
      setState(() => _rows = rows);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'مش عارفين نجيب التقييمات');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التقييمات')),
      body: _error != null
          ? Padding(
              padding: const EdgeInsets.all(YSpace.l),
              child: ErrorState(message: _error!, onRetry: _load),
            )
          : _rows == null
              ? const Padding(
                  padding: EdgeInsets.all(YSpace.l),
                  child: SkeletonCard(),
                )
              : _rows!.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(YSpace.l),
                      child: EmptyState(
                        icon: Icons.star_outline_rounded,
                        title: 'مفيش تقييمات لسه',
                        body: 'أول ما حد يقيّم الشغل هيتكتب هنا.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(YSpace.l),
                      itemCount: _rows!.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final r = _rows![i];
                        return Container(
                          padding: const EdgeInsets.all(YSpace.m),
                          decoration: BoxDecoration(
                            color: YColors.card,
                            borderRadius:
                                BorderRadius.circular(YRadius.input),
                            border: Border.all(
                                color:
                                    YColors.border.withValues(alpha: 0.7)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Stars(
                                      rating: r.stars.toDouble(),
                                      size: 15,
                                      showEmpty: true),
                                  const Spacer(),
                                  Text(timeAgo(r.createdAt),
                                      style: YText.micro),
                                ],
                              ),
                              if (r.comment != null &&
                                  r.comment!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(r.comment!, style: YText.body),
                              ],
                              const SizedBox(height: 4),
                              Text('— ${r.rater?.fullName ?? 'مستخدم'}',
                                  style: YText.micro),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}
