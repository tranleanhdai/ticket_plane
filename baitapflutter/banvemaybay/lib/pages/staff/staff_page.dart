
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbarstaff.dart';
import 'package:banvemaybay/pages/staff/booking_page.dart';
import 'package:banvemaybay/pages/staff/flight_page.dart';
import 'package:flutter/material.dart';

class StaffPage extends StatelessWidget {
  const StaffPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> adminMenus = [
      {"title": "Quản lý booking", "icon": Icons.book_online},
      {"title": "Quản lý chuyến bay", "icon": Icons.airplanemode_active},
    ];

    return Scaffold(
      appBar:CustomAppBar(title: "Trang chủ Staff"),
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
              leading: Icon(item["icon"], color: Colors.greenAccent, size: 30),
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
                if (item["title"] == "Quản lý chuyến bay") {
                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FlightManagementPage()),
                  );
                } else if (item["title"] == "Quản lý booking") {
                  Navigator.push( 
                    context,
                    MaterialPageRoute(builder: (context) => const BookingManagementPage()),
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
