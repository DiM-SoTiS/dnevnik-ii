import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// Прокручиваемая по неделям горизонтальная полоса календаря (Пн–Вс).
/// Свайп влево/вправо листает недели; повторный тап на активный день сбрасывает фильтр.
class WeekCalendarBar extends ConsumerStatefulWidget {
  final String? selectedDate;
  final Set<String> datesWithEntries;
  final ValueChanged<String?> onSelectDate;

  const WeekCalendarBar({
    super.key,
    required this.selectedDate,
    required this.datesWithEntries,
    required this.onSelectDate,
  });

  @override
  ConsumerState<WeekCalendarBar> createState() => _WeekCalendarBarState();
}

class _WeekCalendarBarState extends ConsumerState<WeekCalendarBar> {
  static const int _totalWeeks = 520; // ~10 лет истории
  static const int _todayWeekIndex = _totalWeeks - 1;

  late final PageController _pageController;
  late final DateTime _currentMonday;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    _pageController = PageController(
      initialPage: _weekIndexForDate(widget.selectedDate) ?? _todayWeekIndex,
    );
  }

  @override
  void didUpdateWidget(covariant WeekCalendarBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate &&
        widget.selectedDate != null) {
      final target = _weekIndexForDate(widget.selectedDate);
      if (target != null && _pageController.hasClients) {
        final current = _pageController.page?.round();
        if (current != target) {
          _pageController.animateToPage(
            target,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int? _weekIndexForDate(String? iso) {
    if (iso == null) return null;
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return null;
    final monday = DateTime(parsed.year, parsed.month, parsed.day)
        .subtract(Duration(days: parsed.weekday - 1));
    final diffWeeks = monday.difference(_currentMonday).inDays ~/ 7;
    final idx = _todayWeekIndex + diffWeeks;
    if (idx < 0 || idx >= _totalWeeks) return null;
    return idx;
  }

  String _isoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final weekdays = ref.s.weekdays;
    final todayIso = _isoDate(DateTime.now());

    return SizedBox(
      height: 68,
      child: PageView.builder(
        controller: _pageController,
        itemCount: _totalWeeks,
        itemBuilder: (context, pageIndex) {
          final weekOffset = pageIndex - _todayWeekIndex;
          final weekMonday = _currentMonday.add(Duration(days: weekOffset * 7));
          final days =
              List.generate(7, (i) => weekMonday.add(Duration(days: i)));

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                final day = days[index];
                final iso = _isoDate(day);
                final isSelected = widget.selectedDate == iso;
                final isToday = iso == todayIso;
                final hasEntry = widget.datesWithEntries.contains(iso);
                final highlight =
                    isSelected || (widget.selectedDate == null && isToday);

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (isSelected) {
                        widget.onSelectDate(null);
                      } else {
                        widget.onSelectDate(iso);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: highlight ? p.accentCoral : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: highlight
                            ? [
                                BoxShadow(
                                  color: p.accentCoral.withValues(alpha: 0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            weekdays[index],
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: highlight
                                  ? Colors.white.withValues(alpha: 0.9)
                                  : p.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${day.day}',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: highlight ? Colors.white : p.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasEntry
                                  ? (highlight
                                      ? Colors.white.withValues(alpha: 0.9)
                                      : p.accentCoral)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
