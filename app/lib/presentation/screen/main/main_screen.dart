import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/presentation/common/widget/powered_by_app_bar.dart';
import 'package:app/presentation/screen/calculator/calculator_screen.dart';
import 'package:app/presentation/screen/doctor/doctor_screen.dart';
import 'package:app/presentation/screen/guides/guides_screen.dart';
import 'package:app/presentation/screen/home/home_screen.dart';
import 'package:app/presentation/screen/patient/patients_screen.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:flutter_riverpod/legacy.dart';

final mainTabProvider = StateProvider<int>((ref) => 0);

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(mainTabProvider);

    final pages = [
      HomeScreen(
        onLaunchCalculator: () {
          ref.read(mainTabProvider.notifier).state = 1;
        },
        onViewPatients: () {
          ref.read(mainTabProvider.notifier).state = 2;
        },
        onViewGuides: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GuidesScreen()),
          );
        },
      ),
      const CalculatorScreen(),
      const PatientsScreen(),
      const DoctorScreen(),
    ];

    return Scaffold(
      appBar: const PoweredByAppBar(),
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (int index) {
          ref.read(mainTabProvider.notifier).state = index;
        },
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textMuted,
        backgroundColor: Colors.white,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house),
            activeIcon: Icon(CupertinoIcons.house_fill),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.waveform_path_ecg),
            activeIcon: Icon(CupertinoIcons.waveform_path_ecg),
            label: 'Assessment',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person_2),
            activeIcon: Icon(CupertinoIcons.person_2_fill),
            label: 'Patients',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person_crop_circle),
            activeIcon: Icon(CupertinoIcons.person_crop_circle_fill),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
