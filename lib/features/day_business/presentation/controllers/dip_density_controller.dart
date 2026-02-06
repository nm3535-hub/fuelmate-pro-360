import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/fuel_tank_model.dart';
import '../../data/models/dip_data_model.dart';
import '../../data/services/dip_density_service.dart';

// --- State Class ---
class DipEntryState {
  final int tankId;
  final String tankName;
  final int productId;
  final String productName;
  final double capacity;
  
  // User Inputs
  String dipInput;
  String tempInput; // Celcius
  String densityInput; // Observed Density
  
  // Calculated Results
  double density15C;
  double vcf; // Volume Correction Factor
  double observedVolume;
  double correctedVolume;
  
  bool isDirty; // Has user entered data?

  DipEntryState({
    required this.tankId,
    required this.tankName,
    required this.productId,
    required this.productName,
    required this.capacity,
    this.dipInput = '',
    this.tempInput = '',
    this.densityInput = '',
    this.density15C = 0.0,
    this.vcf = 1.0,
    this.observedVolume = 0.0,
    this.correctedVolume = 0.0,
    this.isDirty = false,
  });

  DipEntryState copyWith({
    String? dipInput,
    String? tempInput,
    String? densityInput,
    double? density15C,
    double? vcf,
    double? observedVolume,
    double? correctedVolume,
    bool? isDirty,
  }) {
    return DipEntryState(
      tankId: tankId,
      tankName: tankName,
      productId: productId,
      productName: productName,
      capacity: capacity,
      dipInput: dipInput ?? this.dipInput,
      tempInput: tempInput ?? this.tempInput,
      densityInput: densityInput ?? this.densityInput,
      density15C: density15C ?? this.density15C,
      vcf: vcf ?? this.vcf,
      observedVolume: observedVolume ?? this.observedVolume,
      correctedVolume: correctedVolume ?? this.correctedVolume,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

// --- Controller ---
class DipDensityController extends StateNotifier<AsyncValue<List<DipEntryState>>> {
  final Ref ref;
  final DipDensityService _service = DipDensityService();

  DipDensityController(this.ref) : super(const AsyncValue.loading()) {
    _loadTanks();
  }

  Future<void> _loadTanks() async {
    try {
      final masterRepo = ref.read(masterRepositoryProvider);
      final tanks = await masterRepo.getTanks();
      final products = await masterRepo.getProducts(); // Need names

      // Map Tanks to Initial States
      final List<DipEntryState> initialStates = tanks.map((tank) {
        final product = products.firstWhere((p) => p.id == tank.productId, orElse: () => products.first);
        return DipEntryState(
          tankId: tank.id!,
          tankName: tank.name,
          productId: tank.productId,
          productName: product.name,
          capacity: tank.capacity,
        );
      }).toList();

      state = AsyncValue.data(initialStates);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // --- Logic for Calculations (ASTM 53B) ---
  void updateEntry(int tankId, {String? dip, String? temp, String? density}) {
    state.whenData((entries) {
      final index = entries.indexWhere((e) => e.tankId == tankId);
      if (index == -1) return;

      var entry = entries[index];
      
      // Update Inputs
      if (dip != null) entry = entry.copyWith(dipInput: dip, isDirty: true);
      if (temp != null) entry = entry.copyWith(tempInput: temp, isDirty: true);
      if (density != null) entry = entry.copyWith(densityInput: density, isDirty: true);

      // Perform Calculation
      final dDip = double.tryParse(entry.dipInput) ?? 0.0;
      final dTemp = double.tryParse(entry.tempInput) ?? 0.0;
      final dDensity = double.tryParse(entry.densityInput) ?? 0.0;

      // 1. Observed Volume (Placeholder Linear Calculation if Chart missing)
      // Since we don't have the Calibration Chart model yet, we assume linear for MVP or max capacity if full
      // Real implementation would look up: entry.observedVolume = await calibrationService.getVolume(tankId, dDip);
      // For now: Volume = (Dip / Height) * Capacity?? No, Dip is in mm. 
      // Let's assume Capacity is roughly correlated to Dip. 
      // HACK: For MVP display, we just use a generic factor or leave at 0 if no chart.
      // Better: Use Capacity * (Dip / 2000) assuming 2 meter tank height? 
      // Let's just use dip * 10 for now as dummy or 0 if dip is 0.
      double obsVol = 0.0;
      if (dDip > 0) {
         // Assuming tank height ~250cm (2500mm)?? This is purely estimation for UI testing.
         // Ideally: CalibrationService.calculate(tankId, dip)
         obsVol = (dDip * 5); // Dummy 5 liters per mm 
      }
      
      double rho15 = 0.0;
      double vcf = 1.0;
      double corrVol = 0.0;

      if (dDensity > 0 && dTemp > 0) {
        final result = _calculateASTM53B(dDensity, dTemp, entry.productName);
        rho15 = result.density15;
        vcf = result.vcf;
        corrVol = obsVol * vcf; // Corrected Volume
      } else {
        corrVol = obsVol;
      }

      final updatedEntry = entry.copyWith(
        observedVolume: double.parse(obsVol.toStringAsFixed(2)),
        density15C: double.parse(rho15.toStringAsFixed(1)),
        vcf: double.parse(vcf.toStringAsFixed(4)),
        correctedVolume: double.parse(corrVol.toStringAsFixed(2)),
      );

      // Update State List
      final newlist = [...entries];
      newlist[index] = updatedEntry;
      state = AsyncValue.data(newlist);
    });
  }

  ({double density15, double vcf}) _calculateASTM53B(double obsDensity, double temp, String productType) {
    // Note: Reused logic from dip_density_screen.dart reference
    
    // 1. Hydrometer Correction (Glass Expansion)
    double correctedObsDensity = obsDensity * (1 - 0.000023 * (temp - 15.0));

    // 2. Constants Selection
    double k0 = 0.0;
    double k1 = 0.0;

    // Simplified Product matching
    final pName = productType.toUpperCase();
    if (pName.contains('PETROL') || pName.contains('MS') || pName.contains('XP') || pName.contains('E20')) {
       k0 = 346.4228; k1 = 0.4388;
    } else if (pName.contains('DIESEL') || pName.contains('HSD')) {
       k0 = 186.9696; k1 = 0.4862;
    } else {
       // Fallback by range
       if (correctedObsDensity < 770) { k0 = 346.4228; k1 = 0.4388; } 
       else { k0 = 186.9696; k1 = 0.4862; }
    }

    // 3. Iteration
    double rho15 = correctedObsDensity;
    double vcf = 1.0;
    double deltaT = temp - 15.0;

    for (int i = 0; i < 5; i++) {
      double alpha = (k0 + (k1 * rho15)) / (rho15 * rho15);
      double power = -alpha * deltaT * (1.0 + (0.8 * alpha * deltaT));
      vcf = exp(power);
      rho15 = correctedObsDensity / vcf;
    }

    return (density15: rho15, vcf: vcf);
  }

  // --- Save Logic ---
  Future<bool> saveAllEntries(int userId) async {
    final currentState = state.value;
    if (currentState == null) return false;

    final validEntries = currentState.where((e) => e.isDirty && e.dipInput.isNotEmpty).toList();
    if (validEntries.isEmpty) return false;

    try {
      final now = DateTime.now();
      
      final dbModels = validEntries.map((e) {
        return DipDataModel(
          date: now,
          tankId: e.tankId,
          tankName: e.tankName,
          productId: e.productId,
          productName: e.productName,
          dipMm: double.parse(e.dipInput),
          tempC: double.parse(e.tempInput.isEmpty ? '0' : e.tempInput),
          densityObs: double.parse(e.densityInput.isEmpty ? '0' : e.densityInput),
          density15c: e.density15C, // Already calculated
          volumeObs: e.observedVolume,
          volumeCorrected: e.correctedVolume,
          createdBy: userId,
          createdAt: now,
        );
      }).toList();

      await _service.saveDipEntries(dbModels);
      
      // Reset isDirty? Or reload?
      // Reloading ensures UI shows fresh state or historical view
      // Ideally we might clear inputs, but for now we just return success
      return true;

    } catch (e) {
      // Handle error (maybe show snackbar via UI listener)
      return false;
    }
  }
}

final dipDensityControllerProvider = StateNotifierProvider<DipDensityController, AsyncValue<List<DipEntryState>>>((ref) {
  return DipDensityController(ref);
});
