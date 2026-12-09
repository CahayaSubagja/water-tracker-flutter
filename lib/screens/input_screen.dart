import 'package:flutter/material.dart';
import '../models/drink_entry.dart';

class InputScreen extends StatefulWidget {
  final DateTime initialTime;
  final DrinkEntry? drink;

  const InputScreen({super.key, required this.initialTime, this.drink});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController amountController;
  late DateTime chosenTime;

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(
      text: '${widget.drink?.amount ?? 300}',
    );
    chosenTime = widget.initialTime;
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void changeAmount(int difference) {
    int oldAmount = int.tryParse(amountController.text) ?? 0;
    int newAmount = oldAmount + difference;
    if (newAmount < 0) newAmount = 0;
    setState(() => amountController.text = '$newAmount');
  }

  Future<void> chooseTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(chosenTime),
    );
    if (picked != null && mounted) {
      setState(() {
        chosenTime = DateTime(chosenTime.year, chosenTime.month,
            chosenTime.day, picked.hour, picked.minute);
      });
    }
  }

  void saveDrink() {
    if (!formKey.currentState!.validate()) return;
    final amount = int.parse(amountController.text.trim());
    Navigator.pop(context, DrinkEntry(amount: amount, time: chosenTime));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Color(0xFFF5F6F8),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.drink == null
                              ? 'How much did you drink?'
                              : 'Edit drink',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  Text('${chosenTime.day}/${chosenTime.month}/${chosenTime.year}'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFE1E1E1), borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        IconButton(onPressed: () => changeAmount(-50), icon: const Icon(Icons.remove_circle, color: Color(0xFF83AFE9))),
                        Expanded(
                          child: TextFormField(
                            key: const Key('amountField'),
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(suffixText: 'ml', border: InputBorder.none, errorMaxLines: 2),
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                            validator: (value) {
                              final amount = int.tryParse(value?.trim() ?? '');
                              if (amount == null || amount <= 0) {
                                return 'Enter a positive amount';
                              }
                              if (amount > 100000) return 'Amount is too large';
                              return null;
                            },
                          ),
                        ),
                        IconButton(onPressed: () => changeAmount(50), icon: const Icon(Icons.add_circle, color: Color(0xFF83AFE9))),
                        const Icon(Icons.local_drink_outlined, size: 36, color: Colors.black54),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    tileColor: const Color(0xFFE1E1E1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    title: const Text('Input Time'),
                    trailing: TextButton(
                      onPressed: chooseTime,
                      child: Text('${chosenTime.hour.toString().padLeft(2, '0')}:${chosenTime.minute.toString().padLeft(2, '0')}'),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveDrink,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF83AFE9), foregroundColor: Colors.black87, padding: const EdgeInsets.all(16)),
                      child: Text(widget.drink == null ? 'Confirm' : 'Save changes', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
