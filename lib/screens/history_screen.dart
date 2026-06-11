import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/gradient_header.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _year = '2026';
  String _category = 'All';
  String _search = '';
  bool _showYearPicker = false;
  bool _showCatPicker = false;

  static const _months = [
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

  List<Payment> get _filtered {
    return payments.where((p) {
      return p.date.startsWith(_year) &&
          (_category == 'All' || p.category == _category) &&
          p.serviceName.toLowerCase().contains(_search.toLowerCase());
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Map<String, List<Payment>> get _grouped {
    final result = <String, List<Payment>>{};
    for (final p in _filtered) {
      final dt = DateTime.parse(p.date);
      final key = '${_months[dt.month - 1]} ${dt.year}';
      result.putIfAbsent(key, () => []).add(p);
    }
    return result;
  }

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

  Subscription? _getSub(String name) =>
      subscriptions.where((s) => s.serviceName == name).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final grouped = _grouped;
    final filtered = _filtered;

    return Column(children: [
      GradientHeader(title: 'Subscriptions', subtitle: 'Payment history'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            // ── Search ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6)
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
                    hintStyle:
                        TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                  ),
                )),
              ]),
            ),
            const SizedBox(height: 12),

            // ── Filters ──
            Row(children: [
              Expanded(
                  child: _FilterButton(
                value: _year,
                onTap: () => setState(() {
                  _showYearPicker = !_showYearPicker;
                  _showCatPicker = false;
                }),
              )),
              const SizedBox(width: 12),
              Expanded(
                  child: _FilterButton(
                value: _category,
                onTap: () => setState(() {
                  _showCatPicker = !_showCatPicker;
                  _showYearPicker = false;
                }),
              )),
            ]),

            if (_showYearPicker)
              _Picker(
                options: const ['2024', '2025', '2026'],
                selected: _year,
                onSelect: (v) => setState(() {
                  _year = v;
                  _showYearPicker = false;
                }),
              ),
            if (_showCatPicker)
              _Picker(
                options: const [
                  'All',
                  'OTT',
                  'Mobile',
                  'Internet',
                  'Software',
                  'Cloud Storage',
                  'Gaming'
                ],
                selected: _category,
                onSelect: (v) => setState(() {
                  _category = v;
                  _showCatPicker = false;
                }),
              ),
            const SizedBox(height: 16),

            // ── Grouped payments ──
            if (grouped.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16)),
                child: const Center(
                    child: Text('No payments found',
                        style: TextStyle(color: Color(0xFF6B7280)))),
              )
            else
              ...grouped.entries.map((entry) {
                final monthTotal =
                    entry.value.fold(0.0, (s, p) => s + p.amount);
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF6B7280))),
                              Text('₹${monthTotal.round()}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151))),
                            ]),
                      ),
                      Container(
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8)
                            ]),
                        child: Column(
                          children: entry.value.asMap().entries.map((e) {
                            final p = e.value;
                            final sub = _getSub(p.serviceName);
                            final status = sub?.status ?? 'Active';
                            const statusColors = {
                              'Active': Color(0xFF15803D),
                              'Cancelled': Color(0xFF6B7280),
                              'Paused': Color(0xFFD97706),
                            };
                            const statusBg = {
                              'Active': Color(0xFFF0FDF4),
                              'Cancelled': Color(0xFFF9FAFB),
                              'Paused': Color(0xFFFFFBEB),
                            };
                            final color =
                                statusColors[status] ?? const Color(0xFF15803D);
                            final bg =
                                statusBg[status] ?? const Color(0xFFF0FDF4);
                            final isLast = e.key == entry.value.length - 1;

                            return Column(children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 16, 16, 16),
                                child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                            Text(p.serviceName,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 15,
                                                    color: Color(0xFF111827))),
                                            const SizedBox(height: 6),
                                            Row(children: [
                                              Text(_fmtDate(p.date),
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          Color(0xFF6B7280))),
                                              const SizedBox(width: 6),
                                              const Text('•',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          Color(0xFF9CA3AF))),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFEFF6FF),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20)),
                                                child: Text(p.category,
                                                    style: const TextStyle(
                                                        fontSize: 11,
                                                        color: AppTheme
                                                            .primaryBlue,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              ),
                                            ]),
                                            const SizedBox(height: 6),
                                            Row(children: [
                                              if (sub != null)
                                                Text(
                                                  '${_fmtDate(sub.startDate)} - Present',
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF9CA3AF)),
                                                ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                decoration: BoxDecoration(
                                                    color: bg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                    border: Border.all(
                                                        color: color.withValues(
                                                            alpha: 0.3))),
                                                child: Text(status,
                                                    style: TextStyle(
                                                        fontSize: 11,
                                                        color: color,
                                                        fontWeight:
                                                            FontWeight.w600)),
                                              ),
                                            ]),
                                          ])),
                                      Text('₹${p.amount.round()}',
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF111827))),
                                    ]),
                              ),
                              if (!isLast)
                                Divider(height: 1, color: Colors.grey[100]),
                            ]);
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ]);
              }),

            // ── Summary gradient card ──
            if (filtered.isNotEmpty)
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
                      Text('Total Spent ($_year)',
                          style: const TextStyle(
                              color: Color(0xFFBFDBFE), fontSize: 13)),
                      const SizedBox(height: 8),
                      Text(
                          '₹${filtered.fold(0.0, (s, p) => s + p.amount).round()}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(
                          '${filtered.length} payment${filtered.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                              color: Color(0xFFBFDBFE), fontSize: 13)),
                    ]),
              ),
          ],
        ),
      ),
    ]);
  }
}

class _FilterButton extends StatelessWidget {
  final String value;
  final VoidCallback onTap;
  const _FilterButton({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04), blurRadius: 4)
            ],
          ),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                    fontSize: 14)),
            const Icon(Icons.filter_list_rounded,
                size: 16, color: Color(0xFF9CA3AF)),
          ]),
        ),
      );
}

class _Picker extends StatelessWidget {
  final List<String> options;
  final String selected;
  final void Function(String) onSelect;
  const _Picker(
      {required this.options, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 4),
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
            children: options
                .map((o) => InkWell(
                      onTap: () => onSelect(o),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(o,
                                  style: TextStyle(
                                      color: selected == o
                                          ? AppTheme.primaryBlue
                                          : const Color(0xFF111827),
                                      fontWeight: selected == o
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      fontSize: 14)),
                              if (selected == o)
                                const Icon(Icons.check,
                                    color: AppTheme.primaryBlue, size: 16),
                            ]),
                      ),
                    ))
                .toList()),
      );
}
