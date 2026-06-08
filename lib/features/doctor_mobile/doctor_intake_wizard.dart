import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../core/feedback/ckm_feedback.dart';
import '../../core/config/app_config.dart';
import '../../core/session/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validation/ckm_validation.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../data/ckm_clinical_schema.dart';
import '../../data/ckm_patient_snapshot.dart';
import '../../data/ckm_repository.dart';
import '../../data/ckm_snapshot_repository.dart';
import 'ckm_medication_flags_section.dart';
import 'ckm_snapshot_form_section.dart';

// --- Reference palette (add patient · labs) ------------------------------------

abstract final class _IntakeUi {
  static const pageBg = Color(0xFFF5F5F5);
  static const label = Color(0xFF757575);
  static const valueMain = Color(0xFF1A1A1A);
  static const sumPinkBg = Color(0xFFFFEBEE);
  static const sumPinkBorder = Color(0xFFFFCDD2);
  static const redText = Color(0xFFD32F2F);
  static const vitalBlue = Color(0xFF0288D1);
  static const kidneyOrange = Color(0xFFE65100);
  static const warnBg = Color(0xFFFFF8E1);
  static const metabolicPurple = Color(0xFF7B1FA2);
  static const stepOrange = Color(0xFFF5A623);
  static const checkBg = Color(0xFFE8F5E9);
  static const checkBorder = Color(0xFFA5D6A7);
  static const checkText = Color(0xFF2E7D32);
  static const checkDone = Color(0xFF2E7D32);
  static const cardBlue = Color(0xFFE3F2FD);
  static const textBlue = Color(0xFF1565C0);
  static const cardYellow = Color(0xFFFFF8E1);
  static const cardTeal = Color(0xFFE0F7FA);
}

enum _Band { normal, warn, crit }

/// Past history answers for CKM triad (Step 2).
enum _HxTri { yes, no, noInfo }

_Band _bandSbp(int? v) {
  if (v == null) return _Band.normal;
  if (v >= 140) return _Band.crit;
  if (v > 130) return _Band.warn;
  return _Band.normal;
}

_Band _bandDbp(int? v) {
  if (v == null) return _Band.normal;
  if (v >= 90) return _Band.crit;
  if (v > 85) return _Band.warn;
  return _Band.normal;
}

_Band _bandHr(int? v) {
  if (v == null) return _Band.normal;
  if (v < 50 || v > 100) return _Band.warn;
  return _Band.normal;
}

_Band _bandSpo2(int? v) {
  if (v == null) return _Band.normal;
  if (v < 95) return _Band.crit;
  return _Band.normal;
}

_Band _bandLab(String k, String raw) {
  final d = double.tryParse(raw.replaceAll(',', '.').trim());
  if (d == null) return _Band.normal;
  switch (k) {
    case 'hba1c':
      if (d >= 7) return _Band.crit;
      if (d > 6) return _Band.warn;
      return _Band.normal;
    case 'creatinine':
      if (d >= 1.5) return _Band.crit;
      if (d > 1.1) return _Band.warn;
      return _Band.normal;
    case 'hdl':
      if (d < 40) return _Band.warn;
      return _Band.normal;
    case 'hemoglobin':
      if (d < 13) return _Band.warn;
      return _Band.normal;
    default:
      return _Band.normal;
  }
}

_Band _bandGlucoseVal(double? g) {
  if (g == null) return _Band.normal;
  if (g > 180) return _Band.crit;
  if (g > 140) return _Band.warn;
  return _Band.normal;
}

({Color bg, Color fg, Color border}) _bandStyle(_Band b) {
  return switch (b) {
    _Band.normal => (
        bg: Colors.white,
        fg: _IntakeUi.valueMain,
        border: const Color(0xFFE0E0E0),
      ),
    _Band.warn => (
        bg: _IntakeUi.warnBg,
        fg: _IntakeUi.kidneyOrange,
        border: const Color(0xFFFFE0B2),
      ),
    _Band.crit => (
        bg: const Color(0xFFFFEBEE),
        fg: _IntakeUi.redText,
        border: const Color(0xFFFFCDD2),
      ),
  };
}

// Kidney / metabolic split — all [ckmLaboratoryFields] still bound to same controllers
const _kidneyLabKeys = {
  'creatinine',
  'bun',
  'albumin',
  'sodium',
  'potassium',
};
const _metabolicLabKeys = {
  'hba1c',
  'hdl',
  'hemoglobin',
  'ldl',
  'triglycerides',
};
const _liverLabKeys = {'alt', 'ast'};
const _cardiacLabKeys = {'bnp', 'troponin', 'crp'};

/// 4-step CKM intake: demographics → history → labs + vitals → twin created.
class DoctorIntakeWizard extends StatefulWidget {
  const DoctorIntakeWizard({super.key, this.initialPatient});

  final PatientProfile? initialPatient;

  @override
  State<DoctorIntakeWizard> createState() => _DoctorIntakeWizardState();
}

class _DoctorIntakeWizardState extends State<DoctorIntakeWizard> {
  int _step = 0;
  final Map<String, TextEditingController> _ctl = {};
  late final TextEditingController _sbp;
  late final TextEditingController _dbp;
  _HxTri _hxHtn = _HxTri.noInfo;
  _HxTri _hxDm = _HxTri.noInfo;
  _HxTri _hxCkd = _HxTri.noInfo;
  _HxTri _hxDialysis = _HxTri.noInfo;
  /// When true, patient has none of the listed conditions; rows show "No" and are locked.
  bool _hxNoneOfAbove = false;
  CkmMedicationFlags _medFlags = const CkmMedicationFlags();
  final List<String> _alerts = [];

  @override
  void initState() {
    super.initState();
    _ctl['fullName'] = TextEditingController();
    _ctl['age'] = TextEditingController();
    _ctl['gender'] = TextEditingController();
    _ctl['height'] = TextEditingController();
    _ctl['weight'] = TextEditingController();
    for (final f in ckmLaboratoryFields) {
      _ctl['lab_${f.key}'] = TextEditingController(text: f.example);
    }
    for (final f in ckmVitalFields) {
      _ctl['vit_${f.key}'] = TextEditingController(text: f.example);
    }
    ensureSnapshotControllers(_ctl);

    final patient = widget.initialPatient;
    if (patient != null) {
      _ctl['fullName']!.text = patient.name;
      _ctl['age']!.text = patient.age.toString();
      _ctl['gender']!.text = patient.twin.gender;
      _ctl['weight']!.text = patient.twin.weightKg.toStringAsFixed(1);
      _ctl['lab_hba1c']!.text = patient.hba1c.toString();
      _ctl['vit_bp']!.text = patient.bp;
      _ctl['vit_heartRate']!.text = patient.twin.heartRateBpm.toString();
      _ctl['vit_spo2']!.text = patient.twin.spo2.toString();
      _ctl['vit_temperature']!.text = patient.twin.temperatureC.toString();
      _ctl['vit_glucose']!.text = patient.twin.glucoseMgDl.toString();

      final sysBp = int.tryParse(patient.bp.split('/').first.trim()) ?? 0;
      _hxHtn = sysBp >= 130 ? _HxTri.yes : _HxTri.no;
      _hxDm = patient.hba1c >= 6.5 ? _HxTri.yes : _HxTri.no;
      _hxCkd = patient.egfr < 60 ? _HxTri.yes : _HxTri.no;
      _hxDialysis = patient.egfr < 15 ? _HxTri.yes : _HxTri.no;
      _ctl['snap_mrn']?.text = patient.id;
      _ctl['snap_egfr']?.text = '${patient.egfr}';
      _ctl['snap_ckm_stage']?.text = patient.stage;
    }
    final bp0 = _ctl['vit_bp']!.text.trim();
    if (bp0.contains('/')) {
      final p = bp0.split('/');
      _sbp = TextEditingController(text: p[0].trim());
      _dbp = TextEditingController(
        text: p.length > 1 ? p[1].trim() : '',
      );
    } else {
      _sbp = TextEditingController(text: bp0);
      _dbp = TextEditingController();
    }
    void syncBp() {
      final a = _sbp.text.trim();
      final b = _dbp.text.trim();
      if (a.isNotEmpty && b.isNotEmpty) {
        _ctl['vit_bp']!.text = '$a/$b';
      }
    }

    _sbp.addListener(syncBp);
    _dbp.addListener(syncBp);
  }

