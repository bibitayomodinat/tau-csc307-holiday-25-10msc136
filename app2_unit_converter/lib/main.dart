import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Tools',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6558D3)),
      scaffoldBackgroundColor: const Color(0xFFF6F6FA),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    ),
    home: const ToolsHome(),
  );
}

class ToolsHome extends StatefulWidget {
  const ToolsHome({super.key});
  @override
  State<ToolsHome> createState() => _ToolsHomeState();
}

class _ToolsHomeState extends State<ToolsHome>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final _valueController = TextEditingController();
  String _category = 'Temperature';
  String _from = '°C';
  String _to = '°F';
  String? _result;
  final _courseController = TextEditingController();
  final _unitController = TextEditingController();
  String _grade = 'A';
  final List<_Course> _courses = [];

  static const _units = <String, List<String>>{
    'Temperature': ['°C', '°F', 'K'],
    'Length': ['m', 'cm', 'km', 'ft', 'in'],
    'Weight': ['kg', 'g', 'lb', 'oz'],
  };

  @override
  void dispose() {
    _tabs.dispose();
    _valueController.dispose();
    _courseController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _changeCategory(String? value) {
    if (value == null) return;
    setState(() {
      _category = value;
      _from = _units[value]!.first;
      _to = _units[value]!.length > 1
          ? _units[value]![1]
          : _units[value]!.first;
      _result = null;
    });
  }

  double _convert(double value) {
    if (_category == 'Temperature') {
      final celsius = switch (_from) {
        '°F' => (value - 32) * 5 / 9,
        'K' => value - 273.15,
        _ => value,
      };
      return switch (_to) {
        '°F' => celsius * 9 / 5 + 32,
        'K' => celsius + 273.15,
        _ => celsius,
      };
    }
    const lengthToMeters = {
      'm': 1.0,
      'cm': .01,
      'km': 1000.0,
      'ft': .3048,
      'in': .0254,
    };
    const weightToKg = {
      'kg': 1.0,
      'g': .001,
      'lb': .45359237,
      'oz': .028349523125,
    };
    final factors = _category == 'Length' ? lengthToMeters : weightToKg;
    return value * factors[_from]! / factors[_to]!;
  }

  void _calculate() {
    final value = double.tryParse(_valueController.text.trim());
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid number to convert.')),
      );
      return;
    }
    setState(() => _result = _convert(value).toStringAsFixed(2));
  }

  void _addCourse() {
    final name = _courseController.text.trim();
    final units = double.tryParse(_unitController.text.trim());
    if (name.isEmpty || units == null || units <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a course name and positive credit units.'),
        ),
      );
      return;
    }
    setState(() {
      _courses.add(
        _Course(
          name,
          units,
          _grade,
          const {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0}[_grade]!,
        ),
      );
      _courseController.clear();
      _unitController.clear();
    });
  }

  double get _gpa {
    if (_courses.isEmpty) return 0;
    final units = _courses.fold<double>(0, (sum, course) => sum + course.units);
    return _courses.fold<double>(
          0,
          (sum, course) => sum + course.units * course.points,
        ) /
        units;
  }

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CAMPUS TOOLKIT',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.7,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Study smarter',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.swap_horiz_rounded), text: 'Converter'),
            Tab(icon: Icon(Icons.school_outlined), text: 'CGPA'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [_converterView(purple), _cgpaView(purple)],
      ),
    );
  }

  Widget _converterView(Color accent) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    children: [
      _HeroPanel(
        icon: Icons.calculate_outlined,
        eyebrow: 'QUICK CONVERSION',
        title: 'Make every unit\nmake sense.',
        subtitle: 'Simple, accurate conversions for your everyday study needs.',
        accent: accent,
      ),
      const SizedBox(height: 22),
      const _Label('CATEGORY'),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        initialValue: _category,
        decoration: _inputDecoration(
          'Choose a category',
          Icons.grid_view_rounded,
        ),
        items: _units.keys
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: _changeCategory,
      ),
      const SizedBox(height: 18),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Label('CONVERT VALUE'),
              const SizedBox(height: 10),
              TextField(
                controller: _valueController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: _inputDecoration(
                  'Enter a number',
                  Icons.numbers_rounded,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _unitDropdown(
                      _from,
                      (v) => setState(() {
                        _from = v!;
                        _result = null;
                      }),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(Icons.arrow_forward_rounded),
                  ),
                  Expanded(
                    child: _unitDropdown(
                      _to,
                      (v) => setState(() {
                        _to = v!;
                        _result = null;
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _calculate,
        icon: const Icon(Icons.bolt_rounded),
        label: const Text('Convert now'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      if (_result != null) ...[
        const SizedBox(height: 18),
        Card(
          color: accent.withValues(alpha: .08),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Label('RESULT'),
                const SizedBox(height: 6),
                Text(
                  '$_result $_to',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                Text(
                  '${_valueController.text} $_from converted to $_to',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  Widget _unitDropdown(String value, ValueChanged<String?> onChanged) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
        items: _units[_category]!
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      );

  Widget _cgpaView(Color accent) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    children: [
      _HeroPanel(
        icon: Icons.auto_graph_rounded,
        eyebrow: 'ACADEMIC SNAPSHOT',
        title: 'Your progress,\nat a glance.',
        subtitle: 'Add courses and grades to calculate your current GPA.',
        accent: accent,
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT GPA',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Grade point average',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
            Text(
              _gpa.toStringAsFixed(2),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      const _Label('ADD A COURSE'),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _courseController,
                decoration: _inputDecoration(
                  'Course name or code',
                  Icons.menu_book_outlined,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _unitController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration(
                        'Credit units',
                        Icons.tune_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _grade,
                      decoration: _inputDecoration(
                        'Grade',
                        Icons.grade_outlined,
                      ),
                      items: ['A', 'B', 'C', 'D', 'E', 'F']
                          .map(
                            (g) => DropdownMenuItem(value: g, child: Text(g)),
                          )
                          .toList(),
                      onChanged: (g) => setState(() => _grade = g!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _addCourse,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add course'),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const _Label('COURSE BREAKDOWN'),
          Text(
            '${_courses.length} courses',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
      const SizedBox(height: 8),
      if (_courses.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Center(
              child: Text(
                'Your courses will show here.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          ),
        )
      else
        ..._courses.asMap().entries.map((entry) {
          final i = entry.key;
          final course = entry.value;
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: accent.withValues(alpha: .1),
                child: Text(
                  course.grade,
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                course.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${course.units} credits - ${course.points} grade points',
              ),
              trailing: IconButton(
                tooltip: 'Remove course',
                onPressed: () => setState(() => _courses.removeAt(i)),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          );
        }),
    ],
  );

  InputDecoration _inputDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 19),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest
            .withValues(alpha: .42),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
      );
}

class _Course {
  const _Course(this.name, this.units, this.grade, this.points);
  final String name;
  final double units;
  final String grade;
  final int points;
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontSize: 10,
      letterSpacing: 1.3,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.accent,
  });
  final IconData icon;
  final String eyebrow;
  final String title;
  final String subtitle;
  final Color accent;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(21),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [accent, Color.lerp(accent, Colors.black, .18)!],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 51,
          height: 51,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: Colors.white, size: 27),
        ),
      ],
    ),
  );
}
