import 'dart:io';

import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/staff/staff_page.dart';
import 'package:banvemaybay/pages/user/my_ticket_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../admin/admin_page.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? userName;
  String? email;
  String? role;
  String? avatar;
  String? username;
  String? id;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString("name") ?? "Người dùng";
      email = prefs.getString("email") ?? "";
      username = prefs.getString("username") ?? "";
      role = prefs.getString("role");
      avatar = prefs.getString("avatar");
      id = prefs.getString("id");
      isLoading = false;
    });
    print("Loaded user info: $userName, $email, $role, $avatar");
  }

  String _getRoleName() {
    switch (role) {
      case "1":
        return "Quản trị viên";
      case "3":
        return "Nhân viên";
      default:
        return "Người dùng";
    }
  }

  Color _getRoleColor() {
    switch (role) {
      case "1":
        return Colors.red;
      case "3":
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận đăng xuất"),
        content: const Text("Bạn có chắc chắn muốn đăng xuất?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Đăng xuất"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  // --- HÀM HIỂN THỊ MENU CHỌN ẢNH ---
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: const Text('Chụp ảnh'),
                onTap: () {
                  Navigator.pop(context); // Đóng menu
                  _pickAndUploadImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.purple),
                title: const Text('Chọn từ thư viện'),
                onTap: () {
                  Navigator.pop(context); // Đóng menu
                  _pickAndUploadImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- HÀM XỬ LÝ ẢNH (NHẬN SOURCE) ---
  Future<void> _pickAndUploadImage(ImageSource source) async {
    final picker = ImagePicker();
    // Chọn ảnh từ source (camera hoặc gallery)
    final picked = await picker.pickImage(source: source);

    if (picked == null) return;

    File file = File(picked.path);

    if (!mounted) return;

    // Hiện loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      String fileName = file.path.split('/').last;

      FormData formData = FormData.fromMap({
        "avatar": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      // Gửi request upload bằng APIClient (Dio)
      final response = await ApiClient.dio.put(
        "/customers/update-avatar/$id",
        data: formData,
      );

      if (!mounted) return;
      Navigator.pop(context); // tắt loading

      if (response.statusCode == 200) {
        String newAvatarUrl = response.data["avatar"];

        // Lưu vào SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("avatar", newAvatarUrl);

        setState(() {
          avatar = newAvatarUrl;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cập nhật ảnh đại diện thành công")),
        );
      } else {
        _showError("Không thể cập nhật ảnh, lỗi server");
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showError("Lỗi upload ảnh: $e");
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                // Header với gradient
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: _getRoleColor(),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _getRoleColor(),
                            _getRoleColor().withOpacity(0.7),
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 60),
                          // Avatar
                          GestureDetector(
                            // GỌI HÀM HIỂN THỊ LỰA CHỌN TẠI ĐÂY
                            onTap: _showImagePickerOptions,
                            child: Hero(
                              tag: 'profile_avatar',
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 15,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 60,
                                      backgroundColor: Colors.white,
                                      backgroundImage:
                                          avatar != null &&
                                          avatar!.isNotEmpty &&
                                          avatar != "null"
                                      ? NetworkImage(avatar!)
                                      : null,
                                      child:
                                          avatar == null ||
                                          avatar!.isEmpty ||
                                          avatar == "null"
                                      ? Icon(
                                          Icons.person,
                                          size: 60,
                                          color: _getRoleColor(),
                                        )
                                      : null,
                                    ),
                                  ),
                                  // Icon camera nhỏ ở góc để gợi ý bấm vào
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.camera_alt,
                                        size: 20,
                                        color: _getRoleColor(),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Tên
                          Text(
                            userName ?? "",
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Badge vai trò
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  role == "1"
                                      ? Icons.admin_panel_settings
                                      : role == "3"
                                      ? Icons.work
                                      : Icons.person,
                                  size: 18,
                                  color: _getRoleColor(),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _getRoleName(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _getRoleColor(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Nội dung
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thông tin cá nhân
                        const Text(
                          "Thông tin cá nhân",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 15),

                        // Card Username
                        _buildInfoCard(
                          icon: Icons.account_circle,
                          iconColor: Colors.purple,
                          title: "Tên đăng nhập",
                          value: username ?? "Chưa cập nhật",
                        ),
                        const SizedBox(height: 12),

                        // Card Email
                        _buildInfoCard(
                          icon: Icons.email,
                          iconColor: Colors.orange,
                          title: "Email",
                          value: email ?? "Chưa cập nhật",
                        ),
                        const SizedBox(height: 12),

                        // Card Vai trò
                        _buildInfoCard(
                          icon: Icons.badge,
                          iconColor: _getRoleColor(),
                          title: "Vai trò",
                          value: _getRoleName(),
                        ),
                        const SizedBox(height: 30),

                        // Button Vé của tôi (cho tất cả users)
                        _buildActionButton(
                          icon: Icons.airplane_ticket,
                          label: "Vé của tôi",
                          color: Colors.blue[600]!,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MyTicketsPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),

                        // Nút điều hướng dựa theo role
                        if (role == "1") ...[
                          _buildActionButton(
                            icon: Icons.admin_panel_settings,
                            label: "Quản lý hệ thống",
                            color: Colors.red,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AdminPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                        ] else if (role == "3") ...[
                          _buildActionButton(
                            icon: Icons.work,
                            label: "Trang nhân viên",
                            color: Colors.green,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const StaffPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        // Nút đăng xuất
                        _buildActionButton(
                          icon: Icons.logout,
                          label: "Đăng xuất",
                          color: Colors.red[400]!,
                          onPressed: _logout,
                          outlined: true,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool outlined = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 20),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 20),
              label: Text(label),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
    );
  }
}