import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../utils/validators.dart';
import '../services/notification_service.dart';
import '../view_model/auth_view_model.dart';
import '../view_model/car_view_model.dart';
import '../view_model/notification_view_model.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Login form controllers
  final _loginFormKey = GlobalKey<FormState>();
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _rememberMe = false;

  // Register form controllers
  final _registerFormKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _plateNumberController = TextEditingController();

  String? _selectedCarMake;
  String? _selectedCarModel;

  // Car data
  final List<String> _carMakes = [
    'Toyota', 'Honda', 'BMW', 'Mercedes', 'Audi', 'Volkswagen',
    'Ford', 'Chevrolet', 'Nissan', 'Hyundai', 'Kia', 'Mazda',
    'Subaru', 'Lexus', 'Acura', 'Infiniti', 'Volvo', 'Jaguar',
    'Land Rover', 'Porsche',
  ];

  final Map<String, List<String>> _carModels = {
    'Toyota': ['Camry', 'Corolla', 'RAV4', 'Prius', 'Highlander', 'Sienna'],
    'Honda': ['Civic', 'Accord', 'CR-V', 'Pilot', 'Odyssey', 'HR-V'],
    'BMW': ['3 Series', '5 Series', '7 Series', 'X3', 'X5', 'X1'],
    'Mercedes': ['C-Class', 'E-Class', 'S-Class', 'GLC', 'GLE', 'A-Class'],
    'Audi': ['A3', 'A4', 'A6', 'Q3', 'Q5', 'Q7'],
    'Volkswagen': ['Golf', 'Passat', 'Jetta', 'Tiguan', 'Touareg', 'Arteon'],
    'Ford': ['Focus', 'Fusion', 'Mustang', 'Escape', 'Explorer', 'F-150'],
    'Chevrolet': ['Malibu', 'Impala', 'Cruze', 'Equinox', 'Traverse', 'Tahoe'],
    'Nissan': ['Altima', 'Sentra', 'Maxima', 'Rogue', 'Murano', 'Pathfinder'],
    'Hyundai': ['Elantra', 'Sonata', 'Tucson', 'Santa Fe', 'Kona', 'Palisade'],
    'Kia': ['Rio', 'Forte', 'Optima', 'Sportage', 'Sorento', 'Telluride'],
    'Mazda': ['Mazda3', 'Mazda6', 'CX-3', 'CX-5', 'CX-9', 'MX-5 Miata'],
    'Subaru': ['Impreza', 'Legacy', 'Outback', 'Forester', 'Crosstrek', 'WRX'],
    'Lexus': ['IS', 'ES', 'GS', 'RX', 'NX', 'LX'],
    'Acura': ['ILX', 'TLX', 'RLX', 'RDX', 'MDX', 'Integra'],
    'Infiniti': ['Q50', 'Q60', 'Q70', 'QX50', 'QX60', 'QX80'],
    'Volvo': ['S60', 'S90', 'V60', 'XC40', 'XC60', 'XC90'],
    'Jaguar': ['XE', 'XF', 'XJ', 'F-PACE', 'E-PACE', 'F-TYPE'],
    'Land Rover': ['Range Rover', 'Range Rover Sport', 'Range Rover Evoque', 'Discovery', 'Defender', 'Velar'],
    'Porsche': ['911', 'Cayenne', 'Macan', 'Panamera', 'Taycan', 'Boxster'],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    final viewModel = Provider.of<AuthViewModel>(context, listen: false);
    _tabController.addListener(() {
      // Check if the controller's animation is finished to avoid multiple calls
      if (!_tabController.indexIsChanging) {
        viewModel.setAuthMode(_tabController.index);
        // Validate the current form after switching tabs
        if (_tabController.index == 0) {
          // Login tab
          _validateLoginForm();
        } else {
          // Register tab
          _validateRegisterForm();
        }
      }
    });
  }

  void _validateLoginForm() {
    final viewModel = Provider.of<AuthViewModel>(context, listen: false);
    viewModel.validateForm(
      email: _loginEmailController.text,
      password: _loginPasswordController.text,
    );
  }

  void _validateRegisterForm() {
    final viewModel = Provider.of<AuthViewModel>(context, listen: false);
    viewModel.validateForm(
      email: _registerEmailController.text,
      password: _registerPasswordController.text,
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phone: _phoneController.text,
      vehicleMake: _selectedCarMake,
      vehicleModel: _selectedCarModel,
      plateNumber: _plateNumberController.text,
    );
  }

  Future<void> _handleLogin() async {
    if (_loginFormKey.currentState?.validate() ?? false) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      final carViewModel = Provider.of<CarViewModel>(context, listen: false); // Get CarViewModel
      authViewModel.setRememberMe(_rememberMe);

      final success = await authViewModel.login(
        email: _loginEmailController.text,
        password: _loginPasswordController.text,
        carViewModel: carViewModel, // Pass it here
      );

      if (success && mounted) {
        final notificationViewModel = Provider.of<NotificationViewModel>(
            context,
            listen: false
        );

        // Get the userId from the authViewModel after successful login
        final userId = authViewModel.currentUser?.userId;
        print(userId);
        if (userId != null) {
          await notificationViewModel.initializeForUser(userId);
        }

        Navigator.of(context).pushReplacementNamed('/home');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authViewModel.errorMessage ?? 'Login failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleRegister() async {
    if (_registerFormKey.currentState?.validate() ?? false) {
      final viewModel = Provider.of<AuthViewModel>(context, listen: false);
      // --- Start of new code ---
      final carViewModel = Provider.of<CarViewModel>(context, listen: false);
      // --- End of new code ---

      final success = await viewModel.register(
        email: _registerEmailController.text,
        password: _registerPasswordController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        phone: _phoneController.text,
        vehicleMake: _selectedCarMake!,
        vehicleModel: _selectedCarModel!,
        plateNumber: _plateNumberController.text,
        carViewModel: carViewModel, // Pass the carViewModel here
      );

      if (success && mounted) {
        final notificationViewModel = Provider.of<NotificationViewModel>(
            context,
            listen: false
        );

        final userId = viewModel.currentUser?.userId;
        final userName = "${viewModel.currentUser!.firstName} ${viewModel.currentUser!.lastName}";
        print(userId);
        if (userId != null) {
          await notificationViewModel.initializeForUser(userId);
          await NotificationService.createWelcomeNotification(
            userId: userId,
            userName: userName,
          );
        }

        Navigator.of(context).pushReplacementNamed('/home');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.errorMessage ?? 'Registration failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleForgotPassword() async {
    if (_loginEmailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email address first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final viewModel = Provider.of<AuthViewModel>(context, listen: false);
    final success = await viewModel.resetPassword(_loginEmailController.text);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset email sent!'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'Failed to send reset email'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _registerEmailController.dispose();
    _phoneController.dispose();
    _registerPasswordController.dispose();
    _plateNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Vector pinned to top-right
            Positioned(
              top: 0,
              right: 0,
              child: Image.asset(
                'assets/images/Vector.png',
                height: 250,
                fit: BoxFit.contain,
              ),
            ),

            // Main scrollable content - everything scrolls together
            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Logo
                  Image.asset(
                    "assets/images/carFixer_logo.png",
                    height: 40,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 24),

                  // Title
                  const Text(
                    'Get Started now',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Subtitle
                  const Text(
                    'Create an account or log in to explore\nabout our app',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Premium Tab Bar Design
                  Container(
                    height: 52,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F2F5),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: const Color(0xFFE8EAED),
                        width: 1,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Animated indicator
                        AnimatedBuilder(
                          animation: _tabController,
                          builder: (context, child) {
                            return AnimatedAlign(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              alignment: _tabController.index == 0
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: FractionallySizedBox(
                                widthFactor: 0.5,
                                child: Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(23),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF4285F4),
                                        Color(0xFF6C63FF),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF4285F4).withOpacity(0.4),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                        spreadRadius: 0,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        // Tab buttons
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _tabController.animateTo(0),
                                child: Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                  child: Center(
                                    child: AnimatedBuilder(
                                      animation: _tabController,
                                      builder: (context, child) {
                                        final isSelected = _tabController.index == 0;
                                        return Text(
                                          'Log In',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? Colors.white
                                                : const Color(0xFF6B7280),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _tabController.animateTo(1),
                                child: Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                  child: Center(
                                    child: AnimatedBuilder(
                                      animation: _tabController,
                                      builder: (context, child) {
                                        final isSelected = _tabController.index == 1;
                                        return Text(
                                          'Sign Up',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? Colors.white
                                                : const Color(0xFF6B7280),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Tab content - shows current tab's content without nested scrolling
                  AnimatedBuilder(
                    animation: _tabController,
                    builder: (context, child) {
                      return _tabController.index == 0
                          ? _buildLoginContent()
                          : _buildRegisterContent();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginContent() {
    return Form(
      key: _loginFormKey,
      child: Column(
        children: [
          // Email field
          CustomTextField(
            labelText: 'Email',
            hintText: 'Enter your email',
            controller: _loginEmailController,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
            prefixIcon: const Icon(
              Icons.email_outlined,
              color: Colors.grey,
            ),
            onChanged: (_) => _validateLoginForm(),
          ),

          const SizedBox(height: 20),

          // Password field
          CustomTextField(
            labelText: 'Password',
            hintText: 'Enter your password',
            controller: _loginPasswordController,
            obscureText: true,
            validator: Validators.validatePassword,
            prefixIcon: const Icon(
              Icons.lock_outline,
              color: Colors.grey,
            ),
            onChanged: (_) => _validateLoginForm(),
          ),

          const SizedBox(height: 16),

          // Remember me + Forgot Password
          Row(
            children: [
              Transform.scale(
                scale: 0.9,
                child: Checkbox(
                  value: _rememberMe,
                  onChanged: (value) {
                    setState(() {
                      _rememberMe = value ?? false;
                    });
                  },
                  activeColor: const Color(0xFF4285F4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const Text(
                'Remember me',
                style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
              const Spacer(),
              TextButton(
                onPressed: _handleForgotPassword,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Forgot Password ?',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4285F4),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Login button
          Consumer<AuthViewModel>(
            builder: (context, viewModel, child) {
              return CustomButton(
                text: 'Log In',
                onPressed: _handleLogin,
                isLoading: viewModel.isLoading,
                isEnabled: viewModel.isFormValid,
              );
            },
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildRegisterContent() {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name fields row
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  labelText: 'First Name',
                  hintText: 'First Name',
                  controller: _firstNameController,
                  validator: (value) => Validators.validateName(value, 'First name'),
                  keyboardType: TextInputType.name,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                  onChanged: (_) => _validateRegisterForm(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  labelText: 'Last Name',
                  hintText: 'Last Name',
                  controller: _lastNameController,
                  validator: (value) => Validators.validateName(value, 'Last name'),
                  keyboardType: TextInputType.name,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                  onChanged: (_) => _validateRegisterForm(),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Email field
          CustomTextField(
            labelText: 'Email',
            hintText: 'Enter your email',
            controller: _registerEmailController,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
            onChanged: (_) => _validateRegisterForm(),
          ),

          const SizedBox(height: 20),

          // Phone field
          CustomTextField(
            labelText: 'Phone Number',
            hintText: 'Enter your phone number',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            validator: Validators.validatePhone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(15),
            ],
            onChanged: (_) => _validateRegisterForm(),
            prefixIcon: Container(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/flag.png',
                    width: 24,
                    height: 16,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 24,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: const Icon(
                          Icons.flag,
                          size: 12,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '(+60)',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Password field
          CustomTextField(
            labelText: 'Set Password',
            hintText: 'Set a strong password',
            controller: _registerPasswordController,
            obscureText: true,
            validator: Validators.validatePassword,
            onChanged: (_) => _validateRegisterForm(),
          ),

          const SizedBox(height: 24),

          // Vehicle information section
          const Text(
            'Vehicle Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),

          const SizedBox(height: 16),

          // Vehicle make and model row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vehicle Make',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE1E5E9)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: const Text(
                            'Select Make',
                            style: TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 16,
                            ),
                          ),
                          value: _selectedCarMake,
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedCarMake = newValue;
                              _selectedCarModel = null;
                            });
                            _validateRegisterForm();
                          },
                          items: _carMakes.map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                value,
                                style: const TextStyle(
                                  color: Color(0xFF1A1A1A),
                                  fontSize: 16,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vehicle Model',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: _selectedCarMake == null
                            ? const Color(0xFFF5F5F5)
                            : const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedCarMake == null
                              ? const Color(0xFFE5E5E5)
                              : const Color(0xFFE1E5E9),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: Text(
                            'Select Model',
                            style: TextStyle(
                              color: _selectedCarMake == null
                                  ? const Color(0xFFBBBBBB)
                                  : const Color(0xFF9CA3AF),
                              fontSize: 16,
                            ),
                          ),
                          value: _selectedCarModel,
                          onChanged: _selectedCarMake == null
                              ? null
                              : (String? newValue) {
                            setState(() {
                              _selectedCarModel = newValue;
                            });
                            _validateRegisterForm();
                          },
                          items: _selectedCarMake == null
                              ? []
                              : (_carModels[_selectedCarMake] ?? [])
                              .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                value,
                                style: const TextStyle(
                                  color: Color(0xFF1A1A1A),
                                  fontSize: 16,
                                ),
                              ),
                            );
                          })
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Vehicle plate number
          CustomTextField(
            labelText: 'Vehicle Plate Number',
            hintText: 'e.g., WMW 2475',
            controller: _plateNumberController,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9\s]')),
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Plate number is required';
              }
              if (value.trim().length < 4) {
                return 'Please enter a valid plate number';
              }
              return null;
            },
            onChanged: (_) => _validateRegisterForm(),
          ),

          const SizedBox(height: 40),

          // Register button
          Consumer<AuthViewModel>(
            builder: (context, viewModel, child) {
              return CustomButton(
                text: 'Register',
                onPressed: _handleRegister,
                isLoading: viewModel.isLoading,
                isEnabled: viewModel.isFormValid,
              );
            },
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}