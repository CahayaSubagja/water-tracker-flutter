import 'package:flutter/material.dart';
import 'models/drink_entry.dart';
import 'screens/home_screen.dart';
import 'screens/input_screen.dart';
import 'screens/weekly_screen.dart';
import 'screens/monthly_screen.dart';
import 'services/drink_storage.dart';

void main() {
  runApp(const WaterTrackerApp());
}

class WaterTrackerApp extends StatelessWidget {
  const WaterTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Water Tracker',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF83AFE9)),
        fontFamily: 'Roboto',
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedPage = 0;
  final int dailyGoal = 2000;
  final DrinkStorage storage = DrinkStorage();
  List<DrinkEntry> drinks = [];
  bool loading = true;
  bool saving = false;
  bool loadFailed = false;

  @override
  void initState() {
    super.initState();
    loadDrinks();
  }

  Future<void> loadDrinks() async {
    setState(() {
      loading = true;
      loadFailed = false;
    });
    try {
      final savedDrinks = await storage.load();
      if (!mounted) return;
      setState(() {
        drinks = savedDrinks;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        loadFailed = true;
      });
    }
  }

  Future<void> saveChanges(List<DrinkEntry> newDrinks, String message) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await storage.save(newDrinks);
      if (!mounted) return;
      setState(() => drinks = newDrinks);
      showMessage(message);
    } catch (_) {
      if (mounted) showMessage('Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> addDrink(DateTime day) async {
    if (saving) return;
    final now = DateTime.now();
    final time = DateTime(day.year, day.month, day.day, now.hour, now.minute);
    final drink = await openInput(time);
    if (!mounted || drink == null) return;
    await saveChanges([...drinks, drink], '${drink.amount} ml added!');
  }

  Future<void> editDrink(DrinkEntry oldDrink) async {
    if (saving) return;
    final edited = await openInput(oldDrink.time, oldDrink);
    if (!mounted || edited == null) return;
    final index = drinks.indexOf(oldDrink);
    if (index == -1) return;
    final newDrinks = List<DrinkEntry>.of(drinks);
    newDrinks[index] = edited;
    await saveChanges(newDrinks, 'Drink updated!');
  }

  Future<void> deleteDrink(DrinkEntry drink) async {
    if (saving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete drink?'),
        content: Text('Remove ${drink.amount} ml from your history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final newDrinks = List<DrinkEntry>.of(drinks);
    newDrinks.remove(drink);
    await saveChanges(newDrinks, 'Drink deleted!');
  }

  Future<DrinkEntry?> openInput(DateTime time, [DrinkEntry? drink]) {
    return showModalBottomSheet<DrinkEntry>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 390),
      backgroundColor: Colors.transparent,
      builder: (context) => InputScreen(initialTime: time, drink: drink),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (loadFailed) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load drink history.'),
              TextButton(onPressed: loadDrinks, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    Widget page;
    if (selectedPage == 0) {
      page = HomeScreen(
        drinks: drinks,
        dailyGoal: dailyGoal,
        onAdd: addDrink,
        onEdit: editDrink,
        onDelete: deleteDrink,
        saving: saving,
      );
    } else if (selectedPage == 1) {
      page = WeeklyScreen(drinks: drinks, dailyGoal: dailyGoal);
    } else {
      page = MonthlyScreen(drinks: drinks, dailyGoal: dailyGoal);
    }

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool showPhoneFrame = constraints.maxWidth > 600;
            const double phoneWidth = 400;

            Widget appContent = Column(
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6E8ED),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: tabButton('Daily', 0)),
                        Expanded(child: tabButton('Weekly', 1)),
                        Expanded(child: tabButton('Monthly', 2)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (saving) const LinearProgressIndicator(minHeight: 2),
                Expanded(child: page),
              ],
            );

            if (!showPhoneFrame) {
              return SizedBox(width: double.infinity, child: appContent);
            }

            return Container(
              color: const Color(0xFFE9EDF2),
              child: Center(
                child: Container(
                  width: phoneWidth,
                  height: constraints.maxHeight > 880 ? 844 : constraints.maxHeight - 36,
                  margin: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6F8),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                    border: Border.all(color: const Color(0xFF222222), width: 5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(27),
                    child: Column(
                      children: [
                        Container(
                          height: 28,
                          alignment: Alignment.center,
                          color: const Color(0xFFF5F6F8),
                          child: Container(
                            width: 110,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Expanded(child: appContent),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget tabButton(String text, int index) {
    bool active = selectedPage == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPage = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: active ? Colors.black : Colors.black54,
          ),
        ),
      ),
    );
  }
}
