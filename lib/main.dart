import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/story_buddy_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PebloStoryBuddyApp());
}

class PebloStoryBuddyApp extends StatelessWidget {
  const PebloStoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StoryBuddyProvider(),
      child: MaterialApp(
        title: 'Peblo Story Buddy',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          colorSchemeSeed: const Color(0xFF8E7CFF),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
