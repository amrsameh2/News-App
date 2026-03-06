import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:news_app/features/main_home/explore/explore.dart';
import 'package:news_app/features/main_home/home/home_screen.dart';
import 'package:news_app/features/main_home/home/saved_screen.dart';

class mainHome extends StatefulWidget {
  static const String routeName = '/mainHome';
  const mainHome({super.key});

  @override
  State<mainHome> createState() => _mainHomeState();
}

class _mainHomeState extends State<mainHome> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true, // مهم جداً عشان الشفافية تبان واللي تحتها يظهر
      bottomNavigationBar: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        // borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.1),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              // border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Container(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.home_outlined, "Home"),
                  _buildNavItem(1, Icons.public, "Explore"),
                  _buildNavItem(2, Icons.menu_book_outlined, ""),
                  _buildNavItem(3, Icons.person_outline, ""),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(child: _screens[_selectedIndex]),
    );
  }

  final List<Widget> _screens = [
    const Home_screen(),
    const ExploreScreen(),
    // const ExploreScreen(),
    SavedScreen(),
    const Center(child: Text("Profile Screen")),
  ];

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1A1A1A) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.black87),
            if (isSelected && label.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
