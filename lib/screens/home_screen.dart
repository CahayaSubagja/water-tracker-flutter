import 'package:flutter/material.dart';
import '../models/drink_entry.dart';

class HomeScreen extends StatefulWidget {
  final List<DrinkEntry> drinks;
  final int dailyGoal;
  final void Function(DateTime) onAdd;
  final void Function(DrinkEntry) onEdit;
  final void Function(DrinkEntry) onDelete;
  final bool saving;

  const HomeScreen({
    super.key,
    required this.drinks,
    required this.dailyGoal,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.saving,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDay = DateTime.now();

  bool sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String timeText(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> chooseDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDay,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() => selectedDay = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<DrinkEntry> todayDrinks = widget.drinks
        .where((drink) => sameDay(drink.time, selectedDay))
        .toList();
    todayDrinks.sort((a, b) => b.time.compareTo(a.time));
    int total = todayDrinks.fold(0, (sum, drink) => sum + drink.amount);
    double progress = (total / widget.dailyGoal).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: todayDrinks.isEmpty ? 2 : todayDrinks.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) return dailySummary(total, progress);
                if (todayDrinks.isEmpty) {
                  return Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE1E1E1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Center(
                      child: Text(
                        'No drinks yet. Tap + Drink to start!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  );
                }
                final drink = todayDrinks[index - 1];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1E1E1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.water_drop_outlined, color: Color(0xFF699EE2)),
                    ),
                    title: Text(
                      '${drink.amount} ml',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    subtitle: Text(timeText(drink.time)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit drink',
                          visualDensity: VisualDensity.compact,
                          onPressed: widget.saving ? null : () => widget.onEdit(drink),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Delete drink',
                          visualDensity: VisualDensity.compact,
                          onPressed: widget.saving ? null : () => widget.onDelete(drink),
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: widget.saving ? null : () => widget.onAdd(selectedDay),
              icon: const Icon(Icons.add),
              label: const Text('Drink'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF83AFE9),
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget dailySummary(int total, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Water Tracker',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Stay hydrated, stay on track',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 74,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            itemBuilder: (context, index) {
              final now = DateTime.now();
              DateTime day = DateTime(now.year, now.month, now.day - 6 + index);
              bool chosen = sameDay(day, selectedDay);
              const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
              return GestureDetector(
                onTap: () => setState(() => selectedDay = day),
                child: Container(
                  width: 54,
                  margin: const EdgeInsets.only(right: 6),
                  child: Column(
                    children: [
                      Text(names[day.weekday - 1], style: const TextStyle(fontSize: 11)),
                      const SizedBox(height: 7),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: chosen ? const Color(0xFF83AFE9) : const Color(0xFFE4E4E4),
                        child: Text(
                          '${day.day}',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: chosen ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                '${selectedDay.day}/${selectedDay.month}/${selectedDay.year}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            TextButton.icon(
              onPressed: chooseDay,
              icon: const Icon(Icons.calendar_today, size: 16),
              label: const Text('Choose date'),
            ),
          ],
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFE1E1E1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Water intake', style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 7),
              Text(
                '$total ml / ${widget.dailyGoal} ml',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFF83AFE9),
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 8),
              Text(
                '${(total / widget.dailyGoal * 100).round()}% of your daily goal',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Drink history',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
