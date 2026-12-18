import 'package:flutter/material.dart';

import '../main.dart';
import '../theme.dart';
import '../widgets.dart';

/// Bottom sheet that records a rating for the other side of a finished job.
Future<void> showRatingSheet(
  BuildContext context, {
  required String jobId,
  required String rateeId,
  required String rateeName,
  required bool employerRates,
}) async {
  final state = AppScope.of(context);
  var stars = 5;
  final comment = TextEditingController();
  var submitting = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setSheet) {
        return Padding(
          padding: EdgeInsets.only(
            left: YSpace.xl,
            right: YSpace.xl,
            top: YSpace.l,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + YSpace.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                      color: YColors.border,
                      borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(height: YSpace.l),
              Text('قيّم $rateeName', style: YText.h1),
              const SizedBox(height: YSpace.xs),
              Text(
                employerRates
                    ? 'دفع في ميعاده؟ اشتغل كويس؟ التقييم بيساعد الناس التانية.'
                    : 'صاحب الشغل ده دفع في ميعاده واتعامل كويس؟',
                style: YText.body.copyWith(color: YColors.muted),
              ),
              const SizedBox(height: YSpace.l),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final active = stars >= i + 1;
                  return IconButton(
                    onPressed: () => setSheet(() => stars = i + 1),
                    iconSize: 40,
                    icon: Icon(
                      active ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: active ? YColors.accent : YColors.border,
                    ),
                  );
                }),
              ),
              const SizedBox(height: YSpace.s),
              TextField(
                controller: comment,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'اكتب حاجة عنه (اختياري)',
                ),
              ),
              const SizedBox(height: YSpace.l),
              FilledButton(
                onPressed: submitting
                    ? null
                    : () async {
                        setSheet(() => submitting = true);
                        try {
                          await state.rate(
                            jobId: jobId,
                            rateeId: rateeId,
                            stars: stars,
                            comment: comment.text,
                          );
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          showYSnack(context, 'شكراً، التقييم اتسجل');
                        } catch (_) {
                          setSheet(() => submitting = false);
                          if (!ctx.mounted) return;
                          showYSnack(ctx, 'مش عارفين نسجل التقييم دلوقتي',
                              error: true);
                        }
                      },
                child: submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.2, color: Colors.white))
                    : const Text('سجّل التقييم'),
              ),
            ],
          ),
        );
      });
    },
  );
}
