import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbar.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

class AllAirManagementPage extends StatefulWidget {
  const AllAirManagementPage({super.key});

  @override
  State<AllAirManagementPage> createState() => _AllAirManagementPageState();
}

class _AllAirManagementPageState extends State<AllAirManagementPage> {
  List<dynamic> airs = [];
  List<dynamic> airBrands = [];
  bool isLoading = true;

  // ... (Giữ nguyên các hàm fetchAir, fetchAirBrand, showAddAirplaneModal, showUpdateAirplaneModal, addAir, updateAir cũ) ...
  
  //==================FETCH DATA==================
  Future<void> fetchAir() async {
    try {
      final response = await ApiClient.dio.get("/air/list");
      if (response.statusCode == 200) {
        if(mounted) setState(() {
          airs = response.data;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("❌ Lỗi fetchAir: $e");
      if(mounted) setState(() => isLoading = false);
    }
  }

  Future<void> fetchAirBrand() async {
    try {
      final response = await ApiClient.dio.get("/brands/list");
      if (response.statusCode == 200) {
        if(mounted) setState(() {
          airBrands = response.data;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("❌ Lỗi fetchAirBrand: $e");
      if(mounted) setState(() => isLoading = false);
    }
  }

  // ... (Các hàm Add/Update giữ nguyên, tôi thu gọn để tập trung vào phần Delete) ...

  // ================== DELETE LOGIC (MỚI) =====================

  // 1. Hàm gọi API Xóa
  Future<void> deleteAirplane(String airId) async {
    try {
      final response = await ApiClient.dio.delete("/air/delete/$airId");
      
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🗑️ Xóa thành công")),
        );
        fetchAir(); // Load lại danh sách
      }
    } on DioException catch (e) {
      // Xử lý lỗi trả về từ Backend
      String errorMessage = "Xóa thất bại!";
      
      if (e.response != null && e.response?.data != null) {
        // Lấy message từ JSON backend trả về
        if (e.response?.data is Map && e.response?.data['message'] != null) {
           errorMessage = e.response?.data['message'];
        } else {
           errorMessage = e.response?.data.toString() ?? errorMessage;
        }
      }

      // Hiện Dialog cảnh báo lỗi (Không thể xóa)
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Không thể xóa", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            content: Text(errorMessage), // VD: "Máy bay này đang được sử dụng..."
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

  // 2. Hàm xác nhận trước khi xóa
  void _confirmDelete(String airId, String airName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: Text("Bạn có chắc chắn muốn xóa máy bay '$airName' không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Hủy
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context); // Đóng dialog confirm
              deleteAirplane(airId);  // Gọi hàm xóa
            },
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
  }

  //==================BUILD===================
  // ... (Phần showAddAirplaneModal, showUpdateAirplaneModal, addAir, updateAir bạn giữ nguyên nhé) ...
  // Để code không quá dài mình chỉ paste lại phần body ListView gọi hàm xóa mới thôi.

  @override
  void initState() {
    super.initState();
    fetchAir();
    fetchAirBrand();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Quản Lý Tất Cả Máy Bay',
        showBackButton: true,
      ),
      drawer: const AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: airs.length,
              itemBuilder: (context, index) {
                final air = airs[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: ListTile(
                    leading: const Icon(Icons.flight_takeoff, color: Colors.redAccent, size: 30),
                    title: Text(
                      "${air["name"]} - ${air["capacity"]} chỗ",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text("Hãng: ${air["Brand"] != null ? air["Brand"]["name"] : 'N/A'}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.update, color: Colors.orange),
                          onPressed: () => showUpdateAirplaneModal(air),
                        ),
                        // Nút Xóa cập nhật gọi hàm confirm
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(air["id"].toString(), air["name"]),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.redAccent,
        onPressed: showAddAirplaneModal,
        child: const Icon(Icons.add),
      ),
    );
  }
  
  // Bạn nhớ paste lại các hàm showAddAirplaneModal, showUpdateAirplaneModal, addAir, updateAir vào đây để code đầy đủ nhé
  // Vì phần đó không thay đổi logic.
  
   Future<void> addAir({
    required String name,
    required int capacity,
    required String brandId,
    required int economy,
    required int business,
    required int economyPrice,
    required int businessPrice,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        "/air/add",
        data: {
          "name": name,
          "capacity": capacity,
          "brandId": brandId,
          "economySeats": economy,
          "businessSeats": business,
          "economyPrice": economyPrice,
          "businessPrice": businessPrice,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Thêm máy bay thành công!")),
        );
        fetchAir();
        fetchAirBrand();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Lỗi kết nối: $e")),
      );
    }
  }

  Future<void> updateAir({
    required String id,
    required String name,
    required int capacity,
    required String brandId,
    required int economy,
    required int business,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        "/air/update/$id",
        data: {
          "ID": id,
          "name": name,
          "capacity": capacity,
          "brandId": brandId,
          "economySeats": economy,
          "businessSeats": business,
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Cập nhật thành công!")),
        );
        fetchAir();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Lỗi kết nối: $e")),
      );
    }
  }
   void showAddAirplaneModal() {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final capacityCtrl = TextEditingController();
  final economyCtrl = TextEditingController();
  final businessCtrl = TextEditingController();
  final economyPriceCtrl = TextEditingController(); // 💰 Giá hạng thường
  final businessPriceCtrl = TextEditingController(); // 💰 Giá hạng thương gia

  String? selectedBrand;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            title: const Text("Thêm Máy Bay",
                style: TextStyle(fontWeight: FontWeight.bold)),
            content: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Tên máy bay",
                        prefixIcon: Icon(Icons.flight),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          val == null || val.isEmpty ? "Bắt buộc nhập tên" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: capacityCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Sức chứa (capacity)",
                        prefixIcon: Icon(Icons.event_seat),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập sức chứa"
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedBrand,
                      isExpanded: true,
                      items: airBrands.map<DropdownMenuItem<String>>((brand) {
                        return DropdownMenuItem<String>(
                          value: brand["id"].toString(),
                          child: Text(brand["name"]),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => selectedBrand = val),
                      decoration: const InputDecoration(
                        labelText: "Hãng (Brand)",
                        prefixIcon: Icon(Icons.apartment),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          val == null ? "Vui lòng chọn hãng" : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: economyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Số ghế hạng thường",
                        prefixIcon: Icon(Icons.chair_alt),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập số ghế hạng thường"
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: businessCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Số ghế hạng thương gia",
                        prefixIcon: Icon(Icons.event_seat),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập số ghế thương gia"
                          : null,
                    ),
                    const SizedBox(height: 12),
                    // 💰 Giá vé hạng thường
                    TextFormField(
                      controller: economyPriceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Giá vé hạng thường (VND)",
                        prefixIcon: Icon(Icons.price_change),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập giá vé hạng thường"
                          : null,
                    ),
                    const SizedBox(height: 12),
                    // 💰 Giá vé hạng thương gia
                    TextFormField(
                      controller: businessPriceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Giá vé hạng thương gia (VND)",
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Bắt buộc nhập giá vé thương gia"
                          : null,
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
                  if (_formKey.currentState!.validate()) {
                    await addAir(
                      name: nameCtrl.text,
                      capacity: int.parse(capacityCtrl.text),
                      brandId: selectedBrand!,
                      economy: int.parse(economyCtrl.text),
                      business: int.parse(businessCtrl.text),
                      economyPrice: int.parse(economyPriceCtrl.text),
                      businessPrice: int.parse(businessPriceCtrl.text),
                    );
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.check),
                label: const Text("Xác nhận"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[300],
                ),
              ),
            ],
          );
        },
      );
    },
  );
}


