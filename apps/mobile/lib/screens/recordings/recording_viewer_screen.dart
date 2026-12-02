import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../design_system/components/empty_state.dart';
import '../../design_system/components/error_state.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_radius.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../features/tactical_board/data/models/movement_keyframe.dart';
import '../../features/tactical_board/data/recording_repository.dart';

class RecordingViewerScreen extends ConsumerStatefulWidget {
  final String recordingId;

  const RecordingViewerScreen({super.key, required this.recordingId});

  @override
  ConsumerState<RecordingViewerScreen> createState() => _RecordingViewerScreenState();
}

class _RecordingViewerScreenState extends ConsumerState<RecordingViewerScreen> {
  Timer? _timer;
  double _t = 0;
  bool _playing = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle(double duration) {
    _timer?.cancel();
    if (_playing) {
      setState(() => _playing = false);
      return;
    }
    if (_t >= duration) _t = 0;
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() {
        _t = (_t + 0.05).clamp(0, duration);
        if (_t >= duration) {
          _playing = false;
          _timer?.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final recording = ref.watch(savedRecordingProvider(widget.recordingId));
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundBase,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text('REGISTRAZIONE', style: AppTypography.headline),
      ),
      body: recording.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorState(
          description: 'Impossibile caricare la registrazione.',
          retryLabel: 'Riprova',
          onRetry: () => ref.invalidate(savedRecordingProvider(widget.recordingId)),
        ),
        data: (saved) => saved == null
            ? const EmptyState(title: 'Registrazione non trovata', icon: Icons.search_off)
            : _player(saved.name, saved.recording),
      ),
    );
  }

  Widget _player(String name, MovementRecording recording) {
    final duration = recording.duration > 0 ? recording.duration : 1.0;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppTypography.title),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: CustomPaint(
              painter: _CourtPainter(_positionsAt(recording, _t)),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              IconButton(
                iconSize: 32,
                color: AppColors.brandPrimary,
                icon: Icon(_playing ? PhosphorIconsFill.pause : PhosphorIconsFill.play),
                onPressed: () => _toggle(duration),
              ),
              Expanded(
                child: Slider(
                  min: 0,
                  max: duration,
                  value: _t.clamp(0, duration),
                  onChanged: (v) => setState(() => _t = v),
                ),
              ),
              Text(
                '${_t.toStringAsFixed(1)} / ${duration.toStringAsFixed(1)} s',
                style: AppTypography.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Map<String, Offset> _positionsAt(MovementRecording recording, double t) {
    final byPlayer = <String, List<MovementKeyframe>>{};
    for (final k in recording.keyframes) {
      byPlayer.putIfAbsent(k.playerId, () => []).add(k);
    }
    final result = <String, Offset>{};
    byPlayer.forEach((id, samples) {
      samples.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      final next = samples.indexWhere((s) => s.timestamp >= t);
      if (next == -1) {
        result[id] = samples.last.position;
      } else if (next == 0) {
        result[id] = samples.first.position;
      } else {
        final a = samples[next - 1];
        final b = samples[next];
        final span = b.timestamp - a.timestamp;
        final f = span <= 0 ? 0.0 : (t - a.timestamp) / span;
        result[id] = Offset.lerp(a.position, b.position, f)!;
      }
    });
    return result;
  }
}

class _CourtPainter extends CustomPainter {
  final Map<String, Offset> positions;

  _CourtPainter(this.positions);

  @override
  void paint(Canvas canvas, Size size) {
    final court = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppRadius.md));
    canvas.drawRRect(court, Paint()..color = AppColors.backgroundSurface);
    canvas.drawRRect(
      court,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.borderBrand,
    );
    final dot = Paint()..color = AppColors.brandPrimary;
    for (final p in positions.values) {
      canvas.drawCircle(Offset(p.dx * size.width, p.dy * size.height), 10, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _CourtPainter old) => old.positions != positions;
}
