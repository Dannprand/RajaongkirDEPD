import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:depd_mvvm_2025/shared/style.dart';
import 'package:depd_mvvm_2025/view/widgets/widgets.dart';
import 'package:depd_mvvm_2025/viewmodel/home_viewmodel.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';

part 'home_page.dart';
part 'hello_page.dart'; 
part 'international_page.dart';

class Pages extends StatefulWidget {
  const Pages({super.key});

  @override
  State<Pages> createState() => _PagesState();
}

class _PagesState extends State<Pages> {
  int _selectedIndex = 0;
  final List<Widget> _pages = const [
    HomePage(),          
    InternationalPage(),
    HelloPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 4,
              offset: const Offset(0, -1),
              color: Colors.black.withOpacity(0.08),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: true,
          selectedItemColor: Style.blue800,
          unselectedItemColor: Style.grey500,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400),

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined), // truck abu
              activeIcon: Icon(Icons.local_shipping),    // truck biru
              label: 'Domestic',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.flight_outlined),         // pesawat abu
              activeIcon: Icon(Icons.flight),            // pesawat biru
              label: 'International',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),      // kotak² abu
              activeIcon: Icon(Icons.dashboard),         // kotak² biru
              label: 'Hello',
            ),
          ],
        ),
      ),
    );
  }
}
