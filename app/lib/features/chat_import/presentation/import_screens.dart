import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<ImportScreen> createState() => _ImportState();
}

class _ImportState extends ConsumerState<ImportScreen> {
  PlatformFile? file;
  bool busy = false;

  Future<void> choose() async {
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt', 'zip'],
        withData: true,
      );
      if (picked != null && mounted) setState(() => file = picked.files.single);
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    }
  }

  Future<void> analyse() async {
    final selected = file;
    if (selected == null) return;
    if (selected.size > 10 * 1024 * 1024) {
      agToast(context, context.l10n.t('import.tooLarge'));
      return;
    }
    final bytes = selected.bytes;
    if (bytes == null) {
      agToast(context, context.l10n.t('import.failed'));
      return;
    }
    setState(() => busy = true);
    try {
      final job = await ref
          .read(repositoryProvider)
          .importChat(widget.eventId, selected.name, bytes);
      if (mounted) context.push('/events/${widget.eventId}/import/${job.id}');
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('import.title'),
    children: [
      AGCard(
        color: context.colors.primarySoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, key) in [
              'import.step1',
              'import.step2',
              'import.step3',
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AGSpacing.md),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: context.colors.primary,
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(color: context.colors.textOnPrimary),
                      ),
                    ),
                    const SizedBox(width: AGSpacing.md),
                    Expanded(child: Text(context.l10n.t(key))),
                  ],
                ),
              ),
          ],
        ),
      ),
      AGButton(
        label: context.l10n.t('import.choose'),
        secondary: true,
        icon: Icons.upload_file_rounded,
        onPressed: choose,
      ),
      if (file != null)
        AGInfo(
          label: '${file!.name} · ${(file!.size / 1024).round()} KB',
          icon: Icons.description_outlined,
        ),
      Text(
        context.l10n.t('import.privacy'),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      AGButton(
        label: context.l10n.t('import.analyse'),
        loading: busy,
        onPressed: file == null ? null : analyse,
      ),
      if (ref.watch(isDemoProvider))
        AGInfo(
          label: context.l10n.t('import.demo'),
          icon: Icons.science_outlined,
        ),
    ],
  );
}

class ImportReviewScreen extends ConsumerStatefulWidget {
  const ImportReviewScreen({
    super.key,
    required this.eventId,
    required this.jobId,
  });
  final String eventId, jobId;
  @override
  ConsumerState<ImportReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<ImportReviewScreen> {
  late Future<ImportJob> job;
  final selected = <String>{};
  bool seeded = false, busy = false;
  @override
  void initState() {
    super.initState();
    job = ref.read(repositoryProvider).getImportJob(widget.jobId);
  }

  Future<void> confirm(ImportJob value) async {
    setState(() => busy = true);
    try {
      await ref.read(workspaceProvider.notifier).mutate((repo) async {
        await repo.confirmImport(
          widget.eventId,
          widget.jobId,
          selected.toList(),
          {},
          availabilityHints: value.availabilityHints,
        );
        await repo.computeRecommendation(widget.eventId);
      });
      if (mounted) context.go('/events/${widget.eventId}/recommendation');
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('import.review'),
    children: [
      FutureBuilder<ImportJob>(
        future: job,
        builder: (context, snapshot) {
          if (!snapshot.hasData && !snapshot.hasError) {
            return const AGSkeleton();
          }
          if (snapshot.hasError) {
            return AGError(
              error: snapshot.error,
              onRetry: () => setState(
                () => job = ref
                    .read(repositoryProvider)
                    .getImportJob(widget.jobId),
              ),
            );
          }
          final value = snapshot.data!;
          if (!seeded) {
            selected.addAll(value.ideas.map((idea) => idea.id));
            seeded = true;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (ref.watch(isDemoProvider))
                AGInfo(
                  label: context.l10n.t('import.demo'),
                  icon: Icons.science_outlined,
                ),
              AGCard(
                color: context.colors.accentSoft,
                child: Text(
                  context.l10n.t('import.summary', {
                    'messages': '${value.messageCount}',
                    'ideas': '${value.ideas.length}',
                    'hints': '${value.availabilityHints.length}',
                  }),
                ),
              ),
              const SizedBox(height: AGSpacing.xl),
              AGSection(title: context.l10n.t('import.ideas')),
              for (final idea in value.ideas)
                CheckboxListTile(
                  value: selected.contains(idea.id),
                  title: Text(idea.title),
                  subtitle: Text(idea.location),
                  onChanged: (checked) => setState(() {
                    if (checked == true) {
                      selected.add(idea.id);
                    } else {
                      selected.remove(idea.id);
                    }
                  }),
                ),
              if (value.availabilityHints.isNotEmpty) ...[
                const SizedBox(height: AGSpacing.lg),
                AGSection(title: context.l10n.t('import.hints')),
                for (final hint in value.availabilityHints)
                  ListTile(title: Text(hint)),
              ],
              if (value.preferences.isNotEmpty) ...[
                const SizedBox(height: AGSpacing.lg),
                AGSection(title: context.l10n.t('import.preferences')),
                for (final preference in value.preferences)
                  ListTile(title: Text(preference)),
              ],
              if (value.nonResponders.isNotEmpty) ...[
                const SizedBox(height: AGSpacing.lg),
                AGSection(title: context.l10n.t('import.nonResponders')),
                for (final name in value.nonResponders)
                  ListTile(title: Text(name)),
              ],
              const SizedBox(height: AGSpacing.lg),
              Text(
                context.l10n.t('import.private'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AGSpacing.xl),
              AGButton(
                label: context.l10n.t('import.confirm'),
                loading: busy,
                onPressed: () => confirm(value),
              ),
            ],
          );
        },
      ),
    ],
  );
}
