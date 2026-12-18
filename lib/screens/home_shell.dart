import 'package:flutter/material.dart';

import '../main.dart';
import '../theme.dart';
import 'feed_tab.dart';
import 'my_jobs_tab.dart';
import 'post_job_screen.dart';
import 'profile_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  Future<void> _postJob() async {
    final state = AppScope.of(context);
    final signedIn = await requireSignIn(context);
    if (!signedIn || !mounted) return;
    final posted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PostJobScreen(state: state)),
    );
    if (posted == true && mounted) {
      setState(() => _index = 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: YColors.bg,
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _index,
              children: [
                FeedTab(onPostJob: _postJob),
                const MyJobsTab(),
                const ProfileTab(),
              ],
            ),
          ),
          floatingActionButton: _index == 2
              ? null
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FloatingActionButton.extended(
                    onPressed: _postJob,
                    backgroundColor: YColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    extendedPadding:
                        const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(YRadius.pill)),
                    icon: const Icon(Icons.add_rounded, size: 22),
                    label: const Text(
                      'انشر شغلانة',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          bottomNavigationBar: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: YColors.card,
              indicatorColor: YColors.primarySoft,
              surfaceTintColor: Colors.transparent,
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: YColors.ink),
              ),
              iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
                    size: 24,
                    color: states.contains(WidgetState.selected)
                        ? YColors.primary
                        : YColors.muted,
                  )),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              height: 68,
              labelBehavior:
                  NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (i) {
                setState(() => _index = i);
                if (i == 1) state.loadMyJobs();
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  selectedIcon: Icon(Icons.search_rounded),
                  label: 'دوّر على شغل',
                ),
                NavigationDestination(
                  icon: Icon(Icons.work_outline_rounded),
                  selectedIcon: Icon(Icons.work_rounded),
                  label: 'شغلي',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'حسابي',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
