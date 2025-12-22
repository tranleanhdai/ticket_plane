import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/appbarstaff.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BookingDetailStaffPage extends StatefulWidget {
  final dynamic booking;

  const BookingDetailStaffPage({
    super.key,
    required this.booking,
  });

  @override
  State<BookingDetailStaffPage> createState() => _BookingDetailStaffPageState();
}

class _BookingDetailStaffPageState extends State<BookingDetailStaffPage> {
  bool isLoading = false;

  String formatDateTime(String date) {
    try {
      return DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }

  String formatDateOnly(String date) {
    try {
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }

  String formatPrice(int price) {
    return NumberFormat("#,###", "vi_VN").format(price);
  }

  Future<void> deleteBooking() async {
    setState(() => isLoading = true);
    try {
      final response = await ApiClient.dio.delete(
        '/bookings/${widget.booking["id"]}',
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Xóa đặt chỗ thành công!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate deletion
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
          content: Text("❌ Lỗi khi xóa: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  void showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          "Xác nhận xóa",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text("Bạn có chắc chắn muốn xóa đặt chỗ này không?"),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.pop(context);
              deleteBooking();
            },
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final id = booking["id"] ?? "";
    final bookingDate = booking["booking_date"] ?? "";
    final totalPrice = booking["total_price"] ?? 0;
    final status = booking["status"] ?? 0;

    final customerName = booking["customer"]?["name"] ?? "Không rõ";
    final customerEmail = booking["customer"]?["email"] ?? "Không rõ";
    final customerPhone = booking["customer"]?["phone"] ?? "Không rõ";

    final flightTime = booking["flight"]?["time_flight"] ?? "";
    final flightAirName =
        booking["flight"]?["airportPlane"]?["air"]?["name"] ?? "Không rõ";
    final startAirportName =
        booking["flight"]?["startAirport"]?["name"] ?? "Không rõ";
    final endAirportName =
        booking["flight"]?["endAirport"]?["name"] ?? "Không rõ";

    final formattedBookingDate = formatDateOnly(bookingDate);
    final formattedFlightTime = formatDateTime(flightTime);

    Color statusColor = status == 1 ? Colors.green : Colors.orange;
    String statusText = status == 1 ? "Đã xác nhận" : "Chờ xử lý";

    return Scaffold(
      appBar: const CustomAppBar(
        title: "Chi tiết Booking",
        showBackButton: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Booking Info Card
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.purple[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.confirmation_number,
                                  color: Colors.purple,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Đặt chỗ #$id",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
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
                                        statusText,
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
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 16),
                          _buildInfoRow(
                            Icons.calendar_today,
                            "Ngày đặt",
                            formattedBookingDate,
                            Colors.teal,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.attach_money,
                            "Tổng tiền",
                            "${formatPrice(totalPrice)} VND",
                            Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Customer Info Card
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.person,
                                color: Colors.blue,
                                size: 24,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Thông tin khách hàng",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow(
                            Icons.badge,
                            "Họ tên",
                            customerName,
                            Colors.blue,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.email,
                            "Email",
                            customerEmail,
                            Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.phone,
                            "Số điện thoại",
                            customerPhone,
                            Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Flight Info Card
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.flight,
                                color: Colors.indigo,
                                size: 24,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Thông tin chuyến bay",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow(
                            Icons.airlines,
                            "Hãng bay",
                            flightAirName,
                            Colors.indigo,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.flight_takeoff,
                            "Sân bay đi",
                            startAirportName,
                            Colors.green,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.flight_land,
                            "Sân bay đến",
                            endAirportName,
                            Colors.red,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.schedule,
                            "Thời gian bay",
                            formattedFlightTime,
                            Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    Color iconColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}