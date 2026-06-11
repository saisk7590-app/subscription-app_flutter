import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/gradient_header.dart';
import 'service_details_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      GradientHeader(
        title: 'Subscriptions',
        subtitle: 'Analytics & insights',
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tab,
                indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10)),
                labelColor: AppTheme.primaryBlue,
                unselectedLabelColor: Colors.white,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                tabs: const [Tab(text: 'Analytics'), Tab(text: 'Stats')],
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: TabBarView(
          controller: _tab,
          children: [
            _AnalyticsTab(),
            _StatsTab(),
          ],
        ),
      ),
    ]);
  }
}

// ════════════════════════════════════════════════
//  ANALYTICS TAB  –  5 Charts
// ════════════════════════════════════════════════
class _AnalyticsTab extends StatefulWidget {
  @override
  State<_AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends State<_AnalyticsTab> {
  String _yearFilter = '3Y';
  String _selectedService = 'Netflix';
  bool _showServicePicker = false;

  List<YearlySpend> get _filteredYearly {
    switch (_yearFilter) {
      case '1Y':
        return yearlySpendingData.takeLast(1);
      case '5Y':
        return yearlySpendingData;
      default:
        return yearlySpendingData.takeLast(3);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Chart 1 – Category Distribution
    final catData = <String, double>{};
    for (final s in subscriptions) {
      catData[s.category] = (catData[s.category] ?? 0) + s.monthlyPrice;
    }
    final catList = catData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Chart 5 – Top Services (horizontal bar)
    final topServices = (subscriptions.toList()
          ..sort((a, b) => b.monthlyPrice.compareTo(a.monthlyPrice)))
        .take(5)
        .toList();

    // Price trend data
    final selectedHistory =
        priceHistory[_selectedService] ?? priceHistory['Netflix']!;
    final serviceNames = subscriptions.map((s) => s.serviceName).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // ── Monthly / Yearly summary pills ──
        Row(children: [
          _SummaryPill(
              label: 'Monthly',
              value:
                  '₹${subscriptions.fold(0.0, (s, e) => s + e.monthlyPrice).round()}',
              color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          _SummaryPill(
              label: 'Yearly',
              value:
                  '₹${subscriptions.fold(0.0, (s, e) => s + e.yearlyPrice).round()}',
              color: AppTheme.primaryPurple),
        ]),
        const SizedBox(height: 16),

        // ── Chart 1: Category Distribution Pie ──
        _CardWrapper(
          title: 'Category Distribution',
          child: Column(children: [
            SizedBox(
              height: 220,
              child: PieChart(PieChartData(
                sections: catList
                    .asMap()
                    .entries
                    .map((e) => PieChartSectionData(
                          value: e.value.value,
                          color: AppTheme
                              .chartColors[e.key % AppTheme.chartColors.length],
                          radius: 60,
                          title:
                              '${e.value.key}\n${(e.value.value / catList.fold(0.0, (s, x) => s + x.value) * 100).round()}%',
                          titleStyle: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ))
                    .toList(),
                centerSpaceRadius: 35,
                sectionsSpace: 2,
              )),
            ),
            const SizedBox(height: 12),
            ...catList.map((e) {
              final idx = catList.indexOf(e);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                                color: AppTheme.chartColors[
                                    idx % AppTheme.chartColors.length],
                                shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text(e.key,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF374151))),
                      ]),
                      Text('₹${e.value.round()}/mo',
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111827))),
                    ]),
              );
            }),
          ]),
        ),
        const SizedBox(height: 16),

        // ── Chart 2: Yearly Spending Bar ──
        _CardWrapper(
          title: 'Yearly Spending',
          trailing: Row(
            children: ['1Y', '3Y', '5Y'].map((f) {
              final active = _yearFilter == f;
              return GestureDetector(
                onTap: () => setState(() => _yearFilter = f),
                child: Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: active ? AppTheme.primaryBlue : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(f,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : Colors.grey[600])),
                ),
              );
            }).toList(),
          ),
          child: SizedBox(
            height: 200,
            child: BarChart(BarChartData(
              barGroups: _filteredYearly
                  .asMap()
                  .entries
                  .map((e) => BarChartGroupData(x: e.key, barRods: [
                        BarChartRodData(
                          toY: e.value.amount,
                          color: AppTheme.primaryBlue,
                          width: 28,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ]))
                  .toList(),
              titlesData: FlTitlesData(
                leftTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i < _filteredYearly.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(_filteredYearly[i].year,
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF6B7280))),
                      );
                    }
                    return const SizedBox();
                  },
                )),
              ),
              gridData: FlGridData(
                show: true,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
                drawVerticalLine: false,
              ),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
                      '₹${rod.toY.round()}',
                      const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            )),
          ),
        ),
        const SizedBox(height: 16),

        // ── Chart 3: Price Trend Line ──
        _CardWrapper(
          title: 'Price Trend',
          child: Column(children: [
            // Service picker
            GestureDetector(
              onTap: () =>
                  setState(() => _showServicePicker = !_showServicePicker),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_selectedService,
                          style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111827))),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF6B7280)),
                    ]),
              ),
            ),
            if (_showServicePicker)
              Container(
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8)
                  ],
                ),
                child: Column(
                  children: serviceNames
                      .map((name) => InkWell(
                            onTap: () => setState(() {
                              _selectedService = name;
                              _showServicePicker = false;
                            }),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(name,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF111827))),
                                    if (_selectedService == name)
                                      const Icon(Icons.check,
                                          color: AppTheme.primaryBlue,
                                          size: 16),
                                  ]),
                            ),
                          ))
                      .toList(),
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(LineChartData(
                lineBarsData: [
                  LineChartBarData(
                    spots: selectedHistory
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value.price))
                        .toList(),
                    isCurved: true,
                    color: AppTheme.primaryPurple,
                    barWidth: 3,
                    dotData: FlDotData(
                      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                          radius: 4, color: AppTheme.primaryPurple),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.primaryPurple.withValues(alpha: 0.08),
                    ),
                  ),
                ],
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, _) {
                      final i = v.toInt();
                      if (i >= 0 && i < selectedHistory.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(selectedHistory[i].month,
                              style: const TextStyle(
                                  fontSize: 10, color: Color(0xFF6B7280))),
                        );
                      }
                      return const SizedBox();
                    },
                  )),
                ),
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
                  drawVerticalLine: false,
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (spots) => spots
                        .map((s) => LineTooltipItem('₹${s.y.round()}',
                            const TextStyle(color: Colors.white, fontSize: 12)))
                        .toList(),
                  ),
                ),
              )),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        // ── Chart 4: OTT Spending Trend Line ──
        _CardWrapper(
          title: 'OTT Spending Trend',
          child: SizedBox(
            height: 200,
            child: LineChart(LineChartData(
              lineBarsData: [
                LineChartBarData(
                  spots: ottSpendingData
                      .asMap()
                      .entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value.amount))
                      .toList(),
                  isCurved: true,
                  color: AppTheme.accentGreen,
                  barWidth: 3,
                  dotData: FlDotData(
                    getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                        radius: 4, color: AppTheme.accentGreen),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.accentGreen.withValues(alpha: 0.08),
                  ),
                ),
              ],
              titlesData: FlTitlesData(
                leftTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i >= 0 && i < ottSpendingData.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(ottSpendingData[i].month,
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFF6B7280))),
                      );
                    }
                    return const SizedBox();
                  },
                )),
              ),
              gridData: FlGridData(
                show: true,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
                drawVerticalLine: false,
              ),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (spots) => spots
                      .map((s) => LineTooltipItem('₹${s.y.round()}',
                          const TextStyle(color: Colors.white, fontSize: 12)))
                      .toList(),
                ),
              ),
            )),
          ),
        ),
        const SizedBox(height: 16),

        // ── Chart 5: Top Services Horizontal Bar ──
        _CardWrapper(
          title: 'Top Services by Spending',
          child: SizedBox(
            height: 280,
            child: BarChart(BarChartData(
              barGroups: topServices
                  .asMap()
                  .entries
                  .map((e) => BarChartGroupData(x: e.key, barRods: [
                        BarChartRodData(
                          toY: e.value.monthlyPrice,
                          color: AppTheme.accentCyan,
                          width: 18,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ]))
                  .toList(),
              titlesData: FlTitlesData(
                leftTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i >= 0 && i < topServices.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(topServices[i].serviceName,
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFF6B7280))),
                      );
                    }
                    return const SizedBox();
                  },
                )),
              ),
              gridData: FlGridData(
                show: true,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
                drawVerticalLine: false,
              ),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
                      '₹${rod.toY.round()}/mo',
                      const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            )),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════
