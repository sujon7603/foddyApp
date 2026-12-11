import 'package:flutter/material.dart';

import 'screens/main_screen.dart';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodyBook',

      theme: ThemeData(
        brightness: Brightness.dark,

        scaffoldBackgroundColor: const Color(0xFF111111),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD71920),
          brightness: Brightness.dark,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFD71920),
          foregroundColor: Colors.white,
        ),

        cardTheme: const CardThemeData(color: Color(0xFF252525), elevation: 3),

        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF111111),
          selectedItemColor: Color(0xFFD71920),
          unselectedItemColor: Colors.grey,
        ),
      ),

      home: const MainScreen(),
    );
  }
}

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Recipe App'),
//         backgroundColor: Colors.red,
//         foregroundColor: Colors.white,
//       ),
//       body: const Center(
//         child: Text(
//           'Welcome to the Recipe App!',
//           style: TextStyle(
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//           ),
//         )
//       )
//     );
//   }
// }
