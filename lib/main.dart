import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftmatch/services/demo_account_store.dart';
import 'package:shiftmatch/services/local_app_store.dart';
import 'package:shiftmatch/screens/welcome_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  final appState = AppState(
    accountStore: DemoAccountStore(),
    localAppStore: LocalAppStore(),
  );
  await appState.restoreAccounts();
  await appState.restoreMarketplaceData();
  runApp(ShiftMatchApp(appState: appState));
}

class ShiftMatchApp extends StatefulWidget {
  const ShiftMatchApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<ShiftMatchApp> createState() => _ShiftMatchAppState();
}

class _ShiftMatchAppState extends State<ShiftMatchApp> {
  late final AppState _appState = widget.appState ?? AppState();

  @override
  void dispose() {
    if (widget.appState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'ShiftMatch',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const WelcomeScreen(),
        builder: (context, child) => AnimatedBuilder(
          animation: _appState,
          builder: (context, _) {
            final error = _appState.persistenceError;
            return Column(
              children: [
                if (error != null)
                  MaterialBanner(
                    content: Text('Could not save local data: $error'),
                    actions: [
                      TextButton(
                        onPressed: _appState.dismissPersistenceError,
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                Expanded(child: child ?? const SizedBox.shrink()),
              ],
            );
          },
        ),
      ),
    );
  }
}
