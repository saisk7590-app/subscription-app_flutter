import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/gradient_header.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  String _fmtDate(String d) {
    final dt = DateTime.parse(d);
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }

  String _daysText(int days) {
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return 'in $days days';
  }

  @override
  Widget build(BuildContext context) {
    final all = subscriptions
        .where((s) => s.reminderEnabled && s.daysUntilDue > 0)
        .map((s) => s)
        .toList()
      ..sort((a, b) => a.daysUntilDue.compareTo(b.daysUntilDue));

    final urgent = all.where((r) => r.daysUntilDue <= 3).toList();
    final upcoming = all.where((r) => r.daysUntilDue > 3).toList();
    final total = all.fold(0.0, (s, r) => s + r.price);

    return Column(children: [
      GradientHeader(title: 'Subscriptions', subtitle: 'Upcoming reminders'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            // ── Summary badge ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10)
                  ]),
              child: Row(children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(25)),
                  child: const Icon(Icons.notifications_rounded,
                      color: AppTheme.primaryBlue, size: 24),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${all.length}',
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827))),
                  const Text('Active reminders',
                      style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                ]),
              ]),
            ),
            const SizedBox(height: 16),

            // ── Urgent ──
            if (urgent.isNotEmpty) ...[
              Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: Color(0xFFEF4444), size: 18),
                ),
                const SizedBox(width: 8),
                const Text('URGENT',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEF4444),
                        letterSpacing: 1)),
              ]),
              const SizedBox(height: 10),
              ...urgent.map((r) => _UrgentCard(
                  sub: r,
                  daysText: _daysText(r.daysUntilDue),
                  fmtDate: _fmtDate)),
              const SizedBox(height: 16),
            ],

            // ── Upcoming ──
            if (upcoming.isNotEmpty) ...[
              const Text('UPCOMING',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6B7280),
                      letterSpacing: 1)),
              const SizedBox(height: 10),
              ...upcoming.map((r) => _UpcomingCard(
                  sub: r,
                  daysText: _daysText(r.daysUntilDue),
                  fmtDate: _fmtDate)),
              const SizedBox(height: 16),
            ],

            // ── Empty state ──
            if (all.isEmpty)
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        color: Colors.grey[100], shape: BoxShape.circle),
                    child: Icon(Icons.notifications_off_outlined,
                        size: 32, color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 16),
                  const Text('No upcoming reminders',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Color(0xFF111827))),
                  const SizedBox(height: 6),
                  Text('All bills are up to date',
                      style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                ]),
              ),

            // ── Total upcoming gradient card ──
            if (all.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.headerGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Upcoming Payments',
                          style: TextStyle(
                              color: Color(0xFFBFDBFE), fontSize: 13)),
                      const SizedBox(height: 8),
                      Text('₹${total.round()}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text('Next 30 days',
                          style: TextStyle(
                              color: Color(0xFFBFDBFE), fontSize: 13)),
                    ]),
              ),
          ],
        ),
      ),
    ]);
  }
}

class _UrgentCard extends StatelessWidget {
  final Subscription sub;
  final String daysText;
  final String Function(String) fmtDate;
  const _UrgentCard(
      {required this.sub, required this.daysText, required this.fmtDate});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(20),
          border: const Border(
              left: BorderSide(color: Color(0xFFEF4444), width: 4)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
          ],
        ),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(sub.serviceName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Color(0xFF111827))),
                  const SizedBox(height: 4),
                  Text(sub.category,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF6B7280))),
                ])),
            Text('₹${sub.price.round()}',
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB91C1C))),
          ]),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.red[200]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                    color: Color(0xFFEF4444), shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text('Due $daysText',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB91C1C))),
            ]),
            Text(fmtDate(sub.nextDueDate),
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
          ]),
        ]),
      );
}

class _UpcomingCard extends StatelessWidget {
  final Subscription sub;
  final String daysText;
  final String Function(String) fmtDate;
  const _UpcomingCard(
      {required this.sub, required this.daysText, required this.fmtDate});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)
          ],
        ),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(sub.serviceName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Color(0xFF111827))),
                  const SizedBox(height: 4),
                  Text(sub.category,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF6B7280))),
                ])),
            Text('₹${sub.price.round()}',
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827))),
          ]),
          const SizedBox(height: 14),
          Divider(height: 1, color: Colors.grey[100]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                    color: AppTheme.primaryBlue, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text('Due $daysText',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue)),
            ]),
            Text(fmtDate(sub.nextDueDate),
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
          ]),
        ]),
      );
}
