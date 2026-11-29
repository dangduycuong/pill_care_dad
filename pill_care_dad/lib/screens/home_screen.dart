import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/medication_config.dart';
import '../models/medication_log.dart';
import '../services/camera_service.dart';
import '../services/firebase_service.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final CameraService _cameraService = CameraService();
  bool _isUploading = false;

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _handleConfirmMedication(MedicationConfig config) async {
    try {
      final imageFile = await _cameraService.takeMedicationPhoto();
      if (imageFile == null) return;

      setState(() => _isUploading = true);

      await _firebaseService.confirmMedicationTaken(
        currentConfig: config,
        imageFile: imageFile,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '✅ Đã lưu xác nhận uống thuốc thành công!',
            style: TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, stackTrace) {
      // IN CHI TIẾT LỖI RA TERMINAL
      debugPrint('================ LỖI UPLOAD ẢNH ================');
      debugPrint('Chi tiết: $e');
      debugPrint('Dòng code bị lỗi:\n$stackTrace');
      debugPrint('================================================');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi upload: $e', style: const TextStyle(fontSize: 16)),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 8),
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Nhắc Uống Thuốc',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, size: 30),
            tooltip: 'Lịch sử',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings, size: 30),
            tooltip: 'Cài đặt thuốc',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<MedicationConfig?>(
        stream: _firebaseService.getMedicationConfigStream(),
        builder: (context, configSnapshot) {
          if (configSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final config = configSnapshot.data;
          if (config == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Chưa có thông tin thuốc tháng này.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 28),
                      label: const Text(
                        'NHẬP THÔNG TIN THUỐC',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return StreamBuilder<List<MedicationLog>>(
            stream: _firebaseService.getMedicationLogsStream(),
            builder: (context, logsSnapshot) {
              final logs = logsSnapshot.data ?? [];
              final now = DateTime.now();

              // Tìm xem hôm nay đã có bản ghi uống thuốc nào chưa
              MedicationLog? todayLog;
              for (final log in logs) {
                if (_isSameDay(log.takenAt, now)) {
                  todayLog = log;
                  break;
                }
              }

              final timeStr =
                  '${config.alarmHour.toString().padLeft(2, '0')}:${config.alarmMinute.toString().padLeft(2, '0')}';

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Thẻ thông tin đợt thuốc hiện tại
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hôm nay, ${DateFormat('dd/MM/yyyy').format(now)}',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const Divider(height: 24),
                            Text(
                              config.medName,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                            Text(
                              config.strengthMg.isNotEmpty
                                  ? '${config.medName} (${config.strengthMg})'
                                  : config.medName,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),

                            const SizedBox(height: 12),
                            _infoRow(
                              Icons.medication,
                              'Liều lượng:',
                              config.dosage,
                            ),
                            const SizedBox(height: 8),
                            _infoRow(Icons.alarm, 'Giờ uống:', timeStr),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.play_circle_outline,
                              'Bắt đầu đợt:',
                              DateFormat('dd/MM/yyyy').format(config.startDate),
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.inventory_2,
                              'Còn lại:',
                              '${config.remainingPills} / ${config.totalPills} viên',
                              valueColor: config.remainingPills <= 5
                                  ? Colors.red
                                  : Colors.black87,
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              Icons.event_available,
                              'Dự kiến hết:',
                              DateFormat('dd/MM/yyyy')
                                  .format(config.estimatedEndDate),
                              valueColor: config.remainingPills <= 5
                                  ? Colors.red
                                  : Colors.teal,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),
                    // Khu vực trạng thái uống thuốc hôm nay
                    if (_isUploading)
                      const Column(
                        children: [
                          CircularProgressIndicator(strokeWidth: 5),
                          SizedBox(height: 16),
                          Text(
                            'Đang lưu ảnh lên hệ thống...',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    else if (todayLog != null)
                      // 1. TRẠNG THÁI ĐÃ UỐNG HÔM NAY
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.green, width: 2),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 64,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'HÔM NAY BỐ ĐÃ UỐNG THUỐC',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Lúc ${DateFormat('HH:mm').format(todayLog.takenAt)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                base64Decode(todayLog.imageUrl),
                                height: 220,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (config.remainingPills <= 0)
                      // 2. TRẠNG THÁI ĐÃ HẾT THUỐC ĐỢT NÀY
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.orange.shade700,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orange.shade800,
                              size: 64,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'ĐÃ HẾT THUỐC ĐỢT NÀY\nCẦN ĐI TÁI KHÁM & CẬP NHẬT ĐỢT MỚI',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade900,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 60,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange.shade700,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SettingsScreen(),
                                  ),
                                ),
                                icon: const Icon(Icons.edit_calendar, size: 28),
                                label: const Text(
                                  'NHẬP ĐỢT THUỐC MỚI',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      // 3. TRẠNG THÁI CHƯA UỐNG: NÚT BẤM SIÊU TO
                      SizedBox(
                        height: 140,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 6,
                          ),
                          onPressed: () => _handleConfirmMedication(config),
                          icon: const Icon(Icons.camera_alt, size: 44),
                          label: const Text(
                            'CHỤP ẢNH &\nXÁC NHẬN UỐNG',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    Color valueColor = Colors.black87,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.teal, size: 26),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
