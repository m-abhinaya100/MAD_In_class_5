// Digital Pet App - In-Class Activity #5
// State Management with StatefulWidget
// Add your name in comments above

import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 100; // Part 2: Energy level (0-100)
  final int maxEnergy = 100;

  final TextEditingController _nameController = TextEditingController();
  Timer? _hungerTimer; // Auto-increase hunger every 30 seconds
  Timer? _winCheckTimer; // Check every second for win condition
  int _happySeconds = 0; // Seconds with happiness > 80 (win at 180)
  bool _gameOver = false;
  bool _gameWon = false;

  // Part 2: Activity selection
  String _selectedActivity = 'Play';
  static const List<String> _activities = ['Play', 'Feed', 'Run', 'Sleep'];

  @override
  void initState() {
    super.initState();
    _nameController.text = petName;
    _startHungerTimer();
    _startWinCheckTimer();
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winCheckTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _startHungerTimer() {
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_gameOver && !_gameWon) {
        setState(() {
          hungerLevel += 5;
          if (hungerLevel > 100) {
            hungerLevel = 100;
            happinessLevel = (happinessLevel - 20).clamp(0, 100);
          }
          _checkLossCondition();
        });
      }
    });
  }

  void _startWinCheckTimer() {
    _winCheckTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_gameOver || _gameWon) return;
      setState(() {
        if (happinessLevel > 80) {
          _happySeconds++;
          if (_happySeconds >= 180) {
            _gameWon = true;
            _showWinDialog();
          }
        } else {
          _happySeconds = 0;
        }
      });
    });
  }

  void _checkLossCondition() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _gameOver = true;
      _showGameOverDialog();
    }
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Game Over'),
        content: const Text(
          'Your pet is too hungry and unhappy. Take better care next time!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _gameOver = false;
                happinessLevel = 50;
                hungerLevel = 50;
                energyLevel = 100;
                _happySeconds = 0;
              });
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('You Win!'),
        content: const Text(
          'Your pet has been happy for 3 minutes. Great job!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _gameWon = false;
                _happySeconds = 0;
              });
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Color _moodColor(int happiness) {
    if (happiness > 70) {
      return Colors.green;
    } else if (happiness >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  String _moodText(int happiness) {
    if (happiness > 70) return 'Happy';
    if (happiness >= 30) return 'Neutral';
    return 'Unhappy';
  }

  String _moodEmoji(int happiness) {
    if (happiness > 70) return '😊';
    if (happiness >= 30) return '😐';
    return '😢';
  }

  void _playWithPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      happinessLevel = (happinessLevel + 10).clamp(0, 100);
      energyLevel = (energyLevel - 15).clamp(0, maxEnergy); // Part 2
      _updateHunger();
      _checkLossCondition();
    });
  }

  void _feedPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      hungerLevel = (hungerLevel - 10).clamp(0, 100);
      _updateHappiness();
      _checkLossCondition();
    });
  }

  void _runWithPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      happinessLevel = (happinessLevel + 15).clamp(0, 100);
      energyLevel = (energyLevel - 25).clamp(0, maxEnergy);
      hungerLevel = (hungerLevel + 8).clamp(0, 100);
      _checkLossCondition();
    });
  }

  void _sleepWithPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      energyLevel = (energyLevel + 30).clamp(0, maxEnergy);
      hungerLevel = (hungerLevel + 10).clamp(0, 100);
      happinessLevel = (happinessLevel - 5).clamp(0, 100);
      _checkLossCondition();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel = (happinessLevel - 20).clamp(0, 100);
    } else {
      happinessLevel = (happinessLevel + 10).clamp(0, 100);
    }
  }

  void _updateHunger() {
    hungerLevel = (hungerLevel + 5).clamp(0, 100);
    if (hungerLevel >= 100) {
      happinessLevel = (happinessLevel - 20).clamp(0, 100);
    }
  }

  void _setPetName() {
    setState(() {
      final name = _nameController.text.trim();
      if (name.isNotEmpty) petName = name;
    });
  }

  void _performSelectedActivity() {
    switch (_selectedActivity) {
      case 'Play':
        _playWithPet();
        break;
      case 'Feed':
        _feedPet();
        break;
      case 'Run':
        _runWithPet();
        break;
      case 'Sleep':
        _sleepWithPet();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _gameOver || _gameWon;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Pet'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // --- Name customization ---
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Pet Name',
                        border: OutlineInputBorder(),
                      ),
                      enabled: !disabled,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: disabled ? null : _setPetName,
                    child: const Text('Set Name'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                'Name: $petName',
                style: const TextStyle(fontSize: 20.0),
              ),
              const SizedBox(height: 8),

              // --- Pet image with ColorFiltered (Part 1: Dynamic color) ---
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(happinessLevel),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  'assets/pet_image.png',
                  height: 160,
                  width: 160,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 120),
                ),
              ),
              const SizedBox(height: 8),

              // --- Mood indicator (Part 1) ---
              Text(
                '${_moodText(happinessLevel)} ${_moodEmoji(happinessLevel)}',
                style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Text(
                'Happiness: $happinessLevel',
                style: const TextStyle(fontSize: 18.0),
              ),
              const SizedBox(height: 8),
              Text(
                'Hunger: $hungerLevel',
                style: const TextStyle(fontSize: 18.0),
              ),

              // --- Part 2: Energy bar ---
              const SizedBox(height: 8),
              const Text('Energy', style: TextStyle(fontSize: 16.0)),
              LinearProgressIndicator(
                value: energyLevel / maxEnergy,
                minHeight: 12,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  energyLevel > 30 ? Colors.blue : Colors.orange,
                ),
              ),
              Text('$energyLevel / $maxEnergy', style: const TextStyle(fontSize: 14.0)),
              const SizedBox(height: 24),

              // --- Part 2: Activity dropdown ---
              DropdownButton<String>(
                value: _selectedActivity,
                items: _activities.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: disabled
                    ? null
                    : (String? value) {
                        if (value != null) {
                          setState(() => _selectedActivity = value);
                        }
                      },
              ),
              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: disabled ? null : _performSelectedActivity,
                child: Text(_selectedActivity == 'Play'
                    ? 'Play with Your Pet'
                    : _selectedActivity == 'Feed'
                        ? 'Feed Your Pet'
                        : '$_selectedActivity'),
              ),

              // Win condition hint
              if (happinessLevel > 80 && !_gameWon) ...[
                const SizedBox(height: 16),
                Text(
                  'Keep it up! Happy for ${_happySeconds ~/ 60}m ${_happySeconds % 60}s (need 3 min)',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
