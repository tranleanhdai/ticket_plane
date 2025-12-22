import 'dart:convert';

import 'package:banvemaybay/pages/user/payment_success.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:banvemaybay/ApiClient.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:async';

class PaymentPage extends StatefulWidget {
  final Map<String, dynamic> flight;
  final List<Map<String, dynamic>> passengers;
  final String token;

  const PaymentPage({
    Key? key,
    required this.flight,
    required this.passengers,
    required this.token,
  }) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final formatter = NumberFormat('#,###', 'vi_VN');
  Timer? _timer;
  String? orderCodeGlobal;
  Future<void> _handlePayment() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString("id");
      print(userId);
      print(widget.flight);
      final amount = widget.flight['totalPrice'];

      // ✅ Gọi API tạo payment
      final response = await ApiClient.dio.post(
        '/payments/create-payment',
        data: {
          "amount": amount,
          "description": "Thanh toán vé máy bay",
          "flight": widget.flight,
          "passengers": widget.passengers,
          "userId": userId,
        },
      );
      print(
        "📥 API Response Full: ${response.data}",
      ); // In ra để xem cấu trúc thật
      final responseData = response.data;

      // Kiểm tra xem dữ liệu nằm trực tiếp hay nằm trong key 'data'
      final paymentInfo = (responseData['data'] != null)
          ? responseData['data']
          : responseData;

      final qrCode = paymentInfo['qrCode'];
      final orderCode = paymentInfo['orderCode']?.toString();

      // Kiểm tra kỹ trước khi bật Modal
      if (qrCode == null || qrCode.isEmpty) {
        throw Exception("Không lấy được mã QR từ API (QR Code is null)");
      }
      orderCodeGlobal = orderCode;
      // ✅ Hiển thị modal QR Code
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => PaymentQrDialog(
            qrCode: qrCode,
            orderCode: orderCode ?? "Unknown",
          ),
        );
      }
    } catch (e) {
      print("❌ Lỗi thanh toán: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Lỗi khi tạo thanh toán: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final flight = widget.flight;
    final passengers = widget.passengers;
    final totalPrice = (flight['totalPrice'] ?? 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF9FAFB),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFlightSummary(flight, formatter),
            const SizedBox(height: 16),
            _buildPassengerSummary(passengers),
            const SizedBox(height: 16),
            _buildPaymentMethods(context),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Tổng cộng:",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "${formatter.format(totalPrice)} VND",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 40,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _handlePayment,
                child: const Text(
                  "Xác nhận thanh toán",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlightSummary(
    Map<String, dynamic> flight,
    NumberFormat formatter,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Thông tin chuyến bay",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            "${flight['startAirport']['City']['name']} → ${flight['endAirport']['City']['name']}",
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text("Giờ khởi hành: ${flight['time_flight']}"),
          Text("Tổng tiền: ${formatter.format(flight['totalPrice'])} VND "),
        ],
      ),
    );
  }

  Widget _buildPassengerSummary(List<Map<String, dynamic>> passengers) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Danh sách hành khách",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          ...List.generate(passengers.length, (i) {
            final p = passengers[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "👤 Hành khách ${i + 1}: ${p['lastName']} ${p['firstName']}",
                  ),
                  Text("Giới tính: ${p['sex'] ?? 'Chưa chọn'}"),
                  Text("Ngày sinh: ${p['dob'] ?? ''}"),
                  const Divider(),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Phương thức thanh toán",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 10),
          ListTile(
            leading: Icon(Icons.qr_code, color: Colors.deepPurple),
            title: Text("Thanh toán bằng QR PayOS"),
          ),
        ],
      ),
    );
  }
}

// ========================== MODAL HIỂN THỊ QR ===============================
// Thay thế toàn bộ class PaymentQrDialog cũ bằng đoạn này
class PaymentQrDialog extends StatefulWidget {
  final String qrCode;
  final String orderCode;

  const PaymentQrDialog({
    super.key,
    required this.qrCode,
    required this.orderCode,
  });

  @override
  State<PaymentQrDialog> createState() => _PaymentQrDialogState();
}

class _PaymentQrDialogState extends State<PaymentQrDialog> {
  bool isPaid = false;
  Timer? _timer; // Khai báo biến Timer để có thể cancel khi dispose

  @override
  void initState() {
    super.initState();
    _pollPaymentStatus();
  }

  @override
  void dispose() {
    _timer?.cancel(); // Hủy timer khi tắt dialog để tránh rò rỉ bộ nhớ
    super.dispose();
  }

  Future<void> _pollPaymentStatus() async {
    // Chạy vòng lặp kiểm tra mỗi 3 giây
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (!mounted || isPaid) {
        timer.cancel();
        return;
      }
      try {
        final response = await ApiClient.dio.get(
          '/payments/${widget.orderCode}',
        );
        // Kiểm tra logic success tùy theo API của bạn trả về
        // Ví dụ: data.status == "PAID" hoặc data.code == "00"
        final status = response.data['data']?['status'] ?? response.data['status']; 
        
        if (status == 'PAID' || status == 'success' || status == 1) { 
          // Lưu ý: PayOS thường trả về status là "PAID" hoặc "CANCELLED"
          setState(() => isPaid = true);
          timer.cancel();

          if (mounted) {
            Navigator.pop(context); // Đóng modal
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Thanh toán thành công!"), backgroundColor: Colors.green),
            );
            Navigator.pushReplacement( // Dùng pushReplacement để không quay lại trang thanh toán
              context,
              MaterialPageRoute(builder: (context) => PaymentSuccessPage()),
            );
          }
        }
      } catch (e) {
        print("❌ Lỗi kiểm tra trạng thái: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text(
        "Quét mã để thanh toán",
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView( // ✅ 1. Bọc scroll để tránh lỗi tràn
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ 2. Bắt buộc bọc SizedBox có width/height cụ thể
            SizedBox(
              height: 250,
              width: 250,
              child: QrImageView(
                data: widget.qrCode,
                version: QrVersions.auto,
                padding: const EdgeInsets.all(0),
                backgroundColor: Colors.white, // Thêm nền trắng cho dễ quét
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Mã đơn hàng: ${widget.orderCode}",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            const Text(
              "Vui lòng mở ứng dụng ngân hàng\nvà quét mã QR ở trên.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            if (isPaid)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text("✅ Đã thanh toán!", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              )
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Hủy bỏ", style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
