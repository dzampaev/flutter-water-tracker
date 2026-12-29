import 'package:material_ui/material_ui.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        scaffoldBackgroundColor: const Color(0xFFF4F8FC),
      ),
      home: const HomeScreen(),
    );
  }
}

class WaterEntry {
  final int amount;
  final DateTime time;

  WaterEntry({required this.amount, required this.time});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int dailyGoal = 2000;

  List<WaterEntry> entries = [];

  List<WaterEntry> get todayEntries {
    final now = DateTime.now();

    return entries.where((entry) {
      return entry.time.year == now.year &&
          entry.time.month == now.month &&
          entry.time.day == now.day;
    }).toList();
  }

  int get totalWater {
    return todayEntries.fold(0, (sum, entry) => sum + entry.amount);
  }

  void addWater(int amount) {
    setState(() {
      entries.add(WaterEntry(amount: amount, time: DateTime.now()));
    });
  }

  Future<void> changeGoal() async {
    final controller = TextEditingController(text: dailyGoal.toString());

    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Daily goal'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Goal in ml',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = int.tryParse(controller.text);

                if (value != null && value > 0) {
                  Navigator.pop(context, value);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null) {
      setState(() {
        dailyGoal = result;
      });
    }
  }

  Future<void> addCustomWater() async {
    final controller = TextEditingController();

    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add water'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount in ml',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = int.tryParse(controller.text);

                if (value != null && value > 0) {
                  Navigator.pop(context, value);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null) {
      addWater(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (totalWater / dailyGoal).clamp(0.0, 1.0).toDouble();

    final remaining = (dailyGoal - totalWater).clamp(0, dailyGoal);

    final history = todayEntries.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Water Tracker 💧',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: changeGoal, icon: const Icon(Icons.settings)),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'Your daily progress',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: 190,
                    height: 190,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 13,
                            backgroundColor: Colors.blue.shade100,
                            strokeCap: StrokeCap.round,
                          ),
                        ),

                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.water_drop,
                              color: Colors.blue,
                              size: 32,
                            ),

                            const SizedBox(height: 8),

                            Text(
                              '$totalWater ml',
                              style: const TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text('of $dailyGoal ml'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    remaining == 0
                        ? 'Daily goal reached!'
                        : '$remaining ml remaining',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Add water',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              waterButton(150),
              waterButton(250),
              waterButton(500),

              FilledButton.tonalIcon(
                onPressed: addCustomWater,
                icon: const Icon(Icons.add),
                label: const Text('Custom'),
              ),
            ],
          ),

          const SizedBox(height: 30),

          const Text(
            'Today\'s history',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          if (history.isEmpty)
            const Card(
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No water added yet.')),
              ),
            )
          else
            ...history.map((entry) {
              return Card(
                elevation: 0,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE3F2FD),
                    child: Icon(Icons.water_drop, color: Colors.blue),
                  ),
                  title: Text('${entry.amount} ml'),
                  trailing: Text(
                    TimeOfDay.fromDateTime(entry.time).format(context),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget waterButton(int amount) {
    return FilledButton.tonal(
      onPressed: () => addWater(amount),
      child: Text('+ $amount ml'),
    );
  }
}
