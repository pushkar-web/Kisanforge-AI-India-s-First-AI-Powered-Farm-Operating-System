/// KisanForge AI - Crop Calendar Screen
/// AI-powered crop lifecycle scheduling

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/crop_event.dart';

/// Calendar state provider
final calendarProvider = StateNotifierProvider<CalendarNotifier, CalendarState>((ref) {
  return CalendarNotifier();
});

class CalendarState {
  final bool isLoading;
  final DateTime selectedDate;
  final DateTime focusedMonth;
  final List<CropEvent> events;
  final String? selectedFarmId;

  const CalendarState({
    this.isLoading = false,
    required this.selectedDate,
    required this.focusedMonth,
    this.events = const [],
    this.selectedFarmId,
  });

  CalendarState copyWith({
    bool? isLoading,
    DateTime? selectedDate,
    DateTime? focusedMonth,
    List<CropEvent>? events,
    String? selectedFarmId,
  }) {
    return CalendarState(
      isLoading: isLoading ?? this.isLoading,
      selectedDate: selectedDate ?? this.selectedDate,
      focusedMonth: focusedMonth ?? this.focusedMonth,
      events: events ?? this.events,
      selectedFarmId: selectedFarmId ?? this.selectedFarmId,
    );
  }

  List<CropEvent> get eventsForSelectedDate {
    return events.where((e) =>
        e.scheduledDate.year == selectedDate.year &&
        e.scheduledDate.month == selectedDate.month &&
        e.scheduledDate.day == selectedDate.day).toList();
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  CalendarNotifier()
      : super(CalendarState(
          selectedDate: DateTime.now(),
          focusedMonth: DateTime.now(),
        )) {
    loadEvents();
  }

  final _uuid = const Uuid();

  Future<void> loadEvents() async {
    state = state.copyWith(isLoading: true);
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    final mockEvents = _generateMockEvents();
    
    state = state.copyWith(
      isLoading: false,
      events: mockEvents,
    );
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void changeFocusedMonth(DateTime month) {
    state = state.copyWith(focusedMonth: month);
  }

  Future<void> addEvent(CropEvent event) async {
    state = state.copyWith(events: [...state.events, event]);
  }

  Future<void> completeEvent(String eventId) async {
    final events = state.events.map((e) {
      if (e.id == eventId) {
        return e.copyWith(
          status: CropEventStatus.completed,
          completedDate: DateTime.now(),
        );
      }
      return e;
    }).toList();
    
    state = state.copyWith(events: events);
  }

  List<CropEvent> _generateMockEvents() {
    final now = DateTime.now();
    return [
      CropEvent(
        id: _uuid.v4(),
        farmId: 'farm1',
        cropName: 'Cotton',
        eventType: CropEventType.irrigation,
        title: 'Irrigation - Cotton Field',
        description: 'Time for scheduled irrigation',
        scheduledDate: now,
        priority: CropEventPriority.high,
        isAiGenerated: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      CropEvent(
        id: _uuid.v4(),
        farmId: 'farm1',
        cropName: 'Soybean',
        eventType: CropEventType.fertilizing,
        title: 'Apply DAP Fertilizer',
        description: 'Second dose of fertilizer',
        scheduledDate: now,
        priority: CropEventPriority.medium,
        estimatedCost: 2500,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      CropEvent(
        id: _uuid.v4(),
        farmId: 'farm1',
        cropName: 'Cotton',
        eventType: CropEventType.pesticide,
        title: 'Pink Bollworm Spray',
        description: 'Apply recommended pesticide for bollworm control',
        scheduledDate: now.add(const Duration(days: 2)),
        priority: CropEventPriority.critical,
        isAiGenerated: true,
        estimatedCost: 3200,
        createdAt: now,
      ),
      CropEvent(
        id: _uuid.v4(),
        farmId: 'farm1',
        cropName: 'Tomato',
        eventType: CropEventType.harvesting,
        title: 'Tomato Harvest',
        description: 'Ready for first harvest',
        scheduledDate: now.add(const Duration(days: 5)),
        priority: CropEventPriority.high,
        createdAt: now,
      ),
      CropEvent(
        id: _uuid.v4(),
        farmId: 'farm1',
        cropName: 'Soybean',
        eventType: CropEventType.weeding,
        title: 'Manual Weeding',
        description: 'Remove weeds from soybean field',
        scheduledDate: now.subtract(const Duration(days: 1)),
        status: CropEventStatus.completed,
        completedDate: now.subtract(const Duration(days: 1)),
        priority: CropEventPriority.medium,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }
}

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryGreen,
                      AppTheme.primaryGreen.withGreen(180),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Crop Calendar',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'पीक दिनदर्शिका',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Calendar Widget
          SliverToBoxAdapter(
            child: _buildCalendarWidget(context, ref, state),
          ),

          // Events Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, MMMM d').format(state.selectedDate),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.slate800,
                        ),
                      ),
                      Text(
                        '${state.eventsForSelectedDate.length} tasks scheduled',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.slate500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 16, color: AppTheme.primaryGreen),
                        const SizedBox(width: 4),
                        Text(
                          'AI Generated',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Events List
          if (state.eventsForSelectedDate.isEmpty)
            SliverToBoxAdapter(
              child: _buildEmptyState(),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final event = state.eventsForSelectedDate[index];
                  return _buildEventCard(context, ref, event);
                },
                childCount: state.eventsForSelectedDate.length,
              ),
            ),

          // Upcoming Tasks
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppTheme.harvestGold,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Upcoming This Week',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.slate800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final upcomingEvents = state.events
                    .where((e) =>
                        e.scheduledDate.isAfter(state.selectedDate) &&
                        e.scheduledDate.isBefore(
                            state.selectedDate.add(const Duration(days: 7))) &&
                        e.status != CropEventStatus.completed)
                    .toList();
                if (index >= upcomingEvents.length) return null;
                return _buildEventCard(context, ref, upcomingEvents[index], compact: true);
              },
              childCount: 5,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddEventSheet(context, ref);
        },
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Task',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildCalendarWidget(BuildContext context, WidgetRef ref, CalendarState state) {
    final firstDay = DateTime(state.focusedMonth.year, state.focusedMonth.month, 1);
    final daysInMonth = DateTime(state.focusedMonth.year, state.focusedMonth.month + 1, 0).day;
    final firstWeekday = firstDay.weekday;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month Navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  ref.read(calendarProvider.notifier).changeFocusedMonth(
                    DateTime(state.focusedMonth.year, state.focusedMonth.month - 1),
                  );
                },
                icon: Icon(Icons.chevron_left, color: AppTheme.slate700),
              ),
              Text(
                DateFormat('MMMM yyyy').format(state.focusedMonth),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.slate800,
                ),
              ),
              IconButton(
                onPressed: () {
                  ref.read(calendarProvider.notifier).changeFocusedMonth(
                    DateTime(state.focusedMonth.year, state.focusedMonth.month + 1),
                  );
                },
                icon: Icon(Icons.chevron_right, color: AppTheme.slate700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Weekday Headers
          Row(
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.slate500,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          // Calendar Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: 42,
            itemBuilder: (context, index) {
              final dayOffset = index - (firstWeekday % 7);
              if (dayOffset < 0 || dayOffset >= daysInMonth) {
                return const SizedBox();
              }
              
              final day = dayOffset + 1;
              final date = DateTime(state.focusedMonth.year, state.focusedMonth.month, day);
              final isSelected = date.year == state.selectedDate.year &&
                  date.month == state.selectedDate.month &&
                  date.day == state.selectedDate.day;
              final isToday = date.year == DateTime.now().year &&
                  date.month == DateTime.now().month &&
                  date.day == DateTime.now().day;
              final hasEvents = state.events.any((e) =>
                  e.scheduledDate.year == date.year &&
                  e.scheduledDate.month == date.month &&
                  e.scheduledDate.day == date.day);

              return GestureDetector(
                onTap: () => ref.read(calendarProvider.notifier).selectDate(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryGreen
                        : (isToday ? AppTheme.primaryGreen.withOpacity(0.1) : null),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontWeight: isSelected || isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : (isToday ? AppTheme.primaryGreen : AppTheme.slate700),
                        ),
                      ),
                      if (hasEvents)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : AppTheme.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, WidgetRef ref, CropEvent event,
      {bool compact = false}) {
    final isCompleted = event.status == CropEventStatus.completed;
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: compact ? 4 : 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: event.priority == CropEventPriority.critical
            ? Border.all(color: Colors.red.withOpacity(0.3), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Event Type Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getEventColor(event.eventType).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                event.eventType.icon,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Event Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: isCompleted ? AppTheme.slate400 : AppTheme.slate800,
                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    if (event.isAiGenerated)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'AI',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      event.cropName,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.slate500,
                      ),
                    ),
                    if (!compact && event.estimatedCost != null) ...[
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 3,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppTheme.slate400,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        '₹${event.estimatedCost!.round()}',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Complete Button
          if (!isCompleted)
            GestureDetector(
              onTap: () {
                ref.read(calendarProvider.notifier).completeEvent(event.id);
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: AppTheme.primaryGreen,
                  size: 20,
                ),
              ),
            )
          else
            Icon(
              Icons.check_circle,
              color: AppTheme.primaryGreen,
              size: 28,
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_available_rounded,
              size: 40,
              color: AppTheme.primaryGreen.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks for this day',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.slate700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to add a new task',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.slate500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getEventColor(CropEventType type) {
    switch (type) {
      case CropEventType.irrigation:
        return Colors.blue;
      case CropEventType.fertilizing:
        return Colors.green;
      case CropEventType.pesticide:
        return Colors.orange;
      case CropEventType.harvesting:
        return Colors.amber;
      case CropEventType.sowing:
        return AppTheme.primaryGreen;
      case CropEventType.weeding:
        return Colors.teal;
      default:
        return AppTheme.slate600;
    }
  }

  void _showAddEventSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.slate300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Add New Task',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.slate800,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  'Task creation form coming soon!',
                  style: TextStyle(color: AppTheme.slate500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
