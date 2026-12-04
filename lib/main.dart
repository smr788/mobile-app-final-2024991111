
import 'package:flutter/material.dart';

// Application starting point
void main() {
  runApp(const RecipeExplorerApp());
}

class RecipeExplorerApp extends StatelessWidget {
  const RecipeExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe Explorer',

      // Application theme
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
        ),
        useMaterial3: true,
      ),

      // First screen
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Recipe Explorer'),
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
        ),

        body: const Center(
          child: Text(
            'Welcome to Recipe Explorer!',
            style: TextStyle(fontSize: 22),
          ),
        ),
      ),
    );
  }
}
