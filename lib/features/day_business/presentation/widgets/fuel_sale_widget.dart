import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/nozzle_model.dart';
import '../../../../data/models/employee_model.dart';
import '../../../../data/models/shift_model.dart';
import '../../../../data/models/product_model.dart';
import '../../data/sales_repository.dart'; 
import '../controllers/sales_controller.dart';
import '../../../master/data/master_repository.dart';

class FuelSaleWidget extends ConsumerStatefulWidget {
  const FuelSaleWidget({super.key});

  @override
  ConsumerState<FuelSaleWidget> createState() => _FuelSaleWidgetState();
}

class FuelRowData {
  final int? id; 
  final NozzleModel nozzle;
  final ProductModel product;
  final TextEditingController closingCtrl;
  final TextEditingController testCtrl;
  int? employeeId;
  bool isEditable; 

  FuelRowData({
    this.id,
    required this.nozzle,
    required this.product,
    int? defaultEmployeeId,
    double? savedClosing,
    double? savedTest,
    this.isEditable = true,
  })  : closingCtrl = TextEditingController(text: savedClosing?.toStringAsFixed(2)),
        testCtrl = TextEditingController(text: savedTest?.toStringAsFixed(2) ?? "0"),
        employeeId = defaultEmployeeId;

  double get closing => double.tryParse(closingCtrl.text) ?? 0;
  double get test => double.tryParse(testCtrl.text) ?? 0;
  double get opening => nozzle.lastClosingReading;
  double get netSale => (closing - opening) - test;
  double get amount => netSale > 0 ? netSale * product.currentPrice : 0;
  bool get isValid => closing >= opening && netSale >= 0 && employeeId != null;

  void dispose() {
    closingCtrl.dispose();
    testCtrl.dispose();
  }
}

enum FuelSaleUIState { blocked, loading, ready }

class _FuelSaleWidgetState extends ConsumerState<FuelSaleWidget> {
  // Top Entry State
  FuelSaleUIState _uiState = FuelSaleUIState.loading; // Explicit State Machine
  DateTime _entryDate = DateTime.now();
  int? _entryShiftId;
  List<FuelRowData> _entryRows = [];
  bool _isEntrySavedMode = false;
  ShiftModel? _currentOpenShift; 


  // Bottom History State
  bool _isLoadingHistory = false;
  List<FuelSaleDTO> _historySales = [];
  DateTime _historyDateFrom = DateTime.now();
  DateTime _historyDateTo = DateTime.now();
  int? _filterShiftId;
  int? _filterProductId;
  final TextEditingController _dsmSearchCtrl = TextEditingController();

  // Common Data
  List<EmployeeModel> _employees = [];
  List<ProductModel> _products = [];
  List<NozzleModel> _nozzles = [];
  List<ShiftModel> _availableShifts = []; // Could be fetched via repository if needed

  @override
  void initState() {
    super.initState();
    _initialLoad();
  }

  Future<void> _initialLoad() async {
    setState(() => _uiState = FuelSaleUIState.loading);
    try {
      // Load Masters
      _employees = await ref.read(masterRepositoryProvider).getEmployees();
      _products = await ref.read(masterRepositoryProvider).getProducts();
      final shift = await ref.read(openShiftProvider.future);
      _currentOpenShift = shift;
      if (shift != null) {
        _entryShiftId = shift.id;
        _entryDate = shift.date;
      }
      
      // Load History Initially
      await _loadHistory();

      // We don't automatically load entry form here to avoid blocking UI immediately. 
      // User must check "Load / Start Entry".
      // But we can set state to READY (empty) so header shows.
      setState(() => _uiState = FuelSaleUIState.ready); 
      
    } catch (e) {
      if(mounted) setState(() => _uiState = FuelSaleUIState.ready);
    }
  }
  
  // --- ENTRY SECTION LOGIC ---
  Future<void> _loadEntryForm() async {
    if (_entryShiftId == null) return;
    
    // TRANSITION: LOADING
    setState(() => _uiState = FuelSaleUIState.loading);
    
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_entryDate);
      