  @override
  void dispose() {
    for (final c in _ctl.values) {
      c.dispose();
    }
    _sbp.dispose();
    _dbp.dispose();
    super.dispose();
  }

  void _next() {
    setState(() {
      _alerts.clear();
    });
    if (_step == 0) {
      final errs = <String>[];
      if (CkmValidation.requiredNonEmpty(_ctl['fullName']?.text) != null) {
        errs.add('Full name is required'.tr());
      }
      final ageErr = CkmValidation.integerInRange(_ctl['age']?.text, 12, 120);
      if (ageErr != null) {
        errs.add('Age: $ageErr');
      }
      final gender = _ctl['gender']?.text.trim() ?? '';
      if (!kGenderOptions.contains(gender)) {
        errs.add('Please choose gender (Male or Female).'.tr());
      }
      if (CkmValidation.positiveNumber(
            _ctl['height']?.text,
            min: 100,
            max: 250,
          ) !=
          null) {
        errs.add('Height (cm) invalid'.tr());
      }
      if (CkmValidation.positiveNumber(
            _ctl['weight']?.text,
            min: 30,
            max: 300,
          ) !=
          null) {
        errs.add('Weight (kg) invalid'.tr());
      }
      if (errs.isNotEmpty) {
        setState(() => _alerts.addAll(errs));
        return;
      }
    }
    if (_step == 2) {
      final errs = <String>[];
      final hba1cErr = CkmValidation.hba1c(_ctl['lab_hba1c']?.text);
      if (hba1cErr != null) {
        errs.add('HbA1c: $hba1cErr');
      }
      final bpErr = CkmValidation.bp(_ctl['vit_bp']?.text);
      if (bpErr != null) {
        errs.add('BP: $bpErr');
      }
      for (final f in ckmLaboratoryFields) {
        if (f.key == 'hba1c') continue;
        if (CkmValidation.requiredNonEmpty(_ctl['lab_${f.key}']?.text) !=
            null) {
          errs.add('${f.label} is required');
        }
      }
      for (final f in ckmVitalFields) {
        if (f.key == 'bp') continue;
        if (CkmValidation.requiredNonEmpty(_ctl['vit_${f.key}']?.text) !=
            null) {
          errs.add('${f.label} is required');
        }
      }
      if (errs.isNotEmpty) {
        setState(() => _alerts.addAll(errs));
        return;
      }
    }
    if (_step < 3) {
      if (_step == 2) {
        _persistSnapshot().catchError((_) {});
      }
      setState(() => _step++);
    }
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepBar(active: _step + 1),
        if (_alerts.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4, left: 16, right: 16),
            child: ProCard(
              color: CKMColors.destructiveSoft,
              borderColor: CKMColors.destructive.withValues(alpha: 0.3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.alertTriangle,
                    color: CKMColors.destructive,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Data validation'.tr(),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                            color: CKMColors.destructive,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        for (final a in _alerts) Text('• $a', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: ColoredBox(
            color: _IntakeUi.pageBg,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              children: [
                if (_step == 0) ..._buildDemographics(context),
                if (_step == 1) ..._buildHistory(context),
                if (_step == 2) ..._buildLabsVitals(context),
                if (_step == 3) _buildTwinCreated(context),
              ],
            ),
          ),
        ),
        if (_step < 3)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: ColoredBox(
              color: _IntakeUi.pageBg,
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(onPressed: _back, child: Text('Back'.tr())),
                  if (_step > 0) const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _step == 2
                            ? const Color(0xFF111827)
                            : CKMColors.clinicAccentBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: Icon(
                        _step == 2 ? LucideIcons.sparkles : LucideIcons.arrowRight,
                        size: 18,
                        color: Colors.white,
                      ),
                      label: Text(
                        _step == 2
                            ? 'Save & run digital twin'
                            : 'Continue'.tr(),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  CkmPatientSnapshot _buildSnapshot() {
    return buildPatientSnapshotFromControllers(
      ctl: _ctl,
      patientIdOverride: widget.initialPatient?.id,
      history: {
        'htn': _hxHtn.name,
        'dm': _hxDm.name,
        'ckd': _hxCkd.name,
        'dialysis': _hxDialysis.name,
      },
      medicationFlags: _medFlags,
    );
  }

  Future<PatientProfile> _finalizePatient() async {
    final snapshot = _buildSnapshot();
    final profile = CKMRepository.registerFromSnapshot(snapshot);
    if (mounted) {
      context.read<AppState>().notifyPatientRegistryChanged();
    }
    try {
      await CkmSnapshotRepository().saveSnapshot(snapshot);
    } catch (_) {
      if (!AppConfig.offlineReviewMode) rethrow;
    }
    return profile;
  }

  Future<void> _persistSnapshot() async {
    await _finalizePatient();
  }

  Future<void> _openPatientRecord() async {
    try {
      await _finalizePatient();
    } catch (e) {
      if (!mounted) return;
      CkmFeedback.showError(
        context,
        'Could not save patient data. Please check required fields and try again.',
      );
      return;
    }
    if (!mounted) return;
    CkmFeedback.showSuccess(
      context,
      'Patient ${_ctl['fullName']?.text.trim() ?? ''} registered successfully.',
    );
    Navigator.pushReplacementNamed(context, AppRoutes.doctorPatientDetail);
  }

  Future<void> _goAi() async {
    try {
      await _finalizePatient();
    } catch (e) {
      if (!mounted) return;
      CkmFeedback.showError(
        context,
        'Could not save patient data. Please check required fields and try again.',
      );
      return;
    }
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.doctorAi);
  }

  Future<void> _goTreatment() async {
    try {
      await _finalizePatient();
    } catch (_) {}
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.doctorTreatment);
  }

  List<Widget> _buildDemographics(BuildContext context) {
    return [
      _whiteCard(
        child: const SectionTitle(
          title: 'Step 1 · Demographics & body',
          icon: LucideIcons.user,
          color: CKMColors.primary,
        ),
      ),
      const SizedBox(height: 12),
      const _FormLabel('FULL NAME', color: _IntakeUi.label),
      _field( controller: _ctl['fullName']!, hint: 'Full legal name'),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FormLabel('AGE', color: _IntakeUi.label),
                _field( controller: _ctl['age']!, hint: '58', type: TextInputType.number),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CkmGenderField(
                  controller: _ctl['gender']!,
                  label: 'GENDER',
                  dense: true,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FormLabel('HEIGHT (CM)', color: _IntakeUi.label),
                _field( controller: _ctl['height']!, hint: '175', type: TextInputType.number),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FormLabel('WEIGHT (KG)', color: _IntakeUi.label),
                _field( controller: _ctl['weight']!, hint: '82', type: TextInputType.number),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildHistory(BuildContext context) {
    const segStyle = TextStyle(fontSize: 11, fontWeight: FontWeight.w800);

    Widget triRow(
      String title,
      _HxTri value,
      void Function(_HxTri) onChanged,
    ) {
      final v = _hxNoneOfAbove ? _HxTri.no : value;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _whiteCard(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Opacity(
                opacity: _hxNoneOfAbove ? 0.45 : 1,
                child: AbsorbPointer(
                  absorbing: _hxNoneOfAbove,
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final w = c.maxWidth;
                      final useShort = w < 340;
                      return SegmentedButton<_HxTri>(
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity(
                            horizontal: -2,
                            vertical: -2,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        segments: [
                          const ButtonSegment(
                            value: _HxTri.yes,
                            label: Text('Yes', style: segStyle),
                          ),
                          const ButtonSegment(
                            value: _HxTri.no,
                            label: Text('No', style: segStyle),
                          ),
                          ButtonSegment(
                            value: _HxTri.noInfo,
                            label: Text(
                              useShort ? 'No info' : 'No information',
                              style: segStyle,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        selected: {v},
                        onSelectionChanged: (s) {
                          if (s.isEmpty) {
                            return;
                          }
                          setState(() {
                            _hxNoneOfAbove = false;
                            onChanged(s.first);
                          });
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return [
      _whiteCard(
        child: const SectionTitle(
          title: 'Step 2 · Past medical history (CKM triad)',
          icon: LucideIcons.clipboardList,
          color: CKMColors.secondary,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Ask the patient: prior hypertension, diabetes, kidney disease, or dialysis.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 12),
      triRow(
        'Hypertension (treated or known)',
        _hxHtn,
        (x) => _hxHtn = x,
      ),
      triRow(
        'Type 2 diabetes / dysglycemia',
        _hxDm,
        (x) => _hxDm = x,
      ),
      triRow(
        'Chronic kidney disease (CKD)',
        _hxCkd,
        (x) => _hxCkd = x,
      ),
      triRow(
        'Dialysis (any modality)',
        _hxDialysis,
        (x) => _hxDialysis = x,
      ),
      _whiteCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: _hxNoneOfAbove,
                  activeColor: CKMColors.doctorMobileHeaderBlue,
                  side: const BorderSide(color: Color(0xFF90A4AE)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  onChanged: (b) {
                    setState(() {
                      final on = b ?? false;
                      _hxNoneOfAbove = on;
                      if (on) {
                        _hxHtn = _hxDm = _hxCkd = _hxDialysis = _HxTri.no;
                      } else {
                        _hxHtn = _hxDm = _hxCkd = _hxDialysis = _HxTri.noInfo;
                      }
                    });
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'None of the above',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Patient has no relevant past history for any of the conditions above.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _IntakeUi.label,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildLabsVitals(BuildContext context) {
    final rrField = ckmVitalFields.firstWhere((e) => e.key == 'rr');

    final kidney = ckmLaboratoryFields
        .where((f) => _kidneyLabKeys.contains(f.key))
        .toList();
    final metabolic = ckmLaboratoryFields
        .where((f) => _metabolicLabKeys.contains(f.key))
        .toList();
    final liver = ckmLaboratoryFields
        .where((f) => _liverLabKeys.contains(f.key))
        .toList();
    final cardiac = ckmLaboratoryFields
        .where((f) => _cardiacLabKeys.contains(f.key))
        .toList();
    return [
      // Summary strip (pink) — like reference
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _IntakeUi.sumPinkBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _IntakeUi.sumPinkBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              LucideIcons.flaskConical,
              color: _IntakeUi.redText,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lab Results & Vitals',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: _IntakeUi.valueMain,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CKM-critical measurements (same fields as RAQIB schema).',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _IntakeUi.label,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      // Vitals
      _sectionShell(
        title: 'VITAL SIGNS',
        color: _IntakeUi.vitalBlue,
        icon: LucideIcons.zap,
        child: Column(
          children: [
            _row2(
              _metric(
                'Systolic BP',
                'mmHg',
                _sbp,
                int.tryParse(_sbp.text),
                (v) => _bandSbp(v),
              ),
              _metric(
                'Diastolic BP',
                'mmHg',
                _dbp,
                int.tryParse(_dbp.text),
                (v) => _bandDbp(v),
              ),
            ),
            const SizedBox(height: 10),
            _row2(
              _metric(
                'Heart Rate',
                'bpm',
                _ctl['vit_heartRate']!,
                int.tryParse(_ctl['vit_heartRate']!.text),
                (v) => _bandHr(v),
              ),
              _metric(
                'SpO₂',
                '%',
                _ctl['vit_spo2']!,
                int.tryParse(_ctl['vit_spo2']!.text),
                (v) => _bandSpo2(v),
              ),
            ),
            const SizedBox(height: 10),
            _row2(
              _metric(
                'Respiratory rate',
                rrField.unit,
                _ctl['vit_rr']!,
                int.tryParse(_ctl['vit_rr']!.text),
                (_) => _Band.normal,
              ),
              _metric(
                'Body temperature',
                '°C',
                _ctl['vit_temperature']!,
                int.tryParse(_ctl['vit_temperature']!.text.replaceAll(RegExp(r'[^0-9\.]'), '')),
                (_) => _Band.normal,
              ),
            ),
            const SizedBox(height: 10),
            _intakeValueRow(
              label: 'Blood glucose',
              unit: 'mg/dL',
              c: _ctl['vit_glucose']!,
              band: _bandGlucoseVal(
                double.tryParse(
                  _ctl['vit_glucose']!.text.replaceAll(RegExp(r'[^0-9\.\,]'), '').replaceAll(',', '.'),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      // Kidney
      _sectionShell(
        title: 'KIDNEY FUNCTION (CKD) & ELECTROLYTES',
        color: _IntakeUi.kidneyOrange,
        icon: LucideIcons.circuitBoard,
        child: Column(
          children: [
            for (var i = 0; i < kidney.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 10),
              _row2(
                _labField(kidney[i]),
                i + 1 < kidney.length
                    ? _labField(kidney[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      // Metabolic
      _sectionShell(
        title: 'METABOLIC PANEL',
        color: _IntakeUi.metabolicPurple,
        icon: LucideIcons.pill,
        child: Column(
          children: [
            for (var i = 0; i < metabolic.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 10),
              _row2(
                _labField(metabolic[i]),
                i + 1 < metabolic.length
                    ? _labField(metabolic[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _sectionShell(
        title: 'LIVER ENZYMES',
        color: _IntakeUi.metabolicPurple,
        icon: LucideIcons.activity,
        child: Column(
          children: [
            for (var i = 0; i < liver.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 10),
              _row2(
                _labField(liver[i]),
                i + 1 < liver.length
                    ? _labField(liver[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _sectionShell(
        title: 'CARDIAC & INFLAMMATION MARKERS',
        color: _IntakeUi.vitalBlue,
        icon: LucideIcons.heartPulse,
        child: Column(
          children: [
            for (var i = 0; i < cardiac.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 10),
              _row2(
                _labField(cardiac[i]),
                i + 1 < cardiac.length
                    ? _labField(cardiac[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _whiteCard(
        child: CkmSnapshotFormSection(controllers: _ctl),
      ),
      const SizedBox(height: 12),
      _whiteCard(
        child: CkmMedicationFlagsSection(
          flags: _medFlags,
          onChanged: (f) => setState(() => _medFlags = f),
        ),
      ),
    ];
  }

  Widget _labField(CkmLabField f) {
    return _intakeValueRow(
      label: f.label,
      unit: f.unit,
      c: _ctl['lab_${f.key}']!,
      band: _bandLab(f.key, _ctl['lab_${f.key}']!.text),
    );
  }

  Widget _row2(Widget a, Widget b) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ],
    );
  }

  Widget _metric(
    String label,
    String unit,
    TextEditingController c,
    int? n,
    _Band Function(int?) bfn,
  ) {
    return _intakeValueRow(
      label: label,
      unit: unit,
      c: c,
      band: bfn(n),
    );
  }

  /// Same schema fields; [band] is display-only.
  Widget _intakeValueRow({
    required String label,
    required String unit,
    required TextEditingController c,
    required _Band band,
  }) {
    final st = _bandStyle(band);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _IntakeUi.label,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'[0-9/.,]'),
            ),
          ],
          onChanged: (_) => setState(() {}),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: st.fg,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: st.bg,
            hintText: '—',
            suffixText: unit,
            suffixStyle: TextStyle(
              fontSize: 11,
              color: st.fg.withValues(alpha: 0.6),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: st.border, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: st.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _IntakeUi.vitalBlue.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionShell({
    required String title,
    required Color color,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _whiteCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
      ),
    );
  }

  Widget _buildTwinCreated(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Column(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _IntakeUi.cardBlue,
                  boxShadow: [
                    BoxShadow(
                      color: _IntakeUi.textBlue.withValues(alpha: 0.45),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.brain,
                  size: 44,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Digital Twin Created',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: _IntakeUi.valueMain,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _ctl['fullName']?.text.trim().isNotEmpty == true
                    ? _ctl['fullName']!.text.trim()
                    : 'New patient',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: _IntakeUi.textBlue,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'AI has analyzed all patient data and generated insights',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _IntakeUi.label,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _twinCheck(
          'Analyzing vital signs & lab data',
          LucideIcons.activity,
        ),
        _twinCheck(
          'Running CKD progression model',
          LucideIcons.brain,
        ),
        _twinCheck(
          'Generating cardiovascular risk score',
          LucideIcons.heart,
        ),
        _twinCheck(
          'Building treatment recommendations',
          LucideIcons.link,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _twinMinicard(
                bg: const Color(0xFFFFEBEE),
                border: const Color(0xFFE57373),
                icon: LucideIcons.alertTriangle,
                iconColor: _IntakeUi.redText,
                value: '78/100',
                valueColor: _IntakeUi.redText,
                caption: 'RISK SCORE',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _twinMinicard(
                bg: _IntakeUi.cardBlue,
                border: _IntakeUi.textBlue.withValues(alpha: 0.4),
                icon: LucideIcons.brain,
                iconColor: _IntakeUi.textBlue,
                value: 'CKM Stage 3',
                valueColor: const Color(0xFF0D47A1),
                caption: 'DIAGNOSIS',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _twinMinicard(
                bg: _IntakeUi.cardYellow,
                border: const Color(0xFFFFE082),
                icon: LucideIcons.eye,
                iconColor: const Color(0xFFE65100),
                value: '4 Predictions',
                valueColor: _IntakeUi.valueMain,
                caption: 'GENERATED',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _twinMinicard(
                bg: _IntakeUi.cardTeal,
                border: const Color(0xFF80DEEA),
                icon: LucideIcons.pill,
                iconColor: const Color(0xFF00838F),
                value: '4 Medications',
                valueColor: _IntakeUi.valueMain,
                caption: 'SUGGESTED',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextButton(
          onPressed: _back,
          child: const Text('Back to edit data'),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _openPatientRecord,
          style: FilledButton.styleFrom(
            backgroundColor: _IntakeUi.textBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(LucideIcons.userCheck, color: Colors.white),
          label: const Text('Open patient record'),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: _goAi,
          style: FilledButton.styleFrom(
            backgroundColor: _IntakeUi.vitalBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(LucideIcons.brain, color: Colors.white),
          label: const Text('View full AI analysis'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _goTreatment,
          style: OutlinedButton.styleFrom(
            foregroundColor: _IntakeUi.valueMain,
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: const BorderSide(color: Color(0xFFE0E0E0)),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(LucideIcons.link),
          label: const Text('Go directly to treatment plan'),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _twinCheck(String text, IconData ico) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: _IntakeUi.checkBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _IntakeUi.checkBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _IntakeUi.checkDone,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              LucideIcons.check,
              size: 15,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Icon(ico, size: 16, color: _IntakeUi.checkText),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: _IntakeUi.checkText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
                height: 1.2,
              ),
            ),
          ),
          const Text(
            'Done',
            style: TextStyle(
              color: _IntakeUi.checkDone,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _twinMinicard({
    required Color bg,
    required Color border,
    required IconData icon,
    required Color iconColor,
    required String value,
    required Color valueColor,
    required String caption,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: _IntakeUi.label,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.active});

  final int active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: ColoredBox(
        color: _IntakeUi.pageBg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'STEP $active/4',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: _IntakeUi.stepOrange,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 1; i <= 4; i++) ...[
                  Expanded(
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: i <= active
                            ? const Color(0xFF1976D2)
                            : const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  if (i < 4) const SizedBox(width: 5),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel(this.label, {this.color = CKMColors.foreground});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        label.tr(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          color: color,
        ),
      ),
    );
  }
}

// Remove unused: _LabeledField, _bandVital, labByKey
