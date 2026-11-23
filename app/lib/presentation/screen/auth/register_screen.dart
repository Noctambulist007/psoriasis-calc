import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:app/data/repository/source/remote/auth_remote_data_source.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/screen/doctor/state/doctor_ui_state.dart';
import 'package:app/presentation/screen/doctor/widget/medical_disclaimer_screen.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/routes.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with TickerProviderStateMixin {
  // Dependencies
  final _authDataSource = GetIt.instance<AuthRemoteDataSource>();

  // Step tracking
  int _activeStep = 0;
  bool _isVerifyingCode = false;
  String? _step1Error;
  bool _agreedToDisclaimer = true;
  final PageController _pageController = PageController();

  // Form keys per step
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _step3Key = GlobalKey<FormState>();

  // Controllers
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _specializationController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _degreesController = TextEditingController();

  bool _obscurePassword = true;

  final List<_StepMeta> _steps = const [
    _StepMeta(
      title: 'Verification',
      subtitle: 'Enter your access code',
      icon: CupertinoIcons.shield_lefthalf_fill,
    ),
    _StepMeta(
      title: 'Account',
      subtitle: 'Set up your credentials',
      icon: CupertinoIcons.person_crop_circle_fill,
    ),
    _StepMeta(
      title: 'Profile',
      subtitle: 'Professional information',
      icon: CupertinoIcons.building_2_fill,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _codeController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    _regNumberController.dispose();
    _specializationController.dispose();
    _hospitalController.dispose();
    _degreesController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    setState(() => _activeStep = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _nextStep() {
    if (_activeStep == 0) {
      _verifyAndAdvance();
    } else if (_activeStep == 1) {
      final valid = _step2Key.currentState?.validate() ?? false;
      if (valid) _goToStep(2);
    } else {
      if (!_agreedToDisclaimer) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please acknowledge the clinical disclaimer and privacy policy to complete registration.',
            ),
            backgroundColor: AppColors.severitySevere,
          ),
        );
        return;
      }
      _onRegister();
    }
  }

  Future<void> _verifyAndAdvance() async {
    // Local form validation first
    final localValid = _step1Key.currentState?.validate() ?? false;
    if (!localValid) return;

    setState(() {
      _isVerifyingCode = true;
      _step1Error = null;
    });

    try {
      final result = await _authDataSource.verifyCode(_codeController.text.trim());
      final isValid = result['valid'] as bool? ?? false;
      final message = result['message'] as String? ?? 'Verification failed';

      if (!mounted) return;

      if (isValid) {
        setState(() => _isVerifyingCode = false);
        _goToStep(1);
      } else {
        setState(() {
          _isVerifyingCode = false;
          _step1Error = message;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifyingCode = false;
        _step1Error = _extractErrorMessage(e);
      });
    }
  }

  String _extractErrorMessage(Object e) {
    final msg = e.toString();
    // Extract the message field from DioException body if present
    final match = RegExp(r'"message":"([^"]+)"').firstMatch(msg);
    if (match != null) return match.group(1) ?? msg;
    if (msg.contains('Invalid doctor verification code') ||
        msg.contains('Invalid code')) {
      return 'Invalid verification code. Please check with your administrator.';
    }
    if (msg.contains('already been claimed') ||
        msg.contains('already been used')) {
      return 'This code has already been used. Please request a new one.';
    }
    return 'Could not verify code. Please try again.';
  }

  void _prevStep() {
    if (_activeStep > 0) _goToStep(_activeStep - 1);
  }

  void _onRegister() {
    final uiState = ref.read(doctorNotifierProvider);
    final isLoading = uiState.whenOrNull(loading: () => true) ?? false;
    if (isLoading) return;

    ref.read(doctorNotifierProvider.notifier).signup(
          code: _codeController.text.trim().toUpperCase(),
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          regNumber: _regNumberController.text.trim().isEmpty
              ? null
              : _regNumberController.text.trim(),
          specialization: _specializationController.text.trim().isEmpty
              ? null
              : _specializationController.text.trim(),
          hospital: _hospitalController.text.trim().isEmpty
              ? null
              : _hospitalController.text.trim(),
          degrees: _degreesController.text.trim().isEmpty
              ? null
              : _degreesController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<DoctorUiState>(doctorNotifierProvider, (previous, next) {
      next.whenOrNull(
        authenticated: (doctor, patients, _) {
          Navigator.pushNamedAndRemoveUntil(
              context, Routes.main, (route) => false);
        },
      );
    });

    final uiState = ref.watch(doctorNotifierProvider);
    final isLoading = uiState.whenOrNull(loading: () => true) ?? false;
    final errorMessage = uiState.whenOrNull(error: (msg) => msg);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: _activeStep > 0
            ? IconButton(
                icon: const Icon(CupertinoIcons.back,
                    color: AppColors.textPrimary),
                onPressed: _prevStep,
              )
            : IconButton(
                icon: const Icon(CupertinoIcons.back,
                    color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
        centerTitle: true,
        title: const Text(
          'Doctor Registration',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Stepper indicator ──────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: EasyStepper(
              activeStep: _activeStep,
              stepShape: StepShape.circle,
              stepBorderRadius: 15,
              borderThickness: 2,
              stepRadius: 28,
              finishedStepBorderColor: AppColors.primaryBlue,
              finishedStepBackgroundColor: AppColors.primaryBlue,
              finishedStepTextColor: Colors.white,
              finishedStepIconColor: Colors.white,
              activeStepIconColor: AppColors.primaryBlue,
              activeStepBorderColor: AppColors.primaryBlue,
              activeStepBackgroundColor:
                  AppColors.primaryBlue.withValues(alpha: 0.1),
              unreachedStepBorderColor: AppColors.cardBorder,
              unreachedStepBackgroundColor: AppColors.cardSubtle,
              unreachedStepIconColor: AppColors.textMuted,
              lineStyle: const LineStyle(
                lineType: LineType.dashed,
                defaultLineColor: AppColors.cardBorder,
                finishedLineColor: AppColors.primaryBlue,
                lineThickness: 2,
              ),
              steps: _steps
                  .asMap()
                  .entries
                  .map((e) => EasyStep(
                        icon: Icon(e.value.icon,
                            size: 20,
                            color: _activeStep > e.key
                                ? Colors.white
                                : _activeStep == e.key
                                    ? AppColors.primaryBlue
                                    : AppColors.textMuted),
                        title: e.value.title,
                        finishIcon: const Icon(CupertinoIcons.checkmark,
                            size: 16, color: Colors.white),
                      ))
                  .toList(),
              onStepReached: (index) {
                // Only allow going back to already completed steps
                if (index < _activeStep) _goToStep(index);
              },
            ),
          ),

          // ── Step subtitle bar ──────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.04),
              border: Border(
                  bottom: BorderSide(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1))),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(
                key: ValueKey(_activeStep),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step ${_activeStep + 1} of 3',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue.withValues(alpha: 0.7),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _steps[_activeStep].subtitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Error banner ──────────────────────────────────────────
          if (errorMessage != null)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.severitySevere.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.severitySevere.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.exclamationmark_circle_fill,
                      color: AppColors.severitySevere, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      errorMessage,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.severitySevere,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ── Page content ──────────────────────────────────────────
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1(),
                _buildStep2(),
                _buildStep3(isLoading),
              ],
            ),
          ),

          // ── Bottom navigation buttons ─────────────────────────────
          _buildBottomNav(isLoading),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  STEP 1 — Verification Code
  // ════════════════════════════════════════════════════════════════
  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _step1Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryBlueLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(CupertinoIcons.shield_lefthalf_fill,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verified Doctor Access Only',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Enter your official verification code provided by Unimed or your hospital admin to proceed.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            _fieldLabel('Doctor Verification Code *',
                hint: 'e.g. DOC-2026', isRequired: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) {
                if (_step1Error != null) setState(() => _step1Error = null);
              },
              style:
                  const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
              decoration: InputDecoration(
                hintText: 'Enter code (e.g. DOC-2026)',
                prefixIcon: const Icon(CupertinoIcons.checkmark_seal_fill,
                    size: 20, color: AppColors.primaryBlue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primaryBlue, width: 2),
                ),
                filled: true,
                fillColor: AppColors.primaryBlueLight.withValues(alpha: 0.2),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Doctor verification code is mandatory';
                }
                if (v.trim().length < 3) return 'Invalid code format';
                return null;
              },
            ),
            // ── Verification result (error from API) ──────────────
            if (_step1Error != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.severitySevere.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.severitySevere.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.xmark_circle_fill,
                        color: AppColors.severitySevere, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _step1Error!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.severitySevere,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ── Verifying indicator ───────────────────────────────
            if (_isVerifyingCode) ...[
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.primaryBlue),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Verifying code with server…',
                    style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primaryBlue,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 32),

            // hint row
            Center(
              child: Text(
                'Don\'t have a code? Contact your hospital admin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  STEP 2 — Account Credentials
  // ════════════════════════════════════════════════════════════════
  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _step2Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _fieldLabel('Doctor Full Name *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: _inputDecor(
                hint: 'e.g. Prof. / Dr. Full Name',
                icon: CupertinoIcons.person_fill,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 18),

            _fieldLabel('Mobile Number *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: _inputDecor(
                hint: '017XXXXXXXX',
                icon: CupertinoIcons.phone_fill,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Mobile number is required'
                  : null,
            ),
            const SizedBox(height: 18),

            _fieldLabel('Password *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: 'At least 6 characters',
                hintStyle: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w400),
                prefixIcon: const Icon(CupertinoIcons.lock_fill,
                    size: 20, color: AppColors.textMuted),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? CupertinoIcons.eye_slash
                        : CupertinoIcons.eye,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppColors.cardSubtle,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Security note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: const Color(0xFFFFE082), width: 1),
              ),
              child: const Row(
                children: [
                  Icon(CupertinoIcons.lock_shield_fill,
                      color: Color(0xFFF9A825), size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Use a strong password with letters, numbers and symbols for better security.',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF795548),
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  STEP 3 — Professional Profile
  // ════════════════════════════════════════════════════════════════
  Widget _buildStep3(bool isLoading) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _step3Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // optional fields note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryBlueLight.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.15)),
              ),
              child: const Row(
                children: [
                  Icon(CupertinoIcons.info_circle_fill,
                      color: AppColors.primaryBlue, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'All fields on this page are optional, but completing them helps build your full doctor profile.',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryBlue,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _fieldLabel('BMDC / Medical Reg. Number'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _regNumberController,
              enabled: !isLoading,
              decoration: _inputDecor(
                hint: 'e.g. A-12345',
                icon: CupertinoIcons.doc_plaintext,
              ),
            ),
            const SizedBox(height: 16),

            _fieldLabel('Specialization'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _specializationController,
              enabled: !isLoading,
              decoration: _inputDecor(
                hint: 'e.g. Consultant Dermatologist',
                icon: CupertinoIcons.star_fill,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Hospital / Chamber'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _hospitalController,
                        enabled: !isLoading,
                        decoration: _inputDecor(
                          hint: 'e.g. DMCH',
                          icon: CupertinoIcons.building_2_fill,
                          compact: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Degrees'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _degreesController,
                        enabled: !isLoading,
                        decoration: _inputDecor(
                          hint: 'e.g. MBBS, FCPS',
                          icon: CupertinoIcons.checkmark_seal,
                          compact: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _fieldLabel('Email Address'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              enabled: !isLoading,
              decoration: _inputDecor(
                hint: 'doctor@hospital.com',
                icon: CupertinoIcons.mail_solid,
              ),
            ),
            const SizedBox(height: 20),

            // Summary card
            _buildSummaryCard(),
            const SizedBox(height: 16),

            // Medical Disclaimer & Privacy Compliance Card
            _buildDisclaimerAgreementCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildDisclaimerAgreementCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _agreedToDisclaimer
            ? const Color(0xFFF0FDF4)
            : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _agreedToDisclaimer
              ? const Color(0xFF86EFAC)
              : const Color(0xFFFCA5A5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _agreedToDisclaimer,
                  activeColor: AppColors.primaryBlue,
                  onChanged: (val) {
                    setState(() => _agreedToDisclaimer = val ?? false);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _agreedToDisclaimer = !_agreedToDisclaimer);
                  },
                  child: Text.rich(
                    TextSpan(
                      text:
                          'I confirm I am a licensed healthcare professional and acknowledge that PAC Easy is a Clinical Decision Support calculation aid. I agree to the ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: 'Clinical Disclaimer',
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              MedicalDisclaimerScreen.open(context,
                                  initialTabIndex: 0);
                            },
                        ),
                        const TextSpan(text: ' & '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              MedicalDisclaimerScreen.open(context,
                                  initialTabIndex: 2);
                            },
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () =>
                    MedicalDisclaimerScreen.open(context, initialTabIndex: 1),
                icon: const Icon(CupertinoIcons.book_circle, size: 14),
                label: const Text(
                  'Scientific Citations',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Registration Summary',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const Divider(height: 14),
          _summaryRow(
              CupertinoIcons.checkmark_seal_fill, 'Code', _codeController.text),
          _summaryRow(CupertinoIcons.person_fill, 'Name', _nameController.text),
          _summaryRow(
              CupertinoIcons.phone_fill, 'Phone', _phoneController.text),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.primaryBlue),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom navigation ──────────────────────────────────────────
  Widget _buildBottomNav(bool isLoading) {
    final isLast = _activeStep == 2;
    final isBusy = isLoading || _isVerifyingCode;
    final buttonLabel = _activeStep == 0
        ? 'Verify & Continue'
        : isLast
            ? 'Create Account'
            : 'Continue';
    final buttonIcon = _activeStep == 0
        ? CupertinoIcons.checkmark_seal_fill
        : isLast
            ? CupertinoIcons.checkmark_shield_fill
            : CupertinoIcons.arrow_right;

    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppColors.cardBorder)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          // Back button (shown from step 2 onwards)
          if (_activeStep > 0) ...[
            OutlinedButton.icon(
              onPressed: isLoading ? null : _prevStep,
              icon: const Icon(CupertinoIcons.chevron_left, size: 16),
              label: const Text('Back'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.cardBorder),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(width: 12),
          ],

          // Next / Create Account button
          Expanded(
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: isBusy ? null : _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: isBusy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.2, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(buttonIcon, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            buttonLabel,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────
  Widget _fieldLabel(String text,
      {String? hint, bool isRequired = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
        ),
        if (hint != null) ...[
          const Spacer(),
          Text(
            hint,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }

  InputDecoration _inputDecor({
    required String hint,
    required IconData icon,
    bool compact = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
          color: AppColors.textMuted,
          fontSize: 14,
          fontWeight: FontWeight.w400),
      prefixIcon:
          Icon(icon, size: compact ? 18 : 20, color: AppColors.textMuted),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: AppColors.cardSubtle,
      contentPadding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14, vertical: compact ? 14 : 16),
    );
  }
}

// ── Step metadata model ─────────────────────────────────────────
class _StepMeta {
  final String title;
  final String subtitle;
  final IconData icon;
  const _StepMeta(
      {required this.title, required this.subtitle, required this.icon});
}
