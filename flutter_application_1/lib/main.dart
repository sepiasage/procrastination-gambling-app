import 'package:flutter/material.dart';
// import 'package:flutter_application_1/home_page.dart';
import 'Pages/home_page.dart';
import 'Pages/calendar.dart';
import 'Pages/chatbot.dart';
import 'Pages/profile.dart';



void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: "Roboto"),
      home: const MainScreen(),

    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    Homepage(),      // Index 0
    CalendarPage(),  // Index 1
    ChatbotPage(),   // Index 2
    Profilepage(),   // Index 3
  ];

@override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomAppBar(
          child: Container(
            height: 50,
            color: Colors.grey,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.assignment_turned_in,
                    color: _currentIndex == 0 ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    // Navigate to home page
                    setState(() {
                      _currentIndex = 0;
                    });
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.calendar_month,
                    color: _currentIndex == 1 ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    // Navigate to calendar page
                    setState(() {
                      _currentIndex = 1;
                    });
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.support_agent,
                    color: _currentIndex == 2 ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    // Navigate to chatbot page
                    setState(() {
                      _currentIndex = 2;
                    });
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.person,
                    color: _currentIndex == 3 ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    // Navigate to settings page
                    setState(() {
                      _currentIndex = 3;
                    });
                    // Navigate to the ProfilePage
                    
                  },
                ),
              ],
            ),
          ),
        )
    );
  }
}