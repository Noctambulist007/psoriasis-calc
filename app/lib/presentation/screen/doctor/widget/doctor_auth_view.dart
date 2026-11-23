import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/presentation/screen/doctor/notifier/provider.dart';
import 'package:app/presentation/theme/color.dart';

class DoctorAuthView extends ConsumerStatefulWidget {
  const DoctorAuthView({super.key});

  @override
  ConsumerState<DoctorAuthView> createState() => _DoctorAuthViewState();
}

class _DoctorAuthViewState extends ConsumerState<DoctorAuthView> {
  int _activeTab = 0; // 0: Login, 1: Sign Up

  // Login Controllers
  final _loginIdentifierController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _loginObscure = true;

  // Sign Up Controllers
  final _signupCodeController = TextEditingController();
  final _signupNameController = TextEditingController();
  final _signupPhoneController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupEmailController = TextEditingController();
  final _signupSpecializationController = TextEditingController();
  final _signupHospitalController = TextEditingController();
  final _signupRegNumberController = TextEditingController();
  final _signupDegreesController = TextEditingController();
  bool _signupObscure = true;

  final _loginFormKey = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _loginIdentifierController.dispose();
    _loginPasswordController.dispose();
    _signupCodeController.dispose();
    _signupNameController.dispose();
    _signupPhoneController.dispose();
    _signupPasswordController.dispose();
    _signupEmailController.dispose();
    _signupSpecializationController.dispose();
    _signupHospitalController.dispose();
    _signupRegNumberController.dispose();
    _signupDegreesController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (_loginFormKey.currentState?.validate() ?? false) {
      ref.read(doctorNotifierProvider.notifier).login(
            _loginIdentifierController.text.trim(),
            _loginPasswordController.text,
          );
    }
  }

  void _onSignup() {
    if (_signupFormKey.currentState?.validate() ?? false) {
      ref.read(doctorNotifierProvider.notifier).signup(
            code: _signupCodeController.text.trim().toUpperCase(),
            name: _signupNameController.text.trim(),
            phone: _signupPhoneController.text.trim(),
            password: _signupPasswordController.text,
            email: _signupEmailController.text.trim().isEmpty
                ? null
                : _signupEmailController.text.trim(),
            specialization: _signupSpecializationController.text.trim().isEmpty
                ? null
                : _signupSpecializationController.text.trim(),
            hospital: _signupHospitalController.text.trim().isEmpty
                ? null
                : _signupHospitalController.text.trim(),
            regNumber: _signupRegNumberController.text.trim().isEmpty
                ? null
                : _signupRegNumberController.text.trim(),
            degrees: _signupDegreesController.text.trim().isEmpty
                ? null
                : _signupDegreesController.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: AppColors.softShadow,
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Clinical Icon & Header
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryBlueBorder),
                  ),
                  child: const Icon(
                    CupertinoIcons.person_crop_circle_badge_checkmark,
                    color: AppColors.primaryBlue,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Doctor Portal',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Manage your patients, clinical evaluations & 16-week milestone reports',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Segmented Switcher
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardSubtle,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTab = 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _activeTab == 0 ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: _activeTab == 0
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Text(
                            'Sign In',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: _activeTab == 0 ? FontWeight.w700 : FontWeight.w500,
                              color: _activeTab == 0 ? AppColors.primaryBlue : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTab = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _activeTab == 1 ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: _activeTab == 1
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Text(
                            'Register Doctor',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: _activeTab == 1 ? FontWeight.w700 : FontWeight.w500,
                              color: _activeTab == 1 ? AppColors.primaryBlue : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Form Body
              if (_activeTab == 0) _buildLoginForm() else _buildSignupForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _loginIdentifierController,
            decoration: InputDecoration(
              labelText: 'Phone Number or Email',
              hintText: 'e.g. 01700000000 or doctor@clinic.com',
              prefixIcon: const Icon(CupertinoIcons.person_fill, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
            validator: (val) =>
                val == null || val.trim().isEmpty ? 'Please enter your phone or email' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _loginPasswordController,
            obscureText: _loginObscure,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(CupertinoIcons.lock_fill, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _loginObscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                  size: 20,
                ),
                onPressed: () => setState(() => _loginObscure = !_loginObscure),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
            validator: (val) =>
                val == null || val.isEmpty ? 'Please enter your password' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _onLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text(
              'Sign In to Clinic',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupForm() {
    return Form(
      key: _signupFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _signupNameController,
            decoration: InputDecoration(
              labelText: 'Doctor Full Name *',
              hintText: 'e.g. Prof. Dr. John Doe',
              prefixIcon: const Icon(CupertinoIcons.person_badge_plus, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
            validator: (val) =>
                val == null || val.trim().isEmpty ? 'Doctor name is required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signupPhoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Phone Number (Unique Login) *',
              hintText: 'e.g. 01712345678',
              prefixIcon: const Icon(CupertinoIcons.phone_fill, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
            validator: (val) =>
                val == null || val.trim().isEmpty ? 'Phone number is required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signupPasswordController,
            obscureText: _signupObscure,
            decoration: InputDecoration(
              labelText: 'Password *',
              prefixIcon: const Icon(CupertinoIcons.lock_fill, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _signupObscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                  size: 20,
                ),
                onPressed: () => setState(() => _signupObscure = !_signupObscure),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
            validator: (val) =>
                val == null || val.length < 6 ? 'Password must be at least 6 characters' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signupEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email Address (Optional)',
              hintText: 'e.g. doctor@hospital.com',
              prefixIcon: const Icon(CupertinoIcons.mail, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signupSpecializationController,
            decoration: InputDecoration(
              labelText: 'Specialization (Optional)',
              hintText: 'e.g. Dermatologist & Venereologist',
              prefixIcon: const Icon(CupertinoIcons.star_circle, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signupHospitalController,
            decoration: InputDecoration(
              labelText: 'Hospital / Institute (Optional)',
              hintText: 'e.g. Dhaka Medical College Hospital',
              prefixIcon: const Icon(CupertinoIcons.building_2_fill, size: 20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: AppColors.cardSubtle,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _signupRegNumberController,
                  decoration: InputDecoration(
                    labelText: 'BMDC Reg No.',
                    hintText: 'e.g. A-12345',
                    prefixIcon: const Icon(CupertinoIcons.number_square, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: AppColors.cardSubtle,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _signupDegreesController,
                  decoration: InputDecoration(
                    labelText: 'Degrees',
                    hintText: 'MBBS, FCPS',
                    prefixIcon: const Icon(CupertinoIcons.book, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: AppColors.cardSubtle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _onSignup,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text(
              'Register & Access Portal',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
