import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/domain/enum/promo/promo_position.dart';
import 'package:app/domain/model/promo/promo_banner.dart';
import 'package:app/presentation/util/app_constants.dart';

class PopupPromoDialog extends StatelessWidget {
  final PromoBanner banner;

  const PopupPromoDialog({super.key, required this.banner});

  static Future<void> show(BuildContext context, PromoBanner banner) async {
    if (banner.position != PromoPosition.popup) return;

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext ctx) => PopupPromoDialog(banner: banner),
    );
  }

  String _resolveImageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final host = AppConstants.baseUrl.replaceAll(RegExp(r'/api/v1/?$'), '');
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$host$cleanPath';
  }

  Future<void> _handleTap(BuildContext context) async {
    if (banner.actionUrl != null && banner.actionUrl!.isNotEmpty) {
      Navigator.of(context).pop();
      final Uri uri = Uri.parse(banner.actionUrl!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullImageUrl = _resolveImageUrl(banner.imageUrl);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      elevation: 0,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topRight,
        children: [
          GestureDetector(
            onTap: () => _handleTap(context),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
                maxWidth: MediaQuery.of(context).size.width * 0.9,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  fullImageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Icon(Icons.campaign, color: Colors.white, size: 64),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: -12,
            right: -12,
            child: Material(
              color: Colors.black87,
              shape: const CircleBorder(),
              elevation: 4,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).pop(),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.close_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
