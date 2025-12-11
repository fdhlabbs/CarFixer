import 'package:car_fixer/view/service_list.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/car.dart';
import '../model/workshop.dart';
import '../utils/app_color.dart';
import '../utils/cus_bottom_nav.dart';
import '../utils/notification_badge_widget.dart';
import '../utils/text_style.dart';
import '../utils/workshop_card.dart';
import '../view_model/auth_view_model.dart';
import '../view_model/car_view_model.dart';
import '../view_model/notification_view_model.dart';
import '../view_model/service_view_model.dart';
import '../widgets/end_of_list.dart';
import '../view/workshop_list_page.dart';
import '../view_model/workshop_view_model.dart';
import 'edit_vehicle.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  final PageController _carPageController = PageController();
  int _currentCarIndex = 0;
  bool _showSetDefaultButton = false;

  late final AnimationController _fadeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _fadeAnimation = CurvedAnimation(
    parent: _fadeController,
    curve: Curves.easeInOut,
  );

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
      _initializeNotifications();
    });
    _fadeController.forward();
  }

  Future<void> _initializeNotifications() async {
    if (currentUserId != null) {
      print(currentUserId);
      final notificationViewModel = context.read<NotificationViewModel>();
      await notificationViewModel.initializeForUser(currentUserId!);
    }
  }

  Future<void> _loadInitialData() async {
    final carViewModel = context.read<CarViewModel>();
    final workshopViewModel = context.read<WorkshopViewModel>();

    // Set initial car index to default car
    if (carViewModel.hasCars) {
      _currentCarIndex = 0;
      if (_carPageController.hasClients) {
        _carPageController.jumpToPage(0);
      }
    }

    // Load top workshops
    if (!workshopViewModel.isLoading) {
      workshopViewModel.loadTopRatedWorkshops(limit: 5);
    }
  }

  @override
  void dispose() {
    _carPageController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onCarPageChanged(int index) {
    setState(() {
      _currentCarIndex = index;
      final carViewModel = context.read<CarViewModel>();
      if (carViewModel.userCars.isNotEmpty) {
        final currentCar = carViewModel.userCars[index];
        _showSetDefaultButton = !currentCar.isDefault;
      }
    });
    _fadeController
      ..reset()
      ..forward();
  }

  Future<void> _setAsDefaultCar() async {
    final carViewModel = context.read<CarViewModel>();
    if (carViewModel.userCars.isNotEmpty) {
      final selectedCar = carViewModel.userCars[_currentCarIndex];
      final success = await carViewModel.setAsDefaultCar(selectedCar);

      if (success) {
        setState(() {
          _showSetDefaultButton = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    '${selectedCar.brand} ${selectedCar.model} set as default',
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  void _navigateToServiceList(Workshop workshop) {
    final carViewModel = context.read<CarViewModel>();
    if (carViewModel.userCars.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => ChangeNotifierProvider(
                create: (context) => ServiceViewModel(),
                child: ServiceListPage(
                  workshop: workshop,
                  car: carViewModel.defaultCar!,
                ),
              ),
        ),
      );
    }
  }

  void _navigateToWorkshopList() {
    final carViewModel = context.read<CarViewModel>();
    if (carViewModel.userCars.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (_) => WorkshopListPage(
                  selectedCar: carViewModel.defaultCar!
              ),
        ),
      );
    }
  }

  void _navigateToAddCar() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => EditVehiclePage(),
      ),
    );
  }

  Widget _buildCarCard(Car car, bool isCurrentlySelected) {
    const double cardHeight = 190;
    final bool isDefault = car.isDefault;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: cardHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              // Background image
              Positioned.fill(
                child: Image.asset(
                  'assets/images/carCard.png',
                  fit: BoxFit.cover,
                ),
              ),

              // Default car indicator (top-left)
              if (isDefault)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text(
                          'DEFAULT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Edit icon (top-right)
              Positioned(
                top: 20,
                right: 30,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditVehiclePage(), // replace with your screen widget
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                  ),
                ),
              ),

              // Car name
              Positioned(
                top: 10,
                left: 16,
                right: 16,
                child: Center(
                  child: Text(
                    '${car.brand} ${car.model}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      shadows: [
                        Shadow(
                          blurRadius: 4,
                          color: Colors.black26,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Plate chip
              Positioned(
                top: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827).withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.directions_car,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          car.plateNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 25,
                child: _buildSetDefaultButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int totalCars) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalCars, (index) {
        final bool selected = _currentCarIndex == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: selected ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color:
                selected
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildSetDefaultButton() {
    return AnimatedOpacity(
      opacity: _showSetDefaultButton ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Center(
        child: ElevatedButton(
          onPressed: _showSetDefaultButton ? _setAsDefaultCar : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Set as Default',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoCarsState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.directions_car_outlined, size: 80, color: Colors.grey),
        const SizedBox(height: 16),
        const Text(
          'No vehicles found',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Please add a vehicle before making an appointment',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _navigateToAddCar,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Add Vehicle',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Simple (flat) app bar row
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: false,
            automaticallyImplyLeading: false,
            toolbarHeight: 56,
            centerTitle: true,
            title: SizedBox(
              height: 35,
              child: Image.asset(
                "assets/images/carFixer_logo.png",
                fit: BoxFit.contain,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (currentUserId != null)
                          NotificationBadgeWidget(
                            userId: currentUserId!,
                            iconSize: 35,
                            iconColor: AppColors.textPrimary,
                          )
                        else
                          Icon(
                            Icons.notifications_outlined,
                            size: 35,
                            color: AppColors.textPrimary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(right: 16.0),
                child: IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    final authViewModel = Provider.of<AuthViewModel>(
                      context,
                      listen: false,
                    );
                    await authViewModel.logout();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed('/login');
                    }
                  },
                ),
              ),
            ],
          ),

          // Everything else goes into a single sliver
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Consumer<CarViewModel>(
                builder: (context, carViewModel, child) {
                  if (carViewModel.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 100),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (carViewModel.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 100,
                        horizontal: 16,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Error: ${carViewModel.errorMessage}',
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed:
                                () => carViewModel.loadUserCars(currentUserId!),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (carViewModel.hasNoCars) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 100,
                        horizontal: 16,
                      ),
                      child: _buildNoCarsState(),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Car selection header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select Your Vehicle',
                              style: AppTextStyles.subheading.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Choose the vehicle for service booking',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Car carousel
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: SizedBox(
                          height: 200,
                          child: PageView.builder(
                            controller: _carPageController,
                            onPageChanged: _onCarPageChanged,
                            itemCount: carViewModel.userCars.length,
                            itemBuilder:
                                (context, i) => _buildCarCard(
                                  carViewModel.userCars[i],
                                  i == _currentCarIndex,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      _buildPageIndicator(carViewModel.userCars.length),
                      const SizedBox(height: 16),

                      // Section header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Top 5 Rated Workshop',
                              style: AppTextStyles.subheading,
                            ),
                            TextButton(
                              onPressed:
                                  carViewModel.canMakeAppointment()
                                      ? _navigateToWorkshopList
                                      : null,
                              child: const Text('See All'),
                            ),
                          ],
                        ),
                      ),

                      // Workshops list (no nested scrolling)
                      Consumer<WorkshopViewModel>(
                        builder: (_, vm, __) {
                          if (vm.isLoading) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (vm.hasError) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text(
                                  'Error: ${vm.errorMessage}',
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            );
                          }

                          final List<Workshop> items = vm.topRatedWorkshops;
                          if (items.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: Text('No workshops found.')),
                            );
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Column(
                              children: [
                                // Render cards (no ListView to avoid nested scroll)
                                ...items.map(
                                  (w) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: InkWell(
                                      splashColor: AppColors.primary
                                          .withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                      onTap:
                                          carViewModel.canMakeAppointment()
                                              ? () => _navigateToServiceList(w)
                                              : null,
                                      child: WorkshopCard(workshop: w),
                                    ),
                                  ),
                                ),
                                const EndOfList(),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: Consumer<CarViewModel>(
        builder: (context, carViewModel, child) {
          return FloatingActionButton(
            backgroundColor:
                carViewModel.canMakeAppointment()
                    ? AppColors.primary
                    : Colors.grey,
            onPressed:
                carViewModel.canMakeAppointment()
                    ? _navigateToWorkshopList
                    : null,
            child: const Icon(Icons.search, color: Colors.white),
          );
        },
      ),

      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }
}
