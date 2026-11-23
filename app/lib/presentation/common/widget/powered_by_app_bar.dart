import 'package:flutter/material.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';

class PoweredByAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showAdminAction;

  const PoweredByAppBar({
    super.key,
    this.title = 'PAC Easy',
    this.showAdminAction = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(65);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      backgroundColor: Colors.white,
      titleSpacing: 16,
      title: Row(
        children: [
          Image.asset(
            AppConstants.appLogoPath,
            height: 32,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.healing,
              color: AppColors.primaryBlue,
              size: 28,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'PAC ',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: 'Easy',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // const SizedBox(width: 6),
                  // Container(
                  //   padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  //   decoration: BoxDecoration(
                  //     color: AppColors.primaryBlueLight,
                  //     borderRadius: BorderRadius.circular(4),
                  //   ),
                  //   child: const Text(
                  //     'PRO',
                  //     style: TextStyle(
                  //       fontSize: 10,
                  //       fontWeight: FontWeight.w800,
                  //       color: AppColors.primaryBlue,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              const Text(
                'Clinical Assessment Suite',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
      // actions: [
      //   // Powered by Company Logo
      //   Padding(
      //     padding: const EdgeInsets.only(right: 12),
      //     child: Column(
      //       mainAxisAlignment: MainAxisAlignment.center,
      //       crossAxisAlignment: CrossAxisAlignment.end,
      //       children: [
      //         const Text(
      //           'POWERED BY',
      //           style: TextStyle(
      //             fontSize: 8,
      //             fontWeight: FontWeight.w700,
      //             color: AppColors.textMuted,
      //             letterSpacing: 0.5,
      //           ),
      //         ),
      //         const SizedBox(height: 2),
      //         Image.asset(
      //           AppConstants.companyLogoPath,
      //           height: 16,
      //           fit: BoxFit.contain,
      //           alignment: Alignment.centerRight,
      //           errorBuilder: (_, __, ___) => const Text(
      //             'Unimed & Unihealth',
      //             style: TextStyle(
      //               fontSize: 11,
      //               fontWeight: FontWeight.w700,
      //               color: AppColors.primarySurface,
      //             ),
      //           ),
      //         ),
      //       ],
      //     ),
      //   ),
      // ],
    );
  }
}
