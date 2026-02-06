import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/working_note_controller.dart';

class WorkingNoteWidget extends ConsumerStatefulWidget {
  final int userId;

  const WorkingNoteWidget({super.key, required this.userId});

  @override
  ConsumerState<WorkingNoteWidget> createState() => _WorkingNoteWidgetState();
}

class _WorkingNoteWidgetState extends ConsumerState<WorkingNoteWidget> {
  final TextEditingController _controller = TextEditingController();
  bool _isEditing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noteAsync = ref.watch(todayNoteProvider);

    return noteAsync.when(
      data: (note) {
        if (!_isEditing && note != null) {
          _controller.text = note.content;
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFFFF9C4),
                const Color(0xFFFFF59D),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.3), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Branding
              Row(
                children: [
                  Image.asset(
                    'assets/image/logo_fuelmate_pro_360_white.png',
                    height: 24,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.sticky_note_2, size: 24, color: Color(0xFF1F3C88));
                    },
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Working Note',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1F3C88),
                    ),
                  ),
                  const Spacer(),
                  if (!_isEditing)
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18, color: Color(0xFF1F3C88)),
                      onPressed: () => setState(() => _isEditing = true),
                      tooltip: 'Edit Note',
                    ),
                ],
              ),
              const Divider(color: Colors.orange),
              const SizedBox(height: 8),

              // Content
              Expanded(
                child: _isEditing
                    ? TextField(
                        controller: _controller,
                        maxLines: null,
                        expands: true,
                        decoration: const InputDecoration(
                          hintText: 'Enter shift notes, manager instructions, pending tasks...',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        style: const TextStyle(fontSize: 13),
                      )
                    : SingleChildScrollView(
                        child: Text(
                          note?.content ?? 'No notes for today. Click edit to add.',
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ),
              ),

              // Save/Cancel Buttons
              if (_isEditing) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isEditing = false;
                          if (note != null) {
                            _controller.text = note.content;
                          } else {
                            _controller.clear();
                          }
                        });
                      },
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F3C88),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.save, size: 18),
                      label: const Text('Save'),
                      onPressed: () async {
                        await ref
                            .read(workingNoteControllerProvider.notifier)
                            .saveNote(_controller.text, widget.userId);
                        ref.invalidate(todayNoteProvider);
                        setState(() => _isEditing = false);
                      },
                    ),
                  ],
                ),
              ],

              // Branding Footer
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Fuelmate Pro 360 • Enterprise Edition',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[700],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}
