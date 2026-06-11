import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/gradient_header.dart';
import 'service_details_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentYear = now.year;
    const months = [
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
    final headerSub = '${months[now.month - 1]} $currentYear';

    final currentYearData =
        yearlySpendingData.where((d) => d.year == '$currentYear').firstOrNull;
    final prevYearData = yearlySpendingData
        .where((d) => d.year == '${currentYear - 1}')
        .firstOrNull;

    double pctChange = 0;
    if (currentYearData != null &&
        prevYearData != null &&
        prevYearData.amount > 0) {
      pctChange = ((currentYearData.amount - prevYearData.amount) /
              prevYearData.amount) *
          100;
    }

    // Category totals (yearly) for KPI cards
    final catTotals = <String, double>{};
    for (final s in subscriptions) {
      catTotals[s.category] = (catTotals[s.category] ?? 0) + s.yearlyPrice;
    }
    final topKPI = (catTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(4)
        .toList();

    // Category distribution (monthly) for pie chart
    final catMonthly = <String, double>{};
    for (final s in subscriptions) {
      catMonthly[s.category] = (catMonthly[s.category] ?? 0) + s.monthlyPrice;
    }
    final topCats = (catMonthly.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(5)
        .toList();

    // Top services
    final topServices = (subscriptions.toList()
          ..sort((a, b) => b.monthlyPrice.compareTo(a.monthlyPrice)))
        .take(3)
        .toList();

    // Upcoming due within 7 days
    final upcomingDue = subscriptions.where((s) {
      final d = s.daysUntilDue;
      return d >= 0 && d <= 7;
    }).firstOrNull;

    final totalYearly = subscriptions.fold(0.0, (s, e) => s + e.yearlyPrice);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        GradientHeader(title: 'Subscriptions', subtitle: headerSub),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          child: Column(children: [
            const SizedBox(height: 8),

            // ── Total Yearly Spending ──
            GestureDetector(
              onTap: () {},
              child: _card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Yearly Spending',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 14)),
                        const SizedBox(height: 10),
                        Text(
                          '₹${_fmt(currentYearData?.amount ?? totalYearly)}',
                          style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827)),
                        ),
                        Text('$currentYear',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 14)),
                        if (pctChange != 0) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: pctChange > 0
                                  ? const Color(0xFFF0FDF4)
                                  : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(
                                  pctChange > 0
                                      ? Icons.trending_up
                                      : Icons.trending_down,
                                  size: 16,
                                  color: pctChange > 0
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFFB91C1C)),
                              const SizedBox(width: 4),
                              Text(
                                '${pctChange > 0 ? '↑' : '↓'} ${pctChange.abs().round()}% vs ${currentYear - 1}',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: pctChange > 0
                                        ? const Color(0xFF15803D)
                                        : const Color(0xFFB91C1C)),
                              ),
                            ]),
                          ),
                        ],
                      ]),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Category KPI Grid ──
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: topKPI.map((e) {
                final color = AppTheme.categoryColor(e.key);
                final icon = AppTheme.categoryIcon(e.key);
                return _card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8)),
                              child: Icon(icon, color: color, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(e.key.toUpperCase(),
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[500],
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5)),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          Text('₹${_fmtInt(e.value)}',
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF111827))),
                        ]),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // ── Insight Card ──
            if (topKPI.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFFAF5FF), Color(0xFFEFF6FF)]),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE9D5FF)),
                ),
                child: Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Center(
                        child: Text('💡', style: TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${topKPI[0].key} is your highest spending category at ₹${_fmtInt(topKPI[0].value)} this year',
                      style: const TextStyle(
                          color: Color(0xFF581C87),
                          fontWeight: FontWeight.w500,
                          fontSize: 14),
                    ),
                  ),
                ]),
              ),
            const SizedBox(height: 16),

            // ── Category Distribution Pie ──
            _card(
                child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Category Distribution',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827))),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 160,
                      child: PieChart(PieChartData(
                        sections: topCats
                            .asMap()
                            .entries
                            .map((e) => PieChartSectionData(
                                  value: e.value.value,
                                  color: AppTheme.chartColors[
                                      e.key % AppTheme.chartColors.length],
                                  radius: 45,
                                  title: '',
                                ))
                            .toList(),
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                      )),
                    ),
                    const SizedBox(height: 12),
                    ...topCats.asMap().entries.map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(children: [
                                  Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                          color: AppTheme.chartColors[e.key %
                                              AppTheme.chartColors.length],
                                          shape: BoxShape.circle)),
                                  const SizedBox(width: 8),
                                  Text(e.value.key,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF374151))),
                                ]),
                                Text('₹${e.value.value.round()}',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF111827))),
                              ]),
                        )),
                  ]),
            )),
            const SizedBox(height: 16),

            // ── Top Services ──
            _card(
                child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Top Services',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827))),
                    const SizedBox(height: 12),
                    ...topServices.map((s) => GestureDetector(
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ServiceDetailsScreen(
                                      serviceName: s.serviceName))),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(s.serviceName,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                                color: Color(0xFF111827))),
                                        const SizedBox(height: 2),
                                        Text(s.category,
                                            style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 13)),
                                      ]),
                                  Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text('₹${s.monthlyPrice.round()}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 17,
                                                color: Color(0xFF111827))),
                                        Text('/month',
                                            style: TextStyle(
                                                color: Colors.grey[400],
                                                fontSize: 11)),
                                      ]),
                                ]),
                          ),
                        )),
                  ]),
            )),
            const SizedBox(height: 16),

            // ── Alert Card ──
            if (upcomingDue != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(16),
                  border: const Border(
                      left: BorderSide(color: Color(0xFFEF4444), width: 4)),
                ),
                child: Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Icon(Icons.warning_amber_rounded,
                        color: Color(0xFFEF4444), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                          '${upcomingDue.serviceName} due in ${upcomingDue.daysUntilDue} days',
                          style: const TextStyle(
                              color: Color(0xFF7F1D1D),
                              fontWeight: FontWeight.w600,
                              fontSize: 14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                            '₹${upcomingDue.price.round()} • ${upcomingDue.nextDueDate}',
                            style: const TextStyle(
                                color: Color(0xFFB91C1C), fontSize: 13)),
                      ])),
                ]),
              ),
          ]),
        ),
      ],
    );
  }
}

Widget _card({required Widget child}) => Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
        ],
      ),
      child: child,
    );

String _fmt(double v) {
  if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
  return v.round().toString();
}

String _fmtInt(double v) => v.round().toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
