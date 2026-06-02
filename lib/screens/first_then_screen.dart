// lib/screens/first_then_screen.dart
// First-Then visual schedule builder with countdown timer.
// Merged from the provider-based copy onto the live service/model stack.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/first_then_session_model.dart';
import '../models/symbol_model.dart';
import '../services/audio_service.dart';
import '../services/database_service.dart';
import '../services/rule_based_caption_service.dart';
import '../utils/constants.dart';

class FirstThenScreen extends StatefulWidget {
  const FirstThenScreen({super.key});

  @override
  State<FirstThenScreen> createState() => _FirstThenScreenState();
}

class _FirstThenScreenState extends State<FirstThenScreen> {
  SymbolModel? _firstSymbol;
  SymbolModel? _thenSymbol;
  int _timerDurationSeconds = TimerPresets.fiveMinutes;
  int _remainingSeconds = TimerPresets.fiveMinutes;
  Timer? _timer;
  bool _timerRunning = false;
  bool _completed = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isReady => _firstSymbol != null && _thenSymbol != null;

  double get _progress {
    if (_timerDurationSeconds <= 0) return 0;
    return _remainingSeconds / _timerDurationSeconds;
  }

  Color get _timerColor {
    final progress = _progress;
    if (progress > 0.5) return AppColors.primary;
    if (progress > 0.25) return const Color(0xFFFFC107);
    return AppColors.warning;
  }

  Future<void> _pickSymbol({required bool isFirst}) async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    final symbols = await db.getAllSymbols();
    if (!mounted) return;

    final selected = await showModalBottomSheet<SymbolModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => _SymbolPickerSheet(symbols: symbols),
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isFirst) {
        _firstSymbol = selected;
      } else {
        _thenSymbol = selected;
      }

      if (!_timerRunning) {
        _completed = false;
      }
    });
  }

  void _setTimerDuration(int seconds) {
    if (_timerRunning) return;
    setState(() {
      _timerDurationSeconds = seconds;
      _remainingSeconds = seconds;
      _completed = false;
    });
  }

  Future<void> _startTimer() async {
    if (!_isReady || _timerRunning) return;

    final captionService = Provider.of<RuleBasedCaptionService>(
      context,
      listen: false,
    );
    final audioService = Provider.of<AudioService>(context, listen: false);
    final caption = captionService.generateFirstThen(
      _firstSymbol!.labelEn,
      _thenSymbol!.labelEn,
      'en',
    );

    final audioPath = _firstSymbol!.audioEnPath;
    if (audioPath != null && audioPath.isNotEmpty) {
      try {
        await audioService.play(audioPath);
      } catch (_) {
        // Keep timer flow working even if optional audio playback fails.
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(caption)),
    );

    setState(() {
      _timerRunning = true;
      _completed = false;
      _remainingSeconds = _timerDurationSeconds;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _timerRunning = false;
          _completed = true;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Done!')));
        return;
      }

      setState(() {
        _remainingSeconds--;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _completed = false;
      _remainingSeconds = _timerDurationSeconds;
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _firstSymbol = null;
      _thenSymbol = null;
      _timerRunning = false;
      _completed = false;
      _timerDurationSeconds = TimerPresets.fiveMinutes;
      _remainingSeconds = TimerPresets.fiveMinutes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('First - Then'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _reset,
            child: const Text(
              'Reset',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildSlot(
                      label: 'FIRST',
                      subtitleSi: 'පළමුව',
                      subtitleTa: 'முதலில்',
                      symbol: _firstSymbol,
                      onTap: () => _pickSymbol(isFirst: true),
                      isActive: _timerRunning || _isReady,
                      timerProgress: _timerRunning ? _progress : null,
                      timerColor: _timerColor,
                    ),
                    AnimatedOpacity(
                      opacity: _isReady ? 1.0 : 0.3,
                      duration: const Duration(milliseconds: 200),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Icon(
                          Icons.arrow_downward,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    _buildSlot(
                      label: 'THEN',
                      subtitleSi: 'ඉන්පසු',
                      subtitleTa: 'பிறகு',
                      symbol: _thenSymbol,
                      onTap: () => _pickSymbol(isFirst: false),
                      isActive: _completed,
                      showCelebration: _completed,
                    ),
                  ],
                ),
              ),
            ),
            _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildSlot({
    required String label,
    required String subtitleSi,
    required String subtitleTa,
    required SymbolModel? symbol,
    required VoidCallback onTap,
    bool isActive = false,
    double? timerProgress,
    Color? timerColor,
    bool showCelebration = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? AppColors.primary
                  : AppColors.textSecondary.withValues(alpha: 0.25),
              width: isActive ? 3 : 2,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (timerProgress != null)
                CustomPaint(
                  size: const Size(220, 220),
                  painter: _TimerRingPainter(
                    progress: timerProgress,
                    color: timerColor ?? AppColors.primary,
                  ),
                ),
              if (symbol != null)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$subtitleSi · $subtitleTa',
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          symbol.labelEn,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'NotoSans',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        symbol.labelEn,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${symbol.labelSi} · ${symbol.labelTa}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Tap to change',
                        style: TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$subtitleSi · $subtitleTa',
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Icon(
                      Icons.add_circle_outline,
                      size: 52,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap to choose',
                      style: TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              if (showCelebration)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text(
                    'DONE!',
                    style: TextStyle(
                      fontFamily: 'NotoSans',
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_timerRunning) ...[
              Text(
                _formatTime(_remainingSeconds),
                style: const TextStyle(
                  fontFamily: 'NotoSans',
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (!_timerRunning && !_completed)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: TimerPresets.all.map((seconds) {
                  final isSelected = _timerDurationSeconds == seconds;
                  return ElevatedButton(
                    onPressed: () => _setTimerDuration(seconds),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isSelected ? AppColors.primary : AppColors.background,
                      foregroundColor:
                          isSelected ? Colors.white : AppColors.textPrimary,
                      minimumSize: const Size(88, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(TimerPresets.label(seconds)),
                  );
                }).toList(),
              ),
            const SizedBox(height: 12),
            if (_isReady && !_timerRunning && !_completed)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _startTimer,
                  child: Text(
                    'Start ${TimerPresets.label(_timerDurationSeconds)}',
                    style: const TextStyle(
                      fontFamily: 'NotoSans',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (_timerRunning)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _stopTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Stop Timer',
                    style: TextStyle(
                      fontFamily: 'NotoSans',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (_completed)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _reset,
                  child: const Text(
                    'Build Another First-Then',
                    style: TextStyle(
                      fontFamily: 'NotoSans',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remaining.toString().padLeft(2, '0')}';
  }
}

class _SymbolPickerSheet extends StatelessWidget {
  final List<SymbolModel> symbols;

  const _SymbolPickerSheet({required this.symbols});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Choose a symbol',
                    style: TextStyle(
                      fontFamily: 'NotoSans',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.9,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: symbols.length,
                itemBuilder: (context, index) {
                  final symbol = symbols[index];
                  return InkWell(
                    onTap: () => Navigator.of(context).pop(symbol),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Categories.color(symbol.category).withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Center(
                              child: Text(
                                symbol.labelEn,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'NotoSans',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            symbol.labelSi,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'NotoSans',
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _TimerRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    const strokeWidth = 8.0;

    final backgroundPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, backgroundPaint);

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
