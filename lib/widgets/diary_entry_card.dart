import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../repositories/diary_repository.dart';
import '../theme/app_theme.dart';
import 'spoiler_text.dart';

/// Преобразует ISO-дату `YYYY-MM-DD` в человеческий формат (`30 ноября`).
String formatHumanDate(String isoDate) {
  final parts = isoDate.split('-');
  if (parts.length != 3) return isoDate;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null || month < 1 || month > 12) {
    return isoDate;
  }

  const months = [
    'января',
    'февраля',
    'марта',
    'апреля',
    'мая',
    'июня',
    'июля',
    'августа',
    'сентября',
    'октября',
    'ноября',
    'декабря',
  ];
  final nowYear = DateTime.now().year;
  final base = '$day ${months[month - 1]}';
  return year == nowYear ? base : '$base $year';
}

/// Премиальная карточка записи дневника (Editorial Bento Card).
class DiaryEntryCard extends ConsumerWidget {
  final DiaryEntry entry;
  final bool isAnalyzing;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final void Function(List<String> paths, int index) onPhotoTap;
  final void Function(DiaryEntry entry, String question) onQuestionTap;

  const DiaryEntryCard({
    super.key,
    required this.entry,
    required this.isAnalyzing,
    required this.onTap,
    this.onDelete,
    required this.onPhotoTap,
    required this.onQuestionTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final s = ref.s;
    final answersMap = entry.followUpAnswers;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: p.cardSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isAnalyzing ? p.accentCoral.withValues(alpha: 0.6) : p.cardBorder,
          ),
          boxShadow: p.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(p, s),
            if (entry.photoPaths.isNotEmpty) ...[
              const SizedBox(height: 14),
              BentoPhotoGrid(
                photoPaths: entry.photoPaths,
                onPhotoTap: onPhotoTap,
              ),
            ],
            const SizedBox(height: 14),
            SpoilerText(
              entry.bodyText,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 15,
                height: 1.48,
              ),
            ),
            if (entry.tags.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: entry.tags.map((t) => DiaryTagPill(tag: t)).toList(),
              ),
            ],
            if (entry.followUpQuestions.isNotEmpty) ...[
              const SizedBox(height: 14),
              ...entry.followUpQuestions.map((q) {
                final answers = answersMap[q.trim()] ?? const [];
                return _buildQuestionBlock(p, q, answers);
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppPalette p, S s) {
    return Row(
      children: [
        Expanded(
          child: Text(
            s.formatHumanDate(entry.date),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (isAnalyzing)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.accentCoral,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                s.aiAnalyzing,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: p.accentCoral,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          )
        else if (entry.mood != null && entry.mood!.isNotEmpty)
          DiaryMoodBadge(mood: entry.mood!),
        if (onDelete != null) ...[
          const SizedBox(width: 4),
          SizedBox(
            width: 28,
            height: 28,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.more_vert_rounded,
                size: 19,
                color: p.textSecondary,
              ),
              color: p.cardSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: p.cardBorder),
              ),
              onSelected: (value) {
                if (value == 'delete') onDelete?.call();
              },
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: p.danger),
                      const SizedBox(width: 8),
                      Text(
                        s.deleteEntry,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: p.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuestionBlock(
    AppPalette p,
    String question,
    List<String> answers,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onQuestionTap(entry, question),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: p.questionBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.questionBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.reply_rounded,
                        color: p.questionIcon,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        question,
                        style: TextStyle(
                          color: p.questionText,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                if (answers.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...answers.map(
                    (ans) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.only(left: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: p.accentCoral.withValues(alpha: 0.65),
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: SpoilerText(
                        ans,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13.5,
                          height: 1.42,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DiaryMoodBadge extends StatelessWidget {
  final String mood;

  const DiaryMoodBadge({super.key, required this.mood});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: p.moodBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_rounded, color: p.accentCoral, size: 13),
          const SizedBox(width: 5),
          Text(
            mood,
            style: TextStyle(
              color: p.moodText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class DiaryTagPill extends StatelessWidget {
  final String tag;

  const DiaryTagPill({super.key, required this.tag});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: p.tagBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '#$tag',
        style: TextStyle(
          color: p.tagText,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Бенто-сетка фотографий: 1 широкий, 2 рядом, 3+ (1 сверху + ряд снизу).
/// Поддерживает скрытые фото (размыты до первого нажатия).
class BentoPhotoGrid extends StatefulWidget {
  final List<String> photoPaths;
  final void Function(List<String> paths, int index) onPhotoTap;

  const BentoPhotoGrid({
    super.key,
    required this.photoPaths,
    required this.onPhotoTap,
  });

  @override
  State<BentoPhotoGrid> createState() => _BentoPhotoGridState();
}

class _BentoPhotoGridState extends State<BentoPhotoGrid> {
  final Set<int> _revealedIndexes = {};

  @override
  Widget build(BuildContext context) {
    final photoPaths = widget.photoPaths;
    if (photoPaths.isEmpty) return const SizedBox.shrink();

    if (photoPaths.length == 1) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: _tile(context, 0, radius: 16),
      );
    }

    if (photoPaths.length == 2) {
      return SizedBox(
        height: 150,
        child: Row(
          children: [
            Expanded(child: _tile(context, 0, radius: 14)),
            const SizedBox(width: 8),
            Expanded(child: _tile(context, 1, radius: 14)),
          ],
        ),
      );
    }

    final bottomCount = (photoPaths.length - 1).clamp(2, 3);
    final remaining = photoPaths.length - 1 - bottomCount;

    return Column(
      children: [
        SizedBox(
          height: 145,
          width: double.infinity,
          child: _tile(context, 0, radius: 16),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 92,
          child: Row(
            children: List.generate(bottomCount, (i) {
              final idx = i + 1;
              final isLast = i == bottomCount - 1 && remaining > 0;
              return Expanded(
                flex: (bottomCount == 3 && i == 0) ? 2 : 1,
                child: Padding(
                  padding: EdgeInsets.only(right: i == bottomCount - 1 ? 0 : 8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _tile(context, idx, radius: 14),
                      if (isLast)
                        IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '+$remaining',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, int index, {required double radius}) {
    final p = context.palette;
    final storedPath = widget.photoPaths[index];
    final isHidden =
        isHiddenPhotoPath(storedPath) && !_revealedIndexes.contains(index);

    final image = Image.file(
      File(rawPhotoPath(storedPath)),
      fit: BoxFit.cover,
      cacheWidth: 720,
      errorBuilder: (_, __, ___) => Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: p.textSecondary.withValues(alpha: 0.4),
          size: 26,
        ),
      ),
    );

    return GestureDetector(
      onTap: () {
        if (isHidden) {
          setState(() => _revealedIndexes.add(index));
        } else {
          widget.onPhotoTap(widget.photoPaths, index);
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          color: p.inputFill,
          child: isHidden
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: image,
                    ),
                    Container(
                      color: Colors.black.withValues(alpha: 0.25),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.52),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_off_outlined,
                              color: Colors.white,
                              size: 15,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Скрыто',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : image,
        ),
      ),
    );
  }
}
