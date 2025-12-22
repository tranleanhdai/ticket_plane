import 'package:banvemaybay/ApiClient.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DetailBookingPage extends StatefulWidget {
  final Map<String, dynamic> bookingData;

  const DetailBookingPage({super.key, required this.bookingData});

  @override
  State<DetailBookingPage> createState() => _DetailBookingPageState();
}

class _DetailBookingPageState extends State<DetailBookingPage> {
  List<dynamic> detailBookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDetailBookings();
  }

  Future<void> fetchDetailBookings() async {
    final bookingId = widget.bookingData['Booking']?['id'] ?? widget.bookingData['id'];

    try {
      final response = await ApiClient.dio.get('/bookings/$bookingId');

      if (response.statusCode == 200) {
        setState(() {
          detailBookings = response.data;
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load detail booking');
      }
    } catch (e) {
      print("Error: $e");
      setState(() => isLoading = false);
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    return DateFormat('dd/MM/yyyy').format(DateTime.parse(date.toString()));
  }

  String _formatMoney(dynamic price) {
    if (price == null) return '0';
    return NumberFormat("#,###").format(price);
  }

  String _sexText(int? sex) {
    if (sex == null) return 'Không rõ';
    return sex == 1 ? 'Nữ' : 'Nam';
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.bookingData['Booking'] ?? widget.bookingData;
    final flight = booking['Flight'] ?? {};
    final customer = widget.bookingData['Customer'] ?? {};

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chi tiết đặt vé"),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBookingInfo(booking),
                  const SizedBox(height: 16),
                  _buildFlightInfo(flight),
                  const SizedBox(height: 16),
                  _buildCustomerInfo(customer),
                  const SizedBox(height: 16),
                  _buildDetailBookingList(),
                ],
              ),
            ),
    );
  }

  Widget _buildBookingInfo(Map<String, dynamic> booking) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Thông tin đặt vé", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text("Mã đặt vé: ${booking['id'] ?? ''}"),
          Text("Ngày đặt: ${_formatDate(booking['booking_date'])}"),
          Text("Tổng tiền: ${_formatMoney(booking['total_price'])} VNĐ"),
        ]),
      ),
    );
  }

  Widget _buildFlightInfo(Map<String, dynamic> flight) {
    final start = flight['startAirport']?['name'] ?? 'N/A';
    final end = flight['endAirport']?['name'] ?? 'N/A';
    final brand = flight['airportPlane']?['Air']?['Brand']?['name'] ?? 'N/A';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Chuyến bay", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text("Từ: $start"),
          Text("Đến: $end"),
          Text("Ngày bay: ${_formatDate(flight['time_flight'])}"),
          Text("Hãng: $brand"),
        ]),
      ),
    );
  }

  Widget _buildCustomerInfo(Map<String, dynamic> customer) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Khách hàng đặt vé", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text("Tên: ${customer['name'] ?? ''}"),
          Text("Email: ${customer['email'] ?? ''}"),
        ]),
      ),
    );
  }

  Widget _buildDetailBookingList() {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Danh sách hành khách",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...detailBookings.map((item) {
            final seat = item['Seat'] ?? {};
            final seatAir = seat['Seat_air'] ?? {};
            final seatId = seat['seat_id'] ?? 'N/A';
            final seatClass = seatAir['class']==1?"Thương gia":"Thường";
            print(seat);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['customer_name'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text("Ghế: $seatId"),
                  Text("Hạng ghế: $seatClass"),
                  Text("Giới tính: ${_sexText(item['sex'])}"),
                  Text("Ngày sinh: ${_formatDate(item['dob'])}"),
                  Text("Giá: ${_formatMoney(item['price'])} VNĐ"),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    ),
  );
}

}
