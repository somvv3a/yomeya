import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'applicants_screen.dart';
import 'rating_sheet.dart';

class MyJobsTab extends StatefulWidget {
  const MyJobsTab({super.key});

  @override
  State<MyJobsTab> createState() => _MyJobsTabState();
}

class _MyJobsTabState extends State<MyJobsTab> {
  List<MyApplication>? _applications;
  bool _loadingApps = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    final state = AppScope.of(context);
    if (state.me == null) return;
    await state.loadMyJobs();
    if (!mounted) return;
    setState(() => _loadingApps = true);
    try {
      final rows = await state.myApplicationsDetailed();
      if (!mounted) return;
      setState(() {
        _applications = rows;
        _loadingApps = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _applications = [];
        _loadingApps = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final open = state.myJobs.where((j) => j.status != 'done').toList();
    final done = state.myJobs.where((j) => j.status == 'done').toList();
    final apps = _applications ?? [];

    return RefreshIndicator(
      color: YColors.primary,
      onRefresh: _loadAll,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(YSpace.l, YSpace.l, YSpace.l, 140),
        children: [
          Text('شغلي', style: YText.display.copyWith(fontSize: 24)),
          const SizedBox(height: YSpace.xs),
          Text('شغل نزلته، وشغل قلت عليه جاهز.',
              style: YText.body.copyWith(color: YColors.muted)),
          const SizedBox(height: YSpace.xl),
          if (state.me == null)
            EmptyState(
              icon: Icons.lock_outline_rounded,
              title: 'ادخل عشان تنشر شغلانة',
              body:
                  'الحساب بيحمي الناس من الشغل الوهمي، وبيخلي التقييمات تبقى حقيقية.',
              action: 'دخول أو تسجيل',
              onAction: () async {
                await requireSignIn(context);
                await _loadAll();
              },
            )
          else ...[
            if (state.myJobsLoading && state.myJobs.isEmpty) ...[
              const SkeletonCard(),
              const SkeletonCard(),
            ] else if (state.myJobsError != null && state.myJobs.isEmpty)
              ErrorState(
                  message: state.myJobsError!, onRetry: state.loadMyJobs)
            else if (state.myJobs.isEmpty)
              EmptyState(
                icon: Icons.post_add_rounded,
                title: 'لسه منزلتش شغلانة',
                body:
                    'لو محتاج سباك أو عامل أو أي حد ليوم واحد، اضغط «انشر شغلانة» وهتلاقي ناس جاهزة.',
              )
            else ...[
              if (open.isNotEmpty) ...[
                const SectionHeader('شغل شغال'),
                for (final job in open) _myJobCard(context, state, job),
              ],
              if (done.isNotEmpty) ...[
                const SizedBox(height: YSpace.m),
                const SectionHeader('خلصت'),
                for (final job in done) _myJobCard(context, state, job),
              ],
            ],
            const SizedBox(height: YSpace.xl),
            const SectionHeader('شغل قلت عليه جاهز'),
            const SizedBox(height: YSpace.s),
            if (_loadingApps && _applications == null)
              const SkeletonCard()
            else if (apps.isEmpty)
              EmptyState(
                icon: Icons.assignment_outlined,
                title: 'لسه مقدمتش على شغل',
                body:
                    'اختار شغلانة قريبة منك واضغط «أنا جاهز»، وهتلاقيها هنا مع حالة الطلب.',
              )
            else
              for (final item in apps) _applicationCard(context, state, item),
          ],
        ],
      ),
    );
  }

  Widget _myJobCard(BuildContext context, AppState state, Job job) {
    final count = state.applicantCounts[job.id] ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: YSpace.m),
      child: Material(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(YRadius.card),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ApplicantsScreen(job: job)),
            );
            if (context.mounted) _loadAll();
          },
          child: Ink(
            padding: const EdgeInsets.all(YSpace.l),
            decoration: BoxDecoration(
              color: YColors.card,
              borderRadius: BorderRadius.circular(YRadius.card),
              border: Border.all(color: YColors.border.withValues(alpha: 0.7)),
              boxShadow: YShadow.soft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: YColors.primarySoft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(tradeIcon(job.trade),
                          size: 20, color: YColors.primary),
                    ),
                    const SizedBox(width: YSpace.m),
                    Expanded(
                      child: Text(job.displayTitle,
                          style: YText.h2.copyWith(fontSize: 15.5),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: YSpace.s),
                    Pill(
                      job.status == 'done' ? 'خلصت' : job.dateLabel,
                      background: job.status == 'done'
                          ? YColors.successSoft
                          : YColors.accentSoft,
                      foreground: job.status == 'done'
                          ? YColors.success
                          : const Color(0xFF8A5A0B),
                    ),
                  ],
                ),
                const SizedBox(height: YSpace.m),
                Row(
                  children: [
                    const Icon(Icons.people_alt_rounded,
                        size: 15, color: YColors.muted),
                    const SizedBox(width: 4),
                    Text(
                      count == 0
                          ? 'لسه محدش قال جاهز'
                          : '$count قالوا إنهم جاهزين',
                      style: YText.micro.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(job.payLabel,
                        style: YText.micro.copyWith(
                            color: YColors.primary,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 11, color: YColors.muted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _applicationCard(
      BuildContext context, AppState state, MyApplication item) {
    final job = item.job;
    final a = item.application;
    final rated = state.ratedKeys.contains('${job.id}|${job.employerId}');
    final canRate = job.status == 'done' && !rated;

    return Container(
      margin: const EdgeInsets.only(bottom: YSpace.s),
      padding: const EdgeInsets.all(YSpace.m),
      decoration: BoxDecoration(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.card),
        border: Border.all(color: YColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: YColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(tradeIcon(job.trade),
                    size: 18, color: YColors.primary),
              ),
              const SizedBox(width: YSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.displayTitle,
                        style: YText.bodyStrong.copyWith(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text('${job.area} • ${job.dateLabel} • ${job.payLabel}',
                        style: YText.micro),
                  ],
                ),
              ),
              Pill(
                a.statusLabel,
                background: a.status == 'accepted'
                    ? YColors.successSoft
                    : a.status == 'declined'
                        ? YColors.dangerSoft
                        : YColors.primarySoft,
                foreground: a.status == 'accepted'
                    ? YColors.success
                    : a.status == 'declined'
                        ? YColors.danger
                        : YColors.primary,
              ),
            ],
          ),
          if (canRate) ...[
            const SizedBox(height: YSpace.s),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => showRatingSheet(
                  context,
                  jobId: job.id,
                  rateeId: job.employerId,
                  rateeName: job.employer?.fullName ?? 'صاحب الشغل',
                  employerRates: false,
                ),
                icon: const Icon(Icons.star_outline_rounded, size: 18),
                label: const Text('قيّم صاحب الشغل'),
              ),
            ),
          ],
          if (job.status != 'done' && a.status == 'ready') ...[
            const SizedBox(height: YSpace.s),
            Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    size: 14, color: YColors.muted),
                const SizedBox(width: 4),
                Text('مستني صاحب الشغل يرد',
                    style: YText.micro),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
