import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/user/detail_booking_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyTicketsPage extends StatefulWidget {
  const MyTicketsPage({super.key});

  @override
  State<MyTicketsPage> createState() => _MyTicketsPageState();
}

class _MyTicketsPageState extends State<MyTicketsPage> {
  List<Map<String, dynamic>> tickets = [];
  bool isLoading = true;
  String? customerId;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      customerId = prefs.getString("id");

      if (customerId == null) {
        throw Exception("Không tìm thấy thông tin khách hàng");
      }

      final response = await ApiClient.dio.get("/tickets/list/$customerId");

      if (response.statusCode == 200) {
        setState(() {
          tickets = List<Map<String, dynamic>>.from(response.data);
          isLoading = false;
        });
      } else {
        throw Exception("Không thể tải danh sách vé");
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Lỗi: ${e.toString()}")));
      }
    }
  }

  dynamic getNested(Map? m, List<String> path) {
    if (m == null) return null;
    dynamic current = m;
    for (var key in path) {
      if (current == null || current is! Map<String, dynamic>) return null;
      final variants = [
        key,
        key[0].toUpperCase() + key.substring(1),
        key.toLowerCase(),
        key.toUpperCase(),
      ];
      dynamic next;
      for (var k in variants) {
        if (current.containsKey(k)) {
          next = current[k];
          break;
        }
      }
      current = next;
    }
    return current;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Vé của tôi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTickets),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tickets.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadTickets,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tickets.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetailBookingPage(bookingData: tickets[index]),
                        ),
                      );
                    },
                    child: _buildTicketCard(tickets[index]),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildEmptyState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.airplane_ticket_outlined,
          size: 100,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 20),
        Text(
          'Chưa có vé nào',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Hãy đặt chuyến bay đầu tiên của bạn',
          style: TextStyle(fontSize: 14, color: Colors.grey[500]),
        ),
      ],
    ),
  );

  Widget _buildTicketCard(Map<String, dynamic> ticket) {
    final booking = getNested(ticket, ['booking']);
    final flight = getNested(ticket, ['booking', 'flight']);
    final startAirport = getNested(ticket, [
      'booking',
      'flight',
      'startAirport',
    ]);
    final endAirport = getNested(ticket, ['booking', 'flight', 'endAirport']);
    final air = getNested(ticket, ['booking', 'flight', 'airportPlane', 'air']);
    final brand = getNested(ticket, [
      'booking',
      'flight',
      'airportPlane',
      'air',
      'brand',
    ]);
    final customer = getNested(ticket, ['customer']);
    final flightTime = getNested(ticket, ['booking', 'flight', 'time_flight']);

    final statusText = _getStatusText(getNested(ticket, ['booking', 'status']));

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[700]!, Colors.blue[500]!],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.airplane_ticket,
                      color: Colors.white,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Mã vé: ${ticket['id'] ?? ''}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  statusText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                // 🔹 Phần sân bay đi & đến giữ nguyên kiểu cũ
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            startAirport?['id'] ?? 'N/A',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            startAirport?['name'] ?? 'N/A',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.flight_takeoff,
                      color: Colors.blue,
                      size: 32,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            endAirport?['id'] ?? 'N/A',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            endAirport?['name'] ?? 'N/A',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Divider(color: Colors.grey[300]),
                const SizedBox(height: 12),

                _buildInfoRow(
                  Icons.calendar_today,
                  "Ngày bay",
                  _formatDateString(flightTime),
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.person,
                  "Hành khách",
                  customer?['name'] ?? 'N/A',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.airplanemode_active,
                  "Máy bay",
                  air?['name'] ?? 'N/A',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.apartment,
                  "Hãng bay",
                  brand?['name'] ?? 'N/A',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.payments,
                  "Giá vé",
                  "${_formatMoney(getNested(ticket, ['booking', 'total_price']))} VNĐ",
                  valueColor: Colors.green[700],
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.access_time,
                  "Ngày thanh toán",
                  _formatDateString(
                    ticket['payment_date'] ?? ticket['paymentDate'],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) => Row(
    children: [
      Icon(icon, size: 20, color: Colors.grey[600]),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: valueColor ?? Colors.black87,
        ),
      ),
    ],
  );

  String _getStatusText(dynamic status) {
    if (status == null) return 'Chưa thanh toán';
    if (status is int) {
      switch (status) {
        case 1:
          return 'Đã thanh toán';
        case 0:
          return 'Chờ thanh toán';
        case -1:
          return 'Đã hủy';
      }
    }
    final s = status.toString().toLowerCase();
    if (s.contains('confirm')) return 'Đã thanh toán';
    if (s.contains('pending')) return 'Chờ thanh toán';
    if (s.contains('cancel')) return 'Đã hủy';
    return s;
  }

  String _formatDateString(dynamic dateInput) {
    if (dateInput == null) return 'N/A';
    try {
      final dt = DateTime.parse(dateInput.toString());
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {
      return 'N/A';
    }
  }

  String _formatMoney(dynamic number) {
    if (number == null) return '0';
    try {
      return NumberFormat('#,###').format(double.parse(number.toString()));
    } catch (_) {
      return number.toString();
    }
  }
}