      // 1. ONE-TIME PRICE CHECK (No Watch)
      ref.invalidate(dailyPriceCheckProvider(dateStr)); // Invalidate cache
      final hasPrices = await ref.read(dailyPriceCheckProvider(dateStr).future);
      
      if (!hasPrices) {
        // TRANSITION: BLOCKED
        if (mounted) setState(() => _uiState = FuelSaleUIState.blocked);
        return;
      }

      // 2. LOAD DATA (If not blocked)
      final savedSales = await ref.read(salesControllerProvider.notifier).getSalesForShift(_entryShiftId!);
      _isEntrySavedMode = savedSales.isNotEmpty;
      
      _nozzles = await ref.read(activeNozzlesProvider.future);
      
      _entryRows.clear();
      // ... (Row building logic remains same, just ensuring correct state end) ...
      if (_isEntrySavedMode) {
           for (var sale in savedSales) {
             final nozzle = _nozzles.firstWhere((n) => n.id == sale.nozzleId, orElse: () => NozzleModel(id: sale.nozzleId, name: 'Unknown', mpdId: 0, productId: sale.productId, currentReading: 0));
             
             final dailyPrice = await ref.read(salesControllerProvider.notifier).getDailyPrice(sale.productId, dateStr);
             final product = _products.firstWhere((p) => p.id == sale.productId, orElse: () => ProductModel(id: 0, name: 'Unknown', type: 'Fuel', currentPrice: 0));
             final effectiveProduct = dailyPrice != null ? product.copyWith(currentPrice: dailyPrice) : product;
 
             _entryRows.add(FuelRowData(
               id: sale.id,
               nozzle: nozzle.copyWith(lastClosingReading: sale.startReading),
               product: effectiveProduct,
               savedClosing: sale.endReading,
               savedTest: sale.testQty,
               defaultEmployeeId: sale.employeeId,
               isEditable: false,
             ));
           }
      } else {
           for (var nozzle in _nozzles) {
             final product = _products.firstWhere((p) => p.id == nozzle.productId, orElse: () => ProductModel(id: 0, name: 'Unknown', type: 'Fuel', currentPrice: 0));
             
             final dailyPrice = await ref.read(salesControllerProvider.notifier).getDailyPrice(product.id!, dateStr);
             final effectiveProduct = dailyPrice != null ? product.copyWith(currentPrice: dailyPrice) : product;

             _entryRows.add(FuelRowData(
               nozzle: nozzle,
               product: effectiveProduct,
               isEditable: true,
             ));
           }
      }
      
