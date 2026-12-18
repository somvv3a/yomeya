import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  runApp(YomeyaApp(state: state));
  state.boot();
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}

class YomeyaApp extends StatelessWidget {
  final AppState state;
  const YomeyaApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'يومية — شغل اليوم في مصر',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: AnimatedBuilder(
          animation: state,
          builder: (context, _) {
            if (state.booting) return const SplashScreen();
            return const HomeShell();
          },
        ),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: YColors.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(size: 72),
            SizedBox(height: YSpace.l),
            Text('يومية', style: YText.display),
            SizedBox(height: YSpace.xs),
            Text('شغل اليوم في مصر', style: YText.label),
            SizedBox(height: YSpace.xl),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pushes the sign-in screen and returns true when the user is signed in.
Future<bool> requireSignIn(BuildContext context) async {
  final state = AppScope.of(context);
  if (state.me != null) return true;
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => AuthScreen(state: state)),
  );
  return ok == true && state.me != null;
}
