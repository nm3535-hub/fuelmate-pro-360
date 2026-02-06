import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../controllers/ro_settings_controller.dart';
import '../../../../data/models/ro_settings_model.dart';

class ROSettingsScreen extends ConsumerStatefulWidget {
  const ROSettingsScreen({super.key});

  @override
  ConsumerState<ROSettingsScreen> createState() => _ROSettingsScreenState();
}

class _ROSettingsScreenState extends ConsumerState<ROSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _roNameController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _pincodeController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _gstNumberController;
  late TextEditingController _vatNumberController;
  late TextEditingController _explosiveLicenseController; // New

  // Dropdown Values
  String _selectedCountry = "India";
  String? _selectedState;
  String? _selectedOMC;
  String _selectedTaxType = "GST"; // Default

  // Lists
  final List<String> _countries = ["India"]; // For now just India
  final List<String> _states = [
    "Andhra Pradesh", "Arunachal Pradesh", "Assam", "Bihar", "Chhattisgarh",
    "Goa", "Gujarat", "Haryana", "Himachal Pradesh", "Jharkhand", "Karnataka",
    "Kerala", "Madhya Pradesh", "Maharashtra", "Manipur", "Meghalaya", "Mizoram",
    "Nagaland", "Odisha", "Punjab", "Rajasthan", "Sikkim", "Tamil Nadu",
    "Telangana", "Tripura", "Uttar Pradesh", "Uttarakhand", "West Bengal",
    "Delhi", "Jammu and Kashmir", "Ladakh", "Puducherry"
  ];
  final List<String> _omcList = ["IOCL", "BPCL", "HPCL", "Nayara", "Reliance", "Shell", "Others"];
  final List<String> _taxTypes = ["GST", "VAT", "None"];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _roNameController = TextEditingController();
    _addressController = TextEditingController();
    _cityController = TextEditingController();
    _pincodeController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _gstNumberController = TextEditingController();
    _vatNumberController = TextEditingController();
    _explosiveLicenseController = TextEditingController();
    
    _loadSettings();
  }

  @override
  void dispose() {
    _roNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _gstNumberController.dispose();
    _vatNumberController.dispose();
    _explosiveLicenseController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final settings = await ref.read(roSettingsRepositoryProvider).getSettings();
      if (settings != null) {
        _roNameController.text = settings.roName;
        _addressController.text = settings.address ?? "";
        _cityController.text = settings.city ?? "";
        _pincodeController.text = settings.pincode ?? "";
        _phoneController.text = settings.phone ?? "";
        _emailController.text = settings.email ?? "";
        
        // Compliance
        _gstNumberController.text = settings.gstNumber ?? "";
        _vatNumberController.text = settings.vatNumber ?? "";
        _explosiveLicenseController.text = settings.explosiveLicenseNumber ?? "";
        
        // Dropdowns
        if (settings.state != null && _states.contains(settings.state)) {
           _selectedState = settings.state;
        }
        if (settings.oilCompany != null && _omcList.contains(settings.oilCompany)) {
          _selectedOMC = settings.oilCompany;
        }
        if (_taxTypes.contains(settings.taxType)) {
          _selectedTaxType = settings.taxType ?? "GST";
        }
        _selectedCountry = settings.country;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error loading settings: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedState == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a State"), backgroundColor: Colors.red),
      );
      return;
    }
    
    if (_selectedOMC == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an Oil Marketing Company"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final settings = ROSettingsModel(
        id: 1,
        roName: _roNameController.text,
        oilCompany: _selectedOMC,
        country: _selectedCountry,
        state: _selectedState,
        city: _cityController.text,
        address: _addressController.text,
        pincode: _pincodeController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        
        // Tax & Compliance
        taxType: _selectedTaxType,
        gstNumber: _selectedTaxType == "GST" ? _gstNumberController.text : null,
        vatNumber: _selectedTaxType == "VAT" ? _vatNumberController.text : null,
        explosiveLicenseNumber: _explosiveLicenseController.text,
        
        updatedAt: DateTime.now(),
      );

      await ref.read(roSettingsControllerProvider.notifier).updateSettings(settings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("RO Profile Settings Saved Successfully")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error saving settings: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("RO Profile Settings"),
        backgroundColor: const Color(0xFF1F3C88),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.check_circle, color: Colors.white),
            label: const Text("SAVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildCardTitle("Basic Information"),
              _buildCard([
                 _buildTextField(
                  controller: _roNameController,
                  label: "RO / Petrol Pump Name",
                  icon: Icons.store,
                  required: true,
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: "Oil Marketing Company (OMC)",
                  value: _selectedOMC,
                  items: _omcList,
                  icon: Icons.local_gas_station,
                  onChanged: (val) => setState(() => _selectedOMC = val),
                ),
              ]),
              
              const SizedBox(height: 24),
              _buildCardTitle("Location & Address"),
              _buildCard([
                _buildTextField(
                  controller: _addressController,
                  label: "Address Line",
                  icon: Icons.location_on,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        label: "Country",
                        value: _selectedCountry,
                        items: _countries,
                        icon: Icons.public,
                        onChanged: (val) => setState(() => _selectedCountry = val!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDropdown(
                        label: "State",
                        value: _selectedState,
                        items: _states,
                        icon: Icons.map,
                        onChanged: (val) => setState(() => _selectedState = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _cityController,
                        label: "City",
                        icon: Icons.location_city,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _pincodeController,
                        label: "Pincode",
                        icon: Icons.pin_drop,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
              ]),
              
              const SizedBox(height: 24),
              _buildCardTitle("Tax & Compliance"),
              _buildCard([
                _buildDropdown(
                  label: "Tax Structure",
                  value: _selectedTaxType,
                  items: _taxTypes,
                  icon: Icons.account_balance,
                  onChanged: (val) => setState(() => _selectedTaxType = val!),
                ),
                const SizedBox(height: 16),
                if (_selectedTaxType == "GST")
                   _buildTextField(
                    controller: _gstNumberController,
                    label: "GST Number",
                    icon: Icons.receipt_long,
                  ),
                if (_selectedTaxType == "VAT")
                   _buildTextField(
                    controller: _vatNumberController,
                    label: "VAT Number",
                    icon: Icons.receipt,
                  ),
                  
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                
                _buildTextField(
                  controller: _explosiveLicenseController,
                  label: "Explosive License Number (Optional)",
                  icon: Icons.warning_amber_rounded,
                ),
              ]),
              
              const SizedBox(height: 24),
              _buildCardTitle("Contact Details"),
              _buildCard([
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _phoneController,
                        label: "Mobile / Phone",
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _emailController,
                        label: "Email Address",
                        icon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                  ],
                ),
              ]),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F3C88),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                  icon: const Icon(Icons.save),
                  label: const Text(
                    "SAVE PROFILE SETTINGS",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: Color(0xFF1F3C88),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey[600], size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1F3C88), width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: required
          ? (value) => value == null || value.trim().isEmpty
                ? '$label is required'
                : null
          : null,
    );
  }
  
  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey[600], size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
         filled: true,
         fillColor: Colors.white,
      ),
    );
  }
}
