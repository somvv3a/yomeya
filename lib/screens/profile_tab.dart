import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'feed_tab.dart';
import 'reviews_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  List<Rating>? _ratings;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final state = AppScope.of(context);
    if (state.me == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await state.ratingsFor(state.me!.id);
      if (!mounted) return;
      setState(() {
        _ratings = rows;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'مش عارفين نجيب التقييمات';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me;

    return RefreshIndicator(
      color: YColors.primary,
      onRefresh: () async {
        await state.refreshMe();
        await _load();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(YSpace.l, YSpace.l, YSpace.l, 120),
        children: [
          Text('حسابي', style: YText.display.copyWith(fontSize: 24)),
          const SizedBox(height: YSpace.xl),
          if (me == null)
            EmptyState(
              icon: Icons.person_outline_rounded,
              title: 'انت مش داخل بحساب',
              body: 'ادخل أو اعمل حساب عشان تنشر شغل، تقدم على شغل، وتاخد تقييم يخلي الناس تثق فيك.',
              action: 'دخول أو تسجيل',
              onAction: () async {
                await requireSignIn(context);
                await _load();
              },
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(YSpace.l),
              decoration: BoxDecoration(
                color: YColors.card,
                borderRadius: BorderRadius.circular(YRadius.card),
                border: Border.all(color: YColors.border.withValues(alpha: 0.7)),
                boxShadow: YShadow.soft,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Avatar(name: me.fullName, size: 56),
                      const SizedBox(width: YSpace.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(me.fullName, style: YText.h1),
                            const SizedBox(height: 2),
                            Text('${me.area ?? ''}${me.governorate != null ? ' • ${me.governorate}' : ''}',
                                style: YText.micro),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _editProfile(context, state, me),
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        color: YColors.muted,
                      ),
                    ],
                  ),
                  const SizedBox(height: YSpace.l),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: YSpace.l, vertical: YSpace.m),
                    decoration: BoxDecoration(
                      color: YColors.bg,
                      borderRadius: BorderRadius.circular(YRadius.input),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _stat(
                            me.ratingCount == 0
                                ? '—'
                                : me.rating.toStringAsFixed(1),
                            'التقييم',
                            trailing: me.ratingCount == 0
                                ? null
                                : Stars(rating: me.rating, size: 12),
                          ),
                        ),
                        Container(width: 1, height: 34, color: YColors.border),
                        Expanded(child: _stat('${me.jobsDone}', 'شغل خلصته')),
                        Container(width: 1, height: 34, color: YColors.border),
                        Expanded(child: _stat('${me.ratingCount}', 'تقييم')),
                      ],
                    ),
                  ),
                  const SizedBox(height: YSpace.m),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 15, color: YColors.muted),
                      const SizedBox(width: 4),
                      Text(me.phone ?? 'مفيش رقم', style: YText.micro),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => showLocationSheet(context),
                        icon: const Icon(Icons.place_outlined, size: 16),
                        label: const Text('غيّر منطقتي'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: YSpace.xl),
            SectionHeader(
              'تقييماتي',
              action: _ratings == null ? null : 'الكل',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => ReviewsScreen(profileId: me.id)),
              ),
            ),
            const SizedBox(height: YSpace.s),
            if (_loading && _ratings == null)
              const SkeletonCard()
            else if (_error != null)
              ErrorState(message: _error!, onRetry: _load)
            else if ((_ratings ?? []).isEmpty)
              EmptyState(
                icon: Icons.star_outline_rounded,
                title: 'لسه مفيش تقييمات',
                body: 'لما تخلص شغل وتاخد تقييم كويس، هيتكتب هنا ويبقى باين لكل صاحب شغل.',
              )
            else
              for (final r in (_ratings ?? []).take(3)) _reviewTile(r),
            const SizedBox(height: YSpace.xl),
            OutlinedButton.icon(
              onPressed: () async {
                await state.signOut();
                if (context.mounted) {
                  setState(() {
                    _ratings = null;
                  });
                }
              },
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('تسجيل خروج'),
              style: OutlinedButton.styleFrom(foregroundColor: YColors.danger),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(String value, String label, {Widget? trailing}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value,
                style: YText.h2.copyWith(
                    fontSize: 18, color: YColors.primary)),
            if (trailing != null) ...[
              const SizedBox(width: 4),
              trailing,
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: YText.micro),
      ],
    );
  }

  Widget _reviewTile(Rating r) {
    return Container(
      margin: const EdgeInsets.only(bottom: YSpace.s),
      padding: const EdgeInsets.all(YSpace.m),
      decoration: BoxDecoration(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.input),
        border: Border.all(color: YColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stars(rating: r.stars.toDouble(), size: 14, showEmpty: true),
              const Spacer(),
              Text(timeAgo(r.createdAt), style: YText.micro),
            ],
          ),
          if (r.comment != null && r.comment!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(r.comment!, style: YText.body.copyWith(fontSize: 13.5)),
          ],
          const SizedBox(height: 4),
          Text('— ${r.rater?.fullName ?? 'مستخدم'}', style: YText.micro),
        ],
      ),
    );
  }

  Future<void> _editProfile(
      BuildContext context, AppState state, Profile me) async {
    final name = TextEditingController(text: me.fullName);
    final phone = TextEditingController(text: me.phone ?? '');
    final area = TextEditingController(text: me.area ?? '');
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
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
            Text('بياناتك', style: YText.h1),
            const SizedBox(height: YSpace.l),
            TextField(
              controller: name,
              decoration: const InputDecoration(hintText: 'الاسم'),
            ),
            const SizedBox(height: YSpace.m),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: 'رقم الموبايل'),
            ),
            const SizedBox(height: YSpace.m),
            TextField(
              controller: area,
              decoration: const InputDecoration(hintText: 'المنطقة'),
            ),
            const SizedBox(height: YSpace.l),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('احفظ'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      final ok = await state.updateProfile({
        'full_name': name.text.trim(),
        'phone': phone.text.trim(),
        'area': area.text.trim(),
      });
      if (context.mounted) {
        showYSnack(context, ok ? 'تم الحفظ' : 'مش عارفين نحفظ دلوقتي',
            error: !ok);
      }
    }
  }
}
