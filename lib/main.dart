import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'database/database_initializer.dart';
import 'app.dart';

/// Main entry point of the application
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize database
    await DatabaseHelper.instance.database;
    
    // Initialize sample data if needed
    await DatabaseInitializer.initialize();
    
    runApp(MyApp());
  } catch (e) {
    print('Error initializing app: $e');
    // Still run the app even if database initialization fails
    runApp(MyApp());
  }
}
