import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/nozzle_model.dart';
import '../controllers/day_business_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart' as import_auth;
import '../../../../core/providers/core_providers.dart';

class ShiftOpeningScreen extends ConsumerStatefulWidget {
  const ShiftOpeningScreen({super.key});

  @override
  ConsumerState<ShiftOpeningScreen> createState() => _ShiftOpeningScreenState();
}

class _ShiftOpeningScreenState extends ConsumerState<ShiftOpeningScreen> {
  bool _isLoading = true;
  final Map<int, TextEditingController> _controllers = {};
  List<NozzleModel> _nozzles = [];
  Map<int, double> _lastClosingReadings = {}; // nozzleId -> reading
  bool _isFirstShift = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // 1. Fetch Nozzles
      final repository = ref.read(dayBusinessRepositoryProvider);
      final masterRepo = ref.read(masterRepositoryProvider);
      
      final nozzles = await masterRepo.getAllNozzles();
      final products = await masterRepo.getProducts();

      if (nozzles.isEmpty) throw Exception("No Nozzles Found. Please add Nozzles first.");

      // 2. Fetch Last Shift Readings
      final lastShift = await repository.getLastClosedShift();
      
      _lastClosingReadings = {};
      
      if (lastShift != null) {
        final readings = await repository.getNozzleReadings(lastShift.id!);
        for (var r in readings) {
           int nid = r['nozzle_id'];
           double val = (r['closing_reading'] as num).toDouble();
           _lastClosingReadings[nid] = val;
        }
        _isFirstShift = false;
      } else {
        _isFirstShift = true;
      }

      // 3. Initialize Controllers
      for (var n in nozzles) {
         if (n.id == null) continue;
         
         double initialVal = _lastClosingReadings[n.id] ?? 0.0;
         _controllers[n.id!] = TextEditingController(text: initialVal.toStringAsFixed(2));
      }

      // Attach Product Names to Nozzles (Optional optimization)
      // For now we just store nozzles
      _nozzles = nozzles;

      setState(() {
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Shift Opening Error")),
        body: Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
    );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Shift Opening - Meter Readings")),
      body: Column(
        children: [
           Padding(
             padding: const EdgeInsets.all(16.0),
             child: Card( // Info Card
               color: Colors.blue.shade50,
               child: Padding(
                 padding: const EdgeInsets.all(12.0),
                 child: Row(
                   children: [
                     const Icon(Icons.info, color: Colors.blue),
                     const SizedBox(width: 10),
                     const Expanded(child: Text("Verify Opening Readings. Amounts will be calculated from these values.")),
                     if (_isFirstShift)
                        const Chip(label: Text("First Shift Setup"), backgroundColor: Colors.orangeAccent),
                   ],
                 ),
               ),
             ),
           ),
           Expanded(
             child: ListView.separated(
               padding: const EdgeInsets.all(16),
               itemCount: _nozzles.length,
               separatorBuilder: (_, __) => const SizedBox(height: 10),
               itemBuilder: (context, index) {
                 final nozzle = _nozzles[index];
                 final ctrl = _controllers[nozzle.id]!;
                 final lastClosing = _lastClosingReadings[nozzle.id];
                 final isEditable = _isFirstShift; // Only editable if first shift (or Admin override, simplified for now)

                 return Card(
                   child: Padding(
                     padding: const EdgeInsets.all(16.0),
                     child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(nozzle.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text("Last Closing: ${lastClosing?.toStringAsFixed(2) ?? 'N/A'}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 150,
                            child: TextFormField(
                              controller: ctrl,
                              readOnly: !isEditable,
                              decoration: const InputDecoration(
                                labelText: "Opening Reading",
                                border: OutlineInputBorder(),
                                suffixText: "Ltr"
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                     ),
                   ),
                 );
               },
             ),
           ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black12)],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
             padding: const EdgeInsets.symmetric(vertical: 16),
             backgroundColor: Colors.green[700],
             foregroundColor: Colors.white
          ),
          onPressed: _submitReadings,
          child: const Text("CONFIRM & DISPATCH SHIFT", style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  Future<void> _submitReadings() async {
    // Validate
    List<Map<String, dynamic>> confirmed = [];
    
    for (var nozzle in _nozzles) {
        final ctrl = _controllers[nozzle.id];
        final val = double.tryParse(ctrl?.text ?? '') ?? -1;
        
        if (val < 0) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Invalid reading for ${nozzle.name}")));
            return;
        }

        // Validate constraint: Opening >= Last Closing
        if (!_isFirstShift) {
           final last = _lastClosingReadings[nozzle.id] ?? 0.0;
           if (val < last) {
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                   content: Text("Error: Opening ($val) cannot be less than Last Closing ($last) for ${nozzle.name}")
               ));
               return;
           }
        }

        confirmed.add({
            'nozzle_id': nozzle.id,
            'opening_reading': val,
            'is_manual': _isFirstShift ? 1 : 0
        });
    }

    // Call Controller
    final user = ref.read(import_auth.currentUserProvider);
    if (user == null) return; // Should handle

    try {
        await ref.read(dayBusinessControllerProvider.notifier).startShift(user.id!, confirmed);
        if (mounted) {
            Navigator.pop(context, true); // Return success
        }
    } catch (e) {
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
        }
    }
  }
}
