import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbar.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class AirManagementPage extends StatefulWidget {
  final String airportId;
  const AirManagementPage({super.key, required this.airportId});

  @override
  State<AirManagementPage> createState() => _AirManagementPageState();
}

class _AirManagementPageState extends State<AirManagementPage> {
  List<dynamic> airplanes = [];
  List<dynamic> airBrands = [];
  bool isLoading = true;
  List<Map<String, dynamic>> existingPlanes = [];
  bool isLoadingPlanes = false;

  //===================FETCH DATA===================
  Future<void> fetchExistingPlanes() async {
    setState(() => isLoadingPlanes = true);
    try {
      final res = await ApiClient.dio.get("/air/list");

      if (res.statusCode == 200) {
        final List data = res.data;
        setState(() {
          existingPlanes = data
              .map(
                (e) => {
                  "id": e["id"].toString(),
                  "name": e["name"],
                  "capacity": e["capacity"],
                  "brandName": e["brand"]?["name"] ?? "",
                },
              )
              .toList();
        });
      }
    } catch (err) {
      debugPrint("❌ Error loading planes: $err");
    } finally {
      if (mounted) setState(() => isLoadingPlanes = false);
    }
  }

  Future<void> fetchAirPortPlan() async {
    try {
      final res = await ApiClient.dio
          .get("/airport-planes/airport/${widget.airportId}");

      if (res.statusCode == 200) {
        if (mounted) {
          setState(() {
            airplanes = res.data;
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> fetchAirBrand() async {
    try {
      final res = await ApiClient.dio.get("/brands/list");

      if (res.statusCode == 200) {
        if (mounted) {
          setState(() {
            airBrands = res.data;
          });
        }
      }
    } catch (e) {
      debugPrint("❌ Error: $e");
    }
  }

  //====================API======================================
  Future<void> addAir({
    String? airId,
    String? name,
    int? capacity,
    String? brandId,
    int? economy,
    int? business,
    int? economyPrice,
    int? businessPrice,
  }) async {
    final body = {
      "airportId": widget.airportId,
      if (airId != null) "airId": airId,
      if (airId == null) ...{
        "name": name,
        "capacity": capacity,
        "brandId": brandId,
        "economySeats": economy,
        "businessSeats": business,
        "economyPrice": economyPrice,
        "businessPrice": businessPrice,
      },
    };

    try {
      String endpoint = "/airport-planes";
      if (airId != null) {
        endpoint = "/airport-planes/existing";
      }

      final res = await ApiClient.dio.post(endpoint, data: body);

      if (!mounted) return;

      if (res.statusCode == 200 || res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Thêm máy bay thành công!")),
        );
        fetchAirPortPlan();
        // fetchAirBrand(); // Không cần thiết gọi lại nếu data brand ít thay đổi
        // fetchExistingPlanes(); // Có thể gọi lại nếu danh sách available planes thay đổi
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Thêm thất bại: ${res.data}")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Lỗi kết nối: $e")),
      );
    }
  }

  // --- HÀM XÓA ĐÃ CẬP NHẬT ---
  Future<void> deleteAirplane(String airportPlaneId) async {
    try {
      final res =
          await ApiClient.dio.delete("/airport-planes/$airportPlaneId");

      if (res.statusCode == 200 || res.statusCode == 204) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Xóa thành công")),
        );
        fetchAirPortPlan();
      }
    } on DioException catch (e) {
      String errorMessage = "Xóa thất bại!";
      
      // Xử lý lấy thông báo lỗi từ Backend (nếu backend trả về JSON)
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map && e.response?.data['message'] != null) {
           errorMessage = e.response?.data['message'];
        } else {
           // Fallback nếu trả về string hoặc định dạng khác
           errorMessage = e.response?.data.toString() ?? errorMessage;
        }
      }

      if (!mounted) return;
      
      // Hiển thị Dialog cảnh báo
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Không thể xóa", style: TextStyle(color: Colors.red)),
          content: Text(errorMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Đã hiểu"),
            ),
          ],
        ),
      );
    }
  }
  // ---------------------------

  //==============MODAL=============================
  void showAddAirplaneModal() {
    final _formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final capacityCtrl = TextEditingController();
    final economyCtrl = TextEditingController();
    final businessCtrl = TextEditingController();
    final economyPriceCtrl = TextEditingController();
    final businessPriceCtrl = TextEditingController();

    String? selectedBrand;
    String? selectedExistingPlaneId;
    bool isAddNew = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Thêm Máy Bay",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 🔘 Chọn chế độ
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ChoiceChip(
                          label: const Text("Thêm mới"),
                          selected: isAddNew,
                          onSelected: (_) => setState(() => isAddNew = true),
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          label: const Text("Chọn có sẵn"),
                          selected: !isAddNew,
                          onSelected: (_) => setState(() => isAddNew = false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    if (isAddNew) ...[
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: "Tên máy bay",
                          prefixIcon: Icon(Icons.flight),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Bắt buộc nhập Tên"
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: capacityCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Sức chứa (capacity)",
                          prefixIcon: Icon(Icons.event_seat),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Bắt buộc nhập Capacity"
                            : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: selectedBrand,
                        isExpanded: true,
                        items: airBrands.map<DropdownMenuItem<String>>((brand) {
                          return DropdownMenuItem<String>(
                            value: brand["id"],
                            child: Text(brand["name"]),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => selectedBrand = val),
                        decoration: const InputDecoration(
                          labelText: "Hãng (Brand)",
                          prefixIcon: Icon(Icons.apartment),
                        ),
                        validator: (val) =>
                            val == null ? "Vui lòng chọn Brand" : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: economyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Số ghế hạng thường",
                          prefixIcon: Icon(Icons.chair_alt),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Bắt buộc nhập số ghế thường"
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: businessCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Số ghế hạng thương gia",
                          prefixIcon: Icon(Icons.event_seat),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Bắt buộc nhập số ghế thương gia"
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: economyPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Giá ghế hạng thường (VND)",
                          prefixIcon: Icon(Icons.price_change),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Bắt buộc nhập giá ghế thường"
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: businessPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Giá ghế hạng thương gia (VND)",
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? "Bắt buộc nhập giá ghế thương gia"
                            : null,
                      ),
                    ],

                    if (!isAddNew) ...[
                      DropdownButtonFormField<String>(
                        value: selectedExistingPlaneId,
                        isExpanded: true,
                        items: existingPlanes
                            .map<DropdownMenuItem<String>>((plane) {
                          return DropdownMenuItem<String>(
                            value: plane["id"],
                            child: Text(
                              "${plane["name"]} - ${plane["capacity"]} chỗ",
                            ),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => selectedExistingPlaneId = val),
                        decoration: const InputDecoration(
                          labelText: "Chọn máy bay có sẵn",
                          prefixIcon: Icon(Icons.flight_takeoff),
                        ),
                        validator: (val) => val == null
                            ? "Vui lòng chọn máy bay có sẵn"
                            : null,
                      ),
                    ],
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
                  if (_formKey.currentState!.validate()) {
                    if (isAddNew) {
                      addAir(
                        airId: null,
                        name: nameCtrl.text,
                        capacity: int.parse(capacityCtrl.text),
                        brandId: selectedBrand!,
                        economy: int.parse(economyCtrl.text),
                        business: int.parse(businessCtrl.text),
                        economyPrice: int.parse(economyPriceCtrl.text),
                        businessPrice: int.parse(businessPriceCtrl.text),
                      );
                    } else {
                      addAir(airId: selectedExistingPlaneId);
                    }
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
          ),
        );
      },
    );
  }

  void confirmDeleteAirplane(String airportPlaneId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Xác nhận"),
          content:
              const Text("Bạn có chắc chắn muốn xóa máy bay này không?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context);
                deleteAirplane(airportPlaneId); // Gọi hàm xóa
              },
              child: const Text("Xóa"),
            ),
          ],
        );
      },
    );
  }

  //====================BUILD=======================
  @override
  void initState() {
    super.initState();
    fetchAirPortPlan();
    fetchAirBrand();
    fetchExistingPlanes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          const CustomAppBar(title: "Quản lý Máy bay", showBackButton: true),
      drawer: const AppDrawer(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : airplanes.isEmpty
              ? const Center(
                  child: Text(
                    "Chưa có máy bay nào",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: airplanes.length,
                  itemBuilder: (context, index) {
                    final airplane = airplanes[index];
                    final air = airplane["Air"];
                    final brandName = air?["Brand"]?["name"] ?? "N/A";
                    final name = air?["name"] ?? "N/A";
                    final capacity = air?["capacity"]?.toString() ?? "0";

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.flight_takeoff,
                          color: Colors.redAccent,
                          size: 30,
                        ),
                        title: Text(
                          "$name - $capacity chỗ",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text("Hãng: $brandName"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () => confirmDeleteAirplane(
                                  airplane["id"].toString()),
                            ),
                          ],
                        ),
                        onTap: () {},
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.redAccent,
        onPressed: () => showAddAirplaneModal(),
        child: const Icon(Icons.add),
      ),
    );
  }
}