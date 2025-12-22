import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/app_drawer.dart';
import 'package:banvemaybay/pages/custom/appbarstaff.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'flight_detail_page.dart';

class FlightManagementPage extends StatefulWidget {
  const FlightManagementPage({super.key});
  @override
  State<FlightManagementPage> createState() => _FlightManagementPage();
}

class _FlightManagementPage extends State<FlightManagementPage> {
  List<dynamic> flightList = [];
  List<dynamic> airports = [];
  List<dynamic> airplanes = [];
  String? airportID;
  bool isLoading = true;

  //============================ FETCH ============================
  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString("token");
    setState(() {
      airportID = prefs.getString("airport_id");
    });
    print("🔑 Token hiện tại: $savedToken");
    print("🔑 Airport ID hiện tại: $airportID");
  }

  Future<void> fetchFlight() async {
    try {
      final response = await ApiClient.dio.get("/flights/list-staff");
      if (response.statusCode == 200) {
        setState(() {
          flightList = response.data;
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

  Future<void> fetchAirPortPlan() async {
    try {
      final res = await ApiClient.dio.get("/airport-planes/${airportID}");

      if (res.statusCode == 200) {
        setState(() {
          airplanes = res.data;
          isLoading = false;
        });
      } else {
        debugPrint("❌ Lỗi server: ${res.data}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Error: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchAirports() async {
    try {
      final response = await ApiClient.dio.get("/airports/list");

      if (response.statusCode == 200) {
        setState(() {
          airports = response.data;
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

  //=========================API==============================
  Future<void> addFlight({
    String? airId,
    String? endAirportId,
    String? timeFlight,
    int? price,
    String? status,
  }) async {
    try {
      final body = {
        "air_id": airId?.trim(),
        "start_airport_id": airportID?.trim(),
        "end_airport_id": endAirportId?.trim(),
        "time_flight": timeFlight?.trim(),
        "price": 0,
        "status": 0,
      };

      final response = await ApiClient.dio.post("/flights/add", data: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context);
        fetchFlight(); // reload list
        fetchAirPortPlan(); // reload list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Thêm chuyến bay thành công!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "❌ Lỗi: ${response.data['message'] ?? 'Không xác định'}",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Lỗi khi thêm: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  //========================= MODAL ==========================
  void showAddFlightModal() {
    final _formKey = GlobalKey<FormState>();
    final airIdCtrl = TextEditingController();
    final startAirportCtrl = TextEditingController();
    final endAirportCtrl = TextEditingController();
    final timeFlightCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? selectedStatus;
    String? selectedAirport;
    String? selectedAirPortPlane;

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
              "Thêm chuyến bay mới",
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
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Air ID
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
                          // End Airport
                          DropdownButtonFormField<String>(
                            value: selectedAirport,
                            isExpanded: true,
                            items: airports.map<DropdownMenuItem<String>>((
                              airport,
                            ) {
                              return DropdownMenuItem<String>(
                                value: airport["id"],
                                child: Text(airport["name"]),
                              );
                            }).toList(),
                            onChanged: (val) =>
                                setState(() => selectedAirport = val),
                            decoration: const InputDecoration(
                              labelText: "Sân bay đến (end_airport_id)",
                              prefixIcon: Icon(Icons.apartment),
                            ),
                            validator: (val) =>
                                val == null ? "Vui lòng chọn sân bay" : null,
                          ),

                          const SizedBox(height: 10),

                          // Time Flight (DateTime)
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
                icon: const Icon(Icons.check),
                label: const Text("Thêm"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    setState(() => isLoading = true);

                    addFlight(
                      airId: selectedAirPortPlane,
                      endAirportId: selectedAirport,
                      timeFlight: timeFlightCtrl.text
                          .trim(), // 👈 thêm dòng này
                      price: int.tryParse(priceCtrl.text.trim()),
                      status: selectedStatus,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  //========================= INIT + BUILD ==========================
  @override
  void initState() {
    super.initState();
    _initAll();
  }

  Future<void> _initAll() async {
    await _loadUserInfo();
    await fetchFlight();
    await fetchAirports();
    await fetchAirPortPlan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Quản lý chuyến bay",
        showBackButton: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : flightList.isEmpty
          ? const Center(
              child: Text(
                "Chưa có chuyến bay nào",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: flightList.length,
              itemBuilder: (context, index) {
                final flight = flightList[index];
                final id = flight["id"] ?? "";
                final timeFlight = flight["time_flight"] ?? "";
                final price = flight["price"] ?? "";
                final status = flight["status"] ?? "unknown";
                final startAirport =
                    flight["startAirport"]?["name"] ?? "Không rõ";
                final endAirport = flight["endAirport"]?["name"] ?? "Không rõ";
                final airName =
                    flight["airportPlane"]["Air"]?["name"] ?? "Không rõ";
                final airId = flight["airportPlane"]["Air"]?["id"] ?? "";
                final formattedTime = timeFlight != null
                    ? DateFormat(
                        'yyyy-MM-dd HH:mm',
                      ).format(DateTime.parse(timeFlight))
                    : 'Chưa có giờ';
                Color statusColor = Colors.grey;
                if (status == "scheduled") statusColor = Colors.blue;
                if (status == "completed") statusColor = Colors.green;
                if (status == "cancelled") statusColor = Colors.red;

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFe3f2fd), Color(0xFFffffff)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    onTap: () async {
                      // Điều hướng sang trang chi tiết và chờ khi người dùng quay lại
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FlightDetailPage(
                            flight: flight,
                            airports: airports,
                            airplanes: airplanes,
                            airportID: airportID,
                          ),
                        ),
                      );

                      // ✅ Sau khi trang detail bị pop, tự động fetch lại danh sách
                      fetchFlight();
                    },

                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.flight_takeoff,
                        color: Colors.blue,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      "Chuyến bay #$id",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.flight_land,
                                color: Colors.green,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  "$startAirport → $endAirport",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule,
                                color: Colors.orange,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "$formattedTime",
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.airlines,
                                color: Colors.indigo,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "$airName",
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.attach_money,
                                color: Colors.teal,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "${price.toString()} VND",
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: statusColor, width: 1),
                            ),
                            child: Text(
                              status.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent,
        onPressed: () => showAddFlightModal(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
