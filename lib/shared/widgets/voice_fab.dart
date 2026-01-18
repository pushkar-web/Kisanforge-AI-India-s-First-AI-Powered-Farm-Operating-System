/// KisanForge AI - Voice FAB Widget
/// Floating action button for voice commands

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

// Voice state provider
final voiceStateProvider =
    StateNotifierProvider<VoiceStateNotifier, VoiceState>(
  (ref) => VoiceStateNotifier(),
);

class VoiceState {
  final bool isListening;
  final String transcript;
  final String? error;

  const VoiceState({
    this.isListening = false,
    this.transcript = '',
    this.error,
  });

  VoiceState copyWith({bool? isListening, String? transcript, String? error}) {
    return VoiceState(
      isListening: isListening ?? this.isListening,
      transcript: transcript ?? this.transcript,
      error: error,
    );
  }
}

class VoiceStateNotifier extends StateNotifier<VoiceState> {
  VoiceStateNotifier() : super(const VoiceState());

  void startListening() {
    state = state.copyWith(isListening: true, transcript: '');
  }

  void stopListening() {
    state = state.copyWith(isListening: false);
  }

  void updateTranscript(String text) {
    state = state.copyWith(transcript: text);
  }

  void setError(String error) {
    state = state.copyWith(error: error, isListening: false);
  }
}

class VoiceFAB extends ConsumerWidget {
  const VoiceFAB({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voiceState = ref.watch(voiceStateProvider);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: voiceState.isListening
              ? [AppTheme.errorRed, AppTheme.errorRed.withOpacity(0.8)]
              : [AppTheme.primaryGreen, const Color(0xFF16A34A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: (voiceState.isListening
                    ? AppTheme.errorRed
                    : AppTheme.primaryGreen)
                .withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: 'voice_fab',
        onPressed: () => _showVoiceDialog(context, ref),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Icon(
          voiceState.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  void _showVoiceDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const VoiceCommandSheet(),
    );
  }
}

class VoiceCommandSheet extends ConsumerStatefulWidget {
  const VoiceCommandSheet({super.key});

  @override
  ConsumerState<VoiceCommandSheet> createState() => _VoiceCommandSheetState();
}

class _VoiceCommandSheetState extends ConsumerState<VoiceCommandSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Start listening
    Future.microtask(() {
      ref.read(voiceStateProvider.notifier).startListening();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceStateProvider);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.52,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 14),
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.slate300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 28),

            // Title
            Text(
              'Voice Command',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.slate800,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'बोला, मी ऐकतोय...',
                style: TextStyle(
                    color: AppTheme.primaryGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w500),
              ),
            ),

            const SizedBox(height: 20),

            // Mic animation with rings
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer ring
                if (voiceState.isListening)
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primaryGreen.withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                // Middle ring
                if (voiceState.isListening)
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryGreen.withOpacity(0.08),
                    ),
                  ),
                // Inner circle with mic
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    gradient: voiceState.isListening
                        ? const LinearGradient(
                            colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: voiceState.isListening ? null : AppTheme.slate200,
                    shape: BoxShape.circle,
                    boxShadow: voiceState.isListening
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryGreen.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    voiceState.isListening
                        ? Icons.mic_rounded
                        : Icons.mic_off_rounded,
                    size: 40,
                    color: voiceState.isListening
                        ? Colors.white
                        : AppTheme.slate500,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Transcript
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                voiceState.transcript.isEmpty
                    ? 'Listening for your command...'
                    : voiceState.transcript,
                style: TextStyle(
                  color: voiceState.transcript.isEmpty
                      ? AppTheme.textHint
                      : AppTheme.textPrimary,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 16),

            // Quick command suggestions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Try saying:',
                    style:
                        TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildSuggestionChip('माझ्या पिकाचे फोटो घ्या'),
                      _buildSuggestionChip('आज पाणी द्यायचे का?'),
                      _buildSuggestionChip('सोयाबीनचा भाव काय?'),
                      _buildSuggestionChip('कर्ज पात्रता तपासा'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // AI Chat button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(voiceStateProvider.notifier).stopListening();
                    Navigator.pop(context);
                    context.push('/chat');
                  },
                  icon: const Icon(Icons.smart_toy),
                  label: const Text('Open AI Chat Assistant'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryGreen,
                    side: const BorderSide(color: AppTheme.primaryGreen),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Stop button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(voiceStateProvider.notifier).stopListening();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorRed,
                  ),
                  child: const Text('Stop Listening'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return InkWell(
      onTap: () {
        ref.read(voiceStateProvider.notifier).updateTranscript(text);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.3)),
        ),
        child: Text(
          text,
          style: const TextStyle(color: AppTheme.primaryGreen, fontSize: 12),
        ),
      ),
    );
  }
}
