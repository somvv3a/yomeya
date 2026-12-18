import 'package:flutter/material.dart';

import '../geo.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import 'job_details_screen.dart';

class PostJobScreen extends StatefulWidget {
  final AppState state;
  const PostJobScreen({super.key, required this.state});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  String _trade = 'سباك';
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _area = TextEditingController();
  final _pay = TextEditingController();
  final _phone = TextEditingController();
  int _workers = 1;
  int _dayOffset = 0;
  DateTime? _customDate;
  String _gov = 'القليوبية';
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final me = widget.state.me;
    _gov = me?.governorate ?? widget.state.governorate;
    _area.text = me?.area ?? widget.state.area;
    _phone.text = me?.phone ?? '';
    _pay.text = '400';
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _area.dispose();
    _pay.dispose();
    _phone.dispose();
    super.dispose();
  }

  DateTime get _workDate {
    if (_customDate != null) return _customDate!;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .add(Duration(days: _dayOffset));
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    final pay = int.tryParse(_pay.text.trim());
    if (_area.text.trim().isEmpty) {
      setState(() => _error = 'اكتب المنطقة اللي فيها الشغل');
      return;
    }
    if (pay == null || pay < 50) {
      setState(() => _error = 'اكتب أجر معقول (٥٠ جنيه على الأقل)');
      return;
    }
    if (_phone.text.replaceAll(RegExp(r'[^0-9]'), '').length < 9) {
      setState(() => _error = 'اكتب رقم موبايل صح عشان الناس تكلمك');
      return;
    }

    setState(() => _submitting = true);
    try {
      final job = await widget.state.postJob(
        trade: _trade,
        title: _title.text,
        description: _description.text,
        gov: _gov,
        areaName: _area.text,
        workDate: _workDate,
        pay: pay,
        workers: _workers,
        phone: _phone.text,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PostedScreen(job: job)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'مش عارفين ننشر الشغلانة دلوقتي، جرب تاني';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = governorateByName(_gov);
    return Scaffold(
      backgroundColor: YColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: const Text('انشر شغلانة'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(YSpace.l, 0, YSpace.l, YSpace.xxxl),
        children: [
          Text('محتاج مين؟', style: YText.label),
          const SizedBox(height: YSpace.s),
          Wrap(
            spacing: YSpace.s,
            runSpacing: YSpace.s,
            children: [
              for (final t in trades)
                GestureDetector(
                  onTap: () => setState(() => _trade = t.name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _trade == t.name ? YColors.primary : YColors.card,
                      borderRadius: BorderRadius.circular(YRadius.input),
                      border: Border.all(
                          color: _trade == t.name
                              ? YColors.primary
                              : YColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(t.icon,
                            size: 17,
                            color: _trade == t.name
                                ? Colors.white
                                : YColors.muted),
                        const SizedBox(width: 6),
                        Text(t.name,
                            style: YText.micro.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _trade == t.name
                                  ? Colors.white
                                  : YColors.ink,
                            )),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: YSpace.xl),
          Text('عنوان الشغلانة', style: YText.label),
          const SizedBox(height: YSpace.s),
          TextField(
            controller: _title,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              hintText: 'مثال: سباك لتركيب خلاط وسيفون',
            ),
          ),
          const SizedBox(height: YSpace.xs),
          Text('لو سيبته فاضي هنكتب اسم المهنة والمنطقة.', style: YText.micro),
          const SizedBox(height: YSpace.xl),
          Text('المنطقة', style: YText.label),
          const SizedBox(height: YSpace.s),
          DropdownButtonFormField<String>(
            initialValue: _gov,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: [
              for (final item in governorates)
                DropdownMenuItem(value: item.name, child: Text(item.name)),
            ],
            onChanged: (v) => setState(() {
              _gov = v ?? _gov;
              final gg = governorateByName(_gov);
              if (gg.areas.isNotEmpty) _area.text = gg.areas.first;
            }),
          ),
          const SizedBox(height: YSpace.m),
          TextField(
            controller: _area,
            decoration: const InputDecoration(
              hintText: 'المنطقة أو الشارع',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          if (g.areas.isNotEmpty) ...[
            const SizedBox(height: YSpace.s),
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: g.areas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, i) {
                  final a = g.areas[i];
                  final selected = _area.text == a;
                  return GestureDetector(
                    onTap: () => setState(() => _area.text = a),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? YColors.primarySoft : Colors.transparent,
                        borderRadius: BorderRadius.circular(YRadius.pill),
                        border: Border.all(
                            color: selected
                                ? YColors.primary
                                : YColors.border),
                      ),
                      child: Text(a,
                          style: YText.micro.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? YColors.primary
                                  : YColors.muted)),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: YSpace.xl),
          Text('الشغل يوم امتى؟', style: YText.label),
          const SizedBox(height: YSpace.s),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _dayOffset = i;
                      _customDate = null;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: (_customDate == null && _dayOffset == i)
                            ? YColors.primary
                            : YColors.card,
                        borderRadius: BorderRadius.circular(YRadius.input),
                        border: Border.all(
                            color: (_customDate == null && _dayOffset == i)
                                ? YColors.primary
                                : YColors.border),
                      ),
                      child: Text(
                        ['النهاردة', 'بكرة', 'بعد بكرة'][i],
                        style: YText.micro.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: (_customDate == null && _dayOffset == i)
                              ? Colors.white
                              : YColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                if (i < 2) const SizedBox(width: YSpace.s),
              ],
            ],
          ),
          const SizedBox(height: YSpace.s),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 3)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 60)),
                  builder: (context, child) => Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: Theme.of(context)
                          .colorScheme
                          .copyWith(primary: YColors.primary),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
                if (picked != null) {
                  setState(() {
                    _customDate = picked;
                  });
                }
              },
              icon: const Icon(Icons.calendar_today_rounded, size: 16),
              label: Text(_customDate == null
                  ? 'اختار يوم تاني'
                  : arabicDay(_customDate!)),
            ),
          ),
          const SizedBox(height: YSpace.l),
          Text('الأجر', style: YText.label),
          const SizedBox(height: YSpace.s),
          TextField(
            controller: _pay,
            keyboardType: TextInputType.number,
            style: const TextStyle(
                fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800),
            decoration: const InputDecoration(
              hintText: '400',
              suffixText: 'ج.م / اليوم',
              suffixStyle: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: YColors.muted),
            ),
          ),
          const SizedBox(height: YSpace.s),
          Wrap(
            spacing: YSpace.s,
            children: [
              for (final p in [300, 400, 500, 700, 1000])
                GestureDetector(
                  onTap: () => setState(() => _pay.text = '$p'),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: _pay.text == '$p'
                          ? YColors.primarySoft
                          : YColors.card,
                      borderRadius: BorderRadius.circular(YRadius.pill),
                      border: Border.all(color: YColors.border),
                    ),
                    child: Text('$p',
                        style: YText.micro.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _pay.text == '$p'
                                ? YColors.primary
                                : YColors.ink)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: YSpace.xl),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('محتاج كام واحد؟', style: YText.label),
                    const SizedBox(height: 2),
                    Text('عدد العمال اللي هيشتغلوا اليوم ده',
                        style: YText.micro),
                  ],
                ),
              ),
              _stepper(),
            ],
          ),
          const SizedBox(height: YSpace.xl),
          Text('رقم التواصل', style: YText.label),
          const SizedBox(height: YSpace.s),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '01xxxxxxxxx',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: YSpace.xs),
          Text('الرقم ده بيظهر للعمال عشان يكلموك على طول.',
              style: YText.micro),
          if (_error != null) ...[
            const SizedBox(height: YSpace.l),
            Container(
              padding: const EdgeInsets.all(YSpace.m),
              decoration: BoxDecoration(
                color: YColors.dangerSoft,
                borderRadius: BorderRadius.circular(YRadius.input),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 18, color: YColors.danger),
                  const SizedBox(width: YSpace.s),
                  Expanded(
                      child: Text(_error!,
                          style: YText.body
                              .copyWith(color: YColors.danger))),
                ],
              ),
            ),
          ],
          const SizedBox(height: YSpace.xl),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: Colors.white))
                : const Text('انشر الشغلانة'),
          ),
          const SizedBox(height: YSpace.s),
          Center(
            child: Text('مجاناً، ومن غير أي رسوم.', style: YText.micro),
          ),
        ],
      ),
    );
  }

  Widget _stepper() {
    return Container(
      decoration: BoxDecoration(
        color: YColors.card,
        borderRadius: BorderRadius.circular(YRadius.input),
        border: Border.all(color: YColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _workers > 1 ? () => setState(() => _workers--) : null,
            icon: const Icon(Icons.remove_rounded, size: 20),
          ),
          SizedBox(
            width: 28,
            child: Text('$_workers',
                textAlign: TextAlign.center,
                style: YText.h2.copyWith(fontSize: 17)),
          ),
          IconButton(
            onPressed: _workers < 20 ? () => setState(() => _workers++) : null,
            icon: const Icon(Icons.add_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class PostedScreen extends StatelessWidget {
  final Job job;
  const PostedScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(YSpace.xl),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                    color: YColors.successSoft, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded,
                    size: 46, color: YColors.success),
              ),
              const SizedBox(height: YSpace.xl),
              Text('شغلانتك نزلت', style: YText.display),
              const SizedBox(height: YSpace.s),
              Text(
                'أي حد يدوّر على ${job.trade} في ${job.area} هيلاقيها. أول ما حد يقول إنه جاهز هتلاقيه في «شغلي».',
                style: YText.body.copyWith(color: YColors.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: YSpace.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(YSpace.l),
                decoration: BoxDecoration(
                  color: YColors.card,
                  borderRadius: BorderRadius.circular(YRadius.card),
                  border: Border.all(color: YColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.displayTitle, style: YText.h2),
                    const SizedBox(height: YSpace.s),
                    Row(
                      children: [
                        const Icon(Icons.event_rounded,
                            size: 15, color: YColors.muted),
                        const SizedBox(width: 4),
                        Text(job.dateLabel, style: YText.micro),
                        const SizedBox(width: YSpace.m),
                        const Icon(Icons.place_rounded,
                            size: 15, color: YColors.muted),
                        const SizedBox(width: 4),
                        Text(job.area, style: YText.micro),
                        const Spacer(),
                        Text(job.payLabel,
                            style: YText.bodyStrong
                                .copyWith(color: YColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('تمام'),
              ),
              const SizedBox(height: YSpace.s),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                      builder: (_) => JobDetailsScreen(job: job)));
                },
                child: const Text('شوف الشغلانة زي ما الناس هتشوفها'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
