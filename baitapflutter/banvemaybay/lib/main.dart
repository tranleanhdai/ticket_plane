import 'package:banvemaybay/ApiClient.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_links/app_links.dart';

import 'pages/auth/login_page.dart';
import 'pages/user/home_page.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString("token");

  runApp(MyApp(isLoggedIn: token != null));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
    ApiClient.setupInterceptors();
  }

  void _initDeepLinks() async {
    _appLinks = AppLinks();

    // Khi app đang chạy mà có link được mở
    _appLinks.uriLinkStream.listen((uri) {
      if (uri != null && uri.host == "verify") {
        final token = uri.queryParameters["token"];
        if (token != null) {
          _handleVerify(token);
        }
      }
    });

    // Khi app mở lần đầu bằng link
    final uri = await _appLinks.getLatestLink();
    if (uri != null && uri.host == "verify") {
      final token = uri.queryParameters["token"];
      if (token != null) {
        _handleVerify(token);
      }
    }
  }

  Future<void> _handleVerify(String token) async {
    // TODO: Gửi token này lên backend để xác thực email
    print("Nhận được token xác thực: $token");

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Email đã được xác thực với token: $token")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
            // ✅ Thêm 2 dòng này
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [
        Locale('vi', 'VN'),
        Locale('en', 'US'),
      ],
      home: widget.isLoggedIn ? const HomePage() : const LoginPage(),
    );
  }
}
