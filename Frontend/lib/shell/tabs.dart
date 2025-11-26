import 'package:flutter/material.dart';
import 'package:skilltrack/services/auth_service.dart';
import 'package:skilltrack/screens/reward.dart';
import 'package:skilltrack/screens/home.dart';
import 'package:skilltrack/screens/skills.dart';
import 'package:skilltrack/screens/weekly_plan.dart';

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int currentPageIndex = 0;
  final authService = AuthService();

  final List<Widget> _pages = <Widget>[
    const HomeScreen(),
    const SkillScreen(),
    const WeeklyPlanPage(),
    const AwardsScreen(),
  ];

  void logout() async {
    await authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),

      //Hamburger Drawer Menu
      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 59, 131, 89),
              ),
              child: Center(
                child: Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  currentPageIndex = 0;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.track_changes),
              title: const Text('Skills'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  currentPageIndex = 1;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('AI Planner'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  currentPageIndex = 2;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.card_giftcard),
              title: const Text('Awards'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  currentPageIndex = 3;
                });
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () async {
                Navigator.pop(context);
                logout();
              },
            ),
          ],
        ),
      ),

      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        indicatorColor: const Color.fromARGB(255, 170, 200, 165),
        selectedIndex: currentPageIndex,
        destinations: const <Widget>[
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.track_changes), label: 'Skills'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'AI Planner'),
          NavigationDestination(
              icon: Icon(Icons.card_giftcard), label: 'Awards'),
        ],
      ),

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        child: _pages[currentPageIndex],
        key: ValueKey<int>(currentPageIndex),
      ),
    );
  }
}
