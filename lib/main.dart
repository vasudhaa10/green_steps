import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const GreenStepsApp());
}

class GreenStepsApp extends StatelessWidget {
  const GreenStepsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Green Steps',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// SPLASH SCREEN
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_walk, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text('Green Steps',
                style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 10),
            const Text('Eco-Friendly Travel Tracker',
                style: TextStyle(fontSize: 16, color: Colors.white70)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// WELCOME SCREEN
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  List<String> savedUsers = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      savedUsers = prefs.getStringList('all_users') ?? [];
    });
  }

  Future<void> _startSession(String name) async {
    if (name.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    if (!savedUsers.contains(name.trim())) {
      savedUsers.add(name.trim());
      await prefs.setStringList('all_users', savedUsers);
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (context) => HomeScreen(userName: name.trim())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_walk, size: 80, color: Colors.white),
              const SizedBox(height: 16),
              const Text('Green Steps',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Eco-Friendly Travel Tracker',
                  style: TextStyle(fontSize: 14, color: Colors.white70)),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Enter Your Name! 👋',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'Enter your name here...',
                        labelText: 'Name',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon:
                            const Icon(Icons.person, color: Colors.green),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            _startSession(_nameController.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("Let's Start! 🌱",
                            style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    if (savedUsers.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const Text('Previous Users:',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      ...savedUsers.map((user) => ListTile(
                            leading: const Icon(Icons.person,
                                color: Colors.green),
                            title: Text(user),
                            trailing: const Icon(Icons.arrow_forward_ios,
                                size: 16, color: Colors.green),
                            onTap: () => _startSession(user),
                          )),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HOME SCREEN
class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int ecoPoints = 0;
  double co2Saved = 0.0;
  double co2Used = 0.0;
  String currentActivity = 'Stationary';
  double currentSpeed = 0.0;
  int footSteps = 0;
  int walkingCount = 0;
  int publicTransportCount = 0;
  int vehicleCount = 0;
  double distanceWalked = 0.0;
  double distancePublicTransport = 0.0;
  List<Map<String, dynamic>> activityHistory = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    _startTracking();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      ecoPoints = prefs.getInt('${widget.userName}_points') ?? 0;
      co2Saved = prefs.getDouble('${widget.userName}_co2saved') ?? 0.0;
      co2Used = prefs.getDouble('${widget.userName}_co2used') ?? 0.0;
      footSteps = prefs.getInt('${widget.userName}_steps') ?? 0;
      walkingCount = prefs.getInt('${widget.userName}_walking') ?? 0;
      publicTransportCount =
          prefs.getInt('${widget.userName}_publictransport') ?? 0;
      vehicleCount = prefs.getInt('${widget.userName}_vehicle') ?? 0;
      distanceWalked =
          prefs.getDouble('${widget.userName}_distWalk') ?? 0.0;
      distancePublicTransport =
          prefs.getDouble('${widget.userName}_distPT') ?? 0.0;
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('${widget.userName}_points', ecoPoints);
    await prefs.setDouble('${widget.userName}_co2saved', co2Saved);
    await prefs.setDouble('${widget.userName}_co2used', co2Used);
    await prefs.setInt('${widget.userName}_steps', footSteps);
    await prefs.setInt('${widget.userName}_walking', walkingCount);
    await prefs.setInt(
        '${widget.userName}_publictransport', publicTransportCount);
    await prefs.setInt('${widget.userName}_vehicle', vehicleCount);
    await prefs.setDouble('${widget.userName}_distWalk', distanceWalked);
    await prefs.setDouble(
        '${widget.userName}_distPT', distancePublicTransport);
  }

  Future<void> _startTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        currentActivity = 'GPS Off';
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          currentActivity = 'Permission Denied';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        currentActivity = 'Permission Denied Forever';
      });
      return;
    }

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      double speedKmh = (position.speed * 3.6);
      if (speedKmh < 0) speedKmh = 0;

      setState(() {
        currentSpeed = speedKmh;

        if (speedKmh < 1) {
          currentActivity = 'Stationary';
        } else if (speedKmh <= 6) {
          currentActivity = 'Walking';
          distanceWalked += 5;
          footSteps += 7;
          co2Saved += 0.0006;
          walkingCount++;
          activityHistory.insert(0, {
            'activity': 'Walking',
            'speed': speedKmh.toStringAsFixed(1),
            'points': '+pts',
            'icon': Icons.directions_walk,
            'color': Colors.green,
            'tip': '',
          });
        } else if (speedKmh <= 60) {
          currentActivity = 'Public Transport';
          distancePublicTransport += 5;
          co2Saved += 0.0003;
          publicTransportCount++;
          activityHistory.insert(0, {
            'activity': 'Public Transport 🚌',
            'speed': speedKmh.toStringAsFixed(1),
            'points': '+pts',
            'icon': Icons.directions_bus,
            'color': Colors.blue,
            'tip': '',
          });
        } else {
          currentActivity = 'Vehicle';
          co2Used += 0.0006;
          vehicleCount++;
          activityHistory.insert(0, {
            'activity': 'Vehicle 🚗',
            'speed': speedKmh.toStringAsFixed(1),
            'points': '0',
            'icon': Icons.directions_car,
            'color': Colors.red,
            'tip': 'Try walking or public transport! 🌱',
          });
        }

        ecoPoints = ((distanceWalked / 1000) * 10).floor() +
            ((distancePublicTransport / 1000) * 3).floor();

        if (activityHistory.length > 20) activityHistory.removeLast();
      });
      _saveData();
    });
  }

  String _getPersonalizedTip() {
    if (vehicleCount > walkingCount && vehicleCount > publicTransportCount) {
      return '${widget.userName}, vehicle use kam karo! Walk ya public transport try karo 🚶';
    } else if (walkingCount > 0) {
      return 'Wah ${widget.userName}! ${(distanceWalked / 1000).toStringAsFixed(2)} km walk kiya! 🌟';
    } else if (publicTransportCount > 0) {
      return 'Great ${widget.userName}! Public transport use kar rahe ho! 🚌';
    } else {
      return 'Chalo ${widget.userName}! Bahar jao aur green travel shuru karo! 🌿';
    }
  }

  Color _getActivityColor() {
    switch (currentActivity) {
      case 'Walking': return Colors.green;
      case 'Public Transport': return Colors.blue;
      case 'Vehicle': return Colors.red;
      case 'GPS Off': return Colors.grey;
      case 'Permission Denied': return Colors.orange;
      case 'Permission Denied Forever': return Colors.orange;
      default: return Colors.grey;
    }
  }

  IconData _getActivityIcon() {
    switch (currentActivity) {
      case 'Walking': return Icons.directions_walk;
      case 'Public Transport': return Icons.directions_bus;
      case 'Vehicle': return Icons.directions_car;
      case 'GPS Off': return Icons.gps_off;
      case 'Permission Denied': return Icons.location_off;
      case 'Permission Denied Forever': return Icons.location_disabled;
      default: return Icons.pause_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hi ${widget.userName}! 🌱'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => EcoTipsScreen(
                          userName: widget.userName,
                          walkingCount: walkingCount,
                          publicTransportCount: publicTransportCount,
                          vehicleCount: vehicleCount,
                          co2Saved: co2Saved,
                          distanceWalked: distanceWalked,
                          distancePublicTransport: distancePublicTransport,
                        ))),
          ),
          IconButton(
            icon: const Icon(Icons.switch_account),
            onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const WelcomeScreen())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Personalized Tip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_getPersonalizedTip(),
                        style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live Activity
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _getActivityColor(),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Current Activity',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 8),
                  Icon(_getActivityIcon(), size: 50, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(currentActivity,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  Text('${currentSpeed.toStringAsFixed(1)} km/h',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.star, color: Colors.green),
                        const Text('Eco Points',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                        Text('$ecoPoints',
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.green)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.directions_walk,
                            color: Colors.blue),
                        const Text('Footsteps',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                        Text('$footSteps',
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.eco, color: Colors.green),
                        const Text('CO₂ Saved',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                        Text('${co2Saved.toStringAsFixed(3)} kg',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.co2, color: Colors.red),
                        const Text('CO₂ Used',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                        Text('${co2Used.toStringAsFixed(3)} kg',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.red)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Distance
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Icon(Icons.directions_walk,
                          color: Colors.purple),
                      const Text('Walk Distance',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      Text(
                          '${(distanceWalked / 1000).toStringAsFixed(2)} km',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ],
                  ),
                  Column(
                    children: [
                      const Icon(Icons.directions_bus,
                          color: Colors.purple),
                      const Text('PT Distance',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      Text(
                          '${(distancePublicTransport / 1000).toStringAsFixed(2)} km',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${widget.userName} Ki Summary',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.directions_walk,
                              color: Colors.green),
                          Text('$walkingCount',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          const Text('Walks',
                              style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(Icons.directions_bus,
                              color: Colors.blue),
                          Text('$publicTransportCount',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          const Text('Public T.',
                              style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(Icons.directions_car,
                              color: Colors.red),
                          Text('$vehicleCount',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          const Text('Vehicle',
                              style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Activity History
            const Text('Activity History',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            activityHistory.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                        'Move around to start tracking! 🌱',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activityHistory.length,
                    itemBuilder: (context, index) {
                      final item = activityHistory[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(item['icon'],
                              color: item['color']),
                          title: Text(item['activity']),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('Speed: ${item['speed']} km/h'),
                              if (item['tip'] != '')
                                Text(item['tip'],
                                    style: const TextStyle(
                                        color: Colors.orange,
                                        fontSize: 12)),
                            ],
                          ),
                          trailing: Text(item['points'],
                              style: TextStyle(
                                  color: item['color'],
                                  fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

// ECO TIPS SCREEN
class EcoTipsScreen extends StatelessWidget {
  final String userName;
  final int walkingCount;
  final int publicTransportCount;
  final int vehicleCount;
  final double co2Saved;
  final double distanceWalked;
  final double distancePublicTransport;

  const EcoTipsScreen({
    super.key,
    required this.userName,
    required this.walkingCount,
    required this.publicTransportCount,
    required this.vehicleCount,
    required this.co2Saved,
    required this.distanceWalked,
    required this.distancePublicTransport,
  });

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> tips = [];

    if (vehicleCount > walkingCount) {
      tips.add({
        'icon': Icons.directions_walk,
        'tip':
            '$userName, tum $vehicleCount baar vehicle use kar chuke ho! Walking try karo! 🚶',
        'color': Colors.orange,
      });
    }

    if (distanceWalked > 0) {
      tips.add({
        'icon': Icons.emoji_events,
        'tip':
            '$userName ne ${(distanceWalked / 1000).toStringAsFixed(2)} km walk kiya! Amazing! 🏆',
        'color': Colors.green,
      });
    }

    if (co2Saved > 0) {
      tips.add({
        'icon': Icons.eco,
        'tip':
            '$userName ne ${co2Saved.toStringAsFixed(3)} kg CO₂ bachaya! Great! 🌍',
        'color': Colors.teal,
      });
    }

    if (publicTransportCount == 0) {
      tips.add({
        'icon': Icons.directions_bus,
        'tip':
            '$userName, public transport try karo! 70% less emissions! 🚌',
        'color': Colors.blue,
      });
    }

    tips.addAll([
      {
        'icon': Icons.directions_walk,
        'tip': 'Walking 1 km saves 120g of CO₂! 🌱',
        'color': Colors.green
      },
      {
        'icon': Icons.directions_bus,
        'tip': 'Public transport reduces emissions by 70%! 🚌',
        'color': Colors.blue
      },
      {
        'icon': Icons.group,
        'tip': 'Carpooling cuts carbon footprint by 75%! 👥',
        'color': Colors.purple
      },
      {
        'icon': Icons.park,
        'tip': 'Plant a tree — absorbs 22 kg CO₂ per year! 🌳',
        'color': Colors.teal
      },
      {
        'icon': Icons.bolt,
        'tip': 'Electric vehicles produce 50% less emissions! ⚡',
        'color': Colors.amber
      },
    ]);

    return Scaffold(
      appBar: AppBar(
        title: Text('$userName\'s Eco Tips 🌿'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tips.length,
        itemBuilder: (context, index) {
          final tip = tips[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    (tip['color'] as Color).withOpacity(0.2),
                child: Icon(tip['icon'] as IconData,
                    color: tip['color'] as Color),
              ),
              title: Text(tip['tip'] as String,
                  style: const TextStyle(fontSize: 14)),
            ),
          );
        },
      ),
    );
  }
}
