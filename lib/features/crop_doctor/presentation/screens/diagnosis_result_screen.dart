/// KisanForge AI - Diagnosis Result Screen
/// Disease diagnosis results with treatment recommendations

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/crop_health.dart';
import '../../../../shared/widgets/voice_fab.dart';
import '../providers/crop_doctor_provider.dart';
import '../widgets/severity_indicator.dart';
import '../widgets/treatment_card.dart';

class DiagnosisResultScreen extends ConsumerStatefulWidget {
  final String diagnosisId;

  const DiagnosisResultScreen({super.key, required this.diagnosisId});

  @override
  ConsumerState<DiagnosisResultScreen> createState() =>
      _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends ConsumerState<DiagnosisResultScreen> {
  bool _showLocalLanguage = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(cropDoctorProvider.notifier).loadDiagnosis(widget.diagnosisId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cropDoctorProvider);
    final diagnosis = state.currentDiagnosis;

    if (diagnosis == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Diagnosis')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final result = diagnosis.diagnosis;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Captured Image
                  Image.file(
                    File(diagnosis.imageLocalPath),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.image, size: 64),
                      );
                    },
                  ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // Disease name at bottom
                  if (result != null)
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showLocalLanguage
                                ? result.diseaseNameLocal
                                : result.diseaseName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${diagnosis.cropName} • ${_formatDate(diagnosis.capturedAt)}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              // Language toggle
              IconButton(
                icon: Icon(
                  _showLocalLanguage ? Icons.translate : Icons.language,
                ),
                onPressed: () {
                  setState(() {
                    _showLocalLanguage = !_showLocalLanguage;
                  });
                },
                tooltip: 'Toggle language',
              ),
              // Share
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () => _shareDiagnosis(diagnosis),
              ),
            ],
          ),

          // Content
          if (result != null) ...[
            // Severity Indicator
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SeverityIndicator(
                  severity: result.severity,
                  confidence: result.confidence,
                  category: result.category,
                ),
              ),
            ),

            // Description
            SliverToBoxAdapter(
              child: _buildSection(
                title: 'Description',
                titleLocal: 'वर्णन',
                child: Text(
                  _showLocalLanguage
                      ? result.descriptionLocal
                      : result.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),

            // Symptoms
            SliverToBoxAdapter(
              child: _buildSection(
                title: 'Symptoms',
                titleLocal: 'लक्षणे',
                child: Column(
                  children:
                      (_showLocalLanguage
                              ? result.symptomsLocal
                              : result.symptoms)
                          .map(
                            (symptom) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppTheme.primaryGreen,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      symptom,
                                      style:
                                          Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),
            ),

            // Impact Alert
            if (result.estimatedYieldLoss != null ||
                result.spreadRiskDays != null)
              SliverToBoxAdapter(child: _buildImpactAlert(result)),

            // Treatments
            SliverToBoxAdapter(
              child: _buildSection(
                title: 'Recommended Treatments',
                titleLocal: 'शिफारस केलेले उपचार',
                child: Column(
                  children:
                      result.treatments
                          .map(
                            (treatment) => TreatmentCard(
                              treatment: treatment,
                              showLocalLanguage: _showLocalLanguage,
                            ),
                          )
                          .toList(),
                ),
              ),
            ),

            // Preventive Measures
            SliverToBoxAdapter(
              child: _buildSection(
                title: 'Preventive Measures',
                titleLocal: 'प्रतिबंधात्मक उपाय',
                child: Column(
                  children:
                      (_showLocalLanguage
                              ? result.preventiveMeasuresLocal
                              : result.preventiveMeasures)
                          .asMap()
                          .entries
                          .map(
                            (entry) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryGreen.withOpacity(
                                        0.1,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${entry.key + 1}',
                                        style: const TextStyle(
                                          color: AppTheme.primaryGreen,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      style:
                                          Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                ),
              ),
            ),

            // Expert Advice
            if (result.expertAdvice != null)
              SliverToBoxAdapter(
                child: _buildSection(
                  title: 'Expert Advice',
                  titleLocal: 'तज्ञांचा सल्ला',
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.waterBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.waterBlue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          color: AppTheme.waterBlue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _showLocalLanguage
                                ? result.expertAdviceLocal ??
                                    result.expertAdvice!
                                : result.expertAdvice!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Action Buttons
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Find nearby shops
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Navigate to find shops
                        },
                        icon: const Icon(Icons.store),
                        label: Column(
                          children: [
                            const Text('Find Nearby Shops'),
                            Text(
                              'जवळची दुकाने शोधा',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Ask expert
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Open expert chat
                        },
                        icon: const Icon(Icons.support_agent),
                        label: Column(
                          children: [
                            const Text('Consult Expert'),
                            Text(
                              'तज्ञांशी बोला',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom padding
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ] else ...[
            // No diagnosis found
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Diagnosis not found',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: const VoiceFAB(),
    );
  }

  Widget _buildSection({
    required String title,
    required String titleLocal,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _showLocalLanguage ? titleLocal : title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (!_showLocalLanguage)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    titleLocal,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildImpactAlert(DiagnosisResult result) {
    Color alertColor;
    IconData alertIcon;

    switch (result.severity) {
      case 'critical':
        alertColor = AppTheme.errorRed;
        alertIcon = Icons.warning;
        break;
      case 'high':
        alertColor = Colors.orange;
        alertIcon = Icons.warning_amber;
        break;
      default:
        alertColor = AppTheme.harvestGold;
        alertIcon = Icons.info_outline;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: alertColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: alertColor.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(alertIcon, color: alertColor),
                const SizedBox(width: 12),
                Text(
                  _showLocalLanguage ? 'संभाव्य प्रभाव' : 'Potential Impact',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: alertColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (result.estimatedYieldLoss != null)
                  Expanded(
                    child: _buildImpactItem(
                      label: _showLocalLanguage ? 'उत्पादन हानी' : 'Yield Loss',
                      value:
                          '~${result.estimatedYieldLoss!.toStringAsFixed(0)}%',
                      color: alertColor,
                    ),
                  ),
                if (result.spreadRiskDays != null)
                  Expanded(
                    child: _buildImpactItem(
                      label:
                          _showLocalLanguage ? 'पसरण्याचा धोका' : 'Spread Risk',
                      value: '${result.spreadRiskDays} days',
                      color: alertColor,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImpactItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: color.withOpacity(0.8)),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _shareDiagnosis(CropHealth diagnosis) {
    final result = diagnosis.diagnosis;
    if (result == null) return;

    final shareText = '''
KisanForge AI - Crop Diagnosis Report

Crop: ${diagnosis.cropName}
Disease: ${result.diseaseName} (${result.diseaseNameLocal})
Severity: ${result.severity}
Confidence: ${(result.confidence * 100).toStringAsFixed(0)}%

Description:
${result.description}

Recommended Treatments:
${result.treatments.map((t) => '• ${t.name}: ${t.dosage}').join('\n')}

Download KisanForge AI for free crop disease detection.
''';

    Share.share(shareText);
  }
}