  void showUpdateAirplaneModal(Map<String, dynamic> air) {
    final _formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: air["name"]);
    final capacityCtrl = TextEditingController(text: air["capacity"].toString());
    final economyCtrl = TextEditingController(text: air["economySeats"].toString());
    final businessCtrl = TextEditingController(text: air["businessSeats"].toString());

    String? selectedBrand =
        air["Brand"] != null ? air["Brand"]["id"].toString() : null;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text("Cập Nhật Máy Bay", style: TextStyle(fontWeight: FontWeight.bold)),
              content: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: "Tên máy bay",
                          prefixIcon: Icon(Icons.flight),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? "Bắt buộc nhập tên" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: capacityCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Sức chứa",
                          prefixIcon: Icon(Icons.event_seat),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? "Bắt buộc nhập sức chứa" : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedBrand,
                        isExpanded: true,
                        items: airBrands.map<DropdownMenuItem<String>>((brand) {
                          return DropdownMenuItem<String>(
                            value: brand["id"].toString(),
                            child: Text(brand["name"]),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => selectedBrand = val),
                        decoration: const InputDecoration(
                          labelText: "Hãng (Brand)",
                          prefixIcon: Icon(Icons.apartment),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: economyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Số ghế hạng thường",
                          prefixIcon: Icon(Icons.chair_alt),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: businessCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Số ghế hạng thương gia",
                          prefixIcon: Icon(Icons.event_seat),
                          border: OutlineInputBorder(),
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
                    if (_formKey.currentState!.validate()) {
                      await updateAir(
                        id: air["id"],
                        name: nameCtrl.text,
                        capacity: int.parse(capacityCtrl.text),
                        brandId: selectedBrand!,
                        economy: int.parse(economyCtrl.text),
                        business: int.parse(businessCtrl.text),
                      );
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.check),
                  label: const Text("Cập nhật"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[400],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}