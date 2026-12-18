import 'package:flutter/material.dart';

import '../links.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'rating_sheet.dart';

class ApplicantsScreen extends StatefulWidget {
  final Job job;
  const ApplicantsScreen({super.key, required this.job});

  @override
  State<ApplicantsScreen> createState() => _ApplicantsScreenState();
}

class _ApplicantsScreenState extends State<ApplicantsScreen> {
  List<Application>? _rows;
  String? _error;
  bool _completing = false;
  late Job _job;

  @override
  void initState() {
    super.initState();
    _job = widget.job;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.of(context);
    try {
      final rows = await state.applicants(_job.id);
      if (!mounted) return;
      setState(() => _rows = rows);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'مش عارفين نجيب اللي قالوا جاهز');
    }
  }

  Future<void> _setStatus(Application a, String status) async {
    final state = AppScope.of(context);
    try {
      await state.setApplicationStatus(a.id, status);
      await _load();
      if (mounted) {
        showYSnack(context,
            status == 'accepted' ? 'اتقبل، كلمه واتفقوا' : 'اترفض');
      }
    } catch (_) {
      if (mounted) {
        showYSnack(context, 'مش عارفين نعدل دلوقتي', error: true);
      }
    }
  }

  Future<void> _complete() async {
    final state = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خلصت الشغل؟'),
        content: const Text(
            'هنقفل الشغلانة، وبعدها تقدر تقيّم اللي اشتغل معاك.',
            style: TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('لسه')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('أيوه خلصت')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _completing = true);
    try {
      await state.completeJob(_job.id);
      if (!mounted) return;
      setState(() {
        _job = Job(
          id: _job.id,
          employerId: _job.employerId,
          trade: _job.trade,
          title: _job.title,
          description: _job.description,
          governorate: _job.governorate,
          area: _job.area,
          lat: _job.lat,
          lng: _job.lng,
          workDate: _job.workDate,
          payAmount: _job.payAmount,
          workersNeeded: _job.workersNeeded,
          contactPhone: _job.contactPhone,
          status: 'done',
          createdAt: _job.createdAt,
          employer: _job.employer,
        );
        _completing = false;
      });
      showYSnack(context, 'تم قفل الشغلانة');
    } catch (_) {
      if (!mounted) return;
      setState(() => _completing = false);
      showYSnack(context, 'مش عارفين نقفلها دلوقتي', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accepted =
        (_rows ?? []).where((a) => a.status == 'accepted').toList();
    final ready = (_rows ?? []).where((a) => a.status == 'ready').toList();

    return Scaffold(
      backgroundColor: YColors.bg,
      appBar: AppBar(title: const Text('مين جاهز')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(YSpace.l, 0, YSpace.l, 120),
        children: [
          Container(
            padding: const EdgeInsets.all(YSpace.l),
            decoration: BoxDecoration(
              color: YColors.card,
              borderRadius: BorderRadius.circular(YRadius.card),
              border: Border.all(color: YColors.border.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_job.displayTitle, style: YText.h2),
                const SizedBox(height: YSpace.s),
                Row(
                  children: [
                    const Icon(Icons.event_rounded,
                        size: 15, color: YColors.muted),
                    const SizedBox(width: 4),
                    Text(_job.dateLabel, style: YText.micro),
                    const SizedBox(width: YSpace.m),
                    const Icon(Icons.place_rounded,
                        size: 15, color: YColors.muted),
                    const SizedBox(width: 4),
                    Text(_job.area, style: YText.micro),
                    const Spacer(),
                    Text(_job.payLabel,
                        style:
                            YText.micro.copyWith(color: YColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: YSpace.l),
          if (_error != null)
            ErrorState(message: _error!, onRetry: _load)
          else if (_rows == null)
            const SkeletonCard()
          else if (_rows!.isEmpty)
            EmptyState(
              icon: Icons.people_outline_rounded,
              title: 'لسه محدش قال جاهز',
              body:
                  'الشغلانة باينة للناس في منطقتك. أول ما حد يضغط «أنا جاهز» هتلاقيه هنا بصورته وتقييمه.',
            )
          else ...[
            if (accepted.isNotEmpty) ...[
              SectionHeader('هييجي (${accepted.length})'),
              for (final a in accepted) _tile(a, accepted: true),
              const SizedBox(height: YSpace.m),
            ],
            if (ready.isNotEmpty) ...[
              SectionHeader('قالوا جاهزين (${ready.length})'),
              for (final a in ready) _tile(a, accepted: false),
            ],
          ],
        ],
      ),
      bottomNavigationBar: _job.status == 'done'
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(
                  YSpace.l,
                  YSpace.m,
                  YSpace.l,
                  MediaQuery.of(context).padding.bottom + YSpace.m),
              decoration: BoxDecoration(
                color: YColors.card,
                border: Border(
                    top: BorderSide(
                        color: YColors.border.withValues(alpha: 0.8))),
              ),
              child: FilledButton.icon(
                onPressed: _completing ? null : _complete,
                style: FilledButton.styleFrom(
                    backgroundColor: YColors.ink),
                icon: _completing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('خلصت الشغل'),
              ),
            ),
    );
  }

  Widget _tile(Application a, {required bool accepted}) {
    final worker = a.worker;
    return Container(
      margin: const EdgeInsets.only(bottom: YSpace.s),
      padding: const EdgeInsets.all(YSpace.m),
      decoration: BoxDecoration(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.card),
        border: Border.all(
            color: accepted
                ? YColors.success.withValues(alpha: 0.35)
                : YColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Avatar(name: worker?.fullName ?? '؟', size: 44),
              const SizedBox(width: YSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(worker?.fullName ?? 'مستخدم',
                        style: YText.bodyStrong.copyWith(fontSize: 14.5)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if ((worker?.ratingCount ?? 0) > 0) ...[
                          Stars(rating: worker!.rating, size: 12),
                          const SizedBox(width: 4),
                          Text(
                              '${worker.rating.toStringAsFixed(1)} • ${worker.jobsDone} شغلانة',
                              style: YText.micro),
                        ] else
                          Text(worker?.area ?? 'منطقتك',
                              style: YText.micro),
                      ],
                    ),
                  ],
                ),
              ),
              if (worker?.phone != null)
                IconButton(
                  onPressed: () => callNumber(worker!.phone!),
                  icon: const Icon(Icons.call_rounded, size: 20),
                  color: YColors.primary,
                ),
              if (worker?.phone != null)
                IconButton(
                  onPressed: () => whatsappNumber(worker!.phone!,
                      text:
                          'السلام عليكم، بخصوص شغلانة ${_job.trade} يوم ${_job.dateLabel} في ${_job.area}.'),
                  icon: const Icon(Icons.chat_rounded, size: 20),
                  color: YColors.success,
                ),
            ],
          ),
          const SizedBox(height: YSpace.s),
          if (_job.status == 'done' && accepted)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => showRatingSheet(context,
                    jobId: _job.id,
                    rateeId: a.workerId,
                    rateeName: worker?.fullName ?? 'العامل',
                    employerRates: true),
                icon: const Icon(Icons.star_outline_rounded, size: 18),
                label: const Text('قيّمه'),
              ),
            )
          else if (!accepted)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _setStatus(a, 'declined'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: YColors.muted,
                        minimumSize: const Size(0, 44)),
                    child: const Text('مش مناسب'),
                  ),
                ),
                const SizedBox(width: YSpace.s),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _setStatus(a, 'accepted'),
                    style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44)),
                    child: const Text('قبله'),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 16, color: YColors.success),
                const SizedBox(width: 4),
                Text('اتقبل وهييجي', style: YText.micro.copyWith(color: YColors.success)),
              ],
            ),
        ],
      ),
    );
  }
}
