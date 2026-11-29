import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/home/ home_cubit.dart';
import '../cubits/home/home_state.dart';
import '../models/medication_config.dart';
import '../models/medication_log.dart';
import '../services/camera_service.dart';
import '../services/firebase_service.dart';
import '../widgets/ medication_info_card.dart';
import '../widgets/ today_logs_list.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends m.StatelessWidget {
  const HomeScreen({super.key});

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  m.Widget build(m.BuildContext context) {
    final firebaseService = FirebaseService();

    return BlocProvider(
      create: (_) => HomeCubit(firebaseService, CameraService()),
      child: BlocConsumer<HomeCubit, HomeState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            m.ScaffoldMessenger.of(context).showSnackBar(
              m.SnackBar(
                content: m.Text(
                  state.successMessage!,
                  style: const m.TextStyle(fontSize: 18),
                ),
                backgroundColor: m.Colors.green,
              ),
            );
          }
          if (state.errorMessage != null) {
            m.ScaffoldMessenger.of(context).showSnackBar(
              m.SnackBar(
                content: m.Text(
                  state.errorMessage!,
                  style: const m.TextStyle(fontSize: 16),
                ),
                backgroundColor: m.Colors.red,
              ),
            );
          }
        },
        builder: (context, homeState) {
          return m.Scaffold(
            backgroundColor: const m.Color(0xFFF5F7FA),
            appBar: m.AppBar(
              title: const m.Text(
                'Nhắc Uống Thuốc',
                style: m.TextStyle(fontSize: 24, fontWeight: m.FontWeight.bold),
              ),
              backgroundColor: m.Colors.teal,
              foregroundColor: m.Colors.white,
              actions: [
                m.IconButton(
                  icon: const m.Icon(m.Icons.history, size: 30),
                  onPressed: () => m.Navigator.push(
                    context,
                    m.MaterialPageRoute(builder: (_) => const HistoryScreen()),
                  ),
                ),
                m.IconButton(
                  icon: const m.Icon(m.Icons.settings, size: 30),
                  onPressed: () => m.Navigator.push(
                    context,
                    m.MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
            body: m.StreamBuilder<MedicationConfig?>(
              stream: firebaseService.getMedicationConfigStream(),
              builder: (context, configSnap) {
                if (configSnap.connectionState == m.ConnectionState.waiting) {
                  return const m.Center(child: m.CircularProgressIndicator());
                }
                final config = configSnap.data;
                if (config == null) {
                  return _buildEmptyConfig(context);
                }

                return m.StreamBuilder<List<MedicationLog>>(
                  stream: firebaseService.getMedicationLogsStream(),
                  builder: (context, logsSnap) {
                    final now = DateTime.now();
                    final todayLogs = (logsSnap.data ?? [])
                        .where((log) => _isSameDay(log.takenAt, now))
                        .toList()
                        .reversed
                        .toList();

                    return m.SingleChildScrollView(
                      padding: const m.EdgeInsets.all(20),
                      child: m.Column(
                        crossAxisAlignment: m.CrossAxisAlignment.stretch,
                        children: [
                          MedicationInfoCard(config: config, now: now),
                          const m.SizedBox(height: 24),
                          _buildActionArea(
                            context,
                            homeState,
                            config,
                            todayLogs.length,
                          ),
                          TodayLogsList(
                            todayLogs: todayLogs,
                            totalDosesPerDay: config.dosesPerDay,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  m.Widget _buildEmptyConfig(m.BuildContext context) {
    return m.Center(
      child: m.Padding(
        padding: const m.EdgeInsets.all(24),
        child: m.Column(
          mainAxisAlignment: m.MainAxisAlignment.center,
          children: [
            const m.Text(
              'Chưa có thông tin đợt thuốc này.',
              textAlign: m.TextAlign.center,
              style: m.TextStyle(fontSize: 22, fontWeight: m.FontWeight.bold),
            ),
            const m.SizedBox(height: 20),
            m.ElevatedButton.icon(
              style: m.ElevatedButton.styleFrom(
                backgroundColor: m.Colors.teal,
                foregroundColor: m.Colors.white,
                padding: const m.EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
              onPressed: () => m.Navigator.push(
                context,
                m.MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              icon: const m.Icon(m.Icons.add, size: 28),
              label: const m.Text(
                'NHẬP THÔNG TIN THUỐC',
                style: m.TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  m.Widget _buildActionArea(
    m.BuildContext context,
    HomeState state,
    MedicationConfig config,
    int takenCountToday,
  ) {
    if (state.isUploading) {
      return const m.Column(
        children: [
          m.CircularProgressIndicator(strokeWidth: 5),
          m.SizedBox(height: 16),
          m.Text(
            'Đang lưu ảnh lên hệ thống...',
            style: m.TextStyle(fontSize: 20),
          ),
        ],
      );
    }

    if (takenCountToday >= config.dosesPerDay) {
      return m.Container(
        padding: const m.EdgeInsets.all(20),
        decoration: m.BoxDecoration(
          color: m.Colors.green.shade50,
          borderRadius: m.BorderRadius.circular(16),
          border: m.Border.all(color: m.Colors.green, width: 2),
        ),
        child: m.Column(
          children: [
            const m.Icon(m.Icons.check_circle, color: m.Colors.green, size: 64),
            const m.SizedBox(height: 10),
            m.Text(
              'HÔM NAY BỐ ĐÃ UỐNG ĐỦ\n$takenCountToday / ${config.dosesPerDay} CỮ THUỐC',
              textAlign: m.TextAlign.center,
              style: const m.TextStyle(
                fontSize: 22,
                fontWeight: m.FontWeight.bold,
                color: m.Colors.green,
              ),
            ),
          ],
        ),
      );
    }

    if (config.remainingPills <= 0) {
      return m.Container(
        padding: const m.EdgeInsets.all(24),
        decoration: m.BoxDecoration(
          color: m.Colors.orange.shade50,
          borderRadius: m.BorderRadius.circular(16),
          border: m.Border.all(color: m.Colors.orange.shade700, width: 2),
        ),
        child: m.Column(
          children: [
            m.Icon(
              m.Icons.warning_amber_rounded,
              color: m.Colors.orange.shade800,
              size: 64,
            ),
            const m.SizedBox(height: 12),
            m.Text(
              'ĐÃ HẾT THUỐC ĐỢT NÀY\nCẦN ĐI TÁI KHÁM & CẬP NHẬT ĐỢT MỚI',
              textAlign: m.TextAlign.center,
              style: m.TextStyle(
                fontSize: 20,
                fontWeight: m.FontWeight.bold,
                color: m.Colors.orange.shade900,
              ),
            ),
          ],
        ),
      );
    }

    final nextDose = takenCountToday + 1;
    return m.SizedBox(
      height: 135,
      child: m.ElevatedButton.icon(
        style: m.ElevatedButton.styleFrom(
          backgroundColor: m.Colors.green.shade600,
          foregroundColor: m.Colors.white,
          shape: m.RoundedRectangleBorder(
            borderRadius: m.BorderRadius.circular(20),
          ),
          elevation: 6,
        ),
        onPressed: () => context.read<HomeCubit>().confirmMedication(
          config: config,
          doseIndexToday: nextDose,
        ),
        icon: const m.Icon(m.Icons.camera_alt, size: 44),
        label: m.Text(
          config.dosesPerDay > 1
              ? 'CHỤP ẢNH & XÁC NHẬN\nUỐNG CỮ $nextDose / ${config.dosesPerDay}'
              : 'CHỤP ẢNH &\nXÁC NHẬN UỐNG',
          textAlign: m.TextAlign.center,
          style: const m.TextStyle(fontSize: 23, fontWeight: m.FontWeight.bold),
        ),
      ),
    );
  }
}
