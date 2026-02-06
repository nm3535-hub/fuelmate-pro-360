import '../../data/day_business_repository.dart';
import '../../../master/data/master_repository.dart';

class StockLogic {
  final MasterRepository _masterRepo;
  final DayBusinessRepository _dayRepo;

  StockLogic(this._masterRepo, this._dayRepo);

  Future<Map<int, double>> calculateExpectedStock(int shiftId) async {
    // 1. Get All Tanks
    final tanks = await _masterRepo.getTanks();
    final Map<int, double> expectedStocks = {};

    // 2. Get Sales for this Shift (Nozzle Sales)
    final sales = await _dayRepo.getSalesByShift(shiftId);
    
    // 3. TODO: Get Purchases (Inward) for this Shift
    // final purchases = await _dayRepo.getPurchasesByShift(shiftId);

    for (var tank in tanks) {
      // Note: tank.currentStock is the live stock
      // For MVP, if we assume tank.currentStock is updated continuously, we are fine.
      // But 'Expected' means: Opening (Morning) + Purchase - Sales (Today).
      
      // Let's assume tank.currentStock IS the live stock for now as we don't have separate 'Opening' table yet.
      // Wait, if we use live stock, then Expected == Current. 
      // Correct Logic: 
      // We need a snapshot of stock at Shift Start.
      // For MVP: We will calculate 'Deduction' from Sales and subtract from 'Known Opening'.
      // If we don't have 'Known Opening', we can't verify.
      
      // ALTERNATIVE MVP LOGIC:
      // Show 'Total Sold' vs 'Dip Reading Difference'.
      
      // Let's return Total Sold per Tank for verification.
      
      double totalSoldFromTank = 0;
      
      // Find nozzles attached to this tank
      final allNozzles = await _masterRepo.getAllNozzles();
      final nozzles = allNozzles.where((n) => n.tankId == tank.id).toList();
      final nozzleIds = nozzles.map((n) => n.id).toSet();
      
      for (var sale in sales) {
        if (nozzleIds.contains(sale.nozzleId)) {
          totalSoldFromTank += (sale.endReading - sale.startReading - sale.testQty);
        }
      }
      
      expectedStocks[tank.id!] = totalSoldFromTank; // Returning 'Sold Qty' for now to verify against Dip
    }

    return expectedStocks;
  }
}