      // TRANSITION: READY
      if (mounted) setState(() => _uiState = FuelSaleUIState.ready);
      
    } catch (e) {
      if(mounted) setState(() => _uiState = FuelSaleUIState.ready); // Fallback to avoid infinite load, maybe show error
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error loading entry: $e")));
    }
  }

  // --- HISTORY SECTION LOGIC ---
  Future<void> _loadHistory() async {
    setState(() => _isLoadingHistory = true);
    try {
      // Resolve DSM search text to IDs
      List<int>? employeeIds;
      if (_dsmSearchCtrl.text.isNotEmpty) {
        employeeIds = _employees
            .where((e) => e.name.toLowerCase().contains(_dsmSearchCtrl.text.toLowerCase()))
            .map((e) => e.id!)
            .toList();
        if (employeeIds.isEmpty) employeeIds = [-1]; // Force no results if name not found
      }

      _historySales = await ref.read(salesControllerProvider.notifier).getFilteredSales(
        startDate: DateFormat('yyyy-MM-dd').format(_historyDateFrom),
        endDate: DateFormat('yyyy-MM-dd').format(_historyDateTo),
        shiftId: _filterShiftId,
        productId: _filterProductId,
        employeeIds: employeeIds,
      );
      setState(() => _isLoadingHistory = false);
    } catch (e) {
      if(mounted) setState(() => _isLoadingHistory = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left/Main Panel
          Expanded(
            child: Column(
              children: [
                // 1. ACTIVE SHIFT ENTRY (Top)
                Expanded(
                  flex: 3,
                  child: Card(
                    margin: const EdgeInsets.all(8),
                    elevation: 2,
                    child: Column(
                      children: [
                        _buildEntryHeader(),
                        Expanded(child: _buildEntryTable()),
                        if (!_isEntrySavedMode && _entryRows.isNotEmpty) _buildEntryFooter(),
                      ],
                    ),
                  ),
                ),
                
                // 2. SAVED SALES HISTORY (Bottom)
                Expanded(
                  flex: 2,
                  child: Card(
                    margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    elevation: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHistoryHeader(),
                        _buildHistoryFilters(),
                        Expanded(child: _buildHistoryList()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- ENTRY WIDGETS ---
  Widget _buildEntryHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: const BorderRadius.vertical(top: Radius.circular(8))),
      child: Row(
        children: [
          const Icon(Icons.edit_note, color: Colors.blue),
          const SizedBox(width: 8),
          const Text("Active Shift Entry", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
          const Spacer(),
          // Date Picker
          TextButton.icon(
            icon: const Icon(Icons.calendar_today, size: 16),
            label: Text(DateFormat('EEEE, dd-MMM-yyyy').format(_entryDate)),
            onPressed: () async {
              final d = await showDatePicker(context: context, initialDate: _entryDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
              if (d != null) setState(() => _entryDate = d);
            },
          ),
          const SizedBox(width: 16),
          // Shift Dropdown (Mocking shifts for now, ideally fetch from DB based on date)
          DropdownButton<int>(
            value: _entryShiftId,
            hint: const Text("Select Shift"),
            items: [
              if (_currentOpenShift != null) 
                 DropdownMenuItem(value: _currentOpenShift!.id, child: Text("Shift #${_currentOpenShift!.id} (Open)")),
              // Can add logic to show closed shifts too if needed for view
            ],
            onChanged: (val) {
              setState(() => _entryShiftId = val);
              // Auto-load on selection? Or separate button?
              // User said: "Start New Shift Entry" button.
            },
          ),
          const SizedBox(width: 16),
          ElevatedButton(
             onPressed: _loadEntryForm,
             child: const Text("Load / Start Entry"),
          )
        ],
      ),
    );
  }

  Widget _buildEntryTable() {
    switch (_uiState) {
      case FuelSaleUIState.loading:
        return const Center(child: CircularProgressIndicator());
      
      case FuelSaleUIState.blocked:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text("Daily Price Not Updated for ${DateFormat('dd-MMM-yyyy').format(_entryDate)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
              const SizedBox(height: 8),
              const Text("You must update today's fuel prices before entering sales.", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.price_change),
                label: const Text("UPDATE PRICES NOW"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                onPressed: () {
                   Navigator.pushNamed(context, '/daily_price_update').then((_) {
                     // On return, just re-load entry. It will re-check prices.
                     _loadEntryForm();
                   });
                },
              )
            ],
          ),
        );
        
      case FuelSaleUIState.ready:
      default:
        if (_entryRows.isEmpty) return const Center(child: Text("Select Shift & Load to Enter Sales"));

        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
              columnSpacing: 20,
              horizontalMargin: 20,
              dataRowMinHeight: 40,
              dataRowMaxHeight: 50,
              columns: [
                const DataColumn(label: Text("Nozzle", style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text("Product", style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text("Opening", style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                const DataColumn(label: Text("Closing", style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                const DataColumn(label: Text("Test", style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                const DataColumn(label: Text("Sale", style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                const DataColumn(label: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                const DataColumn(label: Text("DSM / Attendant", style: TextStyle(fontWeight: FontWeight.bold))),
                if (_isEntrySavedMode) const DataColumn(label: Text("Action")),
              ],
              rows: _entryRows.map((row) => _buildEntryRow(row)).toList(),
            ),
          ),
        );
    }
  }

  DataRow _buildEntryRow(FuelRowData row) {
    return DataRow(cells: [
      DataCell(Text(row.nozzle.name)),
      DataCell(Text(row.product.name, style: TextStyle(color: row.product.name.contains('Diesel') ? Colors.blue : Colors.orange))),
      DataCell(Text(row.opening.toStringAsFixed(2))),
      DataCell(row.isEditable 
        ? SizedBox(width: 80, child: TextField(controller: row.closingCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.right, onChanged: (_) => setState((){}), decoration: const InputDecoration(contentPadding: EdgeInsets.all(8), border: OutlineInputBorder()))) 
        : Text(row.closing.toStringAsFixed(2))),
      DataCell(row.isEditable 
        ? SizedBox(width: 60, child: TextField(controller: row.testCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.right, onChanged: (_) => setState((){}), decoration: const InputDecoration(contentPadding: EdgeInsets.all(8), border: OutlineInputBorder()))) 
        : Text(row.test.toStringAsFixed(2))),
      DataCell(Text(row.netSale.toStringAsFixed(2), style: TextStyle(fontWeight: FontWeight.bold, color: row.netSale < 0 ? Colors.red : Colors.green))),
      DataCell(Text("₹${row.amount.toStringAsFixed(2)}")),
      DataCell(row.isEditable
        ? SizedBox(width: 140, child: DropdownButtonFormField<int>(value: row.employeeId, items: _employees.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name, overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => row.employeeId = v, decoration: const InputDecoration(isDense: true, border: OutlineInputBorder())))
        : Text(_employees.firstWhere((e) => e.id == row.employeeId, orElse: () => EmployeeModel(id: 0, name: 'Unknown', role: '', isActive: true)).name)
      ),
      if (_isEntrySavedMode)
        DataCell(row.isEditable
          ? IconButton(icon: const Icon(Icons.save, color: Colors.green), onPressed: () => _updateRow(row))
          : IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => setState(() => row.isEditable = true)))
    ]);
  }
  
  Widget _buildEntryFooter() {
     // Save All Button
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton.icon(
            onPressed: _saveEntry,
            icon: const Icon(Icons.save),
            label: const Text("SAVE TRANSACTION"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
          )
        ],
      ),
    );
  }

  // --- HISTORY WIDGETS ---
  Widget _buildHistoryHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: const BorderRadius.vertical(top: Radius.circular(8))),
      child: const Text("Saved Sales History", style: TextStyle(fontWeight: FontWeight.bold)),
    );
  }
  
  Widget _buildHistoryFilters() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Date Range
          Row(
             mainAxisSize: MainAxisSize.min,
             children: [
               const Icon(Icons.calendar_month, size: 16, color: Colors.grey),
               TextButton(onPressed: () async {
                 final d = await showDatePicker(context: context, initialDate: _historyDateFrom, firstDate: DateTime(2020), lastDate: DateTime(2030));
                 if (d != null) setState(() => _historyDateFrom = d);
               }, child: Text(DateFormat('dd-MMM').format(_historyDateFrom))),
               const Text("-"),
               TextButton(onPressed: () async {
                 final d = await showDatePicker(context: context, initialDate: _historyDateTo, firstDate: DateTime(2020), lastDate: DateTime(2030));
                 if (d != null) setState(() => _historyDateTo = d);
               }, child: Text(DateFormat('dd-MMM').format(_historyDateTo))),
             ],
          ),
          
          // Shift Filter
          SizedBox(
            width: 120,
            child: DropdownButtonFormField<int>(
              value: _filterShiftId,
              decoration: const InputDecoration(labelText: "Shift", isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8), border: OutlineInputBorder()),
              items: const [DropdownMenuItem(value: null, child: Text("All"))], // Would populate dynamically
              onChanged: (val) => setState(() => _filterShiftId = val),
            ),
          ),
          
          // Product Filter
          SizedBox(
            width: 120,
            child: DropdownButtonFormField<int>(
              value: _filterProductId,
               decoration: const InputDecoration(labelText: "Product", isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8), border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem(value: null, child: Text("All")),
                ..._products.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))),
              ],
              onChanged: (val) => setState(() => _filterProductId = val),
            ),
          ),
          
          // Search
          SizedBox(
            width: 150,
            child: TextField(
              controller: _dsmSearchCtrl,
              decoration: const InputDecoration(labelText: "Search DSM", isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8), border: OutlineInputBorder(), prefixIcon: Icon(Icons.search, size: 16)),
              onSubmitted: (_) => _loadHistory(),
            ),
          ),
          
          IconButton(icon: const Icon(Icons.refresh, color: Colors.blue), onPressed: _loadHistory, tooltip: "Apply Filters"),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    if (_isLoadingHistory) return const Center(child: CircularProgressIndicator());
    if (_historySales.isEmpty) return const Center(child: Text("No records found."));

    return ListView.builder(
      itemCount: _historySales.length,
      itemBuilder: (context, index) {
        final sale = _historySales[index];
        final product = _products.firstWhere((p) => p.id == sale.productId, orElse: () => ProductModel(id: 0, name: '?', type: '', currentPrice: 0));
        final nozzle = _nozzles.firstWhere((n) => n.id == sale.nozzleId, orElse: () => NozzleModel(id: 0, name: 'Nozzle #${sale.nozzleId}', mpdId: 0, productId: 0, currentReading: 0));
        final employee = _employees.firstWhere((e) => e.id == sale.employeeId, orElse: () => EmployeeModel(id: 0, name: '?', role: '', isActive: true));
        final netSale = (sale.endReading - sale.startReading) - sale.testQty;
        final amount = netSale * sale.rate;

        return ListTile(
          dense: true,
          leading: CircleAvatar(backgroundColor: Colors.blue.shade100, child: Text(product.name[0], style: const TextStyle(fontWeight: FontWeight.bold))),
          title: Text("${product.name} - ${nozzle.name} (Qty: ${netSale.toStringAsFixed(2)})"),
          subtitle: Text("DSM: ${employee.name} • Shift #${sale.shiftId} • ${sale.createdAt?.substring(0, 16)}"),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
             crossAxisAlignment: CrossAxisAlignment.end,
            children: [
               Text("₹${amount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
               if(sale.editedAt != null) const Text("Edited", style: TextStyle(fontSize: 10, color: Colors.amber, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }

  // --- ACTIONS ---
  Future<void> _saveEntry() async {
    // Validation
    for (var row in _entryRows) {
       if (row.closing < row.opening) return _showError("Error: Nozzle ${row.nozzle.name} - Closing < Opening");
       if (row.employeeId == null) return _showError("Select DSM for all nozzles");
    }

    List<FuelSaleDTO> dtos = _entryRows.map((row) {
      return FuelSaleDTO(
        shiftId: _entryShiftId!,
        nozzleId: row.nozzle.id!,
        productId: row.nozzle.productId,
        employeeId: row.employeeId!,
        startReading: row.opening,
        endReading: row.closing,
        testQty: row.test,
        rate: row.product.currentPrice, 
      );
    }).toList();

    try {
      await ref.read(salesControllerProvider.notifier).saveAllFuelSales(dtos);
      _showSuccess("Entry Saved!");
      _loadEntryForm(); // Reload to switch to view mode
      _loadHistory(); // Refresh history
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _updateRow(FuelRowData row) async {
    try {
      if (row.closing < row.opening) throw "Closing < Opening";
      final dto = FuelSaleDTO(
        id: row.id,
        shiftId: _entryShiftId!,
        nozzleId: row.nozzle.id!,
        productId: row.nozzle.productId,
        employeeId: row.employeeId!,
        startReading: row.opening,
        endReading: row.closing,
        testQty: row.test,
        rate: row.product.currentPrice,
      );
      await ref.read(salesControllerProvider.notifier).updateFuelSale(dto);
      _showSuccess("Updated!");
      setState(() => row.isEditable = false);
      _loadHistory();
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
}
