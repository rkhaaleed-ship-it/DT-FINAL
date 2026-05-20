import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../core/navigation/ckm_nav.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../data/ckm_repository.dart';

/// Remember me (toggle) + Forgot password (placeholder until Firebase/auth is wired).
class AuthLoginOptions extends StatefulWidget {
  const AuthLoginOptions({
    super.key,
    required this.accentColor,
    this.mutedColor,
  });

  final Color accentColor;
  final Color? mutedColor;

  @override
  State<AuthLoginOptions> createState() => _AuthLoginOptionsState();
}

class _AuthLoginOptionsState extends State<AuthLoginOptions> {
  bool _rememberMe = false;

  void _onForgotPassword() {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'If this account is registered, you will receive password reset instructions by email or SMS.'
              .tr(),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1F2937),
        action: SnackBarAction(
          label: 'OK'.tr(),
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = widget.mutedColor ?? const Color(0xFF374151);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: Checkbox(
            value: _rememberMe,
            activeColor: widget.accentColor,
            side: BorderSide(color: widget.accentColor.withValues(alpha: .6)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            onChanged: (v) => setState(() => _rememberMe = v ?? false),
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          child: InkWell(
            onTap: () => setState(() => _rememberMe = !_rememberMe),
            child: Text(
              'Remember me'.tr(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: muted,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: _onForgotPassword,
          style: TextButton.styleFrom(
            foregroundColor: widget.accentColor,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Forgot password?'.tr(),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/// Splash (S-01 Welcome) — solid clinical blue, squircle + heart + sparkle, brand stack, bar loader.
abstract final class _SplashScreenTheme {
  /// Reference: saturated medium blue (not navy).
  static const background = Color(0xFF004DA0);
  static const iconTile = Color(0xFF1565C0);
  static const iconTileShadow = Color(0xFF0A3D78);
  static const taglineCyan = Color(0xFFB3E5FC);
}

class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) {
    const size = 88.0;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _SplashScreenTheme.iconTile,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: _SplashScreenTheme.iconTileShadow.withValues(alpha: 0.55),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.favorite_border,
              size: 44,
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          top: -4,
          right: -2,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: _SplashScreenTheme.background,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.sparkles,
              size: 16,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _hold = Duration(seconds: 3);

  late final AnimationController _progress;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: _hold)..forward();
    _navigationTimer = Timer(_hold, () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.role);
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: ColoredBox(
        color: _SplashScreenTheme.background,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _SplashMark(),
                        const SizedBox(height: 28),
                        Text(
                          'RAQIB',
                          textAlign: TextAlign.center,
                          style: t.displayMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3,
                            fontSize: 32,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Digital Twin'.tr(),
                          textAlign: TextAlign.center,
                          style: t.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 17,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: 100,
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.32),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'HEALTHCARE INTELLIGENCE'.tr(),
                          textAlign: TextAlign.center,
                          style: t.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            fontSize: 15,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Digital Twin Healthcare Intelligence'.tr(),
                          textAlign: TextAlign.center,
                          style: t.bodySmall?.copyWith(
                            color: _SplashScreenTheme.taglineCyan,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 28),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _progress,
                      builder: (context, _) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: _progress.value,
                            minHeight: 4,
                            backgroundColor: Colors.black.withValues(alpha: 0.25),
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Loading…'.tr(),
                      style: t.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.6),
                        letterSpacing: 0.5,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CKMColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Who are you?'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Select your role to continue'.tr(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              _RoleCard(
                title: 'Doctor',
                subtitle: 'Diagnose, treat &\nmonitor patients',
                icon: LucideIcons.stethoscope,
                route: AppRoutes.doctorLogin,
                selected: true,
              ),
              const SizedBox(height: 14),
              _RoleCard(
                title: 'Patient',
                subtitle: 'Monitor health & track\ntreatments',
                icon: LucideIcons.user,
                route: AppRoutes.patientLogin,
                color: CKMColors.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    this.selected = false,
    this.color = CKMColors.primary,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(CKMRadius.lg),
      onTap: () => Navigator.pushNamed(context, route),
      child: ProCard(
        color: selected ? CKMColors.primarySoft : Colors.white,
        borderColor: selected ? CKMColors.primary : CKMColors.border,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        child: Row(
          children: [
            SoftIcon(icon: icon, color: color),
            const SizedBox(width: CKMSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title.tr(), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(subtitle.tr(), style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 22,
              color: selected ? CKMColors.primary : CKMColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class DoctorLoginScreen extends StatelessWidget {
  const DoctorLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LoginTemplate(
      title: 'Doctor Sign In',
      subtitle: 'Digital twin clinical workspace',
      icon: LucideIcons.stethoscope,
      primaryRoute: AppRoutes.doctorHome,
      secondaryRoute: AppRoutes.doctorDashboard,
      secondaryLabel: 'Open Dashboard',
    );
  }
}

class PatientLoginScreen extends StatefulWidget {
  const PatientLoginScreen({super.key});

  @override
  State<PatientLoginScreen> createState() => _PatientLoginScreenState();
}

class _PatientLoginScreenState extends State<PatientLoginScreen> {
  final TextEditingController _patientIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    // Hide keyboard
    FocusScope.of(context).unfocus();

    final patientId = _patientIdController.text.trim();
    final password = _passwordController.text.trim();

    if (patientId.isEmpty || password.isEmpty) {
      _showErrorDialog('الرجاء إدخال رقم المريض وكلمة المرور.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final formattedEmail = '$patientId@twin.com';

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: formattedEmail,
        password: password,
      );
      
      print('Login successful for patient: $patientId');
      
      CKMRepository.selectPatientForLogin(patientId);
      
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.patientHome);
      }

    } on FirebaseAuthException catch (e) {
      String errorMessage = 'حدث خطأ أثناء تسجيل الدخول. يرجى المحاولة مرة أخرى.'; 
      
      if (e.code == 'user-not-found') {
        errorMessage = 'لم يتم العثور على حساب بهذا الرقم.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'كلمة المرور غير صحيحة.';
      } else if (e.code == 'invalid-credential') {
         errorMessage = 'بيانات الاعتماد غير صالحة. تأكد من رقم المريض وكلمة المرور.';
      } else if (e.code == 'invalid-email') {
         errorMessage = 'صيغة البريد الإلكتروني غير صالحة.';
      }
      
      _showErrorDialog(errorMessage);
    } catch (e) {
      _showErrorDialog('حدث خطأ غير متوقع. يرجى التحقق من اتصالك بالإنترنت.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: Text(
          'Alert'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
          textAlign: TextAlign.right,
        ),
        content: Text(
          message,
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 16, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('OK'.tr(), style: const TextStyle(fontSize: 16, color: Color(0xFF0A4D68))),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _patientIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const fieldRadius = BorderRadius.all(Radius.circular(28));
    const inputBorder = OutlineInputBorder(
      borderRadius: fieldRadius,
      borderSide: BorderSide(color: CKMColors.border),
    );

    return Scaffold(
      backgroundColor: CKMColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => ckmPopOrNamed(context, AppRoutes.role),
                  icon: const Icon(Icons.arrow_back, color: CKMColors.foreground),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: CKMColors.secondary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: CKMColors.secondary.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      LucideIcons.user,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: CKMSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RAQIB',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.w900,
                            color: CKMColors.foreground,
                          ),
                        ),
                        Text(
                          'HEALTHCARE INTELLIGENCE'.tr(),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: CKMColors.muted,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Text(
                'Patient ID'.tr(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: CKMColors.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _patientIdController,
                keyboardType: TextInputType.text,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: CKMColors.foreground,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'P-1042',
                  prefixIcon: Icon(
                    LucideIcons.user,
                    size: 20,
                    color: CKMColors.muted.withValues(alpha: 0.85),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(
                      color: CKMColors.secondary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Password'.tr(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: CKMColors.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: CKMColors.foreground,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter password'.tr(),
                  prefixIcon: Icon(
                    LucideIcons.lock,
                    size: 20,
                    color: CKMColors.muted.withValues(alpha: 0.85),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? LucideIcons.eyeOff
                          : LucideIcons.eye,
                      size: 20,
                      color: CKMColors.muted,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(
                      color: CKMColors.secondary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CKMColors.secondary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          'LOGIN'.tr(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.patientSignUp);
                  },
                  child: Text(
                    "Don't have an account? Sign Up".tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: CKMColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginTemplate extends StatelessWidget {
  const _LoginTemplate({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryRoute,
    this.secondaryRoute,
    this.secondaryLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String primaryRoute;
  final String? secondaryRoute;
  final String? secondaryLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CKMColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).backButtonTooltip,
                  onPressed: () => ckmPopOrNamed(context, AppRoutes.role),
                  icon: const Icon(Icons.arrow_back, color: CKMColors.foreground),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: CKMColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: CKMColors.primary.withValues(alpha: .25),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 23),
                  ),
                  const SizedBox(width: CKMSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RAQIB',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          letterSpacing: .8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        subtitle.tr(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: CKMColors.primaryDark,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 44),
              Text(
                (title.contains('Doctor') ? 'Medical ID' : 'Patient ID').tr(),
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: CKMColors.foreground),
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: title.contains('Doctor')
                      ? 'dr.name@hospital.com'.tr()
                      : 'patient.id@email.com'.tr(),
                  prefixIcon: const Icon(LucideIcons.user, size: 18),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Password'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: CKMColors.foreground),
              ),
              const SizedBox(height: 8),
              TextField(
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Enter password'.tr(),
                  prefixIcon: const Icon(LucideIcons.lock, size: 18),
                ),
              ),
              const SizedBox(height: 10),
              AuthLoginOptions(
                accentColor: CKMColors.primary,
                mutedColor: CKMColors.foreground,
              ),
              const SizedBox(height: CKMSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, primaryRoute),
                  child: Text('Secure Sign In'.tr()),
                ),
              ),
              if (secondaryRoute != null) ...[
                const SizedBox(height: CKMSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      secondaryRoute!,
                    ),
                    child: Text((secondaryLabel ?? 'Continue').tr()),
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
