import 'package:car_fixer/view/service_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/car.dart';
import '../model/workshop.dart';
import '../utils/app_color.dart';
import '../utils/progress_step.dart';
import '../utils/workshop_card.dart';
import '../view_model/service_view_model.dart';
import '../view_model/workshop_view_model.dart';
import '../widgets/end_of_list.dart';

class WorkshopListPage extends StatefulWidget {
  final Car selectedCar;

  const WorkshopListPage({super.key, required this.selectedCar});

  @override
  State<WorkshopListPage> createState() => _WorkshopListPageState();
}

class _WorkshopListPageState extends State<WorkshopListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkshopViewModel>().loadAllWorkshops();
    });
  }

  void _navigateToServiceList(Workshop workshop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => ChangeNotifierProvider(
              create: (context) => ServiceViewModel(),
              child: ServiceListPage(
                workshop: workshop,
                car: widget.selectedCar, // Pass the selected car from Dashboard
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // SliverAppBar with car information
          SliverAppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            pinned: true,
            floating: true,
            title: const Text(
              'Select Workshop',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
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
                      widget.selectedCar.plateNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Progress indicator
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const ProgressStep(
                    icon: Icons.home_repair_service,
                    isActive: true,
                    isCompleted: false,
                  ),
                  Expanded(
                    child: Container(height: 3, color: Colors.grey[300]!),
                  ),
                  const ProgressStep(
                    icon: Icons.build,
                    isActive: false,
                    isCompleted: false,
                  ),
                  Expanded(
                    child: Container(height: 3, color: Colors.grey[300]!),
                  ),
                  const ProgressStep(
                    icon: Icons.access_time,
                    isActive: false,
                    isCompleted: false,
                  ),
                  Expanded(
                    child: Container(height: 3, color: Colors.grey[300]!),
                  ),
                  const ProgressStep(
                    icon: Icons.description,
                    isActive: false,
                    isCompleted: false,
                  ),
                ],
              ),
            ),
          ),

          // Selected Car Information Section
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.directions_car,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${widget.selectedCar.brand} ${widget.selectedCar.model}",
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Plate: ${widget.selectedCar.plateNumber}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'SELECTED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Workshop list
          SliverPadding(
            padding: const EdgeInsets.only(left: 12, right: 12),
            sliver: Consumer<WorkshopViewModel>(
              builder: (_, vm, __) {
                if (vm.isLoading) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (vm.hasError) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${vm.errorMessage}',
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              context
                                  .read<WorkshopViewModel>()
                                  .loadAllWorkshops();
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final List<Workshop> items = vm.workshops;
                if (items.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No workshops found',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Try refreshing or check back later',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == items.length) return const EndOfList();
                      final w = items[index];
                      return InkWell(
                        splashColor: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _navigateToServiceList(w),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Stack(children: [WorkshopCard(workshop: w)]),
                        ),
                      );
                    },
                    childCount: items.length + 1, // +1 for footer
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
