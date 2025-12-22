import 'package:banvemaybay/pages/admin/air_page.dart';
import 'package:banvemaybay/pages/admin/all_air_page.dart';
import 'package:banvemaybay/pages/admin/user_page.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbar.dart';
import 'package:flutter/material.dart';
import 'airport_page.dart';// 👈 import trang quản lý sân bay

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> adminMenus = [
      {"title": "Quản lý tài khoản", "icon": Icons.people},
      {"title": "Quản lý booking", "icon": Icons.book_online},
      {"title": "Quản lý sân bay", "icon": Icons.location_city},
      {"title": "Quản lý máy bay", "icon": Icons.airplanemode_active},
    ];

    return Scaffold(
      appBar:CustomAppBar(title: "Trang chủ Admin"),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: adminMenus.length,
        itemBuilder: (context, index) {
          final item = adminMenus[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(item["icon"], color: Colors.redAccent, size: 30),
              title: Text(
                item["title"],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              onTap: () {
                // ✅ Điều hướng theo menu
                if (item["title"] == "Quản lý sân bay") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AirportManagementPage()),
                  );
                }if (item["title"] == "Quản lý tài khoản") {
                    Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UserManagementPage()),
                  );
                }else if (item["title"] == "Quản lý booking") {
                  // Điều hướng đến trang quản lý booking
                }else if (item["title"] == "Quản lý máy bay") {
                    Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AllAirManagementPage()),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
