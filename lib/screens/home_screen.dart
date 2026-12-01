import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../providers/diary_controller.dart';
import '../repositories/diary_repository.dart';
import '../services/backup_service.dart';
import '../theme/app_theme.dart';
import '../widgets/archive_tab.dart';
import '../widgets/create_entry_sheet.dart';
import '../widgets/diary_entry_card.dart';
import '../widgets/monthly_calendar_sheet.dart';
import '../widgets/photo_viewer_screen.dart';
import '../widgets/settings_tab.dart';
import '../widgets/spoiler_text.dart';
import '../widgets/voice_pill.dart';
import '../widgets/week_calendar_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenModelManager;
  final VoidCallback? onDonateTap;

  const HomeScreen({
    super.key,
    required this.onOpenModelManager,
    this.onDonateTap,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  String? _selectedDate;
  final _archiveController = TextEditingController();

  @override
  void dispose() {
    _archiveController.dispose();
    super.dispose();
  }

  void _openPhotoViewer(List<String> paths, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PhotoViewerScreen(
          photoPaths: paths,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _openMonthlyCalendar(Set<String> datesWithEntries) {
    final p = context.palette;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => MonthlyCalendarSheet(
        selectedDate: _selectedDate,
        datesWithEntries: datesWithEntries,
        onSelectDate: (date) {
          setState(() {
            _selectedDate = date;
            _currentIndex = 0;
          });
        },
      ),
    );
  }

  void _showCreateEntrySheet({bool autoStartDictation = false}) {
    final p = context.palette;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CreateEntrySheet(
        autoStartDictation: autoStartDictation,
        initialDate: _selectedDate,
      ),
    );
  }

  Future<bool> _confirmAndDeleteEntry(DiaryEntry entry) async {
    final p = context.palette;
    final s = S(ref.read(appLanguageProvider));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.cardBorder),
        ),
        title: Text(
          s.deleteTitle,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          s.deleteConfirm(entry.date),
          style: TextStyle(color: p.textSecondary, fontSize: 14, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel, style: TextStyle(color: p.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: p.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(diaryControllerProvider.notifier).deleteEntry(entry.id);
      return true;
    }
    return false;
  }

  Future<void> _openEntryById(String entryId) async {
    final repo = ref.read(diaryRepositoryProvider);
    final entry = await repo.getById(entryId);
    if (!mounted || entry == null) return;

    final p = context.palette;
    final s = S(ref.read(appLanguageProvider));
    final answersMap = entry.followUpAnswers;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.4,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.formatHumanDate(entry.date),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (entry.mood != null && entry.mood!.isNotEmpty)
                    DiaryMoodBadge(mood: entry.mood!),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: s.deleteEntry,
                    onPressed: () async {
                      final deleted = await _confirmAndDeleteEntry(entry);
                      if (deleted && ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                    },
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: p.danger,
                      size: 21,
                    ),
                  ),
                ],
              ),
              if (entry.photoPaths.isNotEmpty) ...[
                const SizedBox(height: 16),
                BentoPhotoGrid(
                  photoPaths: entry.photoPaths,
                  onPhotoTap: _openPhotoViewer,
                ),
              ],
              const SizedBox(height: 16),
              SpoilerText(
                entry.bodyText,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 15.5,
                  height: 1.55,
                ),
              ),
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.tags.map((t) => DiaryTagPill(tag: t)).toList(),
                ),
              ],
              if (entry.followUpQuestions.isNotEmpty) ...[
                const SizedBox(height: 18),
                ...entry.followUpQuestions.map((q) {
                  final answers = answersMap[q.trim()] ?? const [];
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.questionBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.questionBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.reply_rounded,
                              color: p.questionIcon,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                q,
                                style: TextStyle(
                                  color: p.questionText,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (answers.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...answers.map(
                            (ans) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: SpoilerText(
                                ans,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showFollowUpDialog(DiaryEntry entry, String question) {
    final answerCtrl = TextEditingController();
    final p = context.palette;
    final s = S(ref.read(appLanguageProvider));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.cardBorder),
        ),
        title: Text(
          question,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              controller: answerCtrl,
              autofocus: true,
              maxLines: 4,
              style: TextStyle(color: p.textPrimary, fontSize: 14.5),
              decoration: InputDecoration(
                hintText: s.answerHint,
                hintStyle: TextStyle(color: p.textSecondary),
                filled: true,
                fillColor: p.inputFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: p.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: p.accentCoral),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () => wrapSelectionWithSpoiler(answerCtrl),
              icon: Icon(Icons.visibility_off_outlined,
                  size: 16, color: p.textSecondary),
              label: Text(
                s.hideTextBtn,
                style: TextStyle(color: p.textSecondary, fontSize: 12.5),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel, style: TextStyle(color: p.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final ans = answerCtrl.text.trim();
              if (ans.isEmpty) return;
              Navigator.pop(ctx);
              ref.read(diaryControllerProvider.notifier).answerFollowUp(
                    entryId: entry.id,
                    question: question,
                    answerText: ans,
                  );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: p.accentCoral,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(s.appendBtn),
          ),
        ],
      ),
    );
  }

  void _submitArchiveQuestion() {
    final q = _archiveController.text.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    ref.read(diaryControllerProvider.notifier).askArchive(question: q);
  }

  Future<void> _exportBackup() async {
    try {
      final service = BackupService(ref.read(diaryRepositoryProvider));
      await service.exportAndShareBackup();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка экспорта: $e')),
      );
    }
  }

  Future<void> _restoreBackup() async {
    try {
      final service = BackupService(ref.read(diaryRepositoryProvider));
      final ok = await service.pickAndRestoreBackup();
      if (ok && mounted) {
        await ref.read(diaryControllerProvider.notifier).loadFeed();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Дневник успешно восстановлен из бэкапа!'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка восстановления: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = ref.s;
    final state = ref.watch(diaryControllerProvider);
    final llm = ref.watch(localLlmServiceProvider);

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: p.scaffoldBg,
        elevation: 0,
        titleSpacing: 18,
        title: Text(
          _currentIndex == 0
              ? s.tabDiary
              : _currentIndex == 1
                  ? s.tabArchive
                  : s.tabSettings,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        actions: [
          if (llm != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: p.offlineBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: p.offlineAccent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, color: p.offlineAccent, size: 8),
                      const SizedBox(width: 6),
                      Text(
                        'Offline AI',
                        style: TextStyle(
                          color: p.offlineAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildFeedTab(state),
          ArchiveTab(
            controller: _archiveController,
            state: state,
            onSubmit: _submitArchiveQuestion,
            onOpenEntry: _openEntryById,
            onDismissAnswer: () =>
                ref.read(diaryControllerProvider.notifier).dismissArchiveAnswer(),
          ),
          SettingsTab(
            llm: llm,
            onOpenModelManager: widget.onOpenModelManager,
            onExportBackup: _exportBackup,
            onRestoreBackup: _restoreBackup,
            onDonateTap: widget.onDonateTap,
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: p.accentCoral.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FloatingActionButton(
                onPressed: () => _showCreateEntrySheet(),
                backgroundColor: p.accentCoral,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const CircleBorder(),
                child: const Icon(Icons.add_rounded, size: 30),
              ),
            )
          : null,
      bottomNavigationBar: _buildFrostedNavBar(
        p,
        state.entries.map((e) => e.date).toSet(),
      ),
    );
  }

  Widget _buildFeedTab(DiaryState state) {
    final p = context.palette;
    final s = ref.s;
    final datesWithEntries = state.entries.map((e) => e.date).toSet();
    final filteredEntries = _selectedDate == null
        ? state.entries
        : state.entries.where((e) => e.date == _selectedDate).toList();

    return Column(
      children: [
        const SizedBox(height: 4),
        WeekCalendarBar(
          selectedDate: _selectedDate,
          datesWithEntries: datesWithEntries,
          onSelectDate: (d) => setState(() => _selectedDate = d),
        ),
        const SizedBox(height: 14),
        VoicePill(
          onTap: () => _showCreateEntrySheet(autoStartDictation: true),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: state.isLoadingFeed
              ? Center(
                  child: CircularProgressIndicator(color: p.accentCoral),
                )
              : filteredEntries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedDate == null
                                  ? s.emptyFeed
                                  : s.emptyForDate(_selectedDate!),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                            if (_selectedDate != null) ...[
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () =>
                                    setState(() => _selectedDate = null),
                                child: Text(
                                  s.showAllFeed,
                                  style: TextStyle(
                                    color: p.accentCoral,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                      itemCount: filteredEntries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (ctx, index) {
                        final entry = filteredEntries[index];
                        final isAnalyzing =
                            state.analyzingEntryIds.contains(entry.id);
                        return DiaryEntryCard(
                          entry: entry,
                          isAnalyzing: isAnalyzing,
                          onTap: () => _openEntryById(entry.id),
                          onDelete: () => _confirmAndDeleteEntry(entry),
                          onPhotoTap: _openPhotoViewer,
                          onQuestionTap: _showFollowUpDialog,
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildFrostedNavBar(AppPalette p, Set<String> datesWithEntries) {
    final s = ref.s;
    return Container(
      decoration: BoxDecoration(
        color: p.cardSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: p.cardBorder)),
        boxShadow: [
          BoxShadow(
            color: p.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: _navItem(
                  p,
                  active: _currentIndex == 0,
                  icon: Icons.book_outlined,
                  activeIcon: Icons.book_rounded,
                  label: s.tabFeed,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
              ),
              Expanded(
                child: _navItem(
                  p,
                  active: _selectedDate != null && _currentIndex == 0,
                  icon: Icons.calendar_month_outlined,
                  activeIcon: Icons.calendar_month_rounded,
                  label: s.tabCalendar,
                  onTap: () => _openMonthlyCalendar(datesWithEntries),
                ),
              ),
              Expanded(
                child: _navItem(
                  p,
                  active: _currentIndex == 1,
                  icon: Icons.auto_awesome_outlined,
                  activeIcon: Icons.auto_awesome_rounded,
                  label: s.tabArchive,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
              ),
              Expanded(
                child: _navItem(
                  p,
                  active: _currentIndex == 2,
                  icon: Icons.tune_outlined,
                  activeIcon: Icons.tune_rounded,
                  label: s.tabSettings,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    AppPalette p, {
    required bool active,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required VoidCallback onTap,
  }) {
    final color = active ? p.accentCoral : p.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, color: color, size: 23),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
