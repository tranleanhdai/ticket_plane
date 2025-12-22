import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/admin/airport_information_page.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbar.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class AirportManagementPage extends StatefulWidget {
  const AirportManagementPage({super.key});

  @override
  State<AirportManagementPage> createState() => _AirportManagementPageState();
}

class _AirportManagementPageState extends State<AirportManagementPage> {
  List<dynamic> airports = [];
  List<dynamic> cities = []; // Danh sách thành phố để đổ vào Dropdown
  bool isLoading = true;

  // Controllers cho form thêm mới
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  // Biến lưu city_id được chọn từ Dropdown
  String? _selectedCityId;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // --- 1. KHU VỰC GỌI API LẤY DỮ LIỆU ---

  Future<void> _fetchInitialData() async {
    try {
      // Gọi song song cả 2 API để tiết kiệm thời gian
      await Future.wait([fetchAirports(), fetchCities()]);
    } catch (e) {
      debugPrint("Lỗi khi tải dữ liệu ban đầu: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> fetchAirports() async {
    try {
      final response = await ApiClient.dio.get("/airports/list");
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            airports = response.data;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching airports: $e");
    }
  }

  Future<void> fetchCities() async {
    try {
      final response = await ApiClient.dio.get("/cities/list");
      if (response.statusCode == 200) {
        cities = response.data;
      }
    } catch (e) {
      debugPrint("Error fetching cities: $e");
    }
  }

  // --- 2. KHU VỰC XỬ LÝ THÊM MỚI (CREATE) ---

  Future<void> _createAirport() async {
    // Validate
    if (_idController.text.isEmpty ||
        _nameController.text.isEmpty ||
        _selectedCityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin!")),
      );
      return;
    }

    try {
      final response = await ApiClient.dio.post("/airports/create", data: {
        "id": _idController.text.toUpperCase().trim(),
        "name": _nameController.text.trim(),
        "city_id": _selectedCityId,
      });

      if (response.statusCode == 201) {
        Navigator.pop(context); // Đóng modal

        // Reset form
        _idController.clear();
        _nameController.clear();
        setState(() {
          _selectedCityId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Thêm sân bay thành công!")),
        );

        // Load lại danh sách
        fetchAirports();
      }
    } on DioException catch (e) {
      String message = "Có lỗi xảy ra";
      if (e.response != null && e.response?.data != null) {
        message = e.response?.data['message'] ?? e.message;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: $message"), backgroundColor: Colors.red),
      );
    }
  }

  void _showAddAirportDialog() {
    // Reset dữ liệu cũ trước khi mở
    _idController.clear();
    _nameController.clear();
    _selectedCityId = null;

    showDialog(
      context: context,
      builder: (context) {
        // Sử dụng StatefulBuilder để cập nhật Dropdown ngay trong Dialog
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Thêm sân bay mới"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _idController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: "Mã sân bay (ID)",
                        hintText: "VD: SGN, HAN",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Tên sân bay",
                        hintText: "VD: Tân Sơn Nhất",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Dropdown chọn thành phố
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Chọn thành phố",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedCityId,
                      items: cities.map<DropdownMenuItem<String>>((city) {
                        return DropdownMenuItem<String>(
                          value: city["id"].toString(),
                          child: Text(city["name"]),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setStateDialog(() {
                          _selectedCityId = newValue;
                        });
                      },
                      hint: const Text("Chọn thành phố trực thuộc"),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: _createAirport,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent),
                  child: const Text("Thêm mới",
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- 3. KHU VỰC XỬ LÝ XÓA (DELETE) ---

  Future<void> _deleteAirport(String airportId) async {
    try {
      final response =
          await ApiClient.dio.delete("/airports/delete/$airportId");

      if (response.statusCode == 200 || response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Đã xóa sân bay thành công!")),
        );
        fetchAirports(); // Load lại danh sách
      }
    } on DioException catch (e) {
      // Bắt lỗi từ Backend (ví dụ: lỗi khóa ngoại)
      String errorMessage = "Có lỗi xảy ra khi xóa!";
      
      if (e.response != null && e.response?.data != null) {
        // Lấy message cụ thể backend trả về
        errorMessage = e.response?.data['message'] ?? e.message;
      }

      // Hiển thị Dialog báo lỗi chi tiết
      if (mounted) {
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
      }
    }
  }

  void _confirmDelete(String airportId, String airportName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: Text(
            "Bạn có chắc muốn xóa sân bay '$airportName' ($airportId) không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context); // Đóng dialog confirm
              _deleteAirport(airportId); // Gọi hàm xóa
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- 4. GIAO DIỆN CHÍNH (UI) ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "Quản lý Sân bay", showBackButton: true),
      drawer: const AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : airports.isEmpty
              ? const Center(child: Text("Không có dữ liệu sân bay"))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: airports.length,
                  itemBuilder: (context, index) {
                    final airport = airports[index];
                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      child: ListTile(
                        leading: const Icon(Icons.flight_takeoff,
                            color: Colors.redAccent, size: 32),
                        title: Text(
                          "${airport["name"]}",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text("Mã: ${airport["id"]}"),
                        
                        // Row chứa nút Xóa và nút Xem chi tiết
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                _confirmDelete(airport["id"], airport["name"]);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.arrow_forward_ios,
                                  size: 18, color: Colors.grey),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AirportInformationPage(
                                        airportId: airport["id"]),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AirportInformationPage(
                                  airportId: airport["id"]),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.redAccent,
        onPressed: _showAddAirportDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}