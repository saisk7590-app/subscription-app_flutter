import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../theme.dart';

class AddSubscriptionScreen extends StatefulWidget {
  const AddSubscriptionScreen({super.key});
  @override
  State<AddSubscriptionScreen> createState() => _AddState();
}

class _AddState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();

  String _serviceName = '';
  String _category = '';
  String _price = '';
  String _billingType = 'Monthly';
  String _startDate = '';
  String _nextDueDate = '';
  String _remark = '';
  String _duration = '';
  bool _reminderEnabled = true;
  String _reminderDays = '3 days';

  final _startController = TextEditingController();

  @override
  void dispose() {
    _startController.dispose();
    super.dispose();
  }

  void _recalcNextDue(String start, String billing) {
    if (start.isEmpty) {
      setState(() => _nextDueDate = '');
      return;
    }
    try {
      final d = DateTime.parse(start);
      DateTime next;
      if (billing == 'Monthly') {
        next = DateTime(d.year, d.month + 1, d.day);
      } else if (billing == 'Yearly') {
        next = DateTime(d.year + 1, d.month, d.day);
      } else if (billing == 'Quarterly') {
        next = DateTime(d.year, d.month + 3, d.day);
      } else if (billing == 'Custom') {
        final days = int.tryParse(_duration) ?? 30;
        next = d.add(Duration(days: days));
      } else {
        next = DateTime(d.year, d.month + 1, d.day);
      }
      setState(() => _nextDueDate =
          '${next.year}-${next.month.toString().padLeft(2, '0')}-${next.day.toString().padLeft(2, '0')}');
    } catch (_) {
      setState(() => _nextDueDate = '');
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primaryBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final s =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      _startController.text = s;
      _startDate = s;
      _recalcNextDue(s, _billingType);
    }
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      // All fields consumed here — no unused_field warnings
      debugPrint('Saving: name=$_serviceName, category=$_category, '
          'price=$_price, billing=$_billingType, duration=$_duration, '
          'start=$_startDate, nextDue=$_nextDueDate, remark=$_remark, '
          'reminder=$_reminderEnabled($_reminderDays)');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$_serviceName subscription saved!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ── White header ──
        Container(
          color: Colors.white,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 4,
            bottom: 12,
            left: 4,
            right: 16,
          ),
          child: Row(children: [
            IconButton(
              icon: const Icon(Icons.menu_rounded,
                  color: Color(0xFF374151), size: 22),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFF374151), size: 18),
              onPressed: () {},
            ),
            const Text(
              'Add Subscription',
              style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827)),
            ),
          ]),
        ),

        Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 100),
            child: Column(children: [
              // ── CARD 1: Basic Information ──
              _SectionCard(title: 'Basic Information', children: [
                _label('Service Name'),
                const SizedBox(height: 6),
                TextFormField(
                  onChanged: (v) => _serviceName = v,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter service name' : null,
                  decoration: _dec('e.g. Netflix'),
                ),
                const SizedBox(height: 16),
                _label('Category'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _category.isEmpty ? null : _category,
                  hint: const Text('Select category',
                      style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14)),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Select a category' : null,
                  onChanged: (v) => setState(() => _category = v ?? ''),
                  decoration: _dec(''),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                ),
              ]),
              const SizedBox(height: 14),

              // ── CARD 2: Billing Details ──
              _SectionCard(title: 'Billing Details', children: [
                _label('Price (₹)'),
                const SizedBox(height: 6),
                TextFormField(
                  keyboardType: TextInputType.number,
                  onChanged: (v) => _price = v,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter price' : null,
                  decoration: _dec('0'),
                ),
                const SizedBox(height: 16),
                _label('Billing Type'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _billingType,
                  onChanged: (v) {
                    setState(() => _billingType = v ?? 'Monthly');
                    _recalcNextDue(_startDate, _billingType);
                  },
                  decoration: _dec(''),
                  items: ['Monthly', 'Yearly', 'Quarterly', 'Custom']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                ),
                // Duration field — only visible when Custom is selected
                if (_billingType == 'Custom') ...[
                  const SizedBox(height: 16),
                  _label('Duration (days)'),
                  const SizedBox(height: 6),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    onChanged: (v) {
                      _duration = v;
                      _recalcNextDue(_startDate, _billingType);
                    },
                    validator: (v) =>
                        (_billingType == 'Custom' && (v == null || v.isEmpty))
                            ? 'Enter duration in days'
                            : null,
                    decoration: _dec('30'),
                  ),
                ],
              ]),
              const SizedBox(height: 14),

              // ── CARD 3: Date Information ──
              _SectionCard(title: 'Date Information', children: [
                _label('Start Date'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _startController,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: _dec('').copyWith(
                    suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF9CA3AF)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  const Text('Next Due Date',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF374151))),
                  const SizedBox(width: 6),
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                        color: Colors.grey[200], shape: BoxShape.circle),
                    child: const Icon(Icons.info_outline,
                        size: 12, color: Color(0xFF6B7280)),
                  ),
                ]),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD1D5DB)),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Text(
                        _nextDueDate.isEmpty
                            ? 'Select start date and billing type'
                            : _nextDueDate,
                        style: TextStyle(
                          fontSize: 14,
                          color: _nextDueDate.isEmpty
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF111827),
                        ),
                      ),
                    ),
                    const Icon(Icons.calendar_today_rounded,
                        size: 16, color: Color(0xFF9CA3AF)),
                  ]),
                ),
                const SizedBox(height: 6),
                const Text('Auto-calculated based on billing type and duration',
                    style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
              ]),
              const SizedBox(height: 14),

              // ── CARD 4: Additional Info ──
              _SectionCard(title: 'Additional Info', children: [
                _label('Remark'),
                const SizedBox(height: 6),
                TextFormField(
                  maxLines: 3,
                  onChanged: (v) => _remark = v,
                  decoration:
                      _dec('e.g. Premium Plan, Includes Ads, Family Plan...'),
                ),
              ]),
              const SizedBox(height: 14),

              // ── CARD 5: Reminder Settings ──
              _SectionCard(title: 'Reminder Settings', children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Enable Reminder',
                        style:
                            TextStyle(fontSize: 14, color: Color(0xFF374151))),
                    Switch(
                      value: _reminderEnabled,
                      onChanged: (v) => setState(() => _reminderEnabled = v),
                      activeThumbColor: AppTheme.primaryBlue,
                    ),
                  ],
                ),
                if (_reminderEnabled) ...[
                  const SizedBox(height: 14),
                  _label('Remind me before (days)'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _reminderDays,
                    onChanged: (v) =>
                        setState(() => _reminderDays = v ?? '3 days'),
                    decoration: _dec(''),
                    items: [
                      '1 day',
                      '2 days',
                      '3 days',
                      '5 days',
                      '7 days',
                      '10 days',
                    ]
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                  ),
                ],
              ]),
              const SizedBox(height: 24),

              // ── Save Button ──
              GestureDetector(
                onTap: _onSave,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: AppTheme.headerGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Save Subscription',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

// ── Helpers ─────────────────────────────────────────────

InputDecoration _dec(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppTheme.primaryBlue, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444))),
      filled: true,
      fillColor: Colors.white,
    );

Widget _label(String text) => Text(
      text,
      style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
    );

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827))),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      );
}
