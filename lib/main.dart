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
  String newName = "";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 50;
  Timer? _hungertimer;
  Timer? winTimer;
  bool gameOver = false;
  
  String selectedActivity = 'Run';

  void _setPetName() {
    setState(() {
      if (newName.isNotEmpty){
        petName = newName;
      }
    });
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      _updateHunger();
    });
    __checkGameOver();
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      _updateHappiness();
    });
    __checkGameOver();
  }

  void _performActivity(String selectedActivity) {
    setState(() {
      if (selectedActivity == 'Run') {
        happinessLevel += 15;
        energyLevel -= 20;
      } else if (selectedActivity == 'Sleep') {
        energyLevel += 30;
        hungerLevel += 10;
      } else if (selectedActivity == 'Eat') {
        hungerLevel -= 20;
        happinessLevel += 10;
      }
      
    });
    __checkGameOver();
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _hungertimer = Timer.periodic(Duration(seconds: 30), (timer) {
      _updateHunger();
    });
  }

  @override
  void dispose() {
    _hungertimer?.cancel();
    super.dispose();
  }

  void __checkGameOver(){
    if (happinessLevel < 10 || hungerLevel == 100) {
      setState(() {
        gameOver = true;
      });
      _showDialog('Game Over');
    } else if (happinessLevel > 80) {
      if (winTimer == null || !winTimer!.isActive) {
        winTimer = Timer(Duration(minutes: 3), () {
          _showDialog("You win!");
        });
      }
    }
  }
  
  Color _moodColor() {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel > 40) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 50;
      gameOver = false;
    });
  }

  void _showDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Game Over'),
          content: Text('Your pet is too unhappy or too hungry!'),
          actions: <Widget>[
            TextButton(
              child: Text('Restart'),
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text('Name: $petName', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Happiness Level: $happinessLevel', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Hunger Level: $hungerLevel', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _playWithPet,
              child: Text('Play with Your Pet'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _feedPet,
              child: Text('Feed Your Pet'),
            ),
           Row(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
              ColorFiltered(
                colorFilter: ColorFilter.mode(_moodColor(), BlendMode.modulate),
                child: Image.asset('assets/pet_image.jpg', width: 200, height: 200),
              ),
              SizedBox(width: 10),
              Text(
                'Mood: ${happinessLevel > 70 ? "Happy 😁 " : happinessLevel > 40 ? "Neutral 😐" : "Angry 🤬"}',
                style: TextStyle(fontSize: 20.0),
              ),
            ],
          ),
          SizedBox(width: 10),
          TextField(
            onChanged: (value) {
                newName = value;
            },
          ),
          ElevatedButton(
            onPressed: _setPetName,
            child: Text('Set Pet Name'),
          ),
          DropdownButton<String>(
            value: selectedActivity,
            items: <String>['Run', 'Sleep', 'Eat'].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                selectedActivity = newValue;
                _performActivity(selectedActivity);
              }
            },
          ),
          ],
        ),
      ),
    );
  }
}
