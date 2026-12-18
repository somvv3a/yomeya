import 'package:flutter/material.dart';

import '../geo.dart';
import '../main.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'job_details_screen.dart';

class FeedTab extends StatelessWidget {
  final VoidCallback onPostJob;
  const FeedTab({super.key, required this.onPostJob});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final jobs = state.visibleJobs;
    final mine = jobs.where((j) => j.governorate == state.governorate).toList();
    final others = jobs.where((j) => j.governorate != state.governorate).toList();

    return RefreshIndicator(
      color: YColors.primary,
      onRefresh: state.loadJobs,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(YSpace.l, YSpace.m, YSpace.l, 120),
        children: [
          _Header(state: state),
          const SizedBox(height: YSpace.xl),
          Text('شغل النهاردة في ${state.area}',
              style: YText.display.copyWith(fontSize: 24)),
          const SizedBox(height: YSpace.xs),
          Text(_subtitle(state, mine.length), style: YText.body.copyWith(color: YColors.muted)),
          const SizedBox(height: YSpace.l),
          _TradeFilters(state: state),
          const SizedBox(height: YSpace.m),
          _DateFilter(state: state),
          const SizedBox(height: YSpace.l),
          if (state.jobsLoading && state.jobs.isEmpty) ...[
            const SkeletonCard(),
            const SkeletonCard(),
            const SkeletonCard(),
          ] else if (state.jobsError != null && state.jobs.isEmpty)
            ErrorState(message: state.jobsError!, onRetry: state.loadJobs)
          else if (jobs.isEmpty)
            EmptyState(
              icon: Icons.work_off_outlined,
              title: state.dateFilter == 0
                  ? 'مفيش شغل نازل النهاردة'
                  : 'مفيش شغل بالمواصفات دي',
              body: state.dateFilter == 0
                  ? 'جرّب تشوف شغل الأيام الجاية، أو انشر شغلانتك انت وحدد اللي محتاجه.'
                  : 'غيّر المهنة أو اليوم، أو انشر شغلانتك بنفسك.',
              action: state.dateFilter == 0 ? 'شوف كل الأيام' : 'انشر شغلانة',
              onAction: () {
                if (state.dateFilter == 0) {
                  state.dateFilter = 2;
                  state.notify();
                } else {
                  onPostJob();
                }
              },
            )
          else ...[
            if (mine.isNotEmpty) ...[
              _GroupLabel(
                  text: 'في ${state.governorate} — ${arabicCount(mine.length, 'شغلانة', 'شغلانتين', 'شغلانات', 'شغلانة')}'),
              for (final job in mine)
                JobCard(
                  job: job,
                  onTap: () => openJob(context, job),
                ),
            ],
            if (others.isNotEmpty) ...[
              const SizedBox(height: YSpace.m),
              const _GroupLabel(text: 'شغل في محافظات تانية'),
              for (final job in others.take(6))
                JobCard(
                  job: job,
                  onTap: () => openJob(context, job),
                ),
            ],
            if (others.length > 6)
              Padding(
                padding: const EdgeInsets.only(top: YSpace.s),
                child: Text(
                  'في ${others.length - 6} شغلانة كمان في محافظات تانية',
                  style: YText.micro,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _subtitle(AppState state, int count) {
    if (state.jobsLoading && state.jobs.isEmpty) return 'بنجيب الشغلانات...';
    if (count == 0) return 'لسه مفيش شغل نازل في محافظتك';
    return '${arabicCount(count, 'شغلانة متاحة', 'شغلانتين متاحتين', 'شغلانات متاحة', 'شغلانة متاحة')} قريب منك';
  }
}

void openJob(BuildContext context, Job job) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
  );
}

class _Header extends StatelessWidget {
  final AppState state;
  const _Header({required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(size: 40),
        const SizedBox(width: YSpace.m),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('يومية',
                style: YText.h1.copyWith(fontSize: 19, height: 1.1)),
            Text('شغل اليوم في مصر', style: YText.micro),
          ],
        ),
        const Spacer(),
        InkWell(
          onTap: () => showLocationSheet(context),
          borderRadius: BorderRadius.circular(YRadius.pill),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: YColors.card,
              borderRadius: BorderRadius.circular(YRadius.pill),
              border: Border.all(color: YColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.place_rounded, size: 16, color: YColors.primary),
                const SizedBox(width: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Text(
                    state.area,
                    style: YText.micro.copyWith(
                        color: YColors.ink, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 16, color: YColors.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TradeFilters extends StatelessWidget {
  final AppState state;
  const _TradeFilters({required this.state});

  @override
  Widget build(BuildContext context) {
    final items = ['الكل', ...trades.map((t) => t.name)];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: YSpace.s),
        itemBuilder: (context, i) {
          final label = items[i];
          final selected = state.tradeFilter == label;
          return GestureDetector(
            onTap: () {
              state.tradeFilter = label;
              state.notify();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? YColors.primary : YColors.card,
                borderRadius: BorderRadius.circular(YRadius.pill),
                border: Border.all(
                    color: selected ? YColors.primary : YColors.border),
              ),
              child: Row(
                children: [
                  if (label != 'الكل') ...[
                    Icon(tradeIcon(label),
                        size: 15,
                        color: selected ? Colors.white : YColors.muted),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    style: YText.micro.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : YColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DateFilter extends StatelessWidget {
  final AppState state;
  const _DateFilter({required this.state});

  @override
  Widget build(BuildContext context) {
    const labels = ['النهاردة', 'بكرة', 'كل الأيام'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEAE2),
        borderRadius: BorderRadius.circular(YRadius.pill),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = state.dateFilter == i;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                state.dateFilter = i;
                state.notify();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? YColors.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(YRadius.pill),
                  boxShadow: selected ? YShadow.soft : null,
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: YText.micro.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? YColors.primary : YColors.muted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;
  const _GroupLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: YSpace.s, top: YSpace.xs),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
                color: YColors.accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(text, style: YText.label.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

Future<void> showLocationSheet(BuildContext context) async {
  final state = AppScope.of(context);
  String gov = state.governorate;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setSheet) {
        final g = governorateByName(gov);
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
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: YSpace.l),
              Text('انت فين؟', style: YText.h1),
              const SizedBox(height: YSpace.xs),
              Text('اختار محافظتك ومنطقتك عشان نوريك أقرب شغل ليك.',
                  style: YText.body.copyWith(color: YColors.muted)),
              const SizedBox(height: YSpace.l),
              DropdownButtonFormField<String>(
                initialValue: gov,
                decoration: const InputDecoration(
                  hintText: 'المحافظة',
                  prefixIcon: Icon(Icons.map_outlined),
                ),
                items: [
                  for (final item in governorates)
                    DropdownMenuItem(value: item.name, child: Text(item.name)),
                ],
                onChanged: (v) => setSheet(() => gov = v ?? gov),
              ),
              const SizedBox(height: YSpace.l),
              Text('المنطقة', style: YText.label),
              const SizedBox(height: YSpace.s),
              Wrap(
                spacing: YSpace.s,
                runSpacing: YSpace.s,
                children: [
                  for (final a in g.areas)
                    GestureDetector(
                      onTap: () {
                        state.setArea(gov, a);
                        Navigator.of(ctx).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: state.area == a && state.governorate == gov
                              ? YColors.primary
                              : YColors.card,
                          borderRadius: BorderRadius.circular(YRadius.pill),
                          border: Border.all(color: YColors.border),
                        ),
                        child: Text(
                          a,
                          style: YText.micro.copyWith(
                            fontSize: 13,
                            color: state.area == a && state.governorate == gov
                                ? Colors.white
                                : YColors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: YSpace.xl),
              FilledButton(
                onPressed: () {
                  state.setArea(gov, g.areas.isNotEmpty ? g.areas.first : gov);
                  Navigator.of(ctx).pop();
                },
                child: const Text('خلاص، وريني شغل المحافظة دي'),
              ),
              const SizedBox(height: YSpace.s),
              Center(
                child: TextButton.icon(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await state.locate();
                  },
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: const Text('استخدم موقعي الحالي'),
                ),
              ),
            ],
          ),
        );
      });
    },
  );
}
