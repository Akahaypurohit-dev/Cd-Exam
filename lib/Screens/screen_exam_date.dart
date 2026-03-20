import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class ScreenExamDate extends ConsumerStatefulWidget {
  const ScreenExamDate({super.key});

  @override
  ConsumerState<ScreenExamDate> createState() => _ScreenExamDateState();
}

class _ScreenExamDateState extends ConsumerState<ScreenExamDate> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  final List<String> _weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun'
  ];

  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDay = DateTime(now.year, now.month, 1);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  void _onDaySelected(DateTime day) {
    setState(() {
      _selectedDay = day;
    });
    ref.read(settingsProvider.notifier).setExamDate(day.toIso8601String());
  }

  void _changeMonth(int offset) {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + offset, 1);
    });
  }

  Future<void> _showMonthYearPicker() async {
    // Set up initial indices for scroll pickers
    int selectedMonthIndex = _focusedDay.month - 1;
    int selectedYearIndex = _focusedDay.year - 2020;
    int selectedDayIndex = _selectedDay?.day ?? DateTime.now().day;
    selectedDayIndex = selectedDayIndex - 1; // Convert to 0-indexed

    final result = await showDialog<Map<String, int>>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Calculate days in currently selected month/year
            int getDaysInSelectedMonth() {
              final year = 2020 + selectedYearIndex;
              final month = selectedMonthIndex + 1;
              return DateTime(year, month + 1, 0).day;
            }

            // Ensure selected day is valid for current month
            final maxDays = getDaysInSelectedMonth();
            if (selectedDayIndex >= maxDays) {
              selectedDayIndex = maxDays - 1;
            }

            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 360,
                height: 380,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Header with Cancel and Done buttons
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: const Color(0xFF4A4A4A),
                              ),
                            ),
                          ),
                          Text(
                            'Select Date',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF002147),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, {
                                'month': selectedMonthIndex,
                                'day': selectedDayIndex,
                                'year': selectedYearIndex,
                              });
                            },
                            child: Text(
                              'Done',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1A6CE8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scroll Pickers
                    Expanded(
                      child: Row(
                        children: [
                          // Month Picker
                          Expanded(
                            flex: 3,
                            child: Stack(
                              children: [
                                // Selection highlight
                                Center(
                                  child: Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1A6CE8)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                // Month scroll wheel
                                ListWheelScrollView.useDelegate(
                                  controller: FixedExtentScrollController(
                                      initialItem: selectedMonthIndex),
                                  itemExtent: 50,
                                  perspective: 0.003,
                                  diameterRatio: 1.5,
                                  physics: const FixedExtentScrollPhysics(),
                                  onSelectedItemChanged: (index) {
                                    setModalState(() {
                                      selectedMonthIndex = index;
                                    });
                                  },
                                  childDelegate: ListWheelChildBuilderDelegate(
                                    childCount: 12,
                                    builder: (context, index) {
                                      final isSelected =
                                          index == selectedMonthIndex;
                                      return Center(
                                        child: Text(
                                          _months[index],
                                          style: GoogleFonts.poppins(
                                            fontSize: isSelected ? 18 : 15,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: isSelected
                                                ? const Color(0xFF002147)
                                                : const Color(0xFF4A4A4A)
                                                    .withOpacity(0.5),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Divider
                          Container(
                            width: 1,
                            height: 200,
                            color: Colors.grey.shade300,
                          ),

                          // Day Picker
                          Expanded(
                            flex: 2,
                            child: Stack(
                              children: [
                                // Selection highlight
                                Center(
                                  child: Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1A6CE8)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                // Day scroll wheel
                                ListWheelScrollView.useDelegate(
                                  key: ValueKey(
                                      'day_$selectedMonthIndex$selectedYearIndex'),
                                  controller: FixedExtentScrollController(
                                      initialItem: selectedDayIndex),
                                  itemExtent: 50,
                                  perspective: 0.003,
                                  diameterRatio: 1.5,
                                  physics: const FixedExtentScrollPhysics(),
                                  onSelectedItemChanged: (index) {
                                    setModalState(() {
                                      selectedDayIndex = index;
                                    });
                                  },
                                  childDelegate: ListWheelChildBuilderDelegate(
                                    childCount: maxDays,
                                    builder: (context, index) {
                                      final day = index + 1;
                                      final isSelected =
                                          index == selectedDayIndex;
                                      return Center(
                                        child: Text(
                                          '$day',
                                          style: GoogleFonts.poppins(
                                            fontSize: isSelected ? 20 : 16,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: isSelected
                                                ? const Color(0xFF002147)
                                                : const Color(0xFF4A4A4A)
                                                    .withOpacity(0.5),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Divider
                          Container(
                            width: 1,
                            height: 200,
                            color: Colors.grey.shade300,
                          ),

                          // Year Picker
                          Expanded(
                            flex: 2,
                            child: Stack(
                              children: [
                                // Selection highlight
                                Center(
                                  child: Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1A6CE8)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                // Year scroll wheel
                                ListWheelScrollView.useDelegate(
                                  controller: FixedExtentScrollController(
                                      initialItem: selectedYearIndex),
                                  itemExtent: 50,
                                  perspective: 0.003,
                                  diameterRatio: 1.5,
                                  physics: const FixedExtentScrollPhysics(),
                                  onSelectedItemChanged: (index) {
                                    setModalState(() {
                                      selectedYearIndex = index;
                                    });
                                  },
                                  childDelegate: ListWheelChildBuilderDelegate(
                                    childCount: 11, // 2020 to 2030 (11 years)
                                    builder: (context, index) {
                                      final year = 2020 + index;
                                      final isSelected =
                                          index == selectedYearIndex;
                                      return Center(
                                        child: Text(
                                          '$year',
                                          style: GoogleFonts.poppins(
                                            fontSize: isSelected ? 20 : 16,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: isSelected
                                                ? const Color(0xFF002147)
                                                : const Color(0xFF4A4A4A)
                                                    .withOpacity(0.5),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      final newMonth = result['month']! + 1; // Convert back to 1-indexed
      final newDay = result['day']! + 1; // Convert back to 1-indexed
      final newYear = 2020 + result['year']!;

      setState(() {
        _focusedDay = DateTime(newYear, newMonth, 1);
        _selectedDay = DateTime(newYear, newMonth, newDay);
      });
      ref
          .read(settingsProvider.notifier)
          .setExamDate(_selectedDay!.toIso8601String());
    }
  }

  int _daysInMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0).day;
  }

  int _firstDayOffset(DateTime date) {
    // 1 = Mon, 7 = Sun. We want 0-based index for grid starting Mon.
    // DateTime.weekday returns 1 for Mon.
    // So if 1st is Mon (1), offset is 0.
    return DateTime(date.year, date.month, 1).weekday - 1;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Title
          Text(
            'Exam Date',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF002147),
            ),
          ),
          const SizedBox(height: 8),
          // Subtitle
          Text(
            'When is your PMI CAPM scheduled?',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF4A4A4A),
            ),
          ),
          const SizedBox(height: 32),

          // Calendar Card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Month Navigation Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon:
                          const Icon(Icons.chevron_left, color: Colors.black54),
                      onPressed: () => _changeMonth(-1),
                    ),
                    GestureDetector(
                      onTap: _showMonthYearPicker,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          Text(
                            '${_months[_focusedDay.month - 1]} ${_focusedDay.year}',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF002147),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down,
                              color: Color(0xFF1A6CE8), size: 24),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right,
                          color: Colors.black54),
                      onPressed: () => _changeMonth(1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Weekday Headers
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _weekDays
                      .map((day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF4A4A4A),
                                ),
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),

                // Days Grid
                _buildCalendarGrid(),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final int daysInCurrentMonth = _daysInMonth(_focusedDay);
    final int firstWeekdayOffset = _firstDayOffset(_focusedDay);
    final int totalCells =
        ((daysInCurrentMonth + firstWeekdayOffset) / 7).ceil() * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        if (index < firstWeekdayOffset ||
            index >= firstWeekdayOffset + daysInCurrentMonth) {
          // Empty cells or next/prev month days
          if (index < firstWeekdayOffset) {
            // Previous month days
            final prevMonthDate =
                DateTime(_focusedDay.year, _focusedDay.month, 0);
            final dayNum = prevMonthDate.day - (firstWeekdayOffset - index - 1);
            return Center(
              child: Text(
                '$dayNum',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.withOpacity(0.3),
                ),
              ),
            );
          } else {
            // Next month days
            final dayNum =
                index - (firstWeekdayOffset + daysInCurrentMonth) + 1;
            return Center(
              child: Text(
                '$dayNum',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.withOpacity(0.3),
                ),
              ),
            );
          }
        }

        final int day = index - firstWeekdayOffset + 1;
        final DateTime date =
            DateTime(_focusedDay.year, _focusedDay.month, day);
        final bool isSelected = _selectedDay != null &&
            date.year == _selectedDay!.year &&
            date.month == _selectedDay!.month &&
            date.day == _selectedDay!.day;

        // Check if day is today
        final DateTime now = DateTime.now();
        final bool isToday = date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;

        return GestureDetector(
          onTap: () => _onDaySelected(date),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF1A6CE8) : Colors.transparent,
              border: isToday && !isSelected
                  ? Border.all(color: const Color(0xFF1A6CE8), width: 1.5)
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$day',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: (isSelected || isToday)
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: isSelected
                      ? Colors.white
                      : (isToday
                          ? const Color(0xFF1A6CE8)
                          : const Color(0xFF002147)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
