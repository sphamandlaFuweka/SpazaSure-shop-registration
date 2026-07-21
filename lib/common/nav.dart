import 'package:spazasure/home/view/community_screen.dart';
import 'package:spazasure/home/view/homescreen.dart';
import 'package:flutter/material.dart';

class Nav extends StatefulWidget {
  const Nav({super.key});
  @override
  State<Nav> createState() => _NavState();
}

class _NavState extends State<Nav> {
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        height: 55,
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        selectedIndex: currentPageIndex,
        destinations: const <Widget>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: Colors.black),
            selectedIcon: Icon(Icons.home, color: Colors.black),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined, color: Colors.black),
            selectedIcon: Icon(Icons.forum, color: Colors.black),
            label: 'Community',
          ),
        ],
      ),
      body: <Widget>[
        const HomePage(),
        const CommunityScreen(),
      ][currentPageIndex],
    );
  }
}
