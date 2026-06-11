class Subscription {
  final String id;
  final String serviceName;
  final String category;
  final double price;
  final String billingType; // Monthly | Yearly | Custom
  final String startDate;
  final String nextDueDate;
  final String? remark;
  final bool reminderEnabled;
  final int reminderDays;
  final String status; // Active | Cancelled | Paused
  final String? endDate;

  const Subscription({
    required this.id,
    required this.serviceName,
    required this.category,
    required this.price,
    required this.billingType,
    required this.startDate,
    required this.nextDueDate,
    this.remark,
    required this.reminderEnabled,
    required this.reminderDays,
    this.status = 'Active',
    this.endDate,
  });

  double get monthlyPrice =>
      billingType == 'Yearly' ? price / 12 : price;

  double get yearlyPrice =>
      billingType == 'Monthly' ? price * 12 : price;

  int get daysUntilDue {
    final today = DateTime.now();
    final due = DateTime.parse(nextDueDate);
    return due.difference(DateTime(today.year, today.month, today.day)).inDays;
  }
}

class Payment {
  final String id;
  final String serviceName;
  final double amount;
  final String date;
  final String category;

  const Payment({
    required this.id,
    required this.serviceName,
    required this.amount,
    required this.date,
    required this.category,
  });
}

class PricePoint {
  final String month;
  final double price;
  const PricePoint({required this.month, required this.price});
}

class OttSpend {
  final String month;
  final double amount;
  const OttSpend({required this.month, required this.amount});
}

class YearlySpend {
  final String year;
  final double amount;
  const YearlySpend({required this.year, required this.amount});
}
