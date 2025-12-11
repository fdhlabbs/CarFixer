import 'package:car_fixer/view/appointment_list_screen.dart';
import 'package:car_fixer/view/dashboard.dart';
import 'package:car_fixer/view/profile_page.dart';
import 'package:flutter/material.dart';
import 'app_color.dart';
import '../repo/auth_repository.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
  });

  void _navigate(BuildContext context, int index) {
    if (index == currentIndex) return;

    Widget destination;
    switch (index) {
        case 0:
        final user = AuthRepository().getCurrentUser();
        final currentUserId = user?.userId;

        destination = AppointmentListScreen(
          userId: currentUserId, 
        );
        break;
      case 1:
        destination = const Dashboard();
        break;
      case 2:
        destination = const ProfilePage();
        break;
      default:
        destination = const Dashboard();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: "Appointment",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
        onTap: (index) => _navigate(context, index),
      ),
    );
  }
}
