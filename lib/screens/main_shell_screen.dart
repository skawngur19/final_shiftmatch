import 'package:flutter/material.dart';
import 'package:shiftmatch/screens/browse_gigs_screen.dart';
import 'package:shiftmatch/screens/home_screen.dart';
import 'package:shiftmatch/screens/profile_screen.dart';
import 'package:shiftmatch/screens/schedule_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/widgets/bottom_nav_bar.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Scaffold(
      body: IndexedStack(
        index: state.currentTabIndex,
        children: const [
          HomeScreen(),
          BrowseGigsScreen(),
          ScheduleScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: ShiftMatchBottomNavBar(
        currentIndex: state.currentTabIndex,
        onTap: state.setTab,
      ),
    );
  }
}
