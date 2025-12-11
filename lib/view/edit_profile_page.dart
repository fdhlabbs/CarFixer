import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img_pkg;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'package:car_fixer/all.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  File? _savedProfileImage;
  Uint8List? _previewPngBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  Future<void> _loadUserData() async {
    final userVM = context.read<UserViewModel>();
    final user = userVM.currentUser;

    if (user != null) {
      _firstNameCtrl.text = user.firstName;
      _lastNameCtrl.text = user.lastName;
      _phoneCtrl.text = user.phone;
    }

    // Load profile.png from app storage
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/profile.png';
    final saved = File(path);
    if (await saved.exists()) {
      setState(() {
        _savedProfileImage = saved;
      });
    }
  }

  Future<void> _pickNewProfileImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);

      if (picked != null) {
        final originalFile = File(picked.path);
        final bytes = await originalFile.readAsBytes();
        final decoded = img_pkg.decodeImage(bytes);

        if (decoded == null) {
          debugPrint('[EditProfile] Failed to decode image.');
          return;
        }

        _previewPngBytes = img_pkg.encodePng(decoded);
        setState(() {});
        debugPrint('[EditProfile] Preview image ready.');
      }
    } catch (e) {
      debugPrint('[EditProfile] Failed to pick image: $e');
    }
  }

  Future<void> _saveChanges() async {
    final userVM = context.read<UserViewModel>();
    final user = userVM.currentUser;
    if (user == null) return;

    final success = await userVM.updateProfile(
      userId: user.userId,
      firstName: _firstNameCtrl.text,
      lastName: _lastNameCtrl.text,
      phone: _phoneCtrl.text,
    );

    if (success && _previewPngBytes != null) {
      final dir = await getApplicationDocumentsDirectory();
      final dest = File('${dir.path}/profile.png');
      await dest.writeAsBytes(_previewPngBytes!);
      debugPrint('[EditProfile] New profile image saved.');
    }

    if (mounted && success) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserViewModel>(
      builder: (context, userVM, _) {
        final user = userVM.currentUser;
        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Decide which image to show
        ImageProvider displayImage;
        if (_previewPngBytes != null) {
          displayImage = MemoryImage(_previewPngBytes!);
        } else if (_savedProfileImage != null) {
          displayImage = FileImage(_savedProfileImage!);
        } else {
          displayImage = const AssetImage('assets/images/pfp.png');
        }

        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: AppColors.background,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text("Edit Profile", style: AppTextStyles.heading),
          ),
          backgroundColor: AppColors.background,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 12),

                // === Profile Avatar with Edit Icon Overlay ===
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundImage: displayImage,
                      backgroundColor: Colors.grey[200],
                      child: (_previewPngBytes == null && _savedProfileImage == null)
                          ? const Icon(Icons.person, size: 48, color: Colors.grey)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 4,
                      child: GestureDetector(
                        onTap: _pickNewProfileImage,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(Icons.edit, size: 18, color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // === Card with Inputs ===
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                    child: Column(
                      children: [
                        TextField(
                          controller: _firstNameCtrl,
                          decoration: const InputDecoration(
                            labelText: "First Name",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          keyboardType: TextInputType.text,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _lastNameCtrl,
                          decoration: const InputDecoration(
                            labelText: "Last Name",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          keyboardType: TextInputType.text,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _phoneCtrl,
                          decoration: const InputDecoration(
                            labelText: "Phone",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          enabled: false,
                          decoration: InputDecoration(
                            hintText: user.email,
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: userVM.isLoading ? null : _saveChanges,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade400,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: userVM.isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : const Text("Save Changes"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
        );
      },
    );
  }
}
