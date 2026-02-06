import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../master/presentation/controllers/employee_controller.dart';
import '../controllers/day_business_controller.dart';
import '../controllers/sales_entry_controller.dart';

class DayEntryScreen extends ConsumerStatefulWidget {
  const DayEntryScreen({super.key});

  @override
  ConsumerState<DayEntryScreen> createState() => _DayEntryScreenState();
}

class _DayEntryScreenState extends ConsumerState<DayEntryScreen> {
  bool _isLoading = true;
  List<SaleRowState> _rows = [];
  List<EmployeeModel> _activeDsms = [];
  double _totalQty = 0;
  double _totalAmount = 0;

  @override
  void initState() {
    super.initState();
    // Defer initialization to after build to access ref
    Future.microtask(_init);
  }

  Future<void> _init() async {
    try {
      // 1. Fetch Master Data
      final masterRepo = ref.read(masterRepositoryProvider);
      final nozzles = await masterRepo.getNozzlesByStatus(true); // Active only
      final products = await masterRepo.getProducts();
      final employees = await ref.read(employeeListProvider.future);
      
      // Filter Active DSMs
      _activeDsms = employees.where((e) => e.isActive && (e.role == 'DSM' || e.role == 'Operator')).toList();

      // 2. Fetch Opening Readings
      final readingRepo = ref.read(nozzleReadingRepositoryProvider);
      final List<SaleRowState> tempRows = [];

      for (var n in nozzles) {
         // Find product
         NozzleModel nozzle = n;
         ProductModel? product;
         
         // Logic to find product (Nozzle -> Tank -> Product)
         // Assuming we can get it via nozzle's product_id (if consistent) strictly: 
         // If `products` list is small, we can find efficiently.
         // Wait, DatabaseHelper update added `product_id` to nozzle? 
         // Let's assume finding via tank logic or direct if available.
         // fallback: fetch tanks
         if (product == null) {
              final tanks = await masterRepo.getTanks();
              try {
                final tank = tanks.firstWhere((t) => t.id == nozzle.tankId);
                product = products.firstWhere((p) => p.id == tank.productId);
              } catch (_) {}
         }
         
         if (product == null) continue; // Skip if config broken

         // Fetch Last Closing
         double opening = nozzle.currentReading;
         final lastClosing = await readingRepo.getLastClosingReading(nozzle.id!, DateTime.now());
         if (lastClosing != null) {
            opening = lastClosing;
         }

         tempRows.add(SaleRowState(
           nozzle: nozzle,
           product: product,
           opening: opening,
         ));
      }

      if (mounted) {
        setState(() {
          _rows = tempRows;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error loading: $e")));
    }
  }

  void _calculateTotals() {
    double q = 0;
    double a = 0;
    for (var r in _rows) {
      q += r.netSale;
      a += r.amount;
    }
    setState(() {
      _totalQty = q;
      _totalAmount = a;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch logic
    ref.listen(salesEntryControllerProvider, (prev, next) {
       if (next is AsyncData) {
          if (prev is AsyncLoading) {
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All Sales Saved Successfully!"), backgroundColor: Colors.green));
             Navigator.pop(context);
          }
       } else if (next is AsyncError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${next.error}"), backgroundColor: Colors.red));
       }
    });

    final isSaving = ref.watch(salesEntryControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text("Daily Sales Entry")),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _rows.isEmpty 
              ? const Center(child: Text("No Active Nozzles Found"))
              : Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      color: Colors.blue.shade50,
                      child: const Row(
                        children: [
                          Expanded(flex: 3, child: Text("Nozzle / Product", style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text("Opening", style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text("Closing", style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text("Test", style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text("Net Sale", style: TextStyle(fontWeight: FontWeight.bold))),
                          Expanded(flex: 3, child: Text("DSM", style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ),
                    
                    // List
                    Expanded(
                      child: ListView.separated(
                        itemCount: _rows.length,
                        separatorBuilder: (c, i) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final row = _rows[index];
                          return Container(
                            color: index % 2 == 0 ? Colors.white : Colors.grey.shade50,
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                            child: Row(
                              children: [
                                // Nozzle Info
                                Expanded(flex: 3, child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(row.nozzle.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(row.product.name, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                    Text("₹${row.product.currentPrice}", style: const TextStyle(fontSize: 10, color: Colors.green)),
                                  ],
                                )),
                                
                                // Opening
                                Expanded(flex: 2, child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(row.opening.toStringAsFixed(2)),
                                    if (row.isManualOpening) 
                                      const Text("Overridden", style: TextStyle(fontSize: 9, color: Colors.red)),
                                  ],
                                )),
                                
                                // Closing Input
                                Expanded(flex: 2, child: _buildSmallInput(
                                  row.closingCtrl, 
                                  (val) {
                                     row.closing = double.tryParse(val) ?? 0;
                                     _calculateTotals();
                                     setState((){});
                                  }
                                )),
                                const SizedBox(width: 8),

                                // Test Input
                                Expanded(flex: 2, child: _buildSmallInput(
                                  row.testCtrl, 
                                  (val) {
                                     row.test = double.tryParse(val) ?? 0;
                                     _calculateTotals();
                                     setState((){});
                                  }
                                )),
                                
                                // Net Sale / Actions
                                Expanded(flex: 2, child: Column(
                                  children: [
                                    Text(row.netSale.toStringAsFixed(2), style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: row.netSale < 0 ? Colors.red : Colors.black
                                    )),
                                    if (row.netSale == 0) // Show Copy button if 0 (helper)
                                       InkWell(
                                         onTap: () {
                                           row.closingCtrl.text = row.opening.toString();
                                           row.closing = row.opening;
                                           row.testCtrl.text = "0";
                                           row.test = 0;
                                           _calculateTotals();
                                           setState((){});
                                         },
                                         child: Container(
                                            margin: const EdgeInsets.only(top: 4),
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                                            child: const Text("COPY OPEN", style: TextStyle(fontSize: 9, color: Colors.blue)),
                                         ),
                                       )
                                  ],
                                )),

                                // DSM Dropdown
                                Expanded(flex: 3, child: DropdownButtonHideUnderline(
                                  child: DropdownButton<EmployeeModel>(
                                    isExpanded: true,
                                    value: row.selectedDsm,
                                    hint: const Text("Select", style: TextStyle(fontSize: 11)),
                                    items: _activeDsms.map((e) => DropdownMenuItem(
                                      value: e, 
                                      child: Text(e.name, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)
                                    )).toList(),
                                    onChanged: (val) {
                                      setState(() => row.selectedDsm = val);
                                    },
                                  ),
                                )),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // Footer
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))]
                      ),
                      child: SafeArea(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Total Vol: ${_totalQty.toStringAsFixed(2)} Ltr", style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text("Total Amount: ₹${_totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1F3C88))),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1F3C88),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14)
                                ),
                                onPressed: isSaving ? null : _saveAll,
                                child: isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text("SAVE ALL READINGS"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildSmallInput(TextEditingController ctrl, Function(String) onChanged) {
    return SizedBox(
      height: 36,
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 13),
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          border: OutlineInputBorder(),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _saveAll() async {
    // 1. Validate
    final shiftState = ref.read(currentShiftProvider);
    if (!shiftState.hasValue || shiftState.value == null || shiftState.value!.status != 'Open') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No Open Shift!")));
      return;
    }

    final List<Map<String, dynamic>> data = [];
    
    for (var row in _rows) {
       // Allow 0 sales, but simple validation
       if (row.closing < row.opening) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${row.nozzle.name} Closing < Opening")));
         return;
       }
       
       if (row.netSale > 0 && row.selectedDsm == null) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: DSM Required for ${row.nozzle.name}")));
         return;
       }

       data.add({
         'nozzle': row.nozzle,
         'product': row.product,
         'start': row.opening,
         'end': row.closing,
         'test': row.test,
         'employeeId': row.selectedDsm?.id,
         'isManual': row.isManualOpening,
         'manualReason': row.manualReason,
       });
    }

    // 2. Submit
    await ref.read(salesEntryControllerProvider.notifier).saveBulk(
      shiftId: shiftState.value!.id!,
      entries: data,
    );
  }
}

class SaleRowState {
  final NozzleModel nozzle;
  final ProductModel product;
  final double opening;
  
  // State
  double closing = 0;
  double test = 0;
  EmployeeModel? selectedDsm;
  
  // Input Controllers
  late TextEditingController closingCtrl;
  late TextEditingController testCtrl;
  
  // Manual Override Tracking
  bool isManualOpening = false;
  String? manualReason;

  SaleRowState({required this.nozzle, required this.product, required this.opening}) {
    closingCtrl = TextEditingController(); // Start empty to force entry? Or preset? Prompt implies "Closing (input)"
    testCtrl = TextEditingController(text: "0");
  }

  double get netSale => (closing - opening) - test;
  double get amount => netSale * product.currentPrice;
}
