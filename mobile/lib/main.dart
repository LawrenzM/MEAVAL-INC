import 'package:flutter/material.dart';

import 'device_setup_page.dart';
import 'notification_service.dart';

const _blue = Color(0xff2764d5);
const _navy = Color(0xff103875);
const _canvas = Color(0xffe7f0ff);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PetMateServices.initialize();
  runApp(const PetMateApp());
}

class PetMateApp extends StatelessWidget {
  const PetMateApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'PetMate',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: _blue),
      scaffoldBackgroundColor: _canvas,
      fontFamily: 'sans',
    ),
    home: const PetMateHome(),
  );
}

class PetMateHome extends StatefulWidget {
  const PetMateHome({super.key});

  @override
  State<PetMateHome> createState() => _PetMateHomeState();
}

class _PetMateHomeState extends State<PetMateHome> {
  int _tab = 0;
  int _portions = 1;
  bool _foodNow = false;
  final _scheduleEnabled = [true, true, false];

  @override
  Widget build(BuildContext context) {
    final pages = [_home(), _schedule(), _history(), _alerts()];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: pages[_tab]),
            _bottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _page(List<Widget> children) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
    children: children,
  );

  Widget _blueHeader(String title, String subtitle, {String icon = '🐾'}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: _blue,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xffdce8ff),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 29,
              backgroundColor: Colors.white,
              child: Text(icon, style: const TextStyle(fontSize: 32)),
            ),
          ],
        ),
      );

  Widget _home() => _page([
    _blueHeader("Bailey's bowl", 'Updated · 1 min ago', icon: '🐶'),
    const SizedBox(height: 18),
    Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Next meal', style: TextStyle(fontSize: 15, color: _navy)),
          const SizedBox(height: 5),
          const Text(
            '6:00 PM',
            style: TextStyle(
              color: _blue,
              fontSize: 39,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Text('Manual portion', style: TextStyle(fontSize: 14)),
              const Spacer(),
              _roundButton(
                Icons.remove,
                () => setState(() => _portions = (_portions - 1).clamp(1, 5)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '$_portions',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _roundButton(
                Icons.add,
                () => setState(() => _portions = (_portions + 1).clamp(1, 5)),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => setState(() => _foodNow = true),
              style: FilledButton.styleFrom(
                backgroundColor: _blue,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: Text(
                _foodNow ? '✓ Food dispensed' : 'Feed Bailey Now',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    _foodCard(),
    const SizedBox(height: 16),
    _waterCard(),
    const Padding(
      padding: EdgeInsets.only(top: 12),
      child: Text(
        "The address only I can't tell if water is safe to drink.",
        style: TextStyle(fontSize: 11, color: Color(0xff5374a7)),
      ),
    ),
  ]);

  Widget _roundButton(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: CircleAvatar(
      radius: 17,
      backgroundColor: const Color(0xffe6efff),
      child: Icon(icon, size: 21, color: _blue),
    ),
  );

  Widget _foodCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      border: Border.all(color: _navy, width: 1.5),
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text(
              'Food in feeder',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            Spacer(),
            Text('↓ Low', style: TextStyle(fontSize: 13)),
          ],
        ),
        const SizedBox(height: 11),
        Container(
          height: 40,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xff5a78ad)),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            children: List.generate(
              5,
              (index) => Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 2),
                  color: index == 0 ? _blue : const Color(0xffe6efff),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Bailey's kibble is running low. Please refill.",
          style: TextStyle(fontSize: 11, color: Color(0xff5271a0)),
        ),
      ],
    ),
  );

  Widget _waterCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Container(
          height: 104,
          width: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xffaac6f1),
            border: Border.all(color: _navy, width: 2),
          ),
        ),
        const SizedBox(width: 20),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Water supply', style: TextStyle(fontSize: 14)),
            Text(
              'Enough',
              style: TextStyle(
                fontSize: 27,
                color: _blue,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '↓ Cloudy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            Text(
              'Change it by hand',
              style: TextStyle(fontSize: 12, color: Color(0xff5271a0)),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _schedule() => _page([
    _blueHeader('Meal times', 'Every day for Bailey'),
    const SizedBox(height: 20),
    ...[
      '7:00 AM|Breakfast · 1 portion',
      '6:00 PM|Dinner · 1 portion',
      '10:00 PM|Snack · 1 portion',
    ].asMap().entries.map((entry) => _scheduleItem(entry.key, entry.value)),
    const SizedBox(height: 8),
    OutlinedButton.icon(
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const DeviceSetupPage())),
      icon: const Icon(Icons.bluetooth),
      label: const Text('Connect PetMate feeder'),
    ),
    const SizedBox(height: 7),
    OutlinedButton.icon(
      onPressed: () {},
      icon: const Icon(Icons.add),
      label: const Text('Add meal time'),
    ),
  ]);

  Widget _scheduleItem(int index, String item) {
    final parts = item.split('|');
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  parts[0],
                  style: const TextStyle(
                    color: _blue,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(parts[1], style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
          Switch(
            value: _scheduleEnabled[index],
            activeTrackColor: _blue,
            onChanged: (value) =>
                setState(() => _scheduleEnabled[index] = value),
          ),
        ],
      ),
    );
  }

  Widget _history() => _page([
    _blueHeader('Meal diary', 'Feeding history'),
    const SizedBox(height: 14),
    const Text(
      'Today',
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
    ),
    _historyItem('7:00 AM', 'Scheduled · 1 portion', '✓ Dispensed'),
    const SizedBox(height: 7),
    const Text(
      'Yesterday',
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
    ),
    _historyItem('6:00 PM', 'Scheduled · 1 portion', '✓ Dispensed'),
    _historyItem('2:15 PM', 'Manual, from app · 1 portion', '✓ Dispensed'),
    _historyItem(
      '7:00 AM',
      'Scheduled · feeder offline',
      '! Missed',
      missed: true,
    ),
  ]);

  Widget _historyItem(
    String time,
    String description,
    String result, {
    bool missed = false,
  }) => Container(
    margin: const EdgeInsets.only(top: 7),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: const TextStyle(
                  color: _blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(description, style: const TextStyle(fontSize: 9)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: missed ? _navy : const Color(0xffe4eeff),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            result,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: missed ? Colors.white : _blue,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _alerts() => _page([
    _blueHeader('Alerts', 'Things that may help', icon: '🐱'),
    const SizedBox(height: 14),
    _alert(
      '⚡ Bowl water looks cloudy',
      "Replace the water in the bowl. PetMate doesn't change it for you.",
      'Today, 11:20 AM',
      dark: true,
    ),
    _alert(
      '↓ Food is running low',
      '1 of 5 bars left. Refill the food reservoir.',
      'Today, 7:01 AM',
    ),
    const Padding(
      padding: EdgeInsets.only(top: 16, bottom: 2),
      child: Text(
        'Resolved',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
      ),
    ),
    _alert('✓ Water reservoir was low', 'Refilled yesterday, 5:40 PM.', ''),
  ]);

  Widget _alert(
    String title,
    String message,
    String time, {
    bool dark = false,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: dark ? _navy : Colors.white,
      border: dark ? null : Border.all(color: _navy, width: 1.3),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: dark ? Colors.white : _navy,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          message,
          style: TextStyle(color: dark ? Colors.white : _navy, fontSize: 9),
        ),
        if (time.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              time,
              style: TextStyle(
                color: dark ? const Color(0xffdce8ff) : const Color(0xff5271a0),
                fontSize: 8,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _bottomNav() => Container(
    height: 67,
    color: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
    child: Row(
      children: List.generate(4, (index) {
        const labels = ['Home', 'Schedule', 'History', 'Alerts'];
        return Expanded(
          child: TextButton(
            onPressed: () => setState(() => _tab = index),
            style: TextButton.styleFrom(
              backgroundColor: _tab == index ? _blue : Colors.transparent,
              foregroundColor: _tab == index ? Colors.white : _navy,
              padding: const EdgeInsets.symmetric(vertical: 9),
              shape: const StadiumBorder(),
            ),
            child: Text(
              labels[index],
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ),
        );
      }),
    ),
  );
}
