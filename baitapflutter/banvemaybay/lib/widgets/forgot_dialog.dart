import 'package:flutter/material.dart';

class ForgotDialog extends StatelessWidget {
  const ForgotDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Quên mật khẩu'),
      content: const Text(
          'Demo thôi. Thực tế bạn sẽ nhập email để nhận liên kết đặt lại mật khẩu.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}
