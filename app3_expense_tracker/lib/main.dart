import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Spendly',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF24745D)),
      scaffoldBackgroundColor: const Color(0xFFF5F7F5),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
    home: const ExpenseHome(),
  );
}

class Expense {
  Expense({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;
}

class ExpenseHome extends StatefulWidget {
  const ExpenseHome({super.key});
  @override
  State<ExpenseHome> createState() => _ExpenseHomeState();
}

class _ExpenseHomeState extends State<ExpenseHome> {
  final List<Expense> _transactions = [
    Expense(
      title: 'Holiday allowance',
      amount: 85000,
      category: 'Income',
      date: DateTime.now().subtract(const Duration(days: 1)),
      isIncome: true,
    ),
    Expense(
      title: 'Lunch with friends',
      amount: 4800,
      category: 'Food',
      date: DateTime.now(),
      isIncome: false,
    ),
    Expense(
      title: 'Weekly data plan',
      amount: 3500,
      category: 'Data',
      date: DateTime.now(),
      isIncome: false,
    ),
  ];
  String _filter = 'All';
  static const _categories = [
    'All',
    'Food',
    'Transport',
    'Data',
    'Other',
    'Income',
  ];

  double get _income => _transactions
      .where((e) => e.isIncome)
      .fold(0, (sum, e) => sum + e.amount);
  double get _expenses => _transactions
      .where((e) => !e.isIncome)
      .fold(0, (sum, e) => sum + e.amount);
  List<Expense> get _visible => _transactions
      .where((e) => _filter == 'All' || e.category == _filter)
      .toList();

  Future<void> _openAdd() async {
    final expense = await Navigator.of(context).push<Expense>(
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );
    if (expense != null && mounted) {
      setState(() => _transactions.insert(0, expense));
    }
  }

  void _remove(Expense expense) {
    final index = _transactions.indexOf(expense);
    setState(() => _transactions.remove(expense));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${expense.title} removed'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => setState(
            () => _transactions.insert(
              index.clamp(0, _transactions.length).toInt(),
              expense,
            ),
          ),
        ),
      ),
    );
  }

  String _money(double value) =>
      '₦${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

  @override
  Widget build(BuildContext context) {
    final remaining = _income - _expenses;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'YOUR MONEY',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.7,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Spendly',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openAdd,
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add transaction',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF24745D), Color(0xFF174D42)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AVAILABLE BALANCE',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  _money(remaining),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 19),
                Container(height: 1, color: Colors.white24),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryAmount(
                        label: 'INCOME',
                        amount: _money(_income),
                        icon: Icons.south_west_rounded,
                      ),
                    ),
                    Expanded(
                      child: _SummaryAmount(
                        label: 'SPENT',
                        amount: _money(_expenses),
                        icon: Icons.north_east_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transactions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              Text(
                '${_visible.length} entries',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _categories
                  .map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _filter == category,
                        onSelected: (_) => setState(() => _filter = category),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          if (_visible.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Center(
                  child: Text(
                    'No transactions in this category yet.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              ),
            )
          else
            ..._visible.map(
              (expense) => Dismissible(
                key: ObjectKey(expense),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => _remove(expense),
                background: Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.only(right: 18),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 9),
                  child: ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: expense.isIncome
                            ? const Color(0xFFE2F3EC)
                            : const Color(0xFFF1EEFA),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _icon(expense.category),
                        color: expense.isIncome
                            ? const Color(0xFF24745D)
                            : const Color(0xFF6558D3),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      expense.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      '${expense.category} · ${_dateLabel(expense.date)}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Text(
                      '${expense.isIncome ? '+' : '-'}${_money(expense.amount)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: expense.isIncome
                            ? const Color(0xFF24745D)
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add transaction'),
      ),
    );
  }

  IconData _icon(String category) => switch (category) {
    'Food' => Icons.restaurant_rounded,
    'Transport' => Icons.directions_bus_rounded,
    'Data' => Icons.wifi_rounded,
    'Income' => Icons.account_balance_wallet_rounded,
    _ => Icons.shopping_bag_outlined,
  };
  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';
}

class _SummaryAmount extends StatelessWidget {
  const _SummaryAmount({
    required this.label,
    required this.amount,
    required this.icon,
  });
  final String label;
  final String amount;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .13),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                letterSpacing: 1.2,
                color: Colors.white70,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});
  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  String _category = 'Food';
  bool _income = false;
  DateTime _date = DateTime.now();
  static const _options = ['Food', 'Transport', 'Data', 'Other'];

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Expense(
        title: _title.text.trim(),
        amount: double.parse(_amount.text.trim()),
        category: _income ? 'Income' : _category,
        date: _date,
        isIncome: _income,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'New transaction',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: .08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Keep your holiday budget up to date by adding a transaction.',
              style: TextStyle(height: 1.45),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'TRANSACTION TYPE',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                label: Text('Expense'),
                icon: Icon(Icons.north_east_rounded),
              ),
              ButtonSegment(
                value: true,
                label: Text('Income'),
                icon: Icon(Icons.south_west_rounded),
              ),
            ],
            selected: {_income},
            onSelectionChanged: (value) =>
                setState(() => _income = value.first),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Title',
              hintText: 'e.g. Lunch with friends',
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Add a transaction title'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₦ ',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              final amount = double.tryParse(v?.trim() ?? '');
              return amount == null || amount <= 0
                  ? 'Enter an amount greater than zero'
                  : null;
            },
          ),
          if (!_income) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: _options
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
          ],
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text('Date  ·  ${_date.day}/${_date.month}/${_date.year}'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Save transaction'),
          ),
        ],
      ),
    ),
  );
}
