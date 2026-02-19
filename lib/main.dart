import 'package:flutter/material.dart';
import 'dart:async';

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
  int energyLevel = 100;

  Timer? hungerTimer;
  Timer? winTimer;
  int happyDuration = 0;
  bool gameOver = false;
  bool gameWon = false;

  TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Auto-Increasing Hunger every 30 seconds
    hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) hungerLevel = 100;
        _checkGameState();
      });
    });

    // Win Condition Timer
    winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (happinessLevel > 80) {
        happyDuration++;
        if (happyDuration >= 180) {
          setState(() {
            gameWon = true;
          });
        }
      } else {
        happyDuration = 0;
      }
    });
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    winTimer?.cancel();
    super.dispose();
  }

  void _playWithPet() {
    if (gameOver || gameWon) return;

    setState(() {
      happinessLevel += 10;
      energyLevel -= 10;
      if (energyLevel < 0) energyLevel = 0;
      _updateHunger();
      _checkGameState();
    });
  }

  void _feedPet() {
    if (gameOver || gameWon) return;

    setState(() {
      hungerLevel -= 10;
      if (hungerLevel < 0) hungerLevel = 0;
      energyLevel += 5;
      if (energyLevel > 100) energyLevel = 100;
      _updateHappiness();
      _checkGameState();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
    if (happinessLevel > 100) happinessLevel = 100;
    if (happinessLevel < 0) happinessLevel = 0;
  }

  void _updateHunger() {
    hungerLevel += 5;
    if (hungerLevel > 100) {
      hungerLevel = 100;
      happinessLevel -= 20;
    }
  }

  void _checkGameState() {
    if (hungerLevel == 100 && happinessLevel <= 10) {
      gameOver = true;
    }
  }

  Color _moodColor(int happinessLevel) {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  String _moodText() {
    if (happinessLevel > 70) return "Happy 😊";
    if (happinessLevel >= 30) return "Neutral 😐";
    return "Unhappy 😢";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text('Name: $petName', style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 10),

              // Pet Image with Dynamic Color
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(happinessLevel),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  'assets/image1.png',
                  height: 150,
                ),
              ),

              SizedBox(height: 10),
              Text(_moodText(), style: TextStyle(fontSize: 22)),

              SizedBox(height: 20),
              Text('Happiness Level: $happinessLevel',
                  style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 10),
              Text('Hunger Level: $hungerLevel',
                  style: TextStyle(fontSize: 20.0)),
              SizedBox(height: 10),

              // Energy Bar Widget (Advanced Feature 1)
              Text('Energy Level: $energyLevel'),
              SizedBox(height: 5),
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  value: energyLevel / 100,
                ),
              ),

              SizedBox(height: 30),

              ElevatedButton(
                onPressed: _playWithPet,
                child: Text('Play with Your Pet'),
              ),
              SizedBox(height: 16.0),

              ElevatedButton(
                onPressed: _feedPet,
                child: Text('Feed Your Pet'),
              ),

              SizedBox(height: 20),

              // Pet Name Customization
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Enter Pet Name',
                  ),
                ),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    petName = nameController.text;
                  });
                },
                child: Text('Set Pet Name'),
              ),

              SizedBox(height: 20),

              if (gameOver)
                Text("Game Over 💀",
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),

              if (gameWon)
                Text("You Win! 🎉",
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
