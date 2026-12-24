export interface FlutterSourceFile {
  path: string;
  label: string;
  language: 'yaml' | 'dart' | 'markdown';
  content: string;
}

export const FLUTTER_FILES: FlutterSourceFile[] = [
  {
    path: 'pubspec.yaml',
    label: 'pubspec.yaml',
    language: 'yaml',
    content: `name: monefy_widdcally
description: Aplikasi catatan keuangan pribadi bergaya iOS (Monefy WiddCally).
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=3.3.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.2
  shared_preferences: ^2.3.2
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

flutter:
  uses-material-design: true
`,
  },
  {
    path: 'lib/main.dart',
    label: 'main.dart',
    language: 'dart',
    content: `import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/finance_provider.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/wallets_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final provider = FinanceProvider();
  await provider.load();

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const MonefyWiddCallyApp(),
    ),
  );
}

class MonefyWiddCallyApp extends StatelessWidget {
  const MonefyWiddCallyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<FinanceProvider>().isDarkMode;

    return MaterialApp(
      title: 'Monefy WiddCally',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F9FB),
        colorSchemeSeed: const Color(0xFF007AFF),
        cardColor: Colors.white,
        fontFamily: '.SF Pro Text',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          foregroundColor: Color(0xFF111827),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0D11),
        colorSchemeSeed: const Color(0xFF007AFF),
        cardColor: const Color(0xFF161A22),
        fontFamily: '.SF Pro Text',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0D11),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          foregroundColor: Colors.white,
        ),
      ),
      home: const RootTabShell(),
    );
  }
}

class RootTabShell extends StatefulWidget {
  const RootTabShell({super.key});

  @override
  State<RootTabShell> createState() => _RootTabShellState();
}

class _RootTabShellState extends State<RootTabShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    HistoryScreen(),
    WalletsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: CupertinoTabBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        activeColor: const Color(0xFF0A84FF),
        backgroundColor: Theme.of(context).cardColor.withOpacity(0.95),
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.25),
            width: 0.5,
          ),
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chart_pie),
            activeIcon: Icon(CupertinoIcons.chart_pie_fill),
            label: 'Ringkasan',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.list_bullet),
            activeIcon: Icon(CupertinoIcons.list_bullet),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.creditcard),
            activeIcon: Icon(CupertinoIcons.creditcard_fill),
            label: 'Dompet',
          ),
        ],
      ),
    );
  }
}
`,
  },
  {
    path: 'lib/models/finance_models.dart',
    label: 'finance_models.dart',
    language: 'dart',
    content: `import 'package:flutter/cupertino.dart';

enum TransactionType { expense, income, transfer }

enum PeriodMode { day, week, month, year, all }

class FinanceCategory {
  final String id;
  final String name;
  final TransactionType type;
  final IconData icon;
  final Color color;

  const FinanceCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });
}

class WalletAccount {
  final String id;
  final String name;
  final String subtitle;
  final double initialBalance;
  final Color color;
  final IconData icon;

  const WalletAccount({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.initialBalance,
    required this.color,
    required this.icon,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'initialBalance': initialBalance,
        'color': color.value,
      };

  factory WalletAccount.fromJson(Map<String, dynamic> json) => WalletAccount(
        id: json['id'] as String,
        name: json['name'] as String,
        subtitle: (json['subtitle'] ?? 'Dompet') as String,
        initialBalance: (json['initialBalance'] as num).toDouble(),
        color: Color((json['color'] ?? 0xFF0A84FF) as int),
        icon: CupertinoIcons.creditcard_fill,
      );
}

class FinanceTransaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String categoryId;
  final String walletId;
  final String? toWalletId;
  final String note;
  final DateTime date;

  const FinanceTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.walletId,
    this.toWalletId,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'categoryId': categoryId,
        'walletId': walletId,
        'toWalletId': toWalletId,
        'note': note,
        'date': date.toIso8601String(),
      };

  factory FinanceTransaction.fromJson(Map<String, dynamic> json) =>
      FinanceTransaction(
        id: json['id'] as String,
        type: TransactionType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => TransactionType.expense,
        ),
        amount: (json['amount'] as num).toDouble(),
        categoryId: json['categoryId'] as String,
        walletId: json['walletId'] as String,
        toWalletId: json['toWalletId'] as String?,
        note: (json['note'] ?? '') as String,
        date: DateTime.parse(json['date'] as String),
      );
}
`,
  },
  {
    path: 'lib/providers/finance_provider.dart',
    label: 'finance_provider.dart',
    language: 'dart',
    content: `import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/finance_models.dart';

class FinanceProvider extends ChangeNotifier {
  static const _txKey = 'monefy_widdcally_tx_v1';
  static const _walletKey = 'monefy_widdcally_wallets_v1';
  static const _darkKey = 'monefy_widdcally_dark_v1';

  final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool isDarkMode = false;
  PeriodMode periodMode = PeriodMode.month;
  DateTime anchorDate = DateTime.now();

  final List<FinanceCategory> categories = [
    // Pengeluaran (10 kategori)
    const FinanceCategory(id: 'food', name: 'Makanan', type: TransactionType.expense, icon: CupertinoIcons.cart_fill, color: Color(0xFFDC2626)),
    const FinanceCategory(id: 'transport', name: 'Transportasi', type: TransactionType.expense, icon: CupertinoIcons.car_detailed, color: Color(0xFF007AFF)),
    const FinanceCategory(id: 'shopping', name: 'Belanja', type: TransactionType.expense, icon: CupertinoIcons.bag_fill, color: Color(0xFF334155)),
    const FinanceCategory(id: 'bills', name: 'Tagihan', type: TransactionType.expense, icon: CupertinoIcons.bolt_fill, color: Color(0xFFB45309)),
    const FinanceCategory(id: 'education', name: 'Pendidikan', type: TransactionType.expense, icon: CupertinoIcons.book_fill, color: Color(0xFF0F766E)),
    const FinanceCategory(id: 'health', name: 'Kesehatan', type: TransactionType.expense, icon: CupertinoIcons.heart_fill, color: Color(0xFFB91C1C)),
    const FinanceCategory(id: 'leisure', name: 'Hiburan', type: TransactionType.expense, icon: CupertinoIcons.game_controller_solid, color: Color(0xFF475569)),
    const FinanceCategory(id: 'internet', name: 'Internet', type: TransactionType.expense, icon: CupertinoIcons.wifi, color: Color(0xFF2563EB)),
    const FinanceCategory(id: 'housing', name: 'Kebutuhan rumah', type: TransactionType.expense, icon: CupertinoIcons.house_fill, color: Color(0xFF64748B)),
    const FinanceCategory(id: 'expense_other', name: 'Lainnya', type: TransactionType.expense, icon: CupertinoIcons.ellipsis_circle_fill, color: Color(0xFF94A3B8)),

    // Pemasukan (6 kategori)
    const FinanceCategory(id: 'salary', name: 'Gaji', type: TransactionType.income, icon: CupertinoIcons.briefcase_fill, color: Color(0xFF15803D)),
    const FinanceCategory(id: 'business', name: 'Bisnis', type: TransactionType.income, icon: CupertinoIcons.building_2_fill, color: Color(0xFF16A34A)),
    const FinanceCategory(id: 'freelance', name: 'Freelance', type: TransactionType.income, icon: CupertinoIcons.money_dollar_circle_fill, color: Color(0xFF059669)),
    const FinanceCategory(id: 'invest', name: 'Investasi', type: TransactionType.income, icon: CupertinoIcons.graph_circle_fill, color: Color(0xFF007AFF)),
    const FinanceCategory(id: 'gift', name: 'Hadiah', type: TransactionType.income, icon: CupertinoIcons.gift_fill, color: Color(0xFF0F766E)),
    const FinanceCategory(id: 'income_other', name: 'Lainnya', type: TransactionType.income, icon: CupertinoIcons.ellipsis_circle_fill, color: Color(0xFF64748B)),
  ];

  void addCategory(FinanceCategory category) {
    categories.add(category);
    notifyListeners();
  }

  void updateCategory(String id, {String? name, IconData? icon, Color? color}) {
    final idx = categories.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final old = categories[idx];
    categories[idx] = FinanceCategory(
      id: old.id,
      name: name ?? old.name,
      type: old.type,
      icon: icon ?? old.icon,
      color: color ?? old.color,
    );
    notifyListeners();
  }

  void deleteCategory(String id) {
    final idx = categories.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final target = categories[idx];
    final sameType = categories.where((c) => c.type == target.type && c.id != id).toList();
    if (sameType.isEmpty) return;
    final fallbackId = sameType.first.id;
    categories.removeAt(idx);
    transactions = transactions.map((tx) {
      if (tx.categoryId != id) return tx;
      return FinanceTransaction(
        id: tx.id,
        type: tx.type,
        amount: tx.amount,
        categoryId: fallbackId,
        walletId: tx.walletId,
        toWalletId: tx.toWalletId,
        note: tx.note,
        date: tx.date,
      );
    }).toList();
    _persist();
    notifyListeners();
  }

  List<WalletAccount> wallets = const [
    WalletAccount(id: 'tunai', name: 'Tunai', subtitle: 'Dompet harian', initialBalance: 650000, color: Color(0xFF059669), icon: CupertinoIcons.money_dollar),
    WalletAccount(id: 'bca', name: 'BCA', subtitle: 'Rekening utama', initialBalance: 12450000, color: Color(0xFF0A84FF), icon: CupertinoIcons.building_2_fill),
    WalletAccount(id: 'gopay', name: 'GoPay', subtitle: 'E-wallet', initialBalance: 485000, color: Color(0xFF00AA13), icon: CupertinoIcons.creditcard_fill),
  ];

  List<FinanceTransaction> transactions = [];

  String formatRupiah(double value) => _idrFormat.format(value);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool(_darkKey) ?? false;

    final rawWallets = prefs.getString(_walletKey);
    if (rawWallets != null) {
      final decoded = jsonDecode(rawWallets) as List<dynamic>;
      wallets = decoded
          .map((e) => WalletAccount.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final rawTx = prefs.getString(_txKey);
    if (rawTx != null) {
      final decoded = jsonDecode(rawTx) as List<dynamic>;
      transactions = decoded
          .map((e) => FinanceTransaction.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      final now = DateTime.now();
      transactions = [
        FinanceTransaction(
          id: 'seed-1',
          type: TransactionType.income,
          amount: 11500000,
          categoryId: 'salary',
          walletId: 'bca',
          note: 'Gaji bulanan',
          date: now.subtract(const Duration(days: 3)),
        ),
        FinanceTransaction(
          id: 'seed-2',
          type: TransactionType.expense,
          amount: 320000,
          categoryId: 'food',
          walletId: 'gopay',
          note: 'Belanja mingguan',
          date: now.subtract(const Duration(days: 1)),
        ),
        FinanceTransaction(
          id: 'seed-3',
          type: TransactionType.expense,
          amount: 125000,
          categoryId: 'transport',
          walletId: 'tunai',
          note: 'Bensin & tol',
          date: now,
        ),
      ];
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, isDarkMode);
    await prefs.setString(
      _walletKey,
      jsonEncode(wallets.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _txKey,
      jsonEncode(transactions.map((e) => e.toJson()).toList()),
    );
  }

  void toggleDarkMode() {
    isDarkMode = !isDarkMode;
    _persist();
    notifyListeners();
  }

  void setPeriodMode(PeriodMode mode) {
    periodMode = mode;
    notifyListeners();
  }

  void shiftPeriod(int delta) {
    if (periodMode == PeriodMode.month) {
      anchorDate = DateTime(anchorDate.year, anchorDate.month + delta, 1);
    } else if (periodMode == PeriodMode.year) {
      anchorDate = DateTime(anchorDate.year + delta, anchorDate.month, 1);
    } else if (periodMode == PeriodMode.week) {
      anchorDate = anchorDate.add(Duration(days: 7 * delta));
    } else if (periodMode == PeriodMode.day) {
      anchorDate = anchorDate.add(Duration(days: delta));
    }
    notifyListeners();
  }

  String get periodLabel {
    switch (periodMode) {
      case PeriodMode.day:
        return DateFormat('d MMM yyyy', 'id_ID').format(anchorDate);
      case PeriodMode.week:
        return 'Minggu \${DateFormat('d MMM', 'id_ID').format(anchorDate)}';
      case PeriodMode.month:
        return DateFormat('MMMM yyyy', 'id_ID').format(anchorDate);
      case PeriodMode.year:
        return '\${anchorDate.year}';
      case PeriodMode.all:
        return 'Semua Waktu';
    }
  }

  List<FinanceTransaction> get filteredTransactions {
    return transactions.where((tx) {
      switch (periodMode) {
        case PeriodMode.all:
          return true;
        case PeriodMode.year:
          return tx.date.year == anchorDate.year;
        case PeriodMode.month:
          return tx.date.year == anchorDate.year &&
              tx.date.month == anchorDate.month;
        case PeriodMode.day:
          return tx.date.year == anchorDate.year &&
              tx.date.month == anchorDate.month &&
              tx.date.day == anchorDate.day;
        case PeriodMode.week:
          final diff = tx.date.difference(anchorDate).inDays.abs();
          return diff <= 6;
      }
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double get totalIncome => filteredTransactions
      .where((t) => t.type == TransactionType.income)
      .fold(0, (s, t) => s + t.amount);

  double get totalExpense => filteredTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (s, t) => s + t.amount);

  Map<String, double> totalsByCategory(TransactionType type) {
    final map = <String, double>{};
    for (final tx in filteredTransactions.where((t) => t.type == type)) {
      map[tx.categoryId] = (map[tx.categoryId] ?? 0) + tx.amount;
    }
    return map;
  }

  double balanceOf(String walletId) {
    final w = wallets.firstWhere((e) => e.id == walletId);
    double balance = w.initialBalance;
    for (final tx in transactions) {
      if (tx.type == TransactionType.income && tx.walletId == walletId) {
        balance += tx.amount;
      } else if (tx.type == TransactionType.expense && tx.walletId == walletId) {
        balance -= tx.amount;
      } else if (tx.type == TransactionType.transfer) {
        if (tx.walletId == walletId) balance -= tx.amount;
        if (tx.toWalletId == walletId) balance += tx.amount;
      }
    }
    return balance;
  }

  double get netWorth =>
      wallets.fold(0, (sum, w) => sum + balanceOf(w.id));

  FinanceCategory categoryById(String id) => categories.firstWhere(
        (c) => c.id == id,
        orElse: () => categories.first,
      );

  WalletAccount walletById(String id) => wallets.firstWhere(
        (w) => w.id == id,
        orElse: () => wallets.first,
      );

  void addTransaction(FinanceTransaction tx) {
    transactions = [tx, ...transactions];
    _persist();
    notifyListeners();
  }

  void deleteTransaction(String id) {
    transactions = transactions.where((t) => t.id != id).toList();
    _persist();
    notifyListeners();
  }

  void addWallet(WalletAccount wallet) {
    wallets = [...wallets, wallet];
    _persist();
    notifyListeners();
  }
}
`,
  },
  {
    path: 'lib/widgets/monefy_donut_chart.dart',
    label: 'monefy_donut_chart.dart',
    language: 'dart',
    content: `import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/finance_models.dart';

class MonefyDonutChart extends StatelessWidget {
  final List<FinanceCategory> categories;
  final Map<String, double> totals;
  final double totalAmount;
  final String centerLabel;
  final String centerValue;
  final String subValue;
  final ValueChanged<FinanceCategory> onCategoryTap;

  const MonefyDonutChart({
    super.key,
    required this.categories,
    required this.totals,
    required this.totalAmount,
    required this.centerLabel,
    required this.centerValue,
    required this.subValue,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, 340.0);
        final center = size / 2;
        final bubbleRingRadius = size * 0.41;

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size * 0.58, size * 0.58),
                painter: _DonutPainter(
                  categories: categories,
                  totals: totals,
                  totalAmount: totalAmount,
                  trackColor: Theme.of(context).dividerColor.withOpacity(0.18),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    centerValue,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subValue,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
              ...List.generate(categories.length, (i) {
                final cat = categories[i];
                final angle = -math.pi / 2 + (2 * math.pi * i / categories.length);
                final dx = center + bubbleRingRadius * math.cos(angle) - 24;
                final dy = center + bubbleRingRadius * math.sin(angle) - 24;
                final spent = totals[cat.id] ?? 0;

                return Positioned(
                  left: dx,
                  top: dy,
                  child: GestureDetector(
                    onTap: () => onCategoryTap(cat),
                    child: Column(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: spent > 0
                                ? cat.color.withOpacity(0.15)
                                : Colors.grey.withOpacity(0.12),
                          ),
                          child: Icon(
                            cat.icon,
                            size: 20,
                            color: spent > 0 ? cat.color : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          cat.name,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<FinanceCategory> categories;
  final Map<String, double> totals;
  final double totalAmount;
  final Color trackColor;

  _DonutPainter({
    required this.categories,
    required this.totals,
    required this.totalAmount,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 20.0;
    final rect = Offset.zero & size;
    final drawRect = rect.deflate(stroke / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawArc(drawRect, 0, math.pi * 2, false, trackPaint);

    if (totalAmount <= 0) return;

    double start = -math.pi / 2;
    for (final cat in categories) {
      final value = totals[cat.id] ?? 0;
      if (value <= 0) continue;
      final sweep = (value / totalAmount) * math.pi * 2;
      final paint = Paint()
        ..color = cat.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(drawRect, start, math.max(0.02, sweep - 0.03), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.totalAmount != totalAmount || oldDelegate.totals != totals;
}
`,
  },
  {
    path: 'lib/screens/home_screen.dart',
    label: 'home_screen.dart',
    language: 'dart',
    content: `import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/finance_models.dart';
import '../providers/finance_provider.dart';
import '../widgets/monefy_donut_chart.dart';
import 'add_transaction_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TransactionType _chartType = TransactionType.expense;

  void _openEntry(BuildContext context, TransactionType type, {String? categoryId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(
        initialType: type,
        initialCategoryId: categoryId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FinanceProvider>();
    final categories = store.categories.where((c) => c.type == _chartType).toList();
    final totals = store.totalsByCategory(_chartType);
    final activeTotal = _chartType == TransactionType.expense
        ? store.totalExpense
        : store.totalIncome;
    final net = store.totalIncome - store.totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Monefy WiddCally',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: store.toggleDarkMode,
            icon: Icon(
              store.isDarkMode
                  ? CupertinoIcons.sun_max_fill
                  : CupertinoIcons.moon_fill,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Period switcher
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => store.shiftPeriod(-1),
                  icon: const Icon(CupertinoIcons.chevron_left),
                ),
                Text(
                  store.periodLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                IconButton(
                  onPressed: () => store.shiftPeriod(1),
                  icon: const Icon(CupertinoIcons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Donut card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  CupertinoSlidingSegmentedControl<TransactionType>(
                    groupValue: _chartType,
                    children: const {
                      TransactionType.expense: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('Pengeluaran'),
                      ),
                      TransactionType.income: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('Pemasukan'),
                      ),
                    },
                    onValueChanged: (value) {
                      if (value != null) setState(() => _chartType = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  MonefyDonutChart(
                    categories: categories,
                    totals: totals,
                    totalAmount: activeTotal,
                    centerLabel: _chartType == TransactionType.expense
                        ? 'Pengeluaran'
                        : 'Pemasukan',
                    centerValue: store.formatRupiah(activeTotal),
                    subValue: 'Saldo \${store.formatRupiah(net)}',
                    onCategoryTap: (cat) => _openEntry(
                      context,
                      _chartType,
                      categoryId: cat.id,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _openEntry(context, TransactionType.expense),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE11D48),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(CupertinoIcons.minus),
                          label: const Text('Pengeluaran'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _openEntry(context, TransactionType.income),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF059669),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(CupertinoIcons.plus),
                          label: const Text('Pemasukan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
`,
  },
  {
    path: 'lib/screens/add_transaction_sheet.dart',
    label: 'add_transaction_sheet.dart',
    language: 'dart',
    content: `import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/finance_models.dart';
import '../providers/finance_provider.dart';

class AddTransactionSheet extends StatefulWidget {
  final TransactionType initialType;
  final String? initialCategoryId;

  const AddTransactionSheet({
    super.key,
    required this.initialType,
    this.initialCategoryId,
  });

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  late TransactionType _type;
  String _amount = '0';
  String _note = '';
  String? _categoryId;
  String? _walletId;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _categoryId = widget.initialCategoryId;
  }

  void _tapKey(String key) {
    setState(() {
      if (key == 'del') {
        _amount = _amount.length <= 1
            ? '0'
            : _amount.substring(0, _amount.length - 1);
      } else if (_amount.length < 11) {
        _amount = _amount == '0'
            ? (key == '0' || key == '000' ? '0' : key)
            : '$_amount$key';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<FinanceProvider>();
    final cats = store.categories.where((c) => c.type == _type).toList();
    _categoryId ??= cats.first.id;
    _walletId ??= store.wallets.first.id;

    final parsed = double.tryParse(_amount) ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            store.formatRupiah(parsed),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: _type == TransactionType.expense
                  ? const Color(0xFFE11D48)
                  : const Color(0xFF059669),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Catatan singkat (opsional)',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => _note = v,
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.3,
            children: ['7', '8', '9', '4', '5', '6', '1', '2', '3', '000', '0', 'del']
                .map(
                  (k) => FilledButton.tonal(
                    onPressed: () => _tapKey(k),
                    child: k == 'del'
                        ? const Icon(CupertinoIcons.delete_left)
                        : Text(k, style: const TextStyle(fontSize: 18)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: parsed <= 0
                  ? null
                  : () {
                      store.addTransaction(
                        FinanceTransaction(
                          id: 'tx-\${DateTime.now().millisecondsSinceEpoch}',
                          type: _type,
                          amount: parsed,
                          categoryId: _categoryId!,
                          walletId: _walletId!,
                          note: _note.trim(),
                          date: DateTime.now(),
                        ),
                      );
                      Navigator.pop(context);
                    },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Simpan Transaksi'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
`,
  },
  {
    path: 'lib/screens/history_screen.dart',
    label: 'history_screen.dart',
    language: 'dart',
    content: `import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/finance_models.dart';
import '../providers/finance_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FinanceProvider>();
    final items = store.filteredTransactions;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: items.isEmpty
          ? const Center(child: Text('Belum ada transaksi pada periode ini.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final tx = items[index];
                final cat = store.categoryById(tx.categoryId);
                final wallet = store.walletById(tx.walletId);
                final isExpense = tx.type == TransactionType.expense;

                return Dismissible(
                  key: ValueKey(tx.id),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => showCupertinoDialog<bool>(
                    context: context,
                    builder: (ctx) => CupertinoAlertDialog(
                      title: const Text('Hapus Transaksi'),
                      content: const Text('Yakin ingin menghapus catatan transaksi ini?'),
                      actions: [
                        CupertinoDialogAction(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Batal'),
                        ),
                        CupertinoDialogAction(
                          isDestructiveAction: true,
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  ),
                  onDismissed: (_) => store.deleteTransaction(tx.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(CupertinoIcons.trash, color: Colors.white),
                  ),
                  child: ListTile(
                    tileColor: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: cat.color.withOpacity(0.14),
                      child: Icon(cat.icon, color: cat.color, size: 18),
                    ),
                    title: Text(
                      tx.note.isEmpty ? cat.name : tx.note,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '\${cat.name} · \${wallet.name} · \${DateFormat('d MMM HH:mm', 'id_ID').format(tx.date)}',
                    ),
                    trailing: Text(
                      '\${isExpense ? '-' : '+'}\${store.formatRupiah(tx.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isExpense
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF16A34A),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
`,
  },
  {
    path: 'lib/screens/wallets_screen.dart',
    label: 'wallets_screen.dart',
    language: 'dart',
    content: `import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Dompet & Saldo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Kekayaan Bersih', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 4),
                Text(
                  store.formatRupiah(store.netWorth),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...store.wallets.map(
            (w) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: w.color.withOpacity(0.15),
                  child: Icon(w.icon, color: w.color),
                ),
                title: Text(w.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(w.subtitle),
                trailing: Text(
                  store.formatRupiah(store.balanceOf(w.id)),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
`,
  },
  {
    path: 'README.md',
    label: 'Cara Build iOS',
    language: 'markdown',
    content: `# Monefy WiddCally (Flutter / Dart untuk iOS)

## Persiapan di macOS + Xcode
1. Pastikan Flutter SDK & Xcode sudah terpasang (\`flutter doctor\`).
2. Buat proyek baru:
   \`\`\`bash
   flutter create monefy_widdcally --org com.widdcally --platforms ios
   cd monefy_widdcally
   \`\`\`
3. Ganti isi \`pubspec.yaml\` dan salin seluruh file di dalam folder \`lib/\`.
4. Jalankan perintah berikut:
   \`\`\`bash
   flutter pub get
   cd ios && pod install && cd ..
   flutter run -d iphone
   \`\`\`
5. Untuk build rilis IPA (TestFlight / App Store):
   \`\`\`bash
   flutter build ipa --release
   \`\`\`
`,
  },
];
