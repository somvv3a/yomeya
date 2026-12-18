import 'package:flutter/material.dart';

import '../links.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'applicants_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final Job job;
  const JobDetailsScreen({super.key, required this.job});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  bool _applying = false;
  bool _applied = false;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkApplied());
  }

  Future<void> _checkApplied() async {
    final state = AppScope.of(context);
    if (state.me == null) {
      setState(() => _checking = false);
      return;
    }
    try {
      final rows = await state.api.select('applications', {
        'select': 'id',
        'job_id': 'eq.${widget.job.id}',
        'worker_id': 'eq.${state.me!.id}',
        'limit': '1',
      });
      if (!mounted) return;
      setState(() {
        _applied = rows.isNotEmpty;
        _checking = false;
      });
    } catch (_) {
      if (mounted) setState(() => _checking = false);
    }
  }

  bool get _isMine {
    final state = AppScope.of(context);
    return state.me != null && state.me!.id == widget.job.employerId;
  }

  Future<void> _apply() async {
    final state = AppScope.of(context);
    final ok = await requireSignIn(context);
    if (!ok || !mounted) return;
    setState(() => _applying = true);
    try {
      final msg = await state.applyToJob(widget.job);
      if (!mounted) return;
      setState(() {
        _applied = true;
        _applying = false;
      });
      showYSnack(context, msg);
    } catch (_) {
      if (!mounted) return;
      setState(() => _applying = false);
      showYSnack(context, 'مش عارفين نسجلك دلوقتي، جرب تاني', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final phone = job.contactPhone ?? job.employer?.phone;

    return Scaffold(
      backgroundColor: YColors.bg,
      appBar: AppBar(
        backgroundColor: YColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(job.trade,
            style: YText.h2.copyWith(color: Colors.white, fontSize: 16)),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
            onSelected: (v) {
              if (v == 'report') _reportSheet(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'report',
                child: Text('بلّغ عن الشغلانة'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
                YSpace.xl, YSpace.m, YSpace.xl, YSpace.xl),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [YColors.primary, YColors.primaryDark],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(YRadius.sheet)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(YRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(tradeIcon(job.trade),
                              size: 14, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(job.trade,
                              style: YText.micro.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(width: YSpace.s),
                    if (job.isExample)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: YColors.accent,
                          borderRadius: BorderRadius.circular(YRadius.pill),
                        ),
                        child: Text('مثال',
                            style: YText.micro.copyWith(
                                color: const Color(0xFF3A2600),
                                fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
                const SizedBox(height: YSpace.m),
                Text(job.displayTitle,
                    style: YText.display.copyWith(
                        color: Colors.white, fontSize: 22)),
                const SizedBox(height: YSpace.m),
                Text(job.payLabel,
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: YSpace.m),
                Wrap(
                  spacing: YSpace.l,
                  runSpacing: YSpace.xs,
                  children: [
                    _heroMeta(Icons.event_rounded, job.dateLabel),
                    _heroMeta(Icons.place_rounded,
                        '${job.area}${job.distanceKm != null ? ' • ${formatDistanceShort(job.distanceKm)}' : ''}'),
                    _heroMeta(
                        Icons.groups_rounded,
                        job.workersNeeded == 1
                            ? 'محتاج عامل واحد'
                            : 'محتاج ${job.workersNeeded} عمال'),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(YSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (job.description != null &&
                    job.description!.trim().isNotEmpty) ...[
                  const SectionHeader('تفاصيل الشغل'),
                  const SizedBox(height: YSpace.s),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(YSpace.l),
                    decoration: BoxDecoration(
                      color: YColors.card,
                      borderRadius: BorderRadius.circular(YRadius.card),
                      border: Border.all(
                          color: YColors.border.withValues(alpha: 0.7)),
                    ),
                    child: Text(job.description!, style: YText.body),
                  ),
                  const SizedBox(height: YSpace.l),
                ],
                if (job.isExample) ...[
                  Container(
                    padding: const EdgeInsets.all(YSpace.m),
                    decoration: BoxDecoration(
                      color: YColors.accentSoft,
                      borderRadius: BorderRadius.circular(YRadius.input),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 18, color: Color(0xFF8A5A0B)),
                        const SizedBox(width: YSpace.s),
                        Expanded(
                          child: Text(
                            'دي شغلانة مثال عشان تشوف شكل التطبيق. الرقم مش حقيقي.',
                            style: YText.body
                                .copyWith(fontSize: 13, color: const Color(0xFF6B4408)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: YSpace.l),
                ],
                if (job.employer != null) ...[
                  const SectionHeader('صاحب الشغل'),
                  const SizedBox(height: YSpace.s),
                  Container(
                    padding: const EdgeInsets.all(YSpace.l),
                    decoration: BoxDecoration(
                      color: YColors.card,
                      borderRadius: BorderRadius.circular(YRadius.card),
                      border: Border.all(
                          color: YColors.border.withValues(alpha: 0.7)),
                    ),
                    child: Row(
                      children: [
                        Avatar(name: job.employer!.fullName, size: 48),
                        const SizedBox(width: YSpace.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(job.employer!.fullName, style: YText.h2),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  if (job.employer!.ratingCount > 0) ...[
                                    Stars(
                                        rating: job.employer!.rating,
                                        size: 13),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${job.employer!.rating.toStringAsFixed(1)} (${job.employer!.ratingCount})',
                                      style: YText.micro,
                                    ),
                                  ] else
                                    Text('لسه مفيش تقييم', style: YText.micro),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (job.employer!.jobsDone > 0)
                          Pill('${job.employer!.jobsDone} شغلانة',
                              icon: Icons.verified_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: YSpace.l),
                ],
                const SectionHeader('بيانات الشغلانة'),
                const SizedBox(height: YSpace.s),
                Container(
                  padding: const EdgeInsets.all(YSpace.l),
                  decoration: BoxDecoration(
                    color: YColors.card,
                    borderRadius: BorderRadius.circular(YRadius.card),
                    border:
                        Border.all(color: YColors.border.withValues(alpha: 0.7)),
                  ),
                  child: Column(
                    children: [
                      _infoRow('نوع الشغل', job.trade),
                      const Divider(height: 20),
                      _infoRow('اليوم', job.dateLabel),
                      const Divider(height: 20),
                      _infoRow('المنطقة', '${job.area}، ${job.governorate}'),
                      const Divider(height: 20),
                      _infoRow('الأجر', job.payLabel),
                      const Divider(height: 20),
                      _infoRow('اتنشرت', timeAgo(job.createdAt)),
                    ],
                  ),
                ),
                const SizedBox(height: YSpace.xxl),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            YSpace.l,
            YSpace.m,
            YSpace.l,
            MediaQuery.of(context).padding.bottom + YSpace.m),
        decoration: BoxDecoration(
          color: YColors.card,
          border: Border(
              top: BorderSide(color: YColors.border.withValues(alpha: 0.8))),
          boxShadow: YShadow.lifted,
        ),
        child: _isMine
            ? Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => ApplicantsScreen(job: job)),
                      ),
                      icon: const Icon(Icons.people_alt_rounded, size: 18),
                      label: const Text('شوف مين جاهز'),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  if (phone != null && phone.isNotEmpty) ...[
                    _contactButton(
                      icon: Icons.call_rounded,
                      label: 'اتصل',
                      onTap: () => callNumber(phone),
                    ),
                    const SizedBox(width: YSpace.s),
                    _contactButton(
                      icon: Icons.chat_rounded,
                      label: 'واتساب',
                      onTap: () => whatsappNumber(phone,
                          text:
                              'السلام عليكم، بخصوص شغلانة ${job.trade} في ${job.area} على يومية.'),
                    ),
                    const SizedBox(width: YSpace.s),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: (_applying || _checking || _applied)
                          ? null
                          : _apply,
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            _applied ? YColors.success : YColors.primary,
                        disabledBackgroundColor:
                            _applied ? YColors.success : YColors.primary,
                      ),
                      child: _applying
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.2, color: Colors.white),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_applied) ...[
                                  const Icon(Icons.check_circle_rounded,
                                      size: 18, color: Colors.white),
                                  const SizedBox(width: 6),
                                ],
                                Text(_applied ? 'انت جاهز' : 'أنا جاهز'),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _heroMeta(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white70),
          const SizedBox(width: 4),
          Text(text,
              style: YText.micro.copyWith(
                  color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      );

  Widget _infoRow(String label, String value) => Row(
        children: [
          Text(label, style: YText.label),
          const Spacer(),
          Flexible(
            child: Text(value,
                style: YText.bodyStrong.copyWith(fontSize: 14),
                textAlign: TextAlign.left),
          ),
        ],
      );

  Widget _contactButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(YRadius.input),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: YColors.primarySoft,
          borderRadius: BorderRadius.circular(YRadius.input),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: YColors.primary),
            Text(label,
                style: YText.micro.copyWith(
                    color: YColors.primary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Future<void> _reportSheet(BuildContext context) async {
    final state = AppScope.of(context);
    const reasons = [
      'شغلانة وهمية أو مش حقيقية',
      'رقم التواصل غلط',
      'الأجر مش زي ما مكتوب',
      'محتوى غير لائق',
    ];
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(YSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('فيها إيه؟', style: YText.h1),
              const SizedBox(height: YSpace.xs),
              Text('البلاغ بيخفي الشغلانة من عندك وبيوصلنا للمراجعة.',
                  style: YText.body.copyWith(color: YColors.muted)),
              const SizedBox(height: YSpace.l),
              for (final r in reasons)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.flag_outlined,
                      size: 20, color: YColors.danger),
                  title: Text(r, style: YText.bodyStrong),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    try {
                      await state.reportJob(widget.job.id, r);
                      if (!context.mounted) return;
                      showYSnack(context, 'تم، شكراً وهنراجعها');
                      Navigator.of(context).pop();
                    } catch (_) {
                      if (!context.mounted) return;
                      showYSnack(context, 'مش عارفين نبعت البلاغ دلوقتي',
                          error: true);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
