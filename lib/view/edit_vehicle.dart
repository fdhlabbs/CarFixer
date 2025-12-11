import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:car_fixer/all.dart'; // imports Car, CarViewModel, AppColors, AppTextStyles, etc.

/// Car data (brand + models)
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
};

class EditVehiclePage extends StatefulWidget {
  const EditVehiclePage({super.key});

  @override
  State<EditVehiclePage> createState() => _EditVehiclePageState();
}

class _EditVehiclePageState extends State<EditVehiclePage> {
  final _plateController = TextEditingController();
  final _yearController = TextEditingController();

  String? _selectedMake;
  String? _selectedModel;

  @override
  void initState() {
    super.initState();
    final carVM = context.read<CarViewModel>();
    final userId = carVM.currentUserId;
    if (userId != null) {
      carVM.loadUserCars(userId);
    }
  }

  @override
  void dispose() {
    _plateController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _handleAddCar(CarViewModel carVM) async {
    final plate = _plateController.text.trim();
    final year = int.tryParse(_yearController.text.trim());

    if (plate.isEmpty || _selectedMake == null || _selectedModel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Plate, brand, and model are required")),
      );
      return;
    }

    final car = Car(
      carId: '', // repo/VM will handle custom ID
      plateNumber: plate,
      userId: carVM.currentUserId ?? '',
      brand: _selectedMake!,
      model: _selectedModel!,
      year: year,
      color: null,
      isDefault: false,
    );

    await carVM.createCarFromCarList(car);

    // Clear form + close keyboard
    _plateController.clear();
    _yearController.clear();
    setState(() {
      _selectedMake = null;
      _selectedModel = null;
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CarViewModel>(
      builder: (context, carVM, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text("Car List", style: AppTextStyles.h2),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
          ),
          body: carVM.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (carVM.hasCars) _buildCarCarousel(carVM),
                const SizedBox(height: 32),
                _buildAddCarForm(carVM),
              ],
            ),
          ),
          bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
        );
      },
    );
  }


  Widget _buildCarCarousel(CarViewModel carVM) {
    return SizedBox(
      height: 220,
      child: PageView.builder(
        itemCount: carVM.userCars.length,
        itemBuilder: (context, index) {
          final car = carVM.userCars[index];

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              image: const DecorationImage(
                image: AssetImage('assets/images/carCard2.png'),
                fit: BoxFit.cover,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                // Plate banner
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_car, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          car.plateNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Brand + Model
                Positioned(
                  top: 60,
                  left: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(car.brand,
                          style: AppTextStyles.subheading.copyWith(color: Colors.white)),
                      Text(car.model,
                          style: AppTextStyles.body.copyWith(color: Colors.white70)),
                      if (car.isDefault)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            "DEFAULT",
                            style: TextStyle(
                              color: Colors.lightGreenAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Actions
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => carVM.setAsDefaultCar(car),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Colors.white30),
                                right: BorderSide(color: Colors.white30),
                              ),
                            ),
                            child: Text(
                              "SET AS DEFAULT",
                              style: AppTextStyles.body.copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => carVM.deleteCar(car.carId),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Colors.white30),
                              ),
                            ),
                            child: Text(
                              "DELETE",
                              style: AppTextStyles.body.copyWith(color: AppColors.accent),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddCarForm(CarViewModel carVM) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Add Car", style: AppTextStyles.heading),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          color: AppColors.card,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Column(
              children: [
                // Plate input
                TextField(
                  controller: _plateController,
                  decoration: const InputDecoration(
                    labelText: "Car Plate Number",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // Brand dropdown
                DropdownButtonFormField<String>(
                  value: _selectedMake,
                  decoration: const InputDecoration(
                    labelText: "Brand",
                    border: OutlineInputBorder(),
                  ),
                  items: _carMakes
                      .map<DropdownMenuItem<String>>(
                        (make) => DropdownMenuItem<String>(
                      value: make,
                      child: Text(make),
                    ),
                  )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedMake = val;
                      _selectedModel = null; // reset model
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Model dropdown
                DropdownButtonFormField<String>(
                  value: _selectedModel,
                  decoration: const InputDecoration(
                    labelText: "Model",
                    border: OutlineInputBorder(),
                  ),
                  items: (_selectedMake != null
                      ? (_carModels[_selectedMake] ?? [])
                      : [])
                      .map<DropdownMenuItem<String>>(
                        (m) => DropdownMenuItem<String>(
                      value: m,
                      child: Text(m),
                    ),
                  )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedModel = val;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Year input
                TextField(
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: "Year (optional)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: carVM.isLoading ? null : () => _handleAddCar(carVM),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: carVM.isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text("Save Car"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
