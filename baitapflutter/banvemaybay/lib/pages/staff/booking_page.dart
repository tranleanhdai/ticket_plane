import 'dart:convert';

import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/custom/appbarstaff.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'booking_detail_staff_page.dart';

class BookingManagementPage extends StatefulWidget {
  const BookingManagementPage({super.key});

  @override
  State<BookingManagementPage> createState() => _BookingManagementPageState();
}

class _BookingManagementPageState extends State<BookingManagementPage> {
  List<dynamic> bookingList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    try {
      final response = await ApiClient.dio.get('/bookings/list');
      if (response.statusCode == 200) {
        setState(() {
          bookingList = response.data;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Quản lý Booking",
        showBackButton: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : bookingList.isEmpty
              ? const Center(
                  child: Text(
                    "Chưa có đặt chỗ nào",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: bookingList.length,
                  itemBuilder: (context, index) {
                    final booking = bookingList[index];
                    final id = booking["id"] ?? "";
                    final bookingDate = booking["booking_date"] ?? "";
                    final totalPrice = booking["total_price"] ?? 0;
                    final status = booking["status"] ?? 0;
                    
                    final customerName = booking["customer"]?["name"] ?? "Không rõ";
                    final customerEmail = booking["customer"]?["email"] ?? "Không rõ";
                    
                    final flightAirName = booking["flight"]?["airportPlane"]?["air"]?["name"] ?? "Không rõ";

                    final formattedBookingDate = formatDateOnly(bookingDate);
                    
                    Color statusColor = status == 1 ? Colors.green : Colors.orange;
                    String statusText = status == 1 ? "Đã xác nhận" : "Chờ xử lý";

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
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingDetailStaffPage(
                                booking: booking,
                              ),
                            ),
                          );
                          fetchBookings();
                        },
                        leading: Container(
                          width: 50,
                          height: 50,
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
                        title: Text(
                          "Đặt chỗ #$id",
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
                              // Customer info
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person,
                                    color: Colors.blue,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      "$customerName",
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
                                    Icons.email,
                                    color: Colors.grey,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      "$customerEmail",
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Divider(height: 1),
                              const SizedBox(height: 8),
                              // Flight info
                              Row(
                                children: [
                                  const Icon(
                                    Icons.airlines,
                                    color: Colors.indigo,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "$flightAirName",
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    color: Colors.teal,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Ngày đặt: $formattedBookingDate",
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.attach_money,
                                    color: Colors.green,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "${formatPrice(totalPrice)} VND",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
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
                      ),
                    );
                  },
                ),
    );
  }
}