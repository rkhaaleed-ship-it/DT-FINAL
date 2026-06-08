import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_routes.dart';
import '../../core/clinical/vital_source.dart';
import '../../core/feedback/ckm_feedback.dart';
import '../../core/validation/ckm_validation.dart';
import '../../core/navigation/ckm_nav.dart';
import '../../core/locale/app_locale_service.dart';
import '../../core/locale/language_setting_tile.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../core/auth/auth_navigation.dart';
import '../../core/session/live_vitals_controller.dart';
import '../../core/widgets/connection_status_pill.dart';
import '../../data/clinical_data.dart';
import '../../data/ckm_repository.dart';
import '../../data/patient_data_helpers.dart';
import '../../data/patient_rtdb_sync.dart';
import '../../data/patient_twin_metrics.dart';
import 'patient_brand.dart';
import 'patient_shell.dart';

// --- Home (tab 0) ----------------------------------------------------------------

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  late int _manualGlucoseMgDl;
  late double _manualWeightKg;
  late String _manualPressure;
  
  Map<String, dynamic>? _firebaseProfile;
  Map<String, dynamic>? _firebaseSensorData;
  final _rtdbSync = PatientRtdbSync();

  @override
  void initState() {
    super.initState();
    _manualGlucoseMgDl = CKMRepository.selectedPatient.twin.glucoseMgDl;
    _manualWeightKg = CKMRepository.selectedPatient.twin.weightKg;
    _manualPressure = CKMRepository.selectedPatient.bp;

    _attachRealtimeListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<LiveVitalsController>()
          .attach(patient: ClinicalData.selectedPatient);
    });
  }

  @override
  void dispose() {
    _rtdbSync.detach();
    super.dispose();
  }

  void _attachRealtimeListeners() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _rtdbSync.attach(
      uid: uid,
      onProfile: (data) {
        if (!mounted || data == null) return;
        setState(() => _firebaseProfile = data);
      },
      onManualVitals: (vitals) {
        if (!mounted || vitals == null) return;
        setState(() {
          if (vitals['sugar'] != null) {
            _manualGlucoseMgDl = (vitals['sugar'] as num).toInt();
          }
          if (vitals['weight'] != null) {
            _manualWeightKg = (vitals['weight'] as num).toDouble();
          }
          if (vitals['pressure'] != null) {
            _manualPressure = vitals['pressure'].toString();
          }
        });
      },
      onSensorData: (data) {
        if (!mounted) return;
        setState(() => _firebaseSensorData = data);
      },
    );
  }

  /// Sensor channel status: RTDB `channels` when present, else demo cohort mapping.
  (bool heart, bool bp, bool glucose) _sensorStatus(PatientProfile p) {
    final fallback = switch (p.id) {
      'P-1042' => (true, true, false),
      'P-2011' => (true, false, true),
      _ => (true, true, true),
    };
    return PatientRtdbSync.sensorChannels(
      sensorData: _firebaseSensorData,
      fallback: fallback,
    );
  }

  Future<void> _saveToFirebase(String vitalType, dynamic value) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        await FirebaseDatabase.instance
            .ref('patients/$uid/manual_vitals/$vitalType')
            .set(value);
      } catch (e) {
        debugPrint('Error saving $vitalType: $e');
      }
    }
  }

  Future<void> _editGlucose() async {
    final controller = TextEditingController(text: '$_manualGlucoseMgDl');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Blood sugar (manual)'.tr()),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'mg/dL'.tr(),
              hintText: 'e.g. 142'.tr(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel'.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Save'.tr()),
            ),
          ],
        );
      },
    );
    final raw = controller.text;
    controller.dispose();
    if (ok == true && mounted) {
      final err = CkmValidation.glucoseMgDl(raw.trim());
      if (err != null) {
        CkmFeedback.showWarning(context, err);
        return;
      }
      final v = int.parse(raw.trim());
      await _saveToFirebase('sugar', v);
      setState(() => _manualGlucoseMgDl = v);
      CkmFeedback.showSuccess(context, 'Vitals synchronized successfully.');
    }
  }

  Future<void> _editWeight() async {
    final controller = TextEditingController(text: _manualWeightKg.toStringAsFixed(1));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Weight (manual)'.tr()),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'kg'.tr(),
              hintText: 'e.g. 75.5'.tr(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel'.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Save'.tr()),
            ),
          ],
        );
      },
    );
    final raw = controller.text;
    controller.dispose();
    if (ok == true && mounted) {
      final v = double.tryParse(raw.trim());
      if (v == null || v <= 0 || v >= 500) {
        CkmFeedback.showWarning(context, 'Please enter a valid weight in kg.');
        return;
      }
      await _saveToFirebase('weight', v);
      setState(() => _manualWeightKg = v);
      CkmFeedback.showSuccess(context, 'Weight updated successfully.');
    }
  }

  Future<void> _editPressure() async {
    final controller = TextEditingController(text: _manualPressure);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Blood Pressure (manual)'.tr()),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              labelText: 'mmHg'.tr(),
              hintText: 'e.g. 120/80'.tr(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel'.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Save'.tr()),
            ),
          ],
        );
      },
    );
    final raw = controller.text.trim();
    controller.dispose();
    if (ok == true && mounted) {
      final err = CkmValidation.bp(raw);
      if (err != null) {
        CkmFeedback.showWarning(context, err);
        return;
      }
      await _saveToFirebase('pressure', raw);
      setState(() => _manualPressure = raw);
      CkmFeedback.showSuccess(context, 'Blood pressure saved successfully.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    
    String? realName;
    if (_firebaseProfile != null) {
      final fName = _firebaseProfile!['full_name'] as String? ?? '';
      final lName = _firebaseProfile!['father_name'] as String? ?? '';
      realName = '${fName.trim()} ${lName.trim()}'.trim();
      if (realName.isEmpty) realName = null;
    }
    
    final (heartOn, bpOn, gluOn) = _sensorStatus(p);
    final topPad = MediaQuery.paddingOf(context).top;
    return PatientScaffold(
      currentTab: 0,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _PatientTealHeader(
            topPad: topPad,
            patient: p,
            realName: realName,
            onNotifications: () => _showPatientNotifications(context, p),
          ),
          Transform.translate(
            offset: const Offset(0, -22),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _HealthStatusCard(patient: p),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _QuickActionRow(
              onEmergency: () => _showEmergencyDialog(context, p),
              onCallDoc: () => _launchTel(context, p.phone),
              onChat: () => Navigator.pushNamed(context, AppRoutes.patientChat),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PatientSectionLabel('MANUAL VITAL INPUT'.tr()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _MiniInputCard(
                    label: 'Weight (kg)'.tr(),
                    value: _manualWeightKg.toStringAsFixed(1),
                    icon: LucideIcons.scale,
                    source: VitalSource.manual,
                    onTap: _editWeight,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniInputCard(
                    label: 'Pressure (mmHg)'.tr(),
                    value: _manualPressure,
                    icon: LucideIcons.heartPulse,
                    source: VitalSource.manual,
                    onTap: _editPressure,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: _GlucoseManualCard(
              valueMgDl: _manualGlucoseMgDl,
              onTap: _editGlucose,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PatientSectionLabel(
              'YOUR LIVE READINGS'.tr(),
              trailing: const _LivePill(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _LiveReadingCard(
                    icon: LucideIcons.heart,
                    value: heartOn ? '${_firebaseSensorData?['heart_rate'] ?? p.twin.heartRateBpm}' : '—',
                    label: 'Pulse'.tr(),
                    color: const Color(0xFFE11D48),
                    source: VitalSource.sensor,
                    sensorOnline: heartOn,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LiveReadingCard(
                    icon: LucideIcons.heartPulse,
                    value: bpOn ? '${_firebaseSensorData?['pressure'] ?? p.bp}' : '—',
                    label: 'Pressure'.tr(),
                    color: PatientBrand.navActive,
                    source: VitalSource.sensor,
                    sensorOnline: bpOn,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LiveReadingCard(
                    icon: LucideIcons.droplets,
                    value: gluOn ? '${_firebaseSensorData?['sugar'] ?? p.twin.glucoseMgDl}' : '—',
                    label: 'Sugar'.tr(),
                    color: const Color(0xFF2563EB),
                    source: VitalSource.sensor,
                    sensorOnline: gluOn,
                    offlineHint: 'Use manual'.tr(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PatientSectionLabel(
              'TASKS FOR TODAY'.tr(),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'AI GUIDED'.tr(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF047857),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          ),
          for (final task in p.twin.todayTasks)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: _TaskCard(task: task),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _LivePill extends StatelessWidget {
  const _LivePill();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LiveVitalsController>().connection;
    return LiveStatusPill(state: state);
  }
}

class _PatientTealHeader extends StatelessWidget {
  const _PatientTealHeader({
    required this.topPad,
    required this.patient,
    this.realName,
    this.onNotifications,
  });

  final double topPad;
  final PatientProfile patient;
  final String? realName;
  final VoidCallback? onNotifications;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPad + 8, 20, 36),
      decoration: BoxDecoration(
        gradient: PatientBrand.headerGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: PatientBrand.headerTeal.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CKMVisual.headerOrbs(accent: PatientBrand.loginAccent),
          ),
          Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => ckmPopOrNamed(context, AppRoutes.patientLogin),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back'.tr(),
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  realName ?? patient.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.white.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(14),
            child: IconButton(
              onPressed: onNotifications,
              icon: const Icon(LucideIcons.bell, color: Colors.white, size: 22),
            ),
          ),
        ],
          ),
        ],
      ),
    );
  }
}

class _HealthStatusCard extends StatelessWidget {
  const _HealthStatusCard({required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Color(0xFFF0FAF8),
            Color(0xFFEEF6FF),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: PatientBrand.headerTeal.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: PatientBrand.headerTeal.withValues(alpha: 0.1),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'HEALTH STATUS'.tr(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: PatientBrand.textMuted,
                  ),
                ),
              ),
              PatientRiskTierPill(score: patient.twin.overallRiskScore),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              PatientRiskDonut(
                score: patient.twin.overallRiskScore,
                maxScore: 100,
                compact: true,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CKM STAGE'.tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: PatientBrand.textMuted,
                      ),
                    ),
                    Text(
                      patient.stage,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PatientBrand.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'NEXT CHECKUP'.tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: PatientBrand.textMuted,
                      ),
                    ),
                    Text(
                      patient.twin.nextCheckup,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PatientBrand.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.sparkles,
                  size: 18,
                  color: Colors.green.shade700,
                ),
                const SizedBox(width: 8),
              Expanded(
                  child: Text(
                    '${'AI Predicts: '.tr()}${patient.twin.aiStabilityPercent}% ${'Stability tomorrow'.tr()}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.green.shade800,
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

class _QuickActionRow extends StatelessWidget {
  const _QuickActionRow({
    required this.onEmergency,
    required this.onCallDoc,
    required this.onChat,
  });

  final VoidCallback onEmergency;
  final VoidCallback onCallDoc;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QaButton(
            label: 'Emergency'.tr(),
            icon: LucideIcons.bellRing,
            color: const Color(0xFFE11D48),
            onTap: onEmergency,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QaButton(
            label: 'Call Doc'.tr(),
            icon: LucideIcons.phone,
            color: PatientBrand.navActive,
            onTap: onCallDoc,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QaButton(
                  label: 'Chat'.tr(),
            icon: LucideIcons.messagesSquare,
            color: PatientBrand.blueAccent,
            onTap: onChat,
                ),
              ),
            ],
    );
  }
}

class _QaButton extends StatelessWidget {
  const _QaButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: PatientBrand.cardBorder),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: PatientBrand.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveReadingCard extends StatelessWidget {
  const _LiveReadingCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.source = VitalSource.sensor,
    this.sensorOnline = true,
    this.offlineHint,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VitalSource source;
  final bool sensorOnline;
  final String? offlineHint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PatientBrand.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: sensorOnline ? color : PatientBrand.textMuted,
              ),
              const Spacer(),
              if (source == VitalSource.sensor)
                _SensorStatusPill(online: sensorOnline)
              else
                _SourcePill(text: source.shortLabel),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: sensorOnline
                  ? PatientBrand.textPrimary
                  : PatientBrand.textMuted,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: PatientBrand.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!sensorOnline && offlineHint != null) ...[
            const SizedBox(height: 4),
            Text(
              offlineHint!,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Colors.orange.shade800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Green / red dot next to SENSOR label for live stream health.
class _SensorStatusPill extends StatelessWidget {
  const _SensorStatusPill({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: PatientBrand.lifestyleMint,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: PatientBrand.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: online ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            VitalSource.sensor.shortLabel,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w900,
              color: PatientBrand.navActive,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlucoseManualCard extends StatelessWidget {
  const _GlucoseManualCard({
    required this.valueMgDl,
    required this.onTap,
  });

  final int valueMgDl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: PatientBrand.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.droplets,
                  size: 18,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Sugar (mg/dL)'.tr(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: PatientBrand.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _SourcePill(text: VitalSource.manual.shortLabel),
                        ],
                      ),
                      Text(
                        '$valueMgDl',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: PatientBrand.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to edit — use when CGM is missing or unreliable'.tr(),
                        style: TextStyle(
                          fontSize: 9,
                          color: PatientBrand.textMuted.withValues(alpha: .9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: PatientBrand.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniInputCard extends StatelessWidget {
  const _MiniInputCard({
    required this.label,
    required this.value,
    required this.icon,
    this.source = VitalSource.manual,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VitalSource source;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: PatientBrand.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, size: 18, color: PatientBrand.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: const TextStyle(
                                fontSize: 10,
                                color: PatientBrand.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _SourcePill(text: source.shortLabel),
                        ],
                      ),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: PatientBrand.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SourcePill extends StatelessWidget {
  const _SourcePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: PatientBrand.lifestyleMint,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: PatientBrand.cardBorder),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w900,
          color: PatientBrand.navActive,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task});

  final PatientTodayTask task;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PatientBrand.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: task.bar,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: task.iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(task.icon, size: 20, color: task.bar),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                Text(
                            task.title.tr(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: PatientBrand.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            task.subtitle.tr(),
                            style: const TextStyle(
                              fontSize: 11,
                              color: PatientBrand.textMuted,
                            ),
                          ),
              ],
            ),
          ),
                    if (task.showChevron)
                      const Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: PatientBrand.textMuted,
                      )
                    else if (task.done)
                      Icon(
                        LucideIcons.check,
                        size: 20,
                        color: PatientBrand.blueAccent,
                      )
                    else
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: PatientBrand.cardBorder),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Risk (tab 2) -------------------------------------------------------------

class PatientRiskScreen extends StatelessWidget {
  const PatientRiskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    final t = p.twin;
    final breakdown = PatientUiDerived.riskBreakdown(t);
    final tier = PatientRiskVisual.tier(t.overallRiskScore);
    return PatientScaffold(
      currentTab: 2,
      title: 'Risk & Alerts'.tr(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  tier.softBg,
                  Colors.white,
                  Colors.white,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: tier.border.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                  color: tier.glow.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.gauge,
                      size: 13,
                      color: tier.deep.withValues(alpha: 0.75),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'OVERALL RISK SCORE'.tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: tier.deep.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                PatientRiskDonut(score: t.overallRiskScore, maxScore: 100),
                const SizedBox(height: 12),
                PatientRiskTierPill(score: t.overallRiskScore),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      PatientBrand.headerTeal,
                      PatientBrand.loginAccent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'RISK BREAKDOWN'.tr(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: PatientBrand.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < breakdown.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i < breakdown.length - 1 ? 10 : 0,
              ),
              child: PatientRiskBarRow(
                label: breakdown[i].label,
                score: breakdown[i].score,
                color: breakdown[i].color,
              ),
            ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PatientBrand.triadPinkBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PatientBrand.triadPinkBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      LucideIcons.sparkles,
                      size: 16,
                      color: Color(0xFFBE123C),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'THE CKM RISK TRIAD'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF9F1239),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final item in PatientDataHelpers.ckmTriadFor(p))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TriadAlertCard(item: item),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PatientBrand.outlookBlueBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PatientBrand.outlookBlueBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      LucideIcons.share2,
                      size: 16,
                      color: Color(0xFF2563EB),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Long-term Health Outlook'.tr(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E3A5F),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: PatientBrand.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.shieldCheck,
                        color: Colors.green.shade600,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '6-Month Target'.tr(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: PatientBrand.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              PatientDataHelpers.stabilityOutlook(p),
                              style: const TextStyle(
                                fontSize: 12,
                                color: PatientBrand.textMuted,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _TriadAlertCard extends StatelessWidget {
  const _TriadAlertCard({required this.item});

  final ({
    IconData icon,
    String title,
    String badge,
    String body,
    Color badgeBg,
    Color badgeFg,
  })
  item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PatientBrand.cardBorder),
      ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  item.icon,
                  size: 16,
                  color: const Color(0xFF047857),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: item.badgeBg,
                  borderRadius: BorderRadius.circular(99),
                ),
                    child: Text(
                  item.badge.tr(),
                  style: TextStyle(
                    color: item.badgeFg,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                  ),
                ],
              ),
          const SizedBox(height: 6),
          Text(
            item.title.tr(),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: PatientBrand.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.body.tr(),
            style: const TextStyle(
              fontSize: 11,
              color: PatientBrand.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Treatments (tab 3) ---------------------------------------------------------

class PatientTreatmentScreen extends StatelessWidget {
  const PatientTreatmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    final meds = p.twin.medications;
    final done = meds.where((m) => m.done).length;
    final total = meds.length;
    return PatientScaffold(
      currentTab: 3,
      title: 'My Treatments'.tr(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PatientBrand.cardBorder),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
                    Text(
                      "TODAY'S PROGRESS".tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: PatientBrand.textMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$done/$total',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: PatientBrand.navActive,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE5E7EB),
                    color: PatientBrand.navActive,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'MEDICATIONS'.tr(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: PatientBrand.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (final m in meds) _MedRow(med: m),
          const SizedBox(height: 20),
          Text(
            'LIFESTYLE TIPS'.tr(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: PatientBrand.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (final tip in p.twin.lifestyleTips)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: PatientBrand.lifestyleMint,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: PatientBrand.navActive,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                child: Text(
                      tip.tr(),
                  style: const TextStyle(
                        color: Color(0xFF0F766E),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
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

class _MedRow extends StatelessWidget {
  const _MedRow({required this.med});

  final PatientMedRow med;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
                    color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PatientBrand.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: med.done
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              med.done ? LucideIcons.check : LucideIcons.pill,
              size: 18,
              color: med.done
                  ? const Color(0xFF16A34A)
                  : PatientBrand.textMuted,
            ),
          ),
          const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                  '${med.name} - ${med.dose}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: PatientBrand.textPrimary,
                  ),
                    ),
                    Text(
                  med.schedule,
                  style: const TextStyle(
                    fontSize: 12,
                    color: PatientBrand.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            med.done ? 'Done'.tr() : 'Pending'.tr(),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: med.done
                  ? const Color(0xFF16A34A)
                  : PatientBrand.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Settings (tab 4) -----------------------------------------------------------

class PatientSettingsScreen extends StatelessWidget {
  const PatientSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    return Scaffold(
      backgroundColor: PatientBrand.surface,
      bottomNavigationBar: const PatientBottomNav(activeIndex: 4),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              color: PatientBrand.headerTeal,
              padding: EdgeInsets.fromLTRB(
                8,
                MediaQuery.paddingOf(context).top + 4,
                16,
                20,
              ),
        child: Column(
          children: [
                  AppScreenHeader(
                    title: 'Settings'.tr(),
                    showBack: true,
                    onBack: () => ckmPopOrNamed(context, AppRoutes.patientHome),
                    dark: true,
                    trailing: IconButton(
                      onPressed: () => _showSettingsInfo(
                        context,
                        'Settings'.tr(),
                        'Manage language, privacy, and account preferences for ${p.name}.',
                      ),
                      icon: const Icon(
                        LucideIcons.settings,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Material(
                    color: Colors.white.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: () => _showPatientProfileSheet(context, p),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                LucideIcons.user,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${'Patient ID: '.tr()}${p.id}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: .75,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF4ADE80),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${p.stage} - ${'Active'.tr()}',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: .9,
                                          ),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              LucideIcons.chevronRight,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _SettingsSectionLabel('CLINICAL'.tr()),
                _SettingsTile(
                  icon: LucideIcons.history,
                  iconColor: PatientBrand.navActive,
                  iconBg: const Color(0xFFE0E7FF),
                  title: 'Clinical History'.tr(),
                  subtitle: 'Timeline, labs, and twin events'.tr(),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.patientHistory),
                ),
                const Divider(height: 1),
                const SizedBox(height: 20),
                _SettingsSectionLabel('ACCOUNT & SECURITY'.tr()),
                _SettingsTile(
                  icon: LucideIcons.shield,
                  iconColor: PatientBrand.navActive,
                  iconBg: Color(0xFFCCFBF1),
                  title: 'Privacy Policy'.tr(),
                  subtitle: 'How RAQIB protects your data'.tr(),
                  onTap: () => _showSettingsInfo(
                    context,
                    'Privacy Policy'.tr(),
                    'RAQIB encrypts vitals, twin models, and chat for ${p.name} (${p.id}).',
                  ),
                ),
                const Divider(height: 1),
                _SettingsTile(
                  icon: LucideIcons.lock,
                  iconColor: const Color(0xFFDC2626),
                  iconBg: const Color(0xFFFEE2E2),
                  title: 'Change Password'.tr(),
                  subtitle: 'Last changed 30 days ago'.tr(),
                  onTap: () => _showSettingsInfo(
                    context,
                    'Change Password'.tr(),
                    'Use the login screen “Forgot password” flow to reset your account password.',
                  ),
                ),
                const SizedBox(height: 20),
                _SettingsSectionLabel('APP & SUPPORT'.tr()),
                _SettingsTile(
                  icon: LucideIcons.stethoscope,
                  iconColor: PatientBrand.navActive,
                  iconBg: const Color(0xFFDBEAFE),
                  title: 'My Doctor Information'.tr(),
                  subtitle:
                      '${PatientDataHelpers.doctorName.tr()} - ${PatientDataHelpers.doctorSpecialty.tr()}',
                  onTap: () => _launchTel(context, PatientDataHelpers.doctorPhone),
                ),
                const Divider(height: 1),
                const SizedBox(height: 20),
                _SettingsSectionLabel('SYSTEM PREFERENCES'.tr()),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: LanguageSettingTile(
                    scope: AppLocaleScope.patient,
                    iconColor: PatientBrand.navActive,
                    activeThumbColor: PatientBrand.navActive,
                    activeTrackColor:
                        PatientBrand.navActive.withValues(alpha: 0.35),
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () =>
                      AuthNavigation.signOutAndGoToRole(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: BorderSide(
                      color: const Color(0xFFDC2626).withValues(alpha: .35),
                    ),
                    backgroundColor: const Color(0xFFFFF1F2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(LucideIcons.x, size: 18),
                  label: Text(
                    'Sign Out'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  const _SettingsSectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: PatientBrand.textMuted,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: PatientBrand.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: PatientBrand.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: PatientBrand.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- History & Chat (pushed) ----------------------------------------------------

String _localizedChatText(String text, {required String patientFirstName}) {
  if (text.contains('{name}')) {
    return text.tr(namedArgs: {'name': patientFirstName});
  }
  return text.tr();
}

class PatientHistoryScreen extends StatelessWidget {
  const PatientHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    return Scaffold(
      backgroundColor: PatientBrand.surface,
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(
              title: 'History'.tr(),
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final item in CKMRepository.timelineFor(p))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ProCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                              item.title.tr(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${item.description.tr()}\n${item.time.tr()}'),
                          ],
                        ),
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
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.patientFirstName});

  final ({String text, bool fromPatient, String time}) message;
  final String patientFirstName;

  @override
  Widget build(BuildContext context) {
    final fromPatient = message.fromPatient;
    return Align(
      alignment: fromPatient ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: fromPatient ? const Color(0xFF2563EB) : Colors.white,
          borderRadius: BorderRadius.circular(14).copyWith(
            bottomRight: fromPatient ? const Radius.circular(4) : null,
            bottomLeft: fromPatient ? null : const Radius.circular(4),
          ),
          border: fromPatient
              ? null
              : Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _localizedChatText(message.text, patientFirstName: patientFirstName),
              style: TextStyle(
                color: fromPatient ? Colors.white : const Color(0xFF1E3A5F),
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.time,
              style: TextStyle(
                fontSize: 10,
                color: fromPatient
                    ? Colors.white.withValues(alpha: .75)
                    : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PatientChatScreen extends StatefulWidget {
  const PatientChatScreen({super.key});

  @override
  State<PatientChatScreen> createState() => _PatientChatScreenState();
}

class _PatientChatScreenState extends State<PatientChatScreen> {
  final _controller = TextEditingController();
  late List<({String text, bool fromPatient, String time})> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List.of(PatientDataHelpers.chatSeed(CKMRepository.selectedPatient));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add((
        text: text,
        fromPatient: true,
        time: TimeOfDay.now().format(context),
      ));
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.selectedPatient;
    final first = p.name.split(' ').first;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 22),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Icon(
                      LucideIcons.user,
                      color: Color(0xFF2563EB),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          PatientDataHelpers.doctorName.tr(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E3A5F),
                            fontSize: 15,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Online'.tr(),
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        _launchTel(context, PatientDataHelpers.doctorPhone),
                    icon: const Icon(
                      LucideIcons.phone,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E5EA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'TODAY'.tr(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final m in _messages)
                  _ChatBubble(
                    message: m,
                    patientFirstName: first,
                  ),
              ],
            ),
          ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(
              12,
              8,
              12,
              8 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Type a message...'.tr(),
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(99),
                  child: InkWell(
                    onTap: _send,
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(
                        LucideIcons.chevronRight,
                        color: Colors.white,
                        size: 20,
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

void _showPatientNotifications(BuildContext context, PatientProfile p) {
  final items = PatientDataHelpers.notificationsFor(p);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Notifications'.tr(),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          const SizedBox(height: 12),
          for (final n in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(n.body),
              trailing: Text(n.time, style: const TextStyle(fontSize: 11)),
            ),
        ],
      ),
    ),
  );
}

void _showEmergencyDialog(BuildContext context, PatientProfile p) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Emergency'.tr()),
      content: Text(
        'If you have severe symptoms, call emergency services immediately.\n\nPatient: ${p.name}\nCKM stage: ${p.stage}\nCare line: ${PatientDataHelpers.doctorPhone}',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Close'.tr())),
        FilledButton(
          onPressed: () {
            Navigator.pop(ctx);
            _launchTel(context, '123');
          },
          child: Text('Call 123'.tr()),
        ),
      ],
    ),
  );
}

void _showSettingsInfo(BuildContext context, String title, String body) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('OK'.tr())),
      ],
    ),
  );
}

void _showPatientProfileSheet(BuildContext context, PatientProfile p) {
  final t = p.twin;
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          const SizedBox(height: 8),
          Text('${'Patient ID: '.tr()}${p.id}'),
          Text('${p.stage} · ${'Risk'.tr()} ${t.overallRiskScore}%'),
          Text('eGFR ${p.egfr} · HbA1c ${p.hba1c}% · BP ${p.bp}'),
          const SizedBox(height: 12),
          Text('${'Last sync'.tr()}: ${p.lastSync}'),
        ],
      ),
    ),
  );
}

Future<void> _launchTel(BuildContext context, String phone) async {
  final uri = Uri.parse('tel:$phone');
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  }
}
