import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/mock_data.dart';
import '../theme.dart';

class ServiceDetailsScreen extends StatelessWidget {
  final String serviceName;
  const ServiceDetailsScreen({super.key, required this.serviceName});

  String _formatDate(String d) {
    final dt = DateTime.parse(d);
    const months = [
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final service =
        subscriptions.where((s) => s.serviceName == serviceName).firstOrNull;

    if (service == null) {
      return Scaffold(
        body: Center(
            child: Text('Service not found',
                style: TextStyle(color: Colors.grey[500]))),
      );
    }

    final history = priceHistory[serviceName] ?? [];
    final servicePayments = payments
        .where((p) => p.serviceName == serviceName)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final totalSpent = servicePayments.fold(0.0, (s, p) => s + p.amount);
    final priceChange =
        history.length >= 2 ? history.last.price - history.first.price : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ── Header ──
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 20),
                        ),
                        const Text('Back',
                            style:
                                TextStyle(color: Colors.white, fontSize: 15)),
                      ]),
                      Padding(
                        padding: const EdgeInsets.only(left: 16, top: 4),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(service.serviceName,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(service.category,
                                  style: const TextStyle(
                                      color: Color(0xFFBFDBFE), fontSize: 14)),
                            ]),
                      ),
                    ]),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
            child: Column(children: [
              // ── Service Info Card ──
              _card(
                  child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Row(children: [
                    Expanded(
                        child: _InfoCell(
                      label: 'Current Price',
                      value: '₹${service.price.round()}',
                      sub: service.billingType,
                    )),
                    Expanded(
                        child: _InfoCell(
                      label: 'Total Spent',
                      value: '₹${totalSpent.round()}',
                      sub: 'All time',
                      align: CrossAxisAlignment.end,
                    )),
                  ]),
                  const SizedBox(height: 16),
                  Divider(color: Colors.grey[100]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                        child: _InfoCell(
                      label: 'Start Date',
                      value: _formatDate(service.startDate),
                      valueFontSize: 14,
                    )),
                    Expanded(
                        child: _InfoCell(
                      label: 'Next Due',
                      value: _formatDate(service.nextDueDate),
                      valueFontSize: 14,
                      align: CrossAxisAlignment.end,
                    )),
                  ]),
                  if (service.remark != null && service.remark!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Divider(color: Colors.grey[100]),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Plan Details',
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(service.remark!,
                                style: const TextStyle(
                                    color: Color(0xFF111827), fontSize: 14)),
                          ]),
                    ),
                  ],
                ]),
              )),
              const SizedBox(height: 16),

              // ── Price Change Alert ──
              if (priceChange != 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: priceChange > 0
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: priceChange > 0
                            ? const Color(0xFFFECACA)
                            : const Color(0xFFBBF7D0)),
                  ),
                  child: Row(children: [
                    Icon(
                      priceChange > 0 ? Icons.trending_up : Icons.trending_down,
                      color: priceChange > 0
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF10B981),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Price ${priceChange > 0 ? 'increased' : 'decreased'} by ₹${priceChange.abs().round()} since start',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: priceChange > 0
                              ? const Color(0xFF7F1D1D)
                              : const Color(0xFF14532D),
                        ),
                      ),
                    ),
                  ]),
                ),
              if (priceChange != 0) const SizedBox(height: 16),

              // ── Price Timeline Chart ──
              if (history.isNotEmpty)
                _card(
                    child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Price Timeline',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827))),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: LineChart(LineChartData(
                            lineBarsData: [
                              LineChartBarData(
                                spots: history
                                    .asMap()
                                    .entries
                                    .map((e) =>
                                        FlSpot(e.key.toDouble(), e.value.price))
                                    .toList(),
                                isCurved: true,
                                color: AppTheme.primaryPurple,
                                barWidth: 3,
                                dotData: FlDotData(
                                  getDotPainter: (_, __, ___, ____) =>
                                      FlDotCirclePainter(
                                          radius: 4,
                                          color: AppTheme.primaryPurple),
                                ),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppTheme.primaryPurple
                                      .withValues(alpha: 0.08),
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
                                  if (i >= 0 && i < history.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(history[i].month,
                                          style: const TextStyle(
                                              fontSize: 10,
                                              color: Color(0xFF6B7280))),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              )),
                            ),
                            gridData: FlGridData(
                              show: true,
                              getDrawingHorizontalLine: (_) => const FlLine(
                                  color: Color(0xFFF0F0F0), strokeWidth: 1),
                              drawVerticalLine: false,
                            ),
                            borderData: FlBorderData(show: false),
                            lineTouchData: LineTouchData(
                              touchTooltipData: LineTouchTooltipData(
                                getTooltipItems: (spots) => spots
                                    .map((s) => LineTooltipItem(
                                        '₹${s.y.round()}',
                                        const TextStyle(
                                            color: Colors.white, fontSize: 12)))
                                    .toList(),
                              ),
                            ),
                          )),
                        ),
                      ]),
                )),
              if (history.isNotEmpty) const SizedBox(height: 16),

              // ── Recent Payments ──
              _card(
                  child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Recent Payments',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827))),
                      const SizedBox(height: 16),
                      if (servicePayments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                              child: Text('No payments recorded',
                                  style: TextStyle(color: Colors.grey[400]))),
                        )
                      else
                        ...servicePayments.take(5).map((p) => Column(children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(_formatDate(p.date),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Color(0xFF374151))),
                                      Text('₹${p.amount.round()}',
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF111827))),
                                    ]),
                              ),
                              if (servicePayments.take(5).last != p)
                                Divider(height: 1, color: Colors.grey[100]),
                            ])),
                    ]),
              )),
            ]),
          ),
        ],
      ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  final String label, value;
  final String? sub;
  final double valueFontSize;
  final CrossAxisAlignment align;

  const _InfoCell({
    required this.label,
    required this.value,
    this.sub,
    this.valueFontSize = 22,
    this.align = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: align,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: valueFontSize,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF111827))),
          if (sub != null)
            Text(sub!, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
        ],
      );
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
