class DrinkEntry {
  final int amount;
  final DateTime time;

  DrinkEntry({required this.amount, required this.time});

  // Convert a drink to data that can be saved on the device.
  Map<String, dynamic> toJson() {
    return {'amount': amount, 'time': time.toIso8601String()};
  }

  factory DrinkEntry.fromJson(Map<String, dynamic> json) {
    return DrinkEntry(
      amount: json['amount'] as int,
      time: DateTime.parse(json['time'] as String),
    );
  }
}
