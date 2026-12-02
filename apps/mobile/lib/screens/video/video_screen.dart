import 'dart:async';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../design_system/components/app_bottom_sheet.dart';
import '../../design_system/components/app_button.dart';
import '../../design_system/components/app_card.dart';
import '../../design_system/components/app_snackbar.dart';
import '../../design_system/components/empty_state.dart';
import '../../design_system/components/error_state.dart';
import '../../design_system/components/status_chip.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../services/api_client.dart';

final videosProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await ref.watch(apiClientProvider).get<List<dynamic>>('/videos');
  return res.data!.cast<Map<String, dynamic>>();
});

class VideoScreen extends ConsumerStatefulWidget {
  const VideoScreen({super.key});

  @override
  ConsumerState<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends ConsumerState<VideoScreen> {
  Timer? _poll;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) {
      final videos = ref.read(videosProvider).valueOrNull ?? const [];
      if (videos.any((v) => _isActive(v['status'] as String))) ref.invalidate(videosProvider);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  bool _isActive(String status) => status == 'PENDING' || status == 'PROCESSING';

  Future<void> _upload() async {
    final file = (await FilePicker.pickFiles(type: FileType.video)).firstOrNull;
    if (file == null) return;
    setState(() => _uploading = true);
    try {
      final dio = ref.read(apiClientProvider);
      final bytes = await file.readAsBytes();
      final created = await dio.post<Map<String, dynamic>>('/videos', data: {'name': file.name, 'filename': file.name});
      final id = created.data!['id'] as String;
      final upload = await dio.post<Map<String, dynamic>>('/videos/$id/upload-url');
      await Dio().put<void>(
        upload.data!['uploadUrl'] as String,
        data: bytes,
        options: Options(headers: {'Content-Type': 'application/octet-stream'}),
      );
      await dio.post<void>('/videos/$id/analyze');
      if (mounted) AppSnackbar.show(context, 'Video caricato. Analisi avviata.', variant: AppSnackbarVariant.success);
    } on DioException catch (e) {
      if (mounted) AppSnackbar.show(context, 'Caricamento non riuscito: ${e.message ?? 'errore di rete'}', variant: AppSnackbarVariant.error);
    } finally {
      if (mounted) setState(() => _uploading = false);
      ref.invalidate(videosProvider);
    }
  }

  Future<void> _openDetail(String id) async {
    final res = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/videos/$id');
    final video = res.data!;
    final insight = video['insight'] as Map<String, dynamic>?;
    if (!mounted) return;
    await AppBottomSheet.show(
      context,
      title: video['name'] as String,
      builder: (context) => SingleChildScrollView(
        child: Text(
          insight?['description'] as String? ?? 'Analisi non ancora disponibile.',
          style: AppTypography.body,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final videos = ref.watch(videosProvider);
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundBase,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text('ANALISI VIDEO', style: AppTypography.headline),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            AppButton(
              label: _uploading ? 'Caricamento in corso…' : 'Carica video',
              icon: const Icon(PhosphorIconsRegular.uploadSimple),
              isLoading: _uploading,
              onPressed: _uploading ? null : _upload,
              expanded: true,
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: videos.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => ErrorState(
                  description: 'Impossibile caricare i video.',
                  retryLabel: 'Riprova',
                  onRetry: () => ref.invalidate(videosProvider),
                ),
                data: (list) => list.isEmpty
                    ? const EmptyState(
                        title: 'Nessun video',
                        description: 'Carica una partita per l\'analisi AI.',
                        icon: Icons.movie_filter,
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(videosProvider);
                          await ref.read(videosProvider.future);
                        },
                        child: ListView.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, i) => _VideoTile(
                            video: list[i],
                            onTap: () => _openDetail(list[i]['id'] as String),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  final Map<String, dynamic> video;
  final VoidCallback onTap;

  const _VideoTile({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final createdAt = DateTime.parse(video['createdAt'] as String).toLocal();
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(video['name'] as String, style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          _statusChip(video['status'] as String),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    final (Status s, String label) = switch (status) {
      'PENDING' => (Status.pending, 'In attesa'),
      'PROCESSING' => (Status.processing, 'Analisi in corso'),
      'COMPLETED' => (Status.done, 'Completato'),
      _ => (Status.error, 'Errore'),
    };
    return StatusChip(status: s, label: label);
  }
}
