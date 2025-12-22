import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/appbarstaff.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlightDetailPage extends StatefulWidget {
  final Map<String, dynamic> flight;
  final List<dynamic> airports;
  final List<dynamic> airplanes;
  final String? airportID;
  const FlightDetailPage({
    super.key,
    required this.flight,
    required this.airports,
    required this.airplanes,
    this.airportID,
  });

  @override
  State<FlightDetailPage> createState() => _FlightDetailPageState();
}

class _FlightDetailPageState extends State<FlightDetailPage> {
  List<dynamic> seats = [];
  bool isLoading = false;
  //====================================FETCH==========================================
  Future<void> fetchSeat() async {
    setState(() => isLoading = true);
    try {
      final response = await ApiClient.dio.get(
        "/seats/airportplane/list/${widget.flight['air_id']}",
      );
      if (response.statusCode == 200) {
        setState(() {
          seats = response.data;
        });
      } else {
        print("Failed to fetch seat data: ${response.statusCode}");
      }
      print("Fetched seat data for flight ID: ${widget.flight['id']}");
    } catch (e) {
      print("Error fetching seat data: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchFlightDetail(String flightId) async {
    setState(() => isLoading = true);
    try {
      final response = await ApiClient.dio.get("/flights/detail/$flightId");
      if (response.statusCode == 200) {
        setState(() {
          widget.flight.clear();
          widget.flight.addAll(response.data); // Cập nhật lại dữ liệu
        });
      }
    } catch (e) {
      print("Error fetching flight detail: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  //====================================API============================================
  Future<bool> updateFlight({
    required String flightId,
    required String airId,
    required String endAirportId,
    required String timeFlight,
    required int price,
    required String status,
  }) async {
    try {
      final body = {
        "air_id": airId.trim(),
        "end_airport_id": endAirportId.trim(),
        "time_flight": timeFlight.trim(),
        "price": price,
        "status": status,
      };

      final response = await ApiClient.dio.put(
        "/flights/update/$flightId",
        data: body,
      );

      if (response.statusCode == 200) {
        fetchFlightDetail(flightId);
        return true; // ✅ Thành công
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "❌ Lỗi: ${response.data['message'] ?? 'Không xác định'}",
            ),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Lỗi khi cập nhật: $e"),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  // Hàm thực hiện xóa chuyến bay
  Future<void> deleteFlight(BuildContext context, String flightId) async {
    // Ẩn dialog xác nhận (nếu có) trước khi bắt đầu xử lý
    // Navigator.of(context).pop(); 

    setState(() => isLoading = true);
    
    try {
      final response = await ApiClient.dio.delete("/flights/delete/$flightId");

      if (response.statusCode == 200) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("🗑️ Xóa chuyến bay thành công!"),
            backgroundColor: Colors.green,
          ),
        );
        // Thoát khỏi trang chi tiết và trả về true để trang danh sách refresh
        Navigator.of(context).pop(true);
      }
    } on DioException catch (e) {
      String errorMessage = "Xóa thất bại!";
      
      // Lấy thông báo lỗi chi tiết từ Backend trả về
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map) {
           errorMessage = e.response?.data['message'] ?? e.response?.data['error'] ?? errorMessage;
        } else {
           errorMessage = e.response?.data.toString() ?? errorMessage;
        }
      }

      if (!context.mounted) return;

      // Hiển thị Dialog báo lỗi
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Không thể xóa", style: TextStyle(color: Colors.red)),
          content: Text(errorMessage), // VD: "Không thể xóa vì vé đã được bán..."
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Đóng"),
            ),
          ],
        ),
      );

    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("⚠️ Lỗi hệ thống: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Hàm xác nhận xóa
  void confirmDeleteFlight(BuildContext context, String flightId) {
    showDialog(
      context: context,
      builder: (context) {  
        return AlertDialog(
          title: const Text("Xác nhận"),
          content: const Text("Bạn có chắc chắn muốn xóa chuyến bay này không?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Đóng dialog hủy
              child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                Navigator.pop(context); // Đóng dialog xác nhận trước
                deleteFlight(context, flightId); // Gọi hàm xóa
              },
              child: const Text("Xóa"),
            ),
          ],
        );
      },
    );
  }

  //=====================================MODAL==========================================
  void _showEditModal(
    BuildContext context,
    Map<String, dynamic> flight,
    List<dynamic> airports,
    List<dynamic> airplanes,
  ) {
    final _formKey = GlobalKey<FormState>();
    final timeFlightCtrl = TextEditingController(
      text: flight["time_flight"] ?? "",
    );
    final priceCtrl = TextEditingController(
      text: flight["price"]?.toString() ?? "",
    );

    String? selectedStatus = flight["status"]?.toString();
    String? selectedAirport = flight["end_airport_id"]?.toString();
    String? selectedAirPortPlane = flight["air_id"]?.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              top: 16,
              left: 16,
              right: 16,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Chỉnh sửa chuyến bay",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Máy bay
                    DropdownButtonFormField<String>(
                      value: selectedAirPortPlane,
                      isExpanded: true,
                      items: airplanes.map<DropdownMenuItem<String>>((
                        airplane,
                      ) {
                        return DropdownMenuItem<String>(
                          value: airplane["id"],
                          child: Text(airplane["Air"]["name"]),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setState(() => selectedAirPortPlane = val),
                      decoration: const InputDecoration(
                        labelText: "Máy bay",
                        prefixIcon: Icon(Icons.airplanemode_active),
                      ),
                      validator: (val) =>
                          val == null ? "Vui lòng chọn máy bay" : null,
                    ),

                    const SizedBox(height: 10),

                    // Sân bay đến
                    DropdownButtonFormField<String>(
                      value: selectedAirport,
                      isExpanded: true,
                      items: airports.map<DropdownMenuItem<String>>((airport) {
                        return DropdownMenuItem<String>(
                          value: airport["id"],
                          child: Text(airport["name"]),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => selectedAirport = val),
                      decoration: const InputDecoration(
                        labelText: "Sân bay đến",
                        prefixIcon: Icon(Icons.apartment),
                      ),
                      validator: (val) =>
                          val == null ? "Vui lòng chọn sân bay" : null,
                    ),

                    const SizedBox(height: 10),

                    // Thời gian bay
                    TextFormField(
                      controller: timeFlightCtrl,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Thời gian bay (YYYY-MM-DD HH:mm)",
                        prefixIcon: Icon(Icons.schedule),
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (date != null) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            final fullDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                            timeFlightCtrl.text = fullDateTime
                                .toIso8601String();
                          }
                        }
                      },
                      validator: (val) => val == null || val.isEmpty
                          ? "Vui lòng chọn thời gian bay"
                          : null,
                    ),

                    const SizedBox(height: 10),

                    // Giá vé
                    TextFormField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Giá vé (VND)",
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? "Vui lòng nhập giá vé"
                          : null,
                    ),

                    const SizedBox(height: 10),

                    // Trạng thái
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: "Trạng thái",
                        prefixIcon: Icon(Icons.flag),
                      ),
                      items: const [
                        DropdownMenuItem(value: "0", child: Text("Còn ghế")),
                        DropdownMenuItem(value: "1", child: Text("Hết ghế")),
                      ],
                      onChanged: (val) => setState(() => selectedStatus = val),
                      validator: (val) =>
                          val == null ? "Vui lòng chọn trạng thái" : null,
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Hủy"),
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text("Lưu thay đổi"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.greenAccent,
                          ),
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              setState(() => isLoading = true);
                              final success = await updateFlight(
                                flightId: flight["id"].toString(),
                                airId: selectedAirPortPlane!,
                                endAirportId: selectedAirport!,
                                timeFlight: timeFlightCtrl.text,
                                price: int.parse(priceCtrl.text),
                                status: selectedStatus!,
                              );
                              setState(() => isLoading = false);

                              if (success && context.mounted) {
                                Navigator.pop(context);
                                await fetchFlightDetail(
                                  flight["id"].toString(),
                                ); // 🔄 Refresh
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }


  //====================================INIT==========================================
  @override
  void initState() {
    super.initState();
    fetchSeat();
  }

  //====================================UI==========================================
  @override
  Widget build(BuildContext context) {
    final flight = widget.flight;
    final id = flight["id"] ?? "";
    final timeFlight = flight["time_flight"];
    final formattedTime = timeFlight != null
        ? DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(timeFlight))
        : 'Chưa có giờ';

    final startAirport = flight["startAirport"]?["name"] ?? "Không rõ";
    final endAirport = flight["endAirport"]?["name"] ?? "Không rõ";
    final airName = flight["airportPlane"]["Air"]?["name"] ?? "Không rõ";
    final price = flight["price"] ?? "N/A";
    final status = flight["status"] ?? "unknown";

    Color statusColor = Colors.grey;
    if (status == "scheduled") statusColor = Colors.blue;
    if (status == "completed") statusColor = Colors.green;
    if (status == "cancelled") statusColor = Colors.red;

    return Scaffold(
      appBar: CustomAppBar(
        title: "Chi tiết chuyến bay #$id",
        showBackButton: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  const SizedBox(height: 10),
                  // 🔹 Thông tin chuyến bay
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.flight_takeoff,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Chuyến bay #$id",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20, thickness: 1),
                          _infoRow("Từ sân bay", startAirport, Icons.flight),
                          _infoRow(
                            "Đến sân bay",
                            endAirport,
                            Icons.flight_land,
                          ),
                          _infoRow("Máy bay", airName, Icons.airlines),
                          _infoRow("Thời gian", formattedTime, Icons.schedule),
                          _infoRow("Giá vé", "$price VND", Icons.attach_money),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.flag, color: Colors.orange),
                              const SizedBox(width: 8),
                              const Text(
                                "Trạng thái:",
                                style: TextStyle(fontSize: 15),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: statusColor,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  status.toString(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Nút hành động
                  if (status == 0)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.edit),
                      label: const Text("Chỉnh sửa chuyến bay"),
                      onPressed: () {
                        _showEditModal(
                          context,
                          flight,
                          widget.airports,
                          widget.airplanes,
                        );
                      },
                    ),
                  // 🗑️ Nút xóa chuyến bay
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.delete),
                    label: const Text("Xóa chuyến bay"),
                    onPressed: () {
                      confirmDeleteFlight(context, flight["id"].toString());
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal, size: 20),
          const SizedBox(width: 8),
          Text(
            "$label:",
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
