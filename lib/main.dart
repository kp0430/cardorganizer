import 'package:flutter/material.dart';
import 'folders_screen.dart'; 
import 'database_helper.dart'; 

void main() {

  WidgetsFlutterBinding.ensureInitialized(); 
  
 
  DatabaseHelper().database; 

  runApp(const CardOrganizerApp());
}

class CardOrganizerApp extends StatelessWidget {
  const CardOrganizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Card Organizer App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false, 
      ),
      home: const FoldersScreen(), 
    );
  }
}