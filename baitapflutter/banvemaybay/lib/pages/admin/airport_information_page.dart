import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/admin/air_page.dart';
import 'package:banvemaybay/pages/admin/staff_page.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbar.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class AirportInformationPage extends StatefulWidget {
  final String airportId;

  const AirportInformationPage({
    super.key,
    required this.airportId,
  });

  @override
  State<AirportInformationPage> createState() => _AirportInformationPageState();
}

class _AirportInformationPageState extends State<AirportInformationPage> {
  Map<String, dynamic>? airportData;
  bool isLoading = true;

  Future<void> fetchAirportInfor() async {
    try {
      final response = await ApiClient.dio.get("/airports/get/${widget.airportId}");

      if (response.statusCode == 200) {
        setState(() {
          airportData = response.data;
          isLoading = false;
        });
      } else {
        debugPrint("❌ Lỗi server: ${response.data}");
        setState(() => isLoading = false);
      }
    } on DioException catch (e) {
      debugPrint("⚠️ Dio error: ${e.message}");
      setState(() => isLoading = false);
    } catch (e) {
      debugPrint("❌ Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAirportInfor();
  }

  @override
  Widget build(BuildContext context) {
    // Màu chủ đạo nhẹ nhàng
    const primaryColor = Color(0xFF1E88E5); // Xanh dương
    const bgColor = Color(0xFFF5F7FA); // Xám rất nhạt

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(title: "Chi tiết Sân bay", showBackButton: true),
      drawer: const AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : airportData == null
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60, color: Colors.grey),
                      SizedBox(height: 10),
                      Text("Không tìm thấy dữ liệu", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // 1. Header Card: Tên sân bay & Thành phố
                      _buildHeaderCard(primaryColor),
                      
                      const SizedBox(height: 20),
                      
                      // 2. Stats Grid: Số liệu thống kê
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.people,
                              label: "Nhân sự",
                              value: "${airportData?['staffCount'] ?? 0}",
                              color: Colors.orange.shade700,
                              bgColor: Colors.orange.shade50,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.airplanemode_active,
                              label: "Máy bay",
                              value: "${airportData?['planeCount'] ?? 0}",
                              color: primaryColor,
                              bgColor: Colors.blue.shade50,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 40),

                      // 3. Action Buttons Section
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Quản lý",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildActionButton(
                        context,
                        title: "Quản lý Đội bay",
                        subtitle: "Thêm, sửa, xóa máy bay tại sân bay này",
                        icon: Icons.flight_takeoff,
                        color: Colors.blueAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AirManagementPage(
                                  airportId: airportData?['id']),
                            ),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 16),

                      _buildActionButton(
                        context,
                        title: "Quản lý Nhân sự",
                        subtitle: "Danh sách staff và phân quyền",
                        icon: Icons.manage_accounts,
                        color: Colors.deepOrangeAccent,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StaffManagementPage(
                                airportId: airportData?['id'],
                                airportName: airportData?['name'],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
    );
  }

  // Widget hiển thị thông tin chung (Header)
  Widget _buildHeaderCard(Color primaryColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.apartment_rounded, size: 40, color: primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            "${airportData!['name']}",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                airportData!['City']?['name'] ?? 'Chưa cập nhật vị trí',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget hiển thị ô thống kê nhỏ
  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Widget nút bấm dạng Card lớn (dễ bấm)
  Widget _buildActionButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}