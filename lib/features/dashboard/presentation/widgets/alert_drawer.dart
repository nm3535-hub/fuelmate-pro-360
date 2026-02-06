import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/alert_model.dart';
import '../controllers/alert_controller.dart';

class AlertDrawer extends ConsumerWidget {
  const AlertDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertListProvider);

    return Drawer(
      width: 400,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF1F3C88),
            ),
            child: Row(
              children: [
                const Icon(Icons.notifications, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'Notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Mark All as Read Button
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.done_all, size: 18),
                label: const Text('Mark All as Read'),
                onPressed: () async {
                  await ref.read(alertControllerProvider.notifier).markAllAsRead();
                  ref.invalidate(alertListProvider);
                  ref.invalidate(unreadAlertCountProvider);
                },
              ),
            ),
          ),

          const Divider(height: 1),

          // Alert List
          Expanded(
            child: alertsAsync.when(
              data: (alerts) {
                if (alerts.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No notifications',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: alerts.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final alert = alerts[index];
                    return _buildAlertTile(context, ref, alert);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertTile(BuildContext context, WidgetRef ref, AlertModel alert) {
    Color severityColor;
    IconData severityIcon;

    switch (alert.severity) {
      case AlertSeverity.critical:
        severityColor = Colors.red;
        severityIcon = Icons.error;
        break;
      case AlertSeverity.warning:
        severityColor = Colors.orange;
        severityIcon = Icons.warning;
        break;
      case AlertSeverity.info:
      default:
        severityColor = Colors.blue;
        severityIcon = Icons.info;
    }

    return ListTile(
      leading: Icon(severityIcon, color: severityColor, size: 28),
      title: Text(
        alert.title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(alert.message, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            _formatTime(alert.createdAt),
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.close, size: 18),
        onPressed: () async {
          await ref.read(alertControllerProvider.notifier).deleteAlert(alert.id!);
          ref.invalidate(alertListProvider);
          ref.invalidate(unreadAlertCountProvider);
        },
      ),
      onTap: () async {
        if (!alert.isRead) {
          await ref.read(alertControllerProvider.notifier).markAsRead(alert.id!);
          ref.invalidate(alertListProvider);
          ref.invalidate(unreadAlertCountProvider);
        }
      },
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
