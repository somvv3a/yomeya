import 'package:flutter/material.dart';

import '../geo.dart';
import '../links.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class AuthScreen extends StatefulWidget {
  final AppState state;
  const AuthScreen({super.key, required this.state});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _signUp = false;
  bool _obscure = true;

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _area = TextEditingController(text: 'بنها');
  String _gov = 'القليوبية';

  String? _localError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _localError = null);

    final email = _email.text.trim();
    final password = _password.text;

    if (!email.contains('@') || email.length < 6) {
      setState(() => _localError = 'اكتب إيميل صحيح');
      return;
    }
    if (password.length < 6) {
      setState(() => _localError = 'الباسورد لازم ٦ حروف على الأقل');
      return;
    }
    if (_signUp) {
      if (_name.text.trim().length < 3) {
        setState(() => _localError = 'اكتب اسمك');
        return;
      }
      if (normalizePhone(_phone.text).length < 9) {
        setState(() => _localError = 'اكتب رقم موبايل صحيح');
        return;
      }
      if (_area.text.trim().isEmpty) {
        setState(() => _localError = 'اكتب المنطقة');
        return;
      }
    }

    final ok = _signUp
        ? await widget.state.signUp(
            name: _name.text,
            phone: _phone.text,
            email: email,
            password: password,
            gov: _gov,
            areaName: _area.text,
          )
        : await widget.state.signIn(email, password);

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: const Text(''),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.state,
          builder: (context, _) {
            final busy = widget.state.busy;
            final error = _localError ?? widget.state.authError;
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                  YSpace.xl, 0, YSpace.xl, YSpace.xxl),
              children: [
                Center(child: BrandMark(size: 64)),
                const SizedBox(height: YSpace.l),
                Text(_signUp ? 'اعمل حساب في دقيقة' : 'أهلاً بيك في يومية',
                    style: YText.display, textAlign: TextAlign.center),
                const SizedBox(height: YSpace.xs),
                Text(
                  _signUp
                      ? 'الحساب بيفتحلك تنشر شغلانة، تقدم على شغل، وتاخد تقييم.'
                      : 'ادخل عشان تنشر شغلانة أو تقدم على شغل قريب منك.',
                  style: YText.body.copyWith(color: YColors.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: YSpace.xl),
                if (_signUp) ...[
                  TextField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'اسمك',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: YSpace.m),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'رقم الموبايل',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: YSpace.m),
                ],
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'الإيميل',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                ),
                const SizedBox(height: YSpace.m),
                TextField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'الباسورد',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                if (_signUp) ...[
                  const SizedBox(height: YSpace.m),
                  DropdownButtonFormField<String>(
                    initialValue: _gov,
                    decoration: const InputDecoration(
                      hintText: 'المحافظة',
                      prefixIcon: Icon(Icons.map_outlined),
                    ),
                    items: [
                      for (final g in governorates)
                        DropdownMenuItem(value: g.name, child: Text(g.name)),
                    ],
                    onChanged: (v) => setState(() {
                      _gov = v ?? _gov;
                      final g = governorateByName(_gov);
                      if (g.areas.isNotEmpty) _area.text = g.areas.first;
                    }),
                  ),
                  const SizedBox(height: YSpace.m),
                  TextField(
                    controller: _area,
                    decoration: const InputDecoration(
                      hintText: 'المنطقة (مثال: بنها)',
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: YSpace.m),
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
                          child: Text(error,
                              style: YText.body.copyWith(color: YColors.danger)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: YSpace.xl),
                FilledButton(
                  onPressed: busy ? null : _submit,
                  child: busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white),
                        )
                      : Text(_signUp ? 'اعمل الحساب' : 'دخول'),
                ),
                const SizedBox(height: YSpace.m),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                            _signUp = !_signUp;
                            _localError = null;
                            widget.state.authError = null;
                          }),
                  child: Text(_signUp
                      ? 'عندك حساب؟ ادخل'
                      : 'معندكش حساب؟ اعمل حساب'),
                ),
                if (_signUp) ...[
                  const SizedBox(height: YSpace.s),
                  Text(
                    'اسمك ورقمك والمنطقة بيظهروا لأصحاب الشغل عشان يقدروا يتواصلوا معاك.',
                    style: YText.micro,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
