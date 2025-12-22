import 'package:banvemaybay/ApiClient.dart';
import 'package:banvemaybay/pages/user/passenger_selection_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_page.dart';
import 'flights.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  String? userName;
  int _selectedIndex = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _departureController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _passengerController = TextEditingController();
  final TextEditingController _numberPassengerController =
      TextEditingController();
  final TextEditingController _seatClassController = TextEditingController();
  DateTime? _selectedDate;
  bool _isSearching = false;
  List<dynamic> popularFlights = [];
  bool isLoadingPopular = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
    _fetchPopularFlights();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  //========================================FETCH=========================================

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString("name");
    });
  }

  Future<void> _fetchPopularFlights() async {
    try {
      final response = await ApiClient.dio.get("/flights/popular");

      if (response.statusCode == 200) {
        setState(() {
          popularFlights = response.data;
          isLoadingPopular = false;
        });
      }
    } catch (e) {
      print("⚠️ Lỗi khi gọi API chuyến bay phổ biến: $e");
      setState(() => isLoadingPopular = false);
    }
  }

  //=======================================API==========================================
  Future<void> _logout(BuildContext context) async {
    try {
      final response = await ApiClient.dio.post("/customers/logout");
      if (response.statusCode == 200 || response.statusCode == 401) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove("token");
        await prefs.remove("name");

        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      print("⚠️ Lỗi logout: $e");
    }
  }

  Future<void> _search() async {
    final response = await ApiClient.dio.post(
      "/flights/search",
      data: {
        "fromCity": _departureController.text,
        "toCity": _destinationController.text,
        "date": _dateController.text,
        "passengers": _numberPassengerController.text,
        "seatClass": _seatClassController.text,
      },
    );
    if (response.statusCode == 200) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FlightsPage(searchResult: response.data),
        ),
      );
    } else {
      print("Tìm kiếm thất bại: ${response.statusCode}");
      print("Dữ liệu: ${response.data}");
      if (response.data["error"] != null) {
        print("Lỗi: ${response.data["error"]}");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF6366F1);
    final Color secondary = const Color(0xFF8B5CF6);
    final Color accent = const Color(0xFFEC4899);
    final Color lightGray = const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: lightGray,
      body: CustomScrollView(
        slivers: [
          // App Bar với thiết kế trắng hiện đại
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Logo & Brand
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [primary, secondary],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: primary.withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.flight_takeoff_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "SkyTicket",
                                  style: TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  "Fly with confidence",
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Welcome Message
                        if (userName != null)
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    primary.withOpacity(0.08),
                                    secondary.withOpacity(0.08),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: primary.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: primary.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.waving_hand_rounded,
                                      color: primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Xin chào",
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF64748B),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          userName!,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF0F172A),
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              // Logout Button
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFECACA),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Color(0xFFEF4444),
                      size: 22,
                    ),
                  ),
                  onPressed: () => _logout(context),
                ),
              ),
            ],
          ),

          // Nội dung chính
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -10),
                    child: _buildSearchCard(primary, secondary),
                  ),

                  const SizedBox(height: 32),

                  // Quick Actions
                  _buildQuickActions(primary, secondary, accent),

                  const SizedBox(height: 32),

                  // Chuyến bay phổ biến
                  _buildSectionTitle("Chuyến bay phổ biến ✈️", primary),
                  const SizedBox(height: 16),
                  _buildPopularFlights(primary, secondary),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          backgroundColor: Colors.transparent,
          selectedItemColor: primary,
          unselectedItemColor: const Color(0xFF94A3B8),
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() => _selectedIndex = index);
            if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: "Trang chủ",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.flight_rounded),
              label: "Đặt vé",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: "Hồ sơ",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard(Color primary, Color secondary) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primary.withOpacity(0.1),
                        secondary.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.search_rounded, color: primary, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Tìm chuyến bay",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildModernInputField(
              Icons.flight_takeoff_rounded,
              "Điểm khởi hành",
              primary,
            ),
            const SizedBox(height: 12),
            _buildModernInputField(
              Icons.flight_land_rounded,
              "Điểm đến",
              primary,
            ),
            const SizedBox(height: 12),
            _buildModernInputField(
              Icons.calendar_today_rounded,
              "Ngày khởi hành",
              primary,
              readOnly: true,
            ),
            const SizedBox(height: 12),
            _buildModernInputField(
              Icons.people_alt_rounded,
              "Hành khách & Hạng ghế",
              primary,
              readOnly: true,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primary, secondary]),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  _search();
                },
                child: const Text(
                  "Tìm kiếm",
                  style: TextStyle(
                    fontSize: 18,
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

  Widget _buildModernInputField(
    IconData icon,
    String label,
    Color primary, {
    bool readOnly = false,
  }) {
    TextEditingController controller;

    if (label == "Điểm khởi hành") {
      controller = _departureController;
    } else if (label == "Điểm đến") {
      controller = _destinationController;
    } else if (label == "Hành khách & Hạng ghế") {
      controller = _passengerController;
    } else {
      controller = _dateController;
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Color(0xFF0F172A)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF64748B)),
          prefixIcon: Icon(icon, color: primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
        readOnly: readOnly,
        onTap: readOnly
            ? () async {
                if (label == "Ngày khởi hành") {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: primary,
                            onPrimary: Colors.white,
                            surface: Colors.white,
                            onSurface: const Color(0xFF0F172A),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) {
                    setState(() {
                      _selectedDate = picked;
                      _dateController.text = picked.toIso8601String().split(
                        'T',
                      )[0];
                    });
                  }
                } else if (label == "Hành khách & Hạng ghế") {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PassengerSelectionPage(people: 1, seatClass: 0),
                    ),
                  );
                  if (result != null) {
                    setState(() {
                      controller.text =
                          "${result['people']} hành khách, ${result['seatClass'] == 0 ? 'Phổ thông' : 'Thương gia'}";
                      _numberPassengerController.text = result['people']
                          .toString();
                      _seatClassController.text = result['seatClass']
                          .toString();
                    });
                  }
                }
              }
            : null,
      ),
    );
  }

  Widget _buildQuickActions(Color primary, Color secondary, Color accent) {
    return Row(
      children: [
        Expanded(child: _quickActionCard(Icons.history, "Lịch sử", primary)),
        const SizedBox(width: 12),
        Expanded(
          child: _quickActionCard(
            Icons.favorite_border,
            "Yêu thích",
            secondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickActionCard(Icons.support_agent, "Hỗ trợ", accent),
        ),
      ],
    );
  }

  Widget _quickActionCard(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, color.withOpacity(0.3)],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  // Card chuyến bay phổ biến - thiết kế giống flights_page
  Widget _buildFlightCard(
    Map<String, dynamic> flight,
    Color primary,
    Color secondary,
  ) {
    // Lấy thông tin từ API
    final startCity = flight["startAirport"]?["City"]?["name"] ?? "";
    final endCity = flight["endAirport"]?["City"]?["name"] ?? "";
    final startAirport = flight["startAirport"]?["name"] ?? "";
    final endAirport = flight["endAirport"]?["name"] ?? "";
    final timeFlight = flight["time_flight"] ?? "";
    final emptySeats = flight["emptySeats"] ?? 0;

    // Format thời gian
    String formattedTime = "";
    if (timeFlight.isNotEmpty) {
      try {
        final parts = timeFlight.split('T');
        if (parts.length == 2) {
          final date = parts[0];
          final time = parts[1].substring(0, 5);
          formattedTime = "$date $time";
        }
      } catch (e) {
        formattedTime = timeFlight;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Header row với airport info
            Row(
              children: [
                // Departure
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        startAirport,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Center icon
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [primary, secondary]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.flight_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),

                // Arrival
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      
                      Text(
                        endAirport,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Info row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoChip(
                  Icons.access_time_rounded,
                  formattedTime,
                  primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularFlights(Color primary, Color secondary) {
    if (isLoadingPopular) {
      return const Center(child: CircularProgressIndicator());
    }

    if (popularFlights.isEmpty) {
      return Center(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.flight_takeoff_rounded,
                size: 48,
                color: primary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Không có chuyến bay phổ biến",
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: popularFlights.map((flight) {
        return _buildFlightCard(flight, primary, secondary);
      }).toList(),
    );
  }
}
