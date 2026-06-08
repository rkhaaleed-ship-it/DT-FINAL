import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/api/ckm_drug_parser.dart';
import '../../../core/api/ckm_simulation_service.dart';
import '../../../core/api/models/simulation_models.dart';
import '../../../core/feedback/ckm_feedback.dart';
import '../../../core/feedback/clinical_warnings.dart';
import '../../../core/validation/ckm_validation.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pro_widgets.dart';
import '../../../data/ckm_repository.dart';
import 'cafemed_recommendations_card.dart';
import 'clinical_warnings_banner.dart';
import 'simulation_safety_card.dart';
import 'trajectory_vitals_chart.dart';

/// Shared What-If simulation UI for doctor mobile and dashboard.
class WhatIfSimulationPanel extends StatefulWidget {
  const WhatIfSimulationPanel({
    super.key,
    required this.patient,
    this.scenarioController,
    this.treatmentController,
    this.compact = false,
    this.onStateChanged,
  });

  final PatientProfile patient;
  final TextEditingController? scenarioController;
  final TextEditingController? treatmentController;
  final bool compact;
  final VoidCallback? onStateChanged;

  @override
  State<WhatIfSimulationPanel> createState() => WhatIfSimulationPanelState();
}

class WhatIfSimulationPanelState extends State<WhatIfSimulationPanel> {
  late final TextEditingController _treatment;
  late final TextEditingController _scenario;
  final _service = CkmSimulationService();

  bool _loading = false;
  SimulationResponse? _result;
  String? _error;
  List<String> _parsedDrugs = const [];

  @override
  void initState() {
    super.initState();
    _treatment = widget.treatmentController ??
        TextEditingController(text: 'Metformin, Losartan');
    _scenario = widget.scenarioController ??
        TextEditingController(text: 'CKM regimen test');
  }

  @override
  void dispose() {
    if (widget.treatmentController == null) _treatment.dispose();
    if (widget.scenarioController == null) _scenario.dispose();
    super.dispose();
  }

  Future<void> runSimulation() async {
    final medErr = CkmValidation.medicationList(_treatment.text);
    if (medErr != null) {
      setState(() => _error = medErr);
      CkmFeedback.showWarning(context, medErr);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });

    try {
      final drugs = CkmDrugParser.parseTreatmentInput(_treatment.text);
      _parsedDrugs = drugs;
      final response = await _service.runSimulation(
        patientId: widget.patient.id,
        treatmentText: _treatment.text,
        scenarioName: _scenario.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _result = response;
        _loading = false;
      });
      CkmFeedback.showSuccess(
        context,
        'Simulation completed successfully for ${widget.patient.name}.',
      );
      widget.onStateChanged?.call();
    } on SimulationException catch (e) {
      if (!mounted) return;
      final msg = e.message.isNotEmpty
          ? e.message
          : 'Simulation request failed. Please retry.';
      setState(() {
        _error = msg;
        _loading = false;
      });
      CkmFeedback.showError(context, msg);
      widget.onStateChanged?.call();
    } catch (e) {
      if (!mounted) return;
      final msg = CkmFeedback.mapApiError(
        e,
        fallback: 'Simulation request failed. Please retry.',
      );
      setState(() {
        _error = msg;
        _loading = false;
      });
      CkmFeedback.showError(context, msg);
      widget.onStateChanged?.call();
    }
  }

  void reset() {
    setState(() {
      _result = null;
      _error = null;
      _parsedDrugs = const [];
    });
    widget.onStateChanged?.call();
  }

  bool get hasResult => _result != null;

  SimulationResponse? get result => _result;

  List<String> get parsedDrugs => _parsedDrugs;

  String get scenarioName => _scenario.text.trim();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProCard(
          color: const Color(0xFFEFF6FF),
          borderColor: CKMColors.primary.withValues(alpha: 0.20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SoftIcon(
                    icon: LucideIcons.pill,
                    color: CKMColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Treatment input',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Enter drug names separated by commas (sent to API as JSON array).',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: CKMColors.muted,
                    ),
              ),
              const SizedBox(height: 10),
              if (!widget.compact) ...[
                TextField(
                  controller: _scenario,
                  decoration: InputDecoration(
                    labelText: 'Scenario name',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: _treatment,
                maxLines: 2,
                onChanged: (_) {
                  setState(() {
                    _parsedDrugs = CkmDrugParser.parseTreatmentInput(_treatment.text);
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Metformin, Losartan',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: CKMColors.border),
                  ),
                ),
              ),
              if (_parsedDrugs.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _parsedDrugs
                      .map(
                        (d) => PillBadge(
                          label: d,
                          color: CkmDrugParser.isAcuteDrug(d)
                              ? CKMColors.warning
                              : CKMColors.secondary,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 4),
                Text(
                  'API payload: ${CkmDrugParser.parseTreatmentInput(_treatment.text)}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: CKMColors.muted,
                        fontFamily: 'monospace',
                      ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: _loading ? null : runSimulation,
                  style: FilledButton.styleFrom(
                    backgroundColor: CKMColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(LucideIcons.sparkles, size: 18),
                  label: Text(
                    _loading ? 'Running AI simulation…' : 'Run Simulation',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_error != null)
          ProCard(
            color: CKMColors.destructiveSoft,
            borderColor: CKMColors.destructive.withValues(alpha: 0.3),
            child: Text(_error!, style: const TextStyle(color: CKMColors.destructive)),
          ),
        if (_result == null && _error == null && !_loading)
          _AwaitingCard(),
        if (_result != null)
          _ResultsCard(
            result: _result!,
            patient: widget.patient,
            drugs: _parsedDrugs,
          ),
      ],
    );
  }
}

class _AwaitingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ProCard(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        alignment: Alignment.center,
        child: Column(
          children: [
            const Icon(LucideIcons.clipboardList, color: CKMColors.muted, size: 48),
            const SizedBox(height: 10),
            Text(
              'Awaiting Simulation',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Vitals history is loaded on the server from Cosmos using patient_id.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CKMColors.muted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsCard extends StatelessWidget {
  const _ResultsCard({
    required this.result,
    required this.patient,
    required this.drugs,
  });

  final SimulationResponse result;
  final PatientProfile patient;
  final List<String> drugs;

  @override
  Widget build(BuildContext context) {
    final warnings = [
      ...ClinicalWarnings.forPatient(patient),
      ...ClinicalWarnings.forDrugRegimen(drugs),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClinicalWarningsBanner(warnings: warnings),
        ProCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Simulation Results',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const Spacer(),
                  if (result.isProductionFormat)
                    PillBadge(
                      label: '${result.drugResults.length} drug(s)',
                      color: CKMColors.primary,
                    )
                  else
                    PillBadge(
                      label: result.displayMode,
                      color: result.isTrajectory
                          ? CKMColors.warning
                          : CKMColors.success,
                    ),
                ],
              ),
              if (result.usedMockFallback) ...[
                const SizedBox(height: 8),
                Text(
                  'Development preview — configure CKM_API_BASE_URL for live container.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CKMColors.muted,
                      ),
                ),
              ],
            ],
          ),
        ),
        if (result.cafemed != null &&
            result.cafemed!.recommendedDrugs.isNotEmpty) ...[
          const SizedBox(height: 12),
          CafeMedRecommendationsCard(
            cafemed: result.cafemed!,
            cafemedSource: result.cafemedSource,
          ),
        ],
        const SizedBox(height: 12),
        if (result.isProductionFormat)
          ...result.drugResults.map((drug) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        drug.drug,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(width: 8),
                      if (drug.confidence != null)
                        ConfidenceBadge(confidence: drug.confidence!),
                      const Spacer(),
                      PillBadge(
                        label: drug.displayMode,
                        color: drug.isTrajectory
                            ? CKMColors.warning
                            : CKMColors.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (drug.isTrajectory)
                    DrugTrajectoryChart(
                      drug: drug.drug,
                      series: drug.trajectorySeries,
                      modulationNotes: drug.modulationNotes,
                    )
                  else
                    SimulationSafetyCard(safety: drug.toSafetyPayload()),
                ],
              ),
            );
          })
        else if (result.isTrajectory && result.trajectory != null)
          TrajectoryVitalsChart(trajectory: result.trajectory!)
        else if (result.safety != null)
          SimulationSafetyCard(
            safety: result.safety!,
            metrics: result.metrics,
          )
        else
          ProCard(
            child: Text(
              'Simulation completed but returned no trajectory or safety data.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: CKMColors.muted,
                  ),
            ),
          ),
      ],
    );
  }
}