//  STATS TAB
// ════════════════════════════════════════════════
class _StatsTab extends StatefulWidget {
  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  String _selectedYear = '2026';
  String _search = '';
  bool _showYearPicker = false;

  @override
  Widget build(BuildContext context) {
    final currentYearData =
        yearlySpendingData.where((d) => d.year == _selectedYear).firstOrNull;
    final prevYearData = yearlySpendingData
        .where((d) => d.year == '${int.parse(_selectedYear) - 1}')
        .firstOrNull;

    double pct = 0;
    if (currentYearData != null &&
        prevYearData != null &&
        prevYearData.amount > 0) {
      pct = ((currentYearData.amount - prevYearData.amount) /
              prevYearData.amount) *
          100;
    }

    final catTotals = <String, double>{};
    for (final s in subscriptions) {
      catTotals[s.category] = (catTotals[s.category] ?? 0) + s.yearlyPrice;
    }
    final totalSpend = catTotals.values.fold(0.0, (a, b) => a + b);
    final catList = (catTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)));

    final filtered = subscriptions
        .where(
            (s) => s.serviceName.toLowerCase().contains(_search.toLowerCase()))
        .toList()
      ..sort((a, b) => b.yearlyPrice.compareTo(a.yearlyPrice));

    // Insights
    final topCat = catList.isNotEmpty ? catList.first : null;
    final ottTotal = subscriptions
        .where((s) => s.category == 'OTT')
        .fold(0.0, (s, e) => s + e.yearlyPrice * 3);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Search
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
            ],
          ),
          child: Row(children: [
            const Icon(Icons.search, color: Color(0xFF9CA3AF)),
            const SizedBox(width: 8),
            Expanded(
                child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Search subscriptions...',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
              ),
            )),
          ]),
        ),
        const SizedBox(height: 12),

        // Year Selector
        GestureDetector(
          onTap: () => setState(() => _showYearPicker = !_showYearPicker),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04), blurRadius: 4)
              ],
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_selectedYear,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827))),
                  const Icon(Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF6B7280)),
                ]),
          ),
        ),
        if (_showYearPicker)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)
              ],
            ),
            child: Column(
                children: ['2024', '2025', '2026']
                    .map((y) => InkWell(
                          onTap: () => setState(() {
                            _selectedYear = y;
                            _showYearPicker = false;
                          }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(y,
                                      style: TextStyle(
                                          color: _selectedYear == y
                                              ? AppTheme.primaryBlue
                                              : const Color(0xFF111827),
                                          fontWeight: _selectedYear == y
                                              ? FontWeight.w600
                                              : FontWeight.normal)),
                                  if (_selectedYear == y)
                                    const Icon(Icons.check,
                                        color: AppTheme.primaryBlue, size: 16),
                                ]),
                          ),
                        ))
                    .toList()),
          ),
        const SizedBox(height: 12),

        // Year Summary Card
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
            ],
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Total Spending',
                style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            const SizedBox(height: 10),
            Text(
              '₹${(currentYearData?.amount ?? totalSpend).round()}',
              style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827)),
            ),
            if (pct != 0) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: pct > 0
                      ? const Color(0xFFF0FDF4)
                      : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(pct > 0 ? Icons.trending_up : Icons.trending_down,
                      size: 16,
                      color: pct > 0
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB91C1C)),
                  const SizedBox(width: 4),
                  Text(
                      '${pct.abs().round()}% vs ${int.parse(_selectedYear) - 1}',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: pct > 0
                              ? const Color(0xFF15803D)
                              : const Color(0xFFB91C1C))),
                ]),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 16),

        // Category Breakdown
        _CardWrapper(
          title: 'Category Breakdown',
          child: Column(
              children: catList
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.key,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                            color: Color(0xFF111827))),
                                    const SizedBox(height: 2),
                                    Text(
                                        '${((e.value / totalSpend) * 100).round()}% of total',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[500])),
                                  ]),
                              Text('₹${e.value.round()}',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF111827))),
                            ]),
                      ))
                  .toList()),
        ),
        const SizedBox(height: 16),

        // Insights
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFFEFF6FF), Color(0xFFFAF5FF)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Insights',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827))),
            const SizedBox(height: 12),
            if (topCat != null) ...[
              _insightDot('${topCat.key} is your highest spending category'),
              const SizedBox(height: 8),
              if (pct > 0)
                _insightDot(
                    'Spending ${pct.round()}% higher than ${int.parse(_selectedYear) - 1}'),
            ],
            _insightDot(
                'You spent ₹${ottTotal.round()} on OTT in last 3 years'),
          ]),
        ),
        const SizedBox(height: 16),

        // All Services list
        _CardWrapper(
          title: 'All Services',
          child: Column(
              children: filtered.isEmpty
                  ? [
                      Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                              child: Text('No results',
                                  style: TextStyle(color: Colors.grey[400]))))
                    ]
                  : filtered
                      .map((s) => GestureDetector(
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
                                          Text(s.billingType,
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[500])),
                                        ]),
                                    Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text('₹${s.yearlyPrice.round()}',
                                              style: const TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF111827))),
                                          const Text('yearly',
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  color: Color(0xFF9CA3AF))),
                                        ]),
                                  ]),
                            ),
                          ))
                      .toList()),
        ),
      ],
    );
  }
}

Widget _insightDot(String text) =>
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.only(top: 5),
        decoration: const BoxDecoration(
            color: AppTheme.primaryBlue, shape: BoxShape.circle),
      ),
      const SizedBox(width: 10),
      Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 13, color: Color(0xFF1E3A5F), height: 1.4))),
    ]);

// ── Reusable helpers ──
class _CardWrapper extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  const _CardWrapper({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827))),
            if (trailing != null) trailing!,
          ]),
          const SizedBox(height: 16),
          child,
        ]),
      );
}

class _SummaryPill extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SummaryPill(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: color, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ]),
        ),
      );
}

extension _TakeLast<T> on List<T> {
  List<T> takeLast(int n) => length <= n ? this : sublist(length - n);
}
