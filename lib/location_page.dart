import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

class LocationQuestView extends StatefulWidget {
  final String questName;
  final bool isChecked;

  const LocationQuestView({
    super.key,
    required this.questName,
    required this.isChecked,
  });

  @override
  State<LocationQuestView> createState() => _LocationQuestViewState();
}

class _LocationQuestViewState extends State<LocationQuestView> {
  bool isNearby = false;
  bool locationChecked = false;
  double? distanceFromTarget;
  Position? _lastPosition;
  Stream<Position>? _positionStream;
  StreamSubscription<Position>? _positionSubscription;

  final double targetLatitude = 38.8895;
  final double targetLongitude = -77.0353;
  final double maxDistanceMeters = 200;
  final double movementThresholdMeters = 3;

  @override
  void initState() {
    super.initState();
    _initLocationTracking();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initLocationTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await _showLocationDisabledDialog();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      final shouldRequest = await _showPermissionDialog();
      if (!shouldRequest) return;

      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _updateDistance(position);

      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 1,  
        ),
      );

      _positionSubscription = _positionStream!.listen((Position newPosition) {
        if (_lastPosition == null ||
            Geolocator.distanceBetween(
              _lastPosition!.latitude,
              _lastPosition!.longitude,
              newPosition.latitude,
              newPosition.longitude,
            ) >=
                movementThresholdMeters) {
          _updateDistance(newPosition);
        }
      });
    }
  }

  void _updateDistance(Position position) {
    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      targetLatitude,
      targetLongitude,
    );

    setState(() {
      _lastPosition = position;
      locationChecked = true;
      distanceFromTarget = distance;
      isNearby = distance <= maxDistanceMeters;
    });
  }

  Future<bool> _showPermissionDialog() async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black87,
          title: const Text(
            'Location Access Required',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'To complete this quest, we need access to your location. Allow access?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Deny'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Allow'),
            ),
          ],
        );
      },
    ) ??
        false;
  }

  Future<void> _showLocationDisabledDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text(
          'Location Services Disabled',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Please enable location services to use this feature.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.questName),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
        actions: [
          if (isNearby)
            IconButton(
              icon: const Icon(Icons.check_circle),
              onPressed: () {
                Navigator.pop(context, true);
              },
              tooltip: 'Mark as completed',
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('images/background2.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.4),
              BlendMode.darken,
            ),
          ),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade200, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.questName,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const Divider(color: Colors.white38),
                const SizedBox(height: 24),
                if (!locationChecked)
                  const CircularProgressIndicator(color: Colors.white),
                if (locationChecked && distanceFromTarget != null)
                  Column(
                    children: [
                      Text(
                        'Distance: ${distanceFromTarget!.toStringAsFixed(2)} m '
                            '(${(distanceFromTarget! * 3.28084).toStringAsFixed(1)} ft)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      if (!isNearby)
                        const Text(
                          "You're not close enough to the Washington Monument!",
                          style: TextStyle(color: Colors.redAccent, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                if (isNearby)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Mark as Completed'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
