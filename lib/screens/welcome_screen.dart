import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiftmatch/screens/main_shell_screen.dart';
import 'package:shiftmatch/screens/business_shell_screen.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/theme/app_theme.dart';
import 'package:shiftmatch/widgets/shift_match_logo.dart';
import 'package:shiftmatch/widgets/welcome_wave_painter.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _goToMainApp(BuildContext context) {
    final state = AppStateScope.of(context);
    state.setRole(AppRole.student);
    state.setTab(0);
    unawaited(state.refreshLocation());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const MainShellScreen(),
      ),
    );
  }

  void _goToBusinessApp(BuildContext context) {
    final state = AppStateScope.of(context);
    state.setRole(AppRole.employer);
    state.setTab(0);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const BusinessShellScreen(),
      ),
    );
  }

  void _showBusinessLoginSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _BusinessLoginSheet(
          onSignedIn: () {
            Navigator.of(sheetContext).pop();
            _goToBusinessApp(context);
          },
        );
      },
    );
  }

  void _showLoginSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _StudentLoginSheet(
          initialEmail: '',
          onSignedIn: () {
            Navigator.of(sheetContext).pop();
            _goToMainApp(context);
          },
        );
      },
    );
  }

  void _showStudentSignUpSheet(BuildContext context) {
    final state = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _StudentSignUpSheet(
          onCreateAccount: (fullName, programAndSchool, email, password) async {
            final created = await state.createStudentAccount(
              fullName: fullName,
              programAndSchool: programAndSchool,
              email: email,
              password: password,
            );
            if (!context.mounted || !sheetContext.mounted) return false;
            if (!created) return false;
            Navigator.of(sheetContext).pop();
            _goToMainApp(context);
            return true;
          },
        );
      },
    );
  }

  void _showBusinessSignUpSheet(BuildContext context) {
    final state = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _BusinessSignUpSheet(
          onCreateAccount: (businessName, email, password) async {
            final created = await state.createBusinessAccount(
              businessName: businessName,
              email: email,
              password: password,
            );
            if (!context.mounted || !sheetContext.mounted) return false;
            if (!created) return false;
            Navigator.of(sheetContext).pop();
            _goToBusinessApp(context);
            return true;
          },
        );
      },
    );
  }

  void _showAccountTypePicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose Account Type',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: const Text('Student Account'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _showStudentSignUpSheet(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: const Text('Business Owner Account'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _showBusinessSignUpSheet(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          const Expanded(
            child: SafeArea(
              bottom: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShiftMatchLogo(iconSize: 88, fontSize: 38),
                      SizedBox(height: 18),
                      Text(
                        'Flexible gig work that fits\na student\u2019s real schedule',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 330,
            width: double.infinity,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(
                    painter: WelcomeWavePainter(),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Local mode · data stays on this device',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () => _showAccountTypePicker(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: const Color(0x405B3DF5),
                            ),
                            child: const Text('Create an Account'),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () => _showLoginSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.primary,
                              elevation: 2,
                              shadowColor: const Color(0x1F1A1D2E),
                            ),
                            child: const Text('Log In'),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () => _showBusinessLoginSheet(context),
                            icon: const Icon(Icons.storefront_outlined),
                            label: const Text('Business Log In'),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentLoginSheet extends StatefulWidget {
  const _StudentLoginSheet({
    required this.initialEmail,
    required this.onSignedIn,
  });

  final String initialEmail;
  final VoidCallback onSignedIn;

  @override
  State<_StudentLoginSheet> createState() => _StudentLoginSheetState();
}

class _StudentLoginSheetState extends State<_StudentLoginSheet> {
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();
  bool _obscure = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Student Log In',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sign in with the account saved in this browser or device.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => setState(() => _errorMessage = null),
            decoration: const InputDecoration(
              labelText: 'University Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
            onChanged: (_) => setState(() => _errorMessage = null),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              final signedIn = state.signInStudent(
                email: _emailController.text,
                password: _passwordController.text,
              );
              if (!signedIn) {
                final accountExists =
                    state.hasStudentAccount(_emailController.text);
                setState(() {
                  _errorMessage = accountExists
                      ? 'Password is incorrect.'
                      : 'No account is saved on this device. Create an account first.';
                });
                return;
              }
              widget.onSignedIn();
            },
            child: const Text('Log In to ShiftMatch'),
          ),
        ],
      ),
    );
  }
}

class _StudentSignUpSheet extends StatefulWidget {
  const _StudentSignUpSheet({required this.onCreateAccount});

  final Future<bool> Function(
    String fullName,
    String programAndSchool,
    String email,
    String password,
  ) onCreateAccount;

  @override
  State<_StudentSignUpSheet> createState() => _StudentSignUpSheetState();
}

class _StudentSignUpSheetState extends State<_StudentSignUpSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _programController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _accountError;

  @override
  void dispose() {
    _nameController.dispose();
    _programController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Create Student Account',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Set up your student profile to start exploring gigs.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your full name'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _programController,
              textCapitalization: TextCapitalization.words,
              decoration:
                  const InputDecoration(labelText: 'Program and School'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your program and school'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'University Email'),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) =>
                  (value?.length ?? 0) < 8 ? 'Use at least 8 characters' : null,
            ),
            const SizedBox(height: 20),
            if (_accountError != null) ...[
              Text(
                _accountError!,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 8),
            ],
            ElevatedButton(
              onPressed: () async {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                try {
                  final created = await widget.onCreateAccount(
                    _nameController.text.trim(),
                    _programController.text.trim(),
                    _emailController.text.trim(),
                    _passwordController.text,
                  );
                  if (!created) {
                    setState(() {
                      _accountError =
                          'An account with this email already exists.';
                    });
                  }
                } catch (error, stackTrace) {
                  FlutterError.reportError(
                    FlutterErrorDetails(
                      exception: error,
                      stack: stackTrace,
                      library: 'ShiftMatch',
                      context: ErrorDescription(
                        'while saving a student account on this device',
                      ),
                    ),
                  );
                  setState(() {
                    _accountError =
                        'Could not save your account on this device. Try again.';
                  });
                }
              },
              child: const Text('Create Account & Continue'),
            ),
            const SizedBox(height: 10),
            const Text(
              'Your account is saved on this device. This demo does not use a server.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessSignUpSheet extends StatefulWidget {
  const _BusinessSignUpSheet({required this.onCreateAccount});

  final Future<bool> Function(
    String businessName,
    String email,
    String password,
  ) onCreateAccount;

  @override
  State<_BusinessSignUpSheet> createState() => _BusinessSignUpSheetState();
}

class _BusinessSignUpSheetState extends State<_BusinessSignUpSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _accountError;

  @override
  void dispose() {
    _businessNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create Business Account',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _businessNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Business Name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your business name'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Business Email'),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
              validator: (value) =>
                  (value?.length ?? 0) < 8 ? 'Use at least 8 characters' : null,
            ),
            const SizedBox(height: 20),
            if (_accountError != null) ...[
              Text(
                _accountError!,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 8),
            ],
            ElevatedButton(
              onPressed: () async {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                try {
                  final created = await widget.onCreateAccount(
                    _businessNameController.text.trim(),
                    _emailController.text.trim(),
                    _passwordController.text,
                  );
                  if (!created) {
                    setState(() {
                      _accountError =
                          'A business account with this email already exists.';
                    });
                  }
                } catch (error, stackTrace) {
                  FlutterError.reportError(
                    FlutterErrorDetails(
                      exception: error,
                      stack: stackTrace,
                      library: 'ShiftMatch',
                      context: ErrorDescription(
                        'while saving a business account on this device',
                      ),
                    ),
                  );
                  setState(() {
                    _accountError =
                        'Could not save your account on this device. Try again.';
                  });
                }
              },
              child: const Text('Create Business Account & Continue'),
            ),
            const SizedBox(height: 10),
            const Text(
              'Your account is saved on this device. This demo does not use a server.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessLoginSheet extends StatefulWidget {
  const _BusinessLoginSheet({
    required this.onSignedIn,
  });

  final VoidCallback onSignedIn;

  @override
  State<_BusinessLoginSheet> createState() => _BusinessLoginSheetState();
}

class _BusinessLoginSheetState extends State<_BusinessLoginSheet> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscure = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Business Log In',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sign in to manage gigs and applicants.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => setState(() => _errorMessage = null),
            decoration: const InputDecoration(
              labelText: 'Business Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
            onChanged: (_) => setState(() => _errorMessage = null),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              final signedIn = state.signInBusiness(
                email: _emailController.text,
                password: _passwordController.text,
              );
              if (!signedIn) {
                final accountExists =
                    state.hasBusinessAccount(_emailController.text);
                setState(() {
                  _errorMessage = accountExists
                      ? 'Password is incorrect.'
                      : 'No business account is saved on this device. Create an account first.';
                });
                return;
              }
              widget.onSignedIn();
            },
            child: const Text('Log In to Business Dashboard'),
          ),
        ],
      ),
    );
  }
}
