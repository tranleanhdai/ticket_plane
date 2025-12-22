import 'dart:io';
import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});
  @override
  State<UserManagementPage> createState() => _UserManagementPage();
}

class _UserManagementPage extends State<UserManagementPage> {
  List<dynamic> userList = [];
  bool isLoading = true;
  int? selectedRoleFilter; // null = tất cả, 1 = admin, 2 = user, 3 = staff

  //=====================FETCH===============================
  Future<void> fetchUser() async {
    try {
      final response = await ApiClient.dio.get("/customers/list");
      if (response.statusCode == 200) {
        setState(() {
          userList = response.data; // Dio auto parse JSON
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

  //======================================MODAL=======================================
  void showAddStaffModal() {
    final _formKey = GlobalKey<FormState>();
    final usernameCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final dobCtrl = TextEditingController();
    int? selectedRole;
    int? sex;
    File? avatarFile;

    showDialog(
      context: context,
      barrierDismissible: false, // không cho đóng khi đang loading
      builder: (context) {
        bool isLoading = false; // ✅ thêm biến này

        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Thêm User mới",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: isLoading
                ? const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Form(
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
                            controller: dobCtrl,
                            readOnly: true,
                            decoration: const InputDecoration(
                              labelText: "Ngày sinh",
                              prefixIcon: Icon(Icons.calendar_today),
                            ),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime(2000),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                dobCtrl.text = picked.toIso8601String().split(
                                  "T",
                                )[0];
                              }
                            },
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
                              const Text(
                                "Sex:",
                                style: TextStyle(fontSize: 16),
                              ),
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
                          const SizedBox(height: 15),

                          // Dropdown chọn vai trò
                          DropdownButtonFormField<int>(
                            decoration: const InputDecoration(
                              labelText: "Vai trò",
                              prefixIcon: Icon(Icons.work),
                            ),
                            value: selectedRole,
                            items: const [
                              DropdownMenuItem(value: 1, child: Text("Admin")),
                              DropdownMenuItem(value: 2, child: Text("User")),
                            ],
                            onChanged: (val) {
                              setState(() => selectedRole = val);
                            },
                            validator: (val) =>
                                val == null ? "Vui lòng chọn vai trò" : null,
                          ),
                          Column(
                            children: [
                              const SizedBox(height: 10),
                              avatarFile == null
                                  ? const CircleAvatar(
                                      radius: 40,
                                      backgroundColor: Colors.grey,
                                      child: Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.white,
                                      ),
                                    )
                                  : CircleAvatar(
                                      radius: 40,
                                      backgroundImage: FileImage(avatarFile!),
                                    ),
                              TextButton.icon(
                                icon: const Icon(Icons.camera_alt),
                                label: const Text("Chọn ảnh đại diện"),
                                onPressed: () async {
                                  final picked = await ImagePicker().pickImage(
                                    source: ImageSource.gallery,
                                  );
                                  if (picked != null) {
                                    setState(
                                      () => avatarFile = File(picked.path),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),

                          if (sex == null)
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Vui lòng chọn giới tính",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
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
                onPressed: () async {
                  if (_formKey.currentState!.validate() &&
                      sex != null &&
                      selectedRole != null) {
                    setState(() => isLoading = true); // ✅ bật loading

                    await _addStaff(
                      usernameCtrl.text,
                      emailCtrl.text,
                      passwordCtrl.text,
                      nameCtrl.text,
                      sex!,
                      dobCtrl.text,
                      avatarFile,
                      selectedRole!,
                    );

                    setState(() => isLoading = false); // ✅ tắt loading
                  }
                },
                icon: const Icon(Icons.check),
                label: const Text("Thêm"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[300],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void showEditStaffModal(Map<String, dynamic> user) {
    final usernameCtrl = TextEditingController(text: user["username"]);
    final nameCtrl = TextEditingController(text: user["name"]);
    final emailCtrl = TextEditingController(text: user["email"]);
    final dobCtrl = TextEditingController(text: user["dob"]);
    final avatarCtrl = TextEditingController(text: user["avatar"]);
    
    String id = user["id"].toString();
    int? role = user["role"];
    int sex = user["sex"];
    File? avatarFile;

    // --- LOGIC XỬ LÝ DROPDOWN ---
    List<DropdownMenuItem<int>> roleDropdownItems = [
      const DropdownMenuItem(value: 1, child: Text("Admin")),
      const DropdownMenuItem(value: 2, child: Text("User")),
    ];

    // Chỉ thêm lựa chọn "Staff" nếu người dùng hiện tại ĐÃ LÀ Staff (role == 3).
    // Nếu là Admin (1) hoặc User (2), dòng này sẽ bị bỏ qua -> không hiện Staff trong list.
    if (role == 3) {
      roleDropdownItems.insert(1, const DropdownMenuItem(value: 3, child: Text("Staff")));
    }
    // ---------------------------

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool isLoading = false;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Chỉnh sửa thông tin",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: isLoading
                ? const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        // ... Các TextField Username, Name, Email, DOB giữ nguyên ...
                        TextField(
                          controller: usernameCtrl,
                          decoration: InputDecoration(
                            labelText: "Username",
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            labelText: "Name",
                            prefixIcon: const Icon(Icons.badge),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: emailCtrl,
                          decoration: InputDecoration(
                            labelText: "Email",
                            prefixIcon: const Icon(Icons.email),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: dobCtrl,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: "Date of Birth",
                            prefixIcon: const Icon(Icons.calendar_today),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: user["dob"] != null ? DateTime.parse(user["dob"]) : DateTime(2000),
                              firstDate: DateTime(1950),
                              lastDate: DateTime.now(),
                            );
                            if (pickedDate != null) {
                              setState(() {
                                dobCtrl.text = pickedDate.toIso8601String().substring(0, 10);
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        // ... Phần chọn giới tính giữ nguyên ...
                        Row(
                          children: [
                            const Text("Sex:", style: TextStyle(fontSize: 16)),
                            Expanded(
                              child: Row(
                                children: [
                                  Radio<int>(
                                    value: 1,
                                    groupValue: sex,
                                    onChanged: (val) => setState(() => sex = val!),
                                  ),
                                  const Text("Male"),
                                  Radio<int>(
                                    value: 0,
                                    groupValue: sex,
                                    onChanged: (val) => setState(() => sex = val!),
                                  ),
                                  const Text("Female"),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // --- DROPDOWN ĐÃ ĐƯỢC CẬP NHẬT ---
                        DropdownButtonFormField<int>(
                          decoration: const InputDecoration(
                            labelText: "Vai trò",
                            prefixIcon: Icon(Icons.work),
                          ),
                          value: role,
                          items: roleDropdownItems, // Sử dụng list đã lọc ở trên
                          onChanged: (val) {
                            setState(() => role = val);
                          },
                          validator: (val) => val == null ? "Vui lòng chọn vai trò" : null,
                        ),
                        // ---------------------------------

                        const SizedBox(height: 10),
                        // ... Phần chọn Avatar giữ nguyên ...
                        GestureDetector(
                          onTap: () async {
                            final picker = ImagePicker();
                            final picked = await picker.pickImage(source: ImageSource.gallery);
                            if (picked != null) {
                              setState(() => avatarFile = File(picked.path));
                            }
                          },
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey[300],
                            backgroundImage: avatarFile != null
                                ? FileImage(avatarFile!)
                                : (avatarCtrl.text.isNotEmpty ? NetworkImage(avatarCtrl.text) : null) as ImageProvider?,
                            child: avatarFile == null && avatarCtrl.text.isEmpty
                                ? const Icon(Icons.camera_alt, size: 40)
                                : null,
                          ),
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
                onPressed: () async {
                  if (usernameCtrl.text.isNotEmpty && nameCtrl.text.isNotEmpty && emailCtrl.text.isNotEmpty) {
                    setState(() => isLoading = true);
                    await _updateStaff(
                      usernameCtrl.text,
                      emailCtrl.text,
                      nameCtrl.text,
                      sex,
                      dobCtrl.text,
                      avatarFile,
                      id,
                      role,
                    );
                    setState(() => isLoading = false);
                  }
                },
                label: const Text("Cập nhật"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[300]),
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
          content: const Text("Bạn có chắc chắn muốn xóa tài khoản này không?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // đóng dialog
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                deleteStaff(customerId);
                Navigator.pop(context);
              },
              child: const Text("Xóa"),
            ),
          ],
        );
      },
    );
  }

  ///=======================================API================================
  Future<void> _addStaff(
    String username,
    String email,
    String password,
    String name,
    int sex,
    String dob,
    File? avatarFile,
    int role,
  ) async {
    try {
      FormData formData = FormData.fromMap({
        "username": username,
        "email": email,
        "password": password,
        "name": name,
        "sex": sex.toString(),
        "dob": dob,
        "role": role.toString(),
        "isVerifyed": "true",
        if (avatarFile != null)
          "avatar": await MultipartFile.fromFile(
            avatarFile.path,
            filename: avatarFile.path.split('/').last,
          ),
      });

      final response = await ApiClient.dio.post(
        "/customers/add",
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Thêm User thành công!")),
        );
        Navigator.pop(context);
        fetchUser();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("❌ Lỗi: ${response.data}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("⚠️ Lỗi kết nối: $e")));
    }
  }

  Future<void> _updateStaff(
    String username,
    String email,
    String name,
    int sex,
    String dob,
    File? avatarFile,
    String id,
    int? role,
  ) async {
    try {
      FormData formData = FormData.fromMap({
        "username": username,
        "email": email,
        "name": name,
        "sex": sex.toString(),
        "dob": dob,
        "role": role.toString(),
        "isVerifyed": "true",
        if (avatarFile != null)
          "avatar": await MultipartFile.fromFile(
            avatarFile.path,
            filename: avatarFile.path.split('/').last,
          ),
      });

      final response = await ApiClient.dio.put(
        "/customers/update/$id",
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Update User thành công!")),
        );
        Navigator.pop(context);
        fetchUser();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("❌ Lỗi: ${response.data}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("⚠️ Lỗi kết nối: $e")));
    }
  }

  Future<void> deleteStaff(String customerId) async {
    try {
      final response = await ApiClient.dio.delete(
        "/customers/delete/$customerId",
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🗑️ Xóa thành công")),
        );
        fetchUser(); // Load lại danh sách
      }
    } on DioException catch (e) {
      // --- XỬ LÝ LỖI TỪ BACKEND TRẢ VỀ ---
      String errorMessage = "Xóa thất bại!";

      // Kiểm tra xem Backend có trả về nội dung lỗi không
      if (e.response != null && e.response?.data != null) {
        final data = e.response?.data;
        
        // Ưu tiên lấy field 'message' hoặc 'error' từ JSON
        if (data is Map) {
          if (data['message'] != null) {
            errorMessage = data['message'];
          } else if (data['error'] != null) {
            errorMessage = data['error'];
          }
        } else {
          // Nếu backend trả về chuỗi string thô
          errorMessage = data.toString();
        }
      }

      if (!mounted) return;

      // Hiển thị Dialog báo lỗi thay vì SnackBar để người dùng chú ý
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Không thể xóa", style: TextStyle(color: Colors.red)),
          content: Text(errorMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Đóng"),
            ),
          ],
        ),
      );
    } catch (e) {
      // Lỗi khác (Code lỗi, mạng rớt...)
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Lỗi hệ thống: $e")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Quản lý tài khoản",
        showBackButton: true,
      ),
      drawer: AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : userList.isEmpty
          ? const Center(
              child: Text(
                "Chưa có staff nào",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: userList.length,
              itemBuilder: (context, index) {
                final user = userList[index];
                final id = user["id"];
                final name = user["name"];
                final email = user["email"];
                final avatar = user["avatar"];
                final role = user["role"] == 1
                    ? "Admin"
                    : user["role"] == 2
                    ? "User"
                    : "Staff";
                final roleTextColors = {
                  "User": Colors.blue[800],
                  "Admin": Colors.red[800],
                  "Staff": Colors.orange[800],
                };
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
                      backgroundColor: Colors.red[300],
                      backgroundImage: (avatar != null && avatar!.isNotEmpty)
                          ? NetworkImage(avatar!)
                          : null,
                      child: (avatar == null || avatar!.isEmpty)
                          ? Text(
                              name.isNotEmpty ? name[0].toUpperCase() : "?",
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 1,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 1,
                        ),
                        child: Center(
                          child: Text(
                            role,
                            style: TextStyle(color: roleTextColors[role]),
                          ),
                        ),
                      ),
                    ),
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
                            // TODO: show edit dialog
                            showEditStaffModal(user);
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
                            confirmDeleteStaff(user["id"]);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red[300],
        onPressed: showAddStaffModal,
        icon: const Icon(Icons.add),
        label: const Text(""),
      ),
    );
  }
}
