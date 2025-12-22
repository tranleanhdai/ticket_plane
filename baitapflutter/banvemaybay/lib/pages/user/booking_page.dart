import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'payment_page.dart';

class BookingPage extends StatefulWidget {
  final Map<String, dynamic> flight;
  final String token;

  const BookingPage({super.key, required this.flight, required this.token});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late int passengers;
  late TextEditingController nameController;
  late TextEditingController emailController;
  final List<Map<String, dynamic>> passengerForms = [];

  //==========================================================FETCH=========================================================
  Future<void> _loadUserFromToken() async {
    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(widget.token);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      if (token != null) decodedToken = JwtDecoder.decode(token);

      setState(() {
        nameController.text = decodedToken['name'] ?? '';
        emailController.text = decodedToken['email'] ?? '';
      });

      print("Thông tin trong token: $decodedToken");
    } catch (e) {
      print("Lỗi giải mã token: $e");
    }
  }

  //==========================================================INIT=========================================================
  @override
  void initState() {
    super.initState();
    passengers = int.tryParse(widget.flight['passengers'].toString()) ?? 1;
    nameController = TextEditingController();
    emailController = TextEditingController();
    _loadUserFromToken();

    // Khởi tạo danh sách form trống cho từng hành khách
    for (int i = 0; i < passengers; i++) {
      passengerForms.add({
        'sex': null,
        'firstName': '',
        'lastName': '',
        'dob': '', // ngày sinh gộp chung
        'nationality': '',
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  //==========================================================BUILD=========================================================
  @override
  Widget build(BuildContext context) {
    final flight = widget.flight;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${flight['startAirport']['City']['name']} → ${flight['endAirport']['City']['name']}",
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF9FAFB),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildContactSection(),
            const SizedBox(height: 20),

            // Danh sách hành khách
            ...List.generate(passengers, (index) {
              return _buildPassengerForm(index);
            }),

            const SizedBox(height: 30),

            // Nút tiếp tục
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 32,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                print("Thông tin tất cả hành khách:");
                print(passengerForms);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentPage(
                      flight: widget.flight,
                      passengers: passengerForms,
                      token: widget.token,
                    ),
                  ),
                );
              },
              child: const Text(
                "Tiếp tục đến trang thanh toán",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //==========================================================WIDGETS=========================================================
  Widget _buildContactSection() {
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
            "Chi tiết liên lạc",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            label: "Tên",
            controller: nameController,
            readOnly: true,
          ),
          const SizedBox(height: 8),
          _buildTextField(
            label: "Email",
            controller: emailController,
            readOnly: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerForm(int index) {
    final form = passengerForms[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hành khách ${index + 1}: (Người lớn)",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 12),

          // Giới tính
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Nam"),
                  value: "Nam",
                  groupValue: form['sex'],
                  onChanged: (val) => setState(() => form['sex'] = val),
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Nữ"),
                  value: "Nữ",
                  groupValue: form['sex'],
                  onChanged: (val) => setState(() => form['sex'] = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          _buildEditableTextField(
            label: "Họ",
            value: form['lastName'],
            onChanged: (val) => form['lastName'] = val,
          ),
          const SizedBox(height: 8),

          _buildEditableTextField(
            label: "Tên",
            value: form['firstName'],
            onChanged: (val) => form['firstName'] = val,
          ),
          const SizedBox(height: 8),
          _buildDatePickerField(index),
        ],
      ),
    );
  }

  //==========================================================TEXTFIELDS=========================================================
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          readOnly: readOnly,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditableTextField({
    required String label,
    required String value,
    required Function(String) onChanged,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final controller = TextEditingController(text: value);
    controller.selection = TextSelection.fromPosition(
      TextPosition(offset: controller.text.length),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 12,
            ),
          ),
        ),
      ],
    );
  }

  //==========================================================DATE PICKER=========================================================
  Widget _buildDatePickerField(int index) {
    final form = passengerForms[index];
    final dobText = form['dob'].isNotEmpty
        ? DateFormat('dd/MM/yyyy').format(DateTime.parse(form['dob']))
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Ngày sinh",
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        ),
        const SizedBox(height: 4),
        TextField(
          readOnly: true,
          controller: TextEditingController(text: dobText),
          decoration: InputDecoration(
            hintText: "Chọn ngày sinh",
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 12,
            ),
          ),
          onTap: () async {
            // Dùng rootNavigator để đảm bảo nằm trong MaterialApp
            final pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime(2000),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
              locale: const Locale('vi', 'VN'),
            );

            if (pickedDate != null) {
              setState(() {
                form['dob'] = DateFormat('yyyy-MM-dd').format(pickedDate);
              });
            }
          },
        ),
      ],
    );
  }
}
