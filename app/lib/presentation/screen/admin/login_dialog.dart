import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:app/presentation/screen/admin/notifier/provider.dart';
import 'package:app/presentation/theme/color.dart';

final loginEmailProvider = StateProvider<String>((ref) => '');
final loginPasswordProvider = StateProvider<String>((ref) => '');

class LoginDialog extends ConsumerWidget {
  const LoginDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const LoginDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(loginEmailProvider);
    final password = ref.watch(loginPasswordProvider);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: const [
          Icon(CupertinoIcons.lock, color: AppColors.primaryBlue),
          SizedBox(width: 8),
          Text('Admin / Doctor Login', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (val) => ref.read(loginEmailProvider.notifier).state = val,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(CupertinoIcons.mail),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (val) => ref.read(loginPasswordProvider.notifier).state = val,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(CupertinoIcons.lock_fill),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            ref.read(adminNotifierProvider.notifier).login(
                  email.trim(),
                  password.trim(),
                );
            Navigator.pop(context);
          },
          child: const Text('Sign In'),
        ),
      ],
    );
  }
}
