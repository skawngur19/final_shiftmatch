import 'package:flutter/material.dart';
import 'package:shiftmatch/screens/business_applications_screen.dart';
import 'package:shiftmatch/screens/business_dashboard_screen.dart';
import 'package:shiftmatch/screens/business_gigs_screen.dart';
import 'package:shiftmatch/screens/business_profile_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/widgets/bottom_nav_bar.dart';

class BusinessShellScreen extends StatelessWidget {
  const BusinessShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      body: IndexedStack(
        index: state.currentTabIndex,
        children: const [
          BusinessDashboardScreen(),
          BusinessGigsScreen(),
          BusinessApplicationsScreen(),
          BusinessProfileScreen(),
        ],
      ),
      bottomNavigationBar: ShiftMatchBusinessNavBar(
        currentIndex: state.currentTabIndex,
        onTap: state.setTab,
      ),
    );
  }
}
