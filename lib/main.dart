import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'acount_page.dart';

import 'quest.dart';
import 'profile.dart';
import 'login_page.dart';
import 'social_page.dart';
import 'package:audioplayers/audioplayers.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  await flutterLocalNotificationsPlugin.initialize(
    const InitializationSettings(android: androidInit),
  );

  final prefs = await SharedPreferences.getInstance();
  final hasAccount = prefs.getString('username') != null;

  runApp(MyApp(showLogin: !hasAccount));
}

class MyApp extends StatelessWidget {
  final bool showLogin;
  const MyApp({super.key, required this.showLogin});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Questly',
      theme: ThemeData(
        fontFamily: 'Cardo',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      home: showLogin ? const LoginPage() : const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late List<String> itemNames;
  late List<bool> checkedItems;
  List<String> customQuests = [];
  List<bool> customChecks = [];
  List<int> customQuestPoints = [];

  final AudioPlayer _player = AudioPlayer();
  String? userName;

  int totalPoints = 0;
  final List<int> questPoints = [10, 20, 5, 15, 10];

  @override
  void initState() {
    super.initState();
    scheduleDailyQuestNotification();

    itemNames = [
      'Write a journal entry',
      'Visit Washington Monument',
      'Take a picture of your meal',
      'Run a Mile',
      'Do 10 Push Ups',
    ];
    checkedItems = [false, false, false, false, false];

    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final loadedChecks = prefs.getStringList('checked_items');
    final customQuestList = prefs.getStringList('custom_quests') ?? [];
    final customCheckList = prefs.getStringList('custom_quest_checks') ?? [];
    final customPointsList = prefs.getStringList('custom_quest_points') ?? [];

    setState(() {
      userName = prefs.getString('username');
      totalPoints = prefs.getInt('points') ?? 0;

      if (loadedChecks != null && loadedChecks.length == 5) {
        for (int i = 0; i < 5; i++) {
          checkedItems[i] = loadedChecks[i] == '1';
        }
      }

      customQuests = customQuestList;
      customChecks = customCheckList.map((e) => e == '1').toList();
      customQuestPoints = customPointsList.map((e) => int.tryParse(e) ?? 10).toList();

      itemNames += customQuests;
      checkedItems += customChecks;
    });
  }

  Future<void> _showAddQuestDialog() async {
    final nameController = TextEditingController();
    final pointController = TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add a Quest"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: "Quest name"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pointController,
              decoration: const InputDecoration(hintText: "Points (e.g. 10)"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final points = int.tryParse(pointController.text.trim()) ?? 10;
              if (name.isNotEmpty) {
                Navigator.pop(context, {'name': name, 'points': points});
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );

    if (result != null) {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        customQuests.add(result['name']);
        customChecks.add(false);
        customQuestPoints.add(result['points']);
        itemNames.add(result['name']);
        checkedItems.add(false);
      });

      await prefs.setStringList('custom_quests', customQuests);
      await prefs.setStringList('custom_quest_checks', customChecks.map((e) => e ? '1' : '0').toList());
      await prefs.setStringList('custom_quest_points', customQuestPoints.map((e) => e.toString()).toList());
    }
  }

  //not actually used, this is just draft code for a stretch goal
  Future<void> scheduleDailyQuestNotification() async {
    tz.TZDateTime _next9AM() {
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = now.add(const Duration(minutes: 1));
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      return scheduled;
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'New Quests Available',
      'Tap to see today’s quests!',
      _next9AM(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_quests_channel',
          'Daily Quests',
          channelDescription: 'Your daily reminder for new quests',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  void toggleChecked(int index, bool? value) async {
    setState(() {
      checkedItems[index] = value ?? false;
    });

    final prefs = await SharedPreferences.getInstance();

    final builtInChecks = checkedItems.take(5).map((e) => e ? '1' : '0').toList();
    customChecks = checkedItems.skip(5).toList();
    final updatedCustomChecks = customChecks.map((e) => e ? '1' : '0').toList();

    await prefs.setStringList('checked_items', builtInChecks);
    await prefs.setStringList('custom_quest_checks', updatedCustomChecks);

    try {
      _player.play(AssetSource('sound/checkSound.wav'));
    } catch (e) {
      print('Sound error: $e');
    }

    if (value == true) {
      final customIndex = index - questPoints.length;
      totalPoints += (index < questPoints.length)
          ? questPoints[index]
          : (customIndex < customQuestPoints.length ? customQuestPoints[customIndex] : 10);

      await prefs.setInt('points', totalPoints);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Completed quest: ${itemNames[index]}! +${(index < questPoints.length) ? questPoints[index] : (customIndex < customQuestPoints.length ? customQuestPoints[customIndex] : 10)} pts (Total: $totalPoints)',
          ),
        ),
      );

      if (itemNames[index] == 'Visit a local park') {
        try {
          final pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          );

          final dist = Geolocator.distanceBetween(
            pos.latitude,
            pos.longitude,
            37.7749,
            -122.4194,
          );

          if (dist <= 100) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location quest 🎉')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Not at the park yet.')),
            );
            setState(() {
              checkedItems[index] = false;
              totalPoints -= (index < questPoints.length)
                  ? questPoints[index]
                  : (customIndex < customQuestPoints.length ? customQuestPoints[customIndex] : 10);
            });
          }
        } catch (e) {
          print('Location error: $e');
        }
      }
    } else {
      final customIndex = index - questPoints.length;
      totalPoints -= (index < questPoints.length)
          ? questPoints[index]
          : (customIndex < customQuestPoints.length ? customQuestPoints[customIndex] : 10);
      await prefs.setInt('points', totalPoints);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color.fromARGB(255, 208, 160, 123),
          title: const Text('Questly'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add Quest',
              onPressed: _showAddQuestDialog,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list), text: 'Quests'),
              Tab(icon: Icon(Icons.person), text: 'Profile'),
              Tab(icon: Icon(Icons.group), text: 'Social'),
              Tab(icon: Icon(Icons.login), text: 'Account'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListPage(
              itemNames: itemNames,
              checkedItems: checkedItems,
              onToggle: toggleChecked,
            ),
            ProfilePage(
              itemNames: itemNames,
              checkedItems: checkedItems,
              userName: userName,
              totalPoints: totalPoints,
              onNameChanged: (name) async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('username', name);

                setState(() {
                  userName = name;
                });
              },
            ),
            const SocialPage(),
            const AccountPage(),
          ],
        ),
      ),
    );
  }
}
