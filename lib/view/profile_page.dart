import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'package:car_fixer/all.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
    _loadProfileImage();
  }

  Future<void> _loadInitialData() async {
    final userViewModel = context.read<UserViewModel>();
    await userViewModel.initUser(); // load user data
  }

  Future<void> _loadProfileImage() async {
    final dir = await getApplicationDocumentsDirectory();
    final profilePath = '${dir.path}/profile.png';
    final file = File(profilePath);

    if (await file.exists()) {
      setState(() {
        _profileImage = file;
      });
    } else {
      setState(() {
        _profileImage = null; // fallback to icon
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userVM = context.watch<UserViewModel>();
    final user = userVM.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Profile', style: AppTextStyles.heading),
      ),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // === User Info Card ===
            Card(
              color: AppColors.cardBackground,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null
                          ? const Icon(Icons.person, size: 30, color: Colors.grey)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${user.firstName} ${user.lastName}', style: AppTextStyles.subheading),
                          const SizedBox(height: 4),
                          Text(user.email, style: AppTextStyles.body),
                          Text(user.phone, style: AppTextStyles.body),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // === Action List Card ===
            Card(
              color: AppColors.cardBackground,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [


                  ListTile(
                    leading: const Icon(Icons.edit, color: AppColors.textSecondary),
                    title: Text("Edit Profile", style: AppTextStyles.body),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EditProfilePage()),
                      );

                      // If edit was successful, reload profile info
                      if (result == true) {
                        await context.read<UserViewModel>().initUser();
                        setState(() {}); // refresh UI
                      }
                    },
                  ),



                  const Divider(height: 1),


                  ListTile(
                    leading: const Icon(Icons.directions_car, color: AppColors.textSecondary),
                    title: Text("Edit Vehicle", style: AppTextStyles.body),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditVehiclePage()),
                      );
                    },
                  ),



                  const Divider(height: 1),


                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.textSecondary),
                    title: Text("Sign Out", style: AppTextStyles.body),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () async {
                      await userVM.logout();
                      if (context.mounted) {
                        Navigator.of(context).pushReplacementNamed('/login');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
    );
  }
}
