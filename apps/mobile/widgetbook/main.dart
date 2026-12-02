import 'package:flutter/material.dart';
import 'package:matchcoach_mobile/design_system/components/ai_badge.dart';
import 'package:matchcoach_mobile/design_system/components/app_bottom_sheet.dart';
import 'package:matchcoach_mobile/design_system/components/app_button.dart';
import 'package:matchcoach_mobile/design_system/components/app_card.dart';
import 'package:matchcoach_mobile/design_system/components/app_snackbar.dart';
import 'package:matchcoach_mobile/design_system/components/app_text_field.dart';
import 'package:matchcoach_mobile/design_system/components/empty_state.dart';
import 'package:matchcoach_mobile/design_system/components/error_state.dart';
import 'package:matchcoach_mobile/design_system/components/skeleton_loader.dart';
import 'package:matchcoach_mobile/design_system/components/status_chip.dart';
import 'package:matchcoach_mobile/design_system/theme/app_theme.dart';
import 'package:matchcoach_mobile/design_system/tokens/app_spacing.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      directories: [
        WidgetbookComponent(name: 'Button', useCases: [
          for (final v in AppButtonVariant.values)
            WidgetbookUseCase(
              name: v.name,
              builder: (context) => Center(
                child: AppButton(label: v.name, variant: v, onPressed: () {}),
              ),
            ),
          WidgetbookUseCase(
            name: 'loading',
            builder: (context) => Center(
              child: AppButton(label: 'Caricamento', isLoading: true, onPressed: () {}),
            ),
          ),
        ]),
        WidgetbookComponent(name: 'TextField', useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (context) => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: AppTextField(labelText: 'Email', hintText: 'nome@esempio.it'),
            ),
          ),
          WidgetbookUseCase(
            name: 'error',
            builder: (context) => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: AppTextField(labelText: 'Email', errorText: 'Email non valida'),
            ),
          ),
        ]),
        WidgetbookComponent(name: 'Card', useCases: [
          WidgetbookUseCase(
            name: 'low',
            builder: (context) => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: AppCard(child: Text('Contenuto card')),
            ),
          ),
          WidgetbookUseCase(
            name: 'high',
            builder: (context) => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: AppCard(elevation: AppCardElevation.high, child: Text('Contenuto card')),
            ),
          ),
        ]),
        WidgetbookComponent(name: 'StatusChip', useCases: [
          for (final s in Status.values)
            WidgetbookUseCase(
              name: s.name,
              builder: (context) => Center(child: StatusChip(status: s)),
            ),
        ]),
        WidgetbookComponent(name: 'AiBadge', useCases: [
          WidgetbookUseCase(name: 'default', builder: (context) => const Center(child: AiBadge())),
        ]),
        WidgetbookComponent(name: 'EmptyState', useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (context) => const EmptyState(
              title: 'Nessuno schema salvato',
              description: 'Crea il tuo primo schema dalla lavagna.',
            ),
          ),
        ]),
        WidgetbookComponent(name: 'ErrorState', useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (context) => ErrorState(
              description: 'Controlla la connessione e riprova.',
              retryLabel: 'Riprova',
              onRetry: () {},
            ),
          ),
        ]),
        WidgetbookComponent(name: 'SkeletonLoader', useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (context) => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ShimmerSkeleton(child: SkeletonLoader(height: 48)),
            ),
          ),
        ]),
        WidgetbookComponent(name: 'Feedback', useCases: [
          WidgetbookUseCase(
            name: 'snackbar',
            builder: (context) => Center(
              child: AppButton(
                label: 'Mostra snackbar',
                onPressed: () => AppSnackbar.show(context, 'Schema salvato', variant: AppSnackbarVariant.success),
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'bottom sheet',
            builder: (context) => Center(
              child: AppButton(
                label: 'Apri sheet',
                onPressed: () => AppBottomSheet.show(
                  context,
                  title: 'Squadra',
                  builder: (context) => const Text('Contenuto del bottom sheet'),
                ),
              ),
            ),
          ),
        ]),
      ],
    );
  }
}
