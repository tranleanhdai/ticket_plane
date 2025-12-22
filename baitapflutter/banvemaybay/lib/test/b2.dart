import 'package:flutter/material.dart';

class AssetImageDisplay extends StatelessWidget {
  const AssetImageDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ví dụ Image.asset')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text("Nguyễn Vũ Gia Bảo CNPM1"),
            Image.asset(
              'assets/images/my_image.png', // Đường dẫn đến ảnh trong assets
              width: 200, // Chiều rộng
              height: 150, // Chiều cao
              fit: BoxFit.cover, 
              // Các lựa chọn fit: cover, contain, fill, fitWidth, fitHeight, none, scaleDown
            ),
            const SizedBox(height: 20),
            const Text('Hình ảnh từ thư mục assets'),
          ],
        ),
      ),
    );
  }
}
