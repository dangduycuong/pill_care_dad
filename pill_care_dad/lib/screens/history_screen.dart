import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/medication_log.dart';
import '../services/firebase_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  void _showFullImage(BuildContext context, MedicationLog log) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(
                DateFormat('dd/MM/yyyy - HH:mm').format(log.takenAt),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            if (log.imageUrl.isNotEmpty)
              Image.memory(
                base64Decode(log.imageUrl),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Icon(Icons.broken_image, size: 60, color: Colors.grey),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '${log.medName} • ${log.dosage}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = FirebaseService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Lịch Sử Uống Thuốc',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<MedicationLog>>(
        stream: firebaseService.getMedicationLogsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Lỗi tải lịch sử: ${snapshot.error}',
                  style: const TextStyle(fontSize: 18, color: Colors.red),
                ),
              ),
            );
          }

          final logs = snapshot.data ?? [];
          if (logs.isEmpty) {
            return const Center(
              child: Text(
                'Chưa có lịch sử uống thuốc nào.',
                style: TextStyle(fontSize: 20, color: Colors.grey),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  onTap: () => _showFullImage(context, log),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: log.imageUrl.isNotEmpty
                        ? Image.memory(
                            base64Decode(log.imageUrl),
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 68,
                              height: 68,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : Container(
                            width: 68,
                            height: 68,
                            color: Colors.teal.shade50,
                            child: const Icon(
                              Icons.medication,
                              color: Colors.teal,
                              size: 34,
                            ),
                          ),
                  ),
                  title: Text(
                    DateFormat('dd/MM/yyyy - HH:mm').format(log.takenAt),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${log.medName}${log.strengthMg.isNotEmpty ? ' (${log.strengthMg})' : ''} • ${log.dosage}',
                      style: const TextStyle(
                        fontSize: 17,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.zoom_in,
                    color: Colors.teal,
                    size: 30,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
