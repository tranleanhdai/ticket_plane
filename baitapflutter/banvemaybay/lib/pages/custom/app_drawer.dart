import 'package:banvemaybay/pages/admin/admin_page.dart';
import 'package:banvemaybay/pages/admin/all_air_page.dart';
import 'package:banvemaybay/pages/user/home_page.dart';
import 'package:flutter/material.dart';
import '../admin/air_page.dart';
import '../admin/airport_page.dart';
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red, Colors.deepOrange],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Text(
              "Menu Quản lý",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.admin_panel_settings),
            title: const Text("Trang chủ"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminPage()),
              );
            },
          ),
          // Quản lý sân bay
          ListTile(
            leading: const Icon(Icons.flight_takeoff),
            title: const Text("Quản lý Sân bay"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AirportManagementPage()),
              );
            },
          ),
          //Quản lý máy bay
          ListTile(
            leading: const Icon(Icons.flight_takeoff),
            title: const Text("Quản lý Máy bay"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AllAirManagementPage()),
              );
            },
          ),
          //Quản lý tài khoản
          ListTile(
            leading: const Icon(Icons.flight_takeoff),
            title: const Text("Quản lý Tài khoản"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AirportManagementPage()),
              );
            },
          ),
          //Quản lý booking
          ListTile(
            leading: const Icon(Icons.flight_takeoff),
            title: const Text("Quản lý Booking"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AirportManagementPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
