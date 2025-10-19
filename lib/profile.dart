import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class ProfilePage extends StatefulWidget {
  final List<String> itemNames;
  final List<bool> checkedItems;
  final String? userName;
  final int totalPoints;
  final void Function(String) onNameChanged;

  const ProfilePage({
    super.key,
    required this.itemNames,
    required this.checkedItems,
    required this.userName,
    required this.totalPoints,
    required this.onNameChanged,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int daysActive = 0;
  bool isLoading = true;
  String userLevel = "Novice";

  @override
  void initState() {
    super.initState();
    loadDaysActive();
  }

  Future<void> loadDaysActive() async {
    final prefs = await SharedPreferences.getInstance();

    String? firstLoginStr = prefs.getString('first_login_date');
    if (firstLoginStr == null) {
      final now = DateTime.now();
      await prefs.setString('first_login_date', now.toIso8601String());
      firstLoginStr = now.toIso8601String();
    }

    String? lastLoginStr = prefs.getString('last_login_date');
    final today = DateTime.now();

    await prefs.setString('last_login_date', today.toIso8601String());

    final firstLogin = DateTime.parse(firstLoginStr);
    final daysSinceFirstLogin = today.difference(firstLogin).inDays + 1;

    String level = "Novice";
    if (widget.totalPoints >= 500) level = "Master";
    else if (widget.totalPoints >= 300) level = "Expert";
    else if (widget.totalPoints >= 100) level = "Adventurer";
    else if (widget.totalPoints >= 50) level = "Explorer";

    setState(() {
      daysActive = daysSinceFirstLogin;
      userLevel = level;
      isLoading = false;
    });
  }

  void _editName() {
    final controller = TextEditingController(text: widget.userName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit your name"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Your name"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                widget.onNameChanged(controller.text);
                Navigator.of(context).pop();
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final completed = [
      for (int i = 0; i < widget.itemNames.length; i++)
        if (widget.checkedItems[i]) widget.itemNames[i],
    ];

    final completionRate = widget.checkedItems.isNotEmpty
        ? widget.checkedItems.where((checked) => checked).length / widget.checkedItems.length
        : 0.0;

    if (widget.userName == null) {
      Future.microtask(() {
        showDialog(
          context: context,
          builder: (context) {
            final controller = TextEditingController();
            return AlertDialog(
              title: const Text("Enter your name"),
              content: TextField(
                controller: controller,
                decoration: const InputDecoration(hintText: "Your name"),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    widget.onNameChanged(controller.text);
                    Navigator.of(context).pop();
                  },
                  child: const Text("Save"),
                )
              ],
            );
          },
        );
      });
    }

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'images/background2.jpg',
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: Container(color: Colors.black.withOpacity(0.4)),
        ),
        isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.purple.shade800,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          widget.userName != null && widget.userName!.isNotEmpty
                              ? widget.userName![0].toUpperCase()
                              : "?",
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.userName ?? 'Unknown',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.white),
                          onPressed: _editName,
                        ),
                      ],
                    ),
                    Text(
                      userLevel,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.amber.shade300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.purple.shade200, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Stats",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            Icons.star,
                            "Points",
                            widget.totalPoints.toString(),
                            Colors.amber,
                          ),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            Icons.calendar_today,
                            "Days Active",
                            daysActive.toString(),
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            Icons.task_alt,
                            "Completed",
                            completed.length.toString(),
                            Colors.blue,
                          ),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            Icons.percent,
                            "Completion",
                            "${(completionRate * 100).toStringAsFixed(0)}%",
                            Colors.purple,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.purple.shade200, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Level Progress",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "${widget.totalPoints} / ${_getNextLevelPoints(widget.totalPoints)}",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: min(1.0, widget.totalPoints / _getNextLevelPoints(widget.totalPoints)),
                        minHeight: 12,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.purple.shade300),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Next level: ${_getNextLevel(userLevel)}",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (completed.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.purple.shade200, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Completed Quests",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 8),
                      ...completed.map((quest) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                quest,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.purple.shade200, width: 1),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        "No completed quests yet",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Complete some quests to see them here!",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  int _getNextLevelPoints(int currentPoints) {
    if (currentPoints < 50) return 50;
    if (currentPoints < 100) return 100;
    if (currentPoints < 300) return 300;
    if (currentPoints < 500) return 500;
    return 1000;
  }

  String _getNextLevel(String currentLevel) {
    switch (currentLevel) {
      case "Novice": return "Explorer";
      case "Explorer": return "Adventurer";
      case "Adventurer": return "Expert";
      case "Expert": return "Master";
      case "Master": return "Legend";
      default: return "Next Level";
    }
  }
}