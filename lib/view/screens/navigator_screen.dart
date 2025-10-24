import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:news_app/view/screens/main_screen.dart';
import 'package:news_app/view/screens/search_screen.dart';
import 'package:news_app/view/screens/youtube_screen.dart';

class NavigatorScreen extends StatefulWidget {
  const NavigatorScreen({super.key});

  @override
  State<NavigatorScreen> createState() => _NavigatorScreenState();
}

class _NavigatorScreenState extends State<NavigatorScreen> {
  int _currentIndex = 0;
  final List<Widget> _screenList = [
    MainScreen(),
    SearchScreen(),
    YoutubeScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:
          (_currentIndex != 1)
              ? AppBar(
                centerTitle: true,
                backgroundColor: Colors.blueGrey.shade900,
                title: Text(
                  "News App",
                  style: GoogleFonts.merriweather(
                    fontSize: 25,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              )
              : PreferredSize(
                preferredSize: Size(0, 0),
                child: SafeArea(child: const SizedBox()),
              ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.white,
        onTap: (value) {
          setState(() {
            _currentIndex = value;
          });
        },
        currentIndex: _currentIndex,
        backgroundColor: Colors.blueGrey.shade900,
        selectedLabelStyle: GoogleFonts.merriweather(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, color: Colors.white),
            label: "Home",
            backgroundColor: Colors.blueGrey.shade900,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search, color: Colors.white),
            label: "Search",
            backgroundColor: Colors.blueGrey.shade900,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_collection, color: Colors.white),
            label: "Video",
            backgroundColor: Colors.blueGrey.shade900,
          ),
        ],
      ),
      body: _screenList[_currentIndex],
    );
  }
}
