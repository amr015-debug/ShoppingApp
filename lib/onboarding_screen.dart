import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IntroductionScreen(
        globalBackgroundColor: Colors.white,
        pages: [
          PageViewModel(
            title: "Welcome",
            body: "Discover amazing products with Untitled4.",
            image: const Icon(Icons.shopping_bag, size: 150),
          ),
          PageViewModel(
            title: "Categories",
            body: "Browse products by categories from API.",
            image: const Icon(Icons.category, size: 150),
          ),
          PageViewModel(
            title: "Get Started",
            body: "Create an account and start exploring.",
            image: const Icon(Icons.login, size: 150),
          ),
        ],
        showSkipButton: true,
        skip: const Text("Skip"),
        next: const Icon(Icons.arrow_forward),
        done: const Text("Start", style: TextStyle(fontWeight: FontWeight.bold)),
        onDone: () => Navigator.pushReplacementNamed(context, '/login'),
      ),
    );
  }
}