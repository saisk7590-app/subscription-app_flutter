import '../models/models.dart';

final List<Subscription> subscriptions = [
  const Subscription(
    id: '1',
    serviceName: 'Netflix',
    category: 'OTT',
    price: 649,
    billingType: 'Monthly',
    startDate: '2024-01-15',
    nextDueDate: '2026-07-20',
    remark: 'Premium Plan',
    reminderEnabled: true,
    reminderDays: 3,
    status: 'Active',
  ),
  const Subscription(
    id: '2',
    serviceName: 'Airtel',
    category: 'Mobile',
    price: 399,
    billingType: 'Monthly',
    startDate: '2024-03-01',
    nextDueDate: '2026-08-01',
    remark: 'Unlimited 5G',
    reminderEnabled: true,
    reminderDays: 5,
    status: 'Active',
  ),
  const Subscription(
    id: '3',
    serviceName: 'WiFi',
    category: 'Internet',
    price: 799,
    billingType: 'Monthly',
    startDate: '2024-02-10',
    nextDueDate: '2026-07-10',
    reminderEnabled: true,
    reminderDays: 7,
    status: 'Active',
  ),
  const Subscription(
    id: '4',
    serviceName: 'Spotify',
    category: 'OTT',
    price: 119,
    billingType: 'Monthly',
    startDate: '2024-01-01',
    nextDueDate: '2026-07-01',
    remark: 'Premium',
    reminderEnabled: false,
    reminderDays: 3,
    status: 'Active',
  ),
  const Subscription(
    id: '5',
    serviceName: 'Amazon Prime',
    category: 'OTT',
    price: 1499,
    billingType: 'Yearly',
    startDate: '2024-06-01',
    nextDueDate: '2026-06-01',
    reminderEnabled: true,
    reminderDays: 7,
    status: 'Active',
  ),
];

final List<Payment> payments = [
  const Payment(id: '1',  serviceName: 'Netflix',      amount: 649, date: '2026-03-20', category: 'OTT'),
  const Payment(id: '2',  serviceName: 'Airtel',        amount: 399, date: '2026-04-01', category: 'Mobile'),
  const Payment(id: '3',  serviceName: 'WiFi',          amount: 799, date: '2026-04-10', category: 'Internet'),
  const Payment(id: '4',  serviceName: 'Spotify',       amount: 119, date: '2026-04-01', category: 'OTT'),
  const Payment(id: '5',  serviceName: 'Netflix',       amount: 649, date: '2026-02-20', category: 'OTT'),
  const Payment(id: '6',  serviceName: 'Airtel',        amount: 399, date: '2026-03-01', category: 'Mobile'),
  const Payment(id: '7',  serviceName: 'WiFi',          amount: 799, date: '2026-03-10', category: 'Internet'),
  const Payment(id: '8',  serviceName: 'Spotify',       amount: 119, date: '2026-03-01', category: 'OTT'),
  const Payment(id: '9',  serviceName: 'Netflix',       amount: 649, date: '2026-01-20', category: 'OTT'),
  const Payment(id: '10', serviceName: 'Airtel',        amount: 399, date: '2026-02-01', category: 'Mobile'),
  const Payment(id: '11', serviceName: 'WiFi',          amount: 799, date: '2026-02-10', category: 'Internet'),
  const Payment(id: '12', serviceName: 'Spotify',       amount: 119, date: '2026-02-01', category: 'OTT'),
  const Payment(id: '13', serviceName: 'Netflix',       amount: 649, date: '2025-12-20', category: 'OTT'),
  const Payment(id: '14', serviceName: 'Airtel',        amount: 399, date: '2026-01-01', category: 'Mobile'),
  const Payment(id: '15', serviceName: 'WiFi',          amount: 799, date: '2026-01-10', category: 'Internet'),
  const Payment(id: '16', serviceName: 'Amazon Prime',  amount: 1499,date: '2025-06-01', category: 'OTT'),
  const Payment(id: '17', serviceName: 'Netflix',       amount: 649, date: '2025-11-20', category: 'OTT'),
  const Payment(id: '18', serviceName: 'Airtel',        amount: 399, date: '2025-12-01', category: 'Mobile'),
  const Payment(id: '19', serviceName: 'Netflix',       amount: 649, date: '2025-10-20', category: 'OTT'),
  const Payment(id: '20', serviceName: 'WiFi',          amount: 799, date: '2025-11-10', category: 'Internet'),
];

const List<String> categories = [
  'OTT', 'Mobile', 'Internet', 'Software', 'Cloud Storage', 'Gaming'
];

const List<YearlySpend> yearlySpendingData = [
  YearlySpend(year: '2024', amount: 45000),
  YearlySpend(year: '2025', amount: 52000),
  YearlySpend(year: '2026', amount: 28000),
];

const Map<String, List<PricePoint>> priceHistory = {
  'Netflix': [
    PricePoint(month: 'Jan', price: 649),
    PricePoint(month: 'Feb', price: 649),
    PricePoint(month: 'Mar', price: 649),
    PricePoint(month: 'Apr', price: 649),
    PricePoint(month: 'May', price: 649),
    PricePoint(month: 'Jun', price: 649),
  ],
  'Airtel': [
    PricePoint(month: 'Jan', price: 299),
    PricePoint(month: 'Feb', price: 299),
    PricePoint(month: 'Mar', price: 399),
    PricePoint(month: 'Apr', price: 399),
    PricePoint(month: 'May', price: 399),
    PricePoint(month: 'Jun', price: 399),
  ],
  'WiFi': [
    PricePoint(month: 'Jan', price: 699),
    PricePoint(month: 'Feb', price: 699),
    PricePoint(month: 'Mar', price: 799),
    PricePoint(month: 'Apr', price: 799),
    PricePoint(month: 'May', price: 799),
    PricePoint(month: 'Jun', price: 799),
  ],
  'Spotify': [
    PricePoint(month: 'Jan', price: 119),
    PricePoint(month: 'Feb', price: 119),
    PricePoint(month: 'Mar', price: 119),
    PricePoint(month: 'Apr', price: 119),
    PricePoint(month: 'May', price: 119),
    PricePoint(month: 'Jun', price: 119),
  ],
  'Amazon Prime': [
    PricePoint(month: 'Jan', price: 1299),
    PricePoint(month: 'Feb', price: 1299),
    PricePoint(month: 'Mar', price: 1499),
    PricePoint(month: 'Apr', price: 1499),
    PricePoint(month: 'May', price: 1499),
    PricePoint(month: 'Jun', price: 1499),
  ],
};

const List<OttSpend> ottSpendingData = [
  OttSpend(month: 'Jan', amount: 768),
  OttSpend(month: 'Feb', amount: 768),
  OttSpend(month: 'Mar', amount: 768),
  OttSpend(month: 'Apr', amount: 768),
  OttSpend(month: 'May', amount: 2267),
  OttSpend(month: 'Jun', amount: 768),
];
