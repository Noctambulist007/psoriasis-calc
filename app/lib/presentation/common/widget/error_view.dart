import 'package:flutter/material.dart';
import 'package:app/presentation/common/widget/no_internet_view.dart';

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final String? title;

  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return NoInternetView(
      title: title,
      message: message,
      onRetry: onRetry,
    );
  }
}

