import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_colors.dart';
import '../providers/user_provider.dart';
import '../ui/widgets.dart';
import 'drawer/attendance.dart';
import 'drawer/marks.dart';
import 'drawer/time_table.dart';
import 'drawer/datesheet.dart';
import 'drawer/mentor_card.dart';
import 'drawer/feedback.dart';
import 'drawer/academic_document.dart';
import 'drawer/notification.dart';
import 'drawer/profile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Map<String, dynamic> _attendanceSummary = {};
  bool _loadingAttendance = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAttendance());
  }

  Future<void> _loadAttendance() async {
    final user = ref.read(userProvider).valueOrNull;
    if (user == null) return;
    try {
      final semester = user.semester ?? 'sem_6';
      final doc = await FirebaseFirestore.instance
          .collection('courses')
          .doc(user.course ?? '')
          .collection('branches')
          .doc(user.branch ?? '')
          .collection('sections')
          .doc(user.section ?? '')
          .collection('students')
          .doc(user.studentId ?? user.uid)
          .collection('attendance')
          .doc(semester)
          .collection('total')
          .doc('summary')
          .get();

      if (mounted && doc.exists) {
        setState(() { _attendanceSummary = doc.data() ?? {}; });
      }
    } catch (_) {}
    finally { if (mounted) setState(() => _loadingAttendance = false); }
  }

  double get _overallPercent {
    final total   = (_attendanceSummary['total']   as num?)?.toDouble() ?? 0;
    final present = (_attendanceSummary['Physical'] as num?)?.toDouble() ?? 0;
    if (total == 0) return 0;
    return present / total;
  }

  int get _classesNeeded {
    final pct = _overallPercent;
    if (pct >= 0.80) return 0;
    final present = (_attendanceSummary['Physical'] as num?)?.toInt() ?? 0;
    final total   = (_attendanceSummary['total']   as num?)?.toInt()   ?? 0;
    // solve: (present + x) / (total + x) >= 0.80
    if (total == 0) return 0;
    return ((0.80 * total - present) / 0.20).ceil().clamp(0, 999);
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    return userAsync.when(
      loading: () => const Scaffold(backgroundColor: AppColors.bgPrimary, body: LoadingOverlay()),
      error: (_, __) => const Scaffold(backgroundColor: AppColors.bgPrimary, body: Center(child: Text('Error loading profile'))),
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback(
                  (_) => Navigator.pushReplacementNamed(context, '/login'));
          return const SizedBox();
        }
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadAttendance,
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(user),
                  SliverToBoxAdapter(child: _buildAttendanceHero()),
                  SliverToBoxAdapter(child: _buildQuickGrid(context, user)),
                  SliverToBoxAdapter(child: _buildTodaySchedule(user)),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  SliverAppBar _buildAppBar(user) => SliverAppBar(
    backgroundColor: AppColors.bgPrimary,
    floating: true,
    titleSpacing: 16,
    automaticallyImplyLeading: false,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Good morning 👋',
            style: TextStyle(color: AppColors.light, fontSize: 13)),
        Text(user.username,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w500)),
      ],
    ),
    actions: [
      IconButton(
        onPressed: () => Navigator.pushNamed(context, '/notifications'),
        icon: const Icon(Icons.notifications_outlined, color: AppColors.light),
      ),
      GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/profile'),
        child: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: UserAvatar(photoUrl: user.photoUrl, initials: user.initials, radius: 18),
        ),
      ),
    ],
  );

  Widget _buildAttendanceHero() {
    final pct = _overallPercent;
    final pctText = '${(pct * 100).toStringAsFixed(1)}%';
    final needed = _classesNeeded;
    return AccentCard(
      child: _loadingAttendance
          ? const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('OVERALL ATTENDANCE',
                      style: TextStyle(color: Color(0xFF9FE1CB), fontSize: 11, letterSpacing: 0.5)),
                  const SizedBox(height: 6),
                  Text(pctText,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 36, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    needed > 0
                        ? '⚠️  Need $needed more classes to reach 80%'
                        : '✅  Above 80% threshold — you\'re safe!',
                    style: const TextStyle(color: Color(0xFF9FE1CB), fontSize: 12),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/attendance'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('Details →',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickGrid(BuildContext context, user) {
    final items = [
      _QuickItem(Icons.calendar_today_outlined,    'Attendance',  '/attendance'),
      _QuickItem(Icons.bar_chart_rounded,           'Marks',       '/marks'),
      _QuickItem(Icons.event_note_outlined,         'Datesheet',   '/datesheet'),
      _QuickItem(Icons.access_time_outlined,        'Timetable',   '/timetable'),
      _QuickItem(Icons.person_outline_rounded,      'Mentor',      '/mentor'),
      _QuickItem(Icons.folder_outlined,             'Documents',   '/docs'),
      _QuickItem(Icons.chat_bubble_outline_rounded, 'Feedback',    '/feedback'),
      _QuickItem(Icons.settings_outlined,           'Settings',    '/profile'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Quick Access'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.9,
            ),
            itemBuilder: (_, i) {
              final item = items[i];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, item.route),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, color: AppColors.light, size: 24),
                      const SizedBox(height: 6),
                      Text(item.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTodaySchedule(user) {
    // Static sample — replace with Firestore timetable query
    final schedule = [
      _ScheduleItem('Machine Learning', 'Dr. Mehta', '9:00 AM', 'Room 302', true, false),
      _ScheduleItem('Computer Networks', 'Dr. Singh', '11:00 AM', 'Room 204', false, false),
      _ScheduleItem('Software Engg.', 'Prof. Rao', '2:00 PM', 'Room 101', false, true),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel("Today's Schedule"),
        ...schedule.map((s) => _buildScheduleCard(s)),
      ],
    );
  }

  Widget _buildScheduleCard(_ScheduleItem s) => DarkCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: s.isOngoing
                ? AppColors.bgAccent
                : s.isDone
                ? AppColors.border
                : AppColors.warningBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            s.time,
            style: TextStyle(
              color: s.isOngoing
                  ? AppColors.light
                  : s.isDone
                  ? AppColors.textMuted
                  : AppColors.warning,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.subject,
                  style: TextStyle(
                      color: s.isDone
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text('${s.teacher} · ${s.room}',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ),
        StatusChip(
          s.isOngoing
              ? 'Ongoing'
              : s.isDone
              ? 'Done'
              : 'Upcoming',
          status: s.isOngoing
              ? ChipStatus.green
              : s.isDone
              ? ChipStatus.blue
              : ChipStatus.amber,
        ),
      ],
    ),
  );
}

class _QuickItem {
  final IconData icon;
  final String label;
  final String route;
  const _QuickItem(this.icon, this.label, this.route);
}

class _ScheduleItem {
  final String subject, teacher, time, room;
  final bool isOngoing, isDone;
  const _ScheduleItem(
      this.subject, this.teacher, this.time, this.room, this.isOngoing, this.isDone);
}