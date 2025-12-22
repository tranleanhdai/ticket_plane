import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StaffManagementPage extends StatefulWidget {
  final String airportId;
  final String airportName;
  const StaffManagementPage({
    super.key,
    required this.airportId,
    required this.airportName,
  });

  @override
  State<StaffManagementPage> createState() => _StaffManagementPageState();
}

class _StaffManagementPageState extends State<StaffManagementPage> {
  List<dynamic> staffList = [];
  bool isLoading = true;
//===================FETCH DATA===================
  Future<void> fetchStaff() async {
    try {
      final response = await ApiClient.dio.get("/airports/${widget.airportId}");

      if (response.statusCode == 200) {
        setState(() {
          staffList = response.data; // Dio auto parse JSON
          isLoading = false;
        });
      } else {
        debugPrint("❌ Lỗi server: ${response.data}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Error: $e");
      setState(() => isLoading = false);
    }
  }

//===================API======================
//===================API======================
Future<void> _addStaff(
  String username,
  String email,
  String password,
  String name,
  int sex,
) async {
  final body = {
    "name": name,
    "email": email,
    "username": username,
    "password": password,
    "sex": sex,
    "role": 3,
    "isVerifyed": true,
  };

  try {
    final response = await ApiClient.dio.post(
      "/airports/${widget.airportId}/addstaff",
      data: body,
    );

    if (!mounted) return;

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Đăng ký thành công!")),
      );
      Navigator.pop(context);
      fetchStaff();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Đăng ký thất bại: ${response.data}")),
      );
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("⚠️ Lỗi kết nối: $e")),
    );
  }
}

Future<void> _editStaff(
  String username,
  String email,
  String name,
  int sex,
  String customerId,
) async {
  final body = {
    "name": name,
    "email": email,
    "username": username,
    "sex": sex,
    "role": 3,
    "isVerifyed": true,
  };

  try {
    final response = await ApiClient.dio.put(
      "/airports/${widget.airportId}/editstaff/$customerId",
      data: body,
    );

    if (!mounted) return;

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Sửa thành công!")),
      );
      Navigator.pop(context);
      fetchStaff();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Sửa thất bại: ${response.data}")),
      );
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("⚠️ Lỗi kết nối: $e")),
    );
  }
}

  Future<void> deleteStaff(String customerId) async {
    try {
      final response = await ApiClient.dio.delete(
        "/airports/${widget.airportId}/deletestaff/$customerId",
      );

      // Nếu thành công (Status 200)
      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Xóa thành công!")),
        );
        fetchStaff(); // Load lại danh sách
      } 
    } on DioException catch (e) {
      // Xử lý lỗi từ Backend trả về
      String errorMessage = "Xóa thất bại!";
      
      // Lấy message từ JSON backend: { "message": "Không thể xóa..." }
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map && e.response?.data['message'] != null) {
           errorMessage = e.response?.data['message'];
        } else {
           errorMessage = e.response?.data.toString() ?? errorMessage;
        }
      }

      if (!mounted) return;

      // Hiển thị Dialog thông báo lý do không xóa được
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Không thể xóa", style: TextStyle(color: Colors.red)),
          content: Text(errorMessage), // "Nhân viên này đang có dữ liệu liên quan..."
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Đã hiểu"),
            ),
          ],
        ),
      );
    } catch (e) {
      // Lỗi kết nối mạng hoặc lỗi khác
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Lỗi hệ thống: $e")),
      );
    }
  }

//===================MODAL======================
  void showAddStaffModal() {
    final _formKey = GlobalKey<FormState>();
    final usernameCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    int? sex;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Thêm Staff mới",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(
                      controller: usernameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập Username"
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Name",
                        prefixIcon: Icon(Icons.badge),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập Name"
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "Bắt buộc nhập Email";
                        }
                        if (!val.contains("@")) {
                          return "Email không hợp lệ";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập Password"
                          : (val.length < 6
                                ? "Password phải >= 6 ký tự"
                                : null),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        const Text("Sex:", style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Row(
                            children: [
                              Radio<int>(
                                value: 1,
                                groupValue: sex,
                                onChanged: (val) {
                                  setState(() => sex = val);
                                },
                              ),
                              const Text("Male"),
                              Radio<int>(
                                value: 0,
                                groupValue: sex,
                                onChanged: (val) {
                                  setState(() => sex = val);
                                },
                              ),
                              const Text("Female"),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (sex == null)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Vui lòng chọn giới tính",
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Hủy"),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate() && sex != null) {
                    _addStaff(
                      usernameCtrl.text,
                      emailCtrl.text,
                      passwordCtrl.text,
                      nameCtrl.text,
                      sex!,
                    );
                  }
                },
                icon: const Icon(Icons.check),
                label: const Text("Thêm"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[300],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void showEditStaffModal(Map<String, dynamic> staff) {
    final usernameCtrl = TextEditingController(text: staff["Customer"]["username"]);
    final nameCtrl = TextEditingController(text: staff["Customer"]["name"]);
    final emailCtrl = TextEditingController(text: staff["Customer"]["email"]);
    final customerId = staff["customer_id"];
    int sex = staff["Customer"]["sex"];
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Chỉnh sửa thông tin",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  _buildTextField(usernameCtrl, "Username", Icons.person),
                  const SizedBox(height: 10),
                  _buildTextField(nameCtrl, "Name", Icons.badge),
                  const SizedBox(height: 10),
                  _buildTextField(emailCtrl, "Email", Icons.email),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Sex:", style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: Row(
                          children: [
                            Radio<int>(
                              value: 1,
                              groupValue: sex,
                              onChanged: (val) {
                                setState(() => sex = val!);
                              },
                            ),
                            const Text("Male"),
                            Radio<int>(
                              value: 0,
                              groupValue: sex,
                              onChanged: (val) {
                                setState(() => sex = val!);
                              },
                            ),
                            const Text("Female"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Hủy"),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  if (usernameCtrl.text.isNotEmpty &&
                      nameCtrl.text.isNotEmpty &&
                      emailCtrl.text.isNotEmpty) {
                        _editStaff(
                      usernameCtrl.text,
                      emailCtrl.text,
                      nameCtrl.text,
                      sex!,
                      customerId,
                    );
                      }
                },
                icon: const Icon(Icons.check),
                label: const Text("Thêm"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[300],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void confirmDeleteStaff(String customerId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Xác nhận"),
          content: const Text("Bạn có chắc chắn muốn xóa nhân viên này không?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // đóng dialog
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context); // đóng dialog
                deleteStaff(customerId);
              },
              child: const Text("Xóa"),
            ),
          ],
        );
      },
    );
  }
//===================BUILD======================
  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isPassword = false,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchStaff();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "Quản lý Staff", showBackButton: true),
      drawer: const AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : staffList.isEmpty
          ? const Center(
              child: Text(
                "Chưa có staff nào",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: staffList.length,
              itemBuilder: (context, index) {
                final staff = staffList[index];
                final name = staff["Customer"]["name"];
                final email = staff["Customer"]["email"];
                final id = staff["Customer"]["id"];

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.orange[300],
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : "?",
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text("ID: $id\nEmail: $email"),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: "Sửa",
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.orange,
                            size: 26,
                          ),
                          onPressed: () {
                            showEditStaffModal(staff);
                            // TODO: show edit dialog
                          },
                        ),
                        IconButton(
                          tooltip: "Xóa",
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                            size: 26,
                          ),
                          onPressed: () {
                            confirmDeleteStaff(id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.orange[300],
        onPressed: showAddStaffModal,
        icon: const Icon(Icons.add),
        label: const Text("Thêm Staff"),
      ),
    );
  }
}
