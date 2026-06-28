import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'models/login_response.dart';

// Import Screens
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/face_verification_screen.dart';
import 'screens/login_screen.dart';
import 'screens/history_screen.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Smart Attendance",
      theme: ThemeData(
        fontFamily: "Poppins",
        scaffoldBackgroundColor: Colors.grey.shade100,
        brightness: Brightness.light,
      ),
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(), // Login first
    );
  }
}

// =======================================================
//        BOTTOM NAVIGATION + HEADER USING MODEL
// =======================================================
class BottomNavApp extends StatefulWidget {
  final LoginResponse user;   // <-- coming from login screen

  const BottomNavApp({super.key, required this.user});

  @override
  State<BottomNavApp> createState() => _BottomNavAppState();
}

class _BottomNavAppState extends State<BottomNavApp>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isDrawerOpen = false;
  late AnimationController _drawerController;

  late List<Widget> _screens;

  final List<String> _titles = [
    "Home",
    "Search",
    "Verify Face",
    "Profile",
  ];

  @override
  void initState() {
    super.initState();

    _drawerController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

    // Pass user model to all screens that need it
    _screens = [
      HomeScreen(
        user: widget.user,
        onMarkAttendance: () => setState(() => _currentIndex = 2),
      ),
      SearchScreen(user: widget.user),
      FaceVerificationPage(user: widget.user),
      ProfileScreen(user: widget.user),
    ];
  }

  @override
  void dispose() {
    _drawerController.dispose();
    super.dispose();
  }

  void _toggleDrawer() {
    setState(() {
      _isDrawerOpen = !_isDrawerOpen;
      _isDrawerOpen ? _drawerController.forward() : _drawerController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    double drawerWidth = MediaQuery.of(context).size.width * 0.7;

    return AnimatedBuilder(
      animation: _drawerController,
      builder: (context, child) {
        double scale = 1 - (_drawerController.value * 0.1);
        double blurValue = _drawerController.value * 5;

        return Stack(
          children: [
            Transform.scale(
              scale: scale,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blurValue, sigmaY: blurValue),
                  child: Scaffold(
                    extendBodyBehindAppBar: true,
                    backgroundColor: Colors.grey.shade100,

                    // ===============================
                    //             HEADER
                    // ===============================
                    appBar: AppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      title: Text(
                        "${_titles[_currentIndex]} - ${widget.user.branchName}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 20,
                        ),
                      ),
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.account_circle, color: Colors.black87),
                          onPressed: _toggleDrawer,
                        )
                      ],
                    ),

                    // ===============================
                    //         SCREEN CONTENT
                    // ===============================
                    body: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: _screens[_currentIndex],
                    ),

                    // ===============================
                    //      BOTTOM NAV BAR
                    // ===============================
                    bottomNavigationBar: Container(
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: BottomNavigationBar(
                          currentIndex: _currentIndex,
                          onTap: (i) => setState(() => _currentIndex = i),
                          showSelectedLabels: false,
                          showUnselectedLabels: false,
                          type: BottomNavigationBarType.fixed,
                          items: const [
                            BottomNavigationBarItem(
                              icon: Icon(Icons.home_outlined),
                              activeIcon: Icon(Icons.home),
                              label: "",
                            ),
                            BottomNavigationBarItem(
                              icon: Icon(Icons.search_outlined),
                              activeIcon: Icon(Icons.search),
                              label: "",
                            ),
                            BottomNavigationBarItem(
                              icon: Icon(Icons.verified_user_outlined),
                              activeIcon: Icon(Icons.verified_user),
                              label: "",
                            ),
                            BottomNavigationBarItem(
                              icon: Icon(Icons.person_outline),
                              activeIcon: Icon(Icons.person),
                              label: "",
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // DARK BACKDROP
            if (_isDrawerOpen)
              GestureDetector(
                onTap: _toggleDrawer,
                child: Container(
                  color: Colors.black.withOpacity(_drawerController.value * 0.4),
                ),
              ),

            // ===============================
            //        CUSTOM DRAWER
            // ===============================
            Transform.translate(
              offset: Offset(
                MediaQuery.of(context).size.width * (1 - _drawerController.value),
                0,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: Material(
                  elevation: 12,
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                  child: Container(
                    width: drawerWidth,
                    height: double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // USER HEADER SECTION
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.business, size: 60, color: Colors.blue),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.user.companyName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                  Text("Branch: ${widget.user.branchCode}"),
                                ],
                              )
                            ],
                          ),
                        ),

                        const Divider(height: 30),

                        ListTile(
                          leading: const Icon(Icons.settings),
                          title: const Text("Settings"),
                          onTap: () {},
                        ),
                        ListTile(
                          leading: const Icon(Icons.history),
                          title: const Text("History"),
                          onTap: () {
                            _toggleDrawer();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HistoryScreen(user: widget.user),
                              ),
                            );
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.logout, color: Colors.red),
                          title: const Text("Logout", style: TextStyle(color: Colors.red)),
                          onTap: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const LoginScreen()),
                              (route) => false,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
