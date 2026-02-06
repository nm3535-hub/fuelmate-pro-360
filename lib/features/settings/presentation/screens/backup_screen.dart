import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/services/backup_service.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _isLoading = false;
  String _status = "";

  late BackupService _backupService;

  @override
  void initState() {
    super.initState();
    _backupService = BackupService(DatabaseHelper());
  }

  Future<void> _createBackup() async {
    setState(() => _isLoading = true);
    try {
      // Pick Directory
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory == null) {
         setState(() {
           _isLoading = false;
           _status = "Cancelled selection.";
         });
         return;
      }

      final path = await _backupService.createBackup(selectedDirectory);
      setState(() => _status = "Backup Created Successfully at:\n$path");
    } catch (e) {
      setState(() => _status = "Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _restoreBackup() async {
    // WARN USER
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("⚠️ Danger Zone"),
        content: const Text("Restoring a backup will OVERWRITE all current data. This cannot be undone. Are you sure?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true), 
            child: const Text("YES, OVERWRITE DATA", style: TextStyle(color: Colors.white))
          ),
        ],
      )
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Select Backup File',
        type: FileType.any, // .db is not a standard filter in some OS
      );

      if (result != null && result.files.single.path != null) {
        String filePath = result.files.single.path!;
        await _backupService.restoreBackup(filePath);
        setState(() => _status = "Restore Successful! Please Restart the Application.");
        
        // Optionally exit app
        // exit(0);
      } else {
        setState(() => _status = "Restore Cancelled.");
      }
    } catch (e) {
      setState(() => _status = "Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Backup & Restore")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security, size: 80, color: Colors.blueGrey),
              const SizedBox(height: 20),
              const Text("Secure Your Data", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text("Create regular backups to avoid data loss."),
              const SizedBox(height: 40),
              
              if (_isLoading) 
                const CircularProgressIndicator()
              else ...[
                // Backup Button
                SizedBox(
                  width: 300,
                  height: 60,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.cloud_upload),
                    label: const Text("CREATE BACKUP", style: TextStyle(fontSize: 18)),
                    onPressed: _createBackup,
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Restore Button
                SizedBox(
                  width: 300,
                  height: 60,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[700],
                      side: BorderSide(color: Colors.red.shade700),
                    ),
                    icon: const Icon(Icons.cloud_download),
                    label: const Text("RESTORE FROM FILE", style: TextStyle(fontSize: 18)),
                    onPressed: _restoreBackup,
                  ),
                ),
              ],
              
              const SizedBox(height: 30),
              
              // Status
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300)
                ),
                child: Text(
                  _status.isEmpty ? "Ready" : _status,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _status.contains("Error") ? Colors.red : Colors.black87,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
