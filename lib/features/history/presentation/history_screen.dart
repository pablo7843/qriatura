import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../models/scan_result_model.dart';
import '../../../service/history_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'safe':
        return Colors.green;
      case 'warning':
        return Colors.amber.shade700;
      case 'dangerous':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Supabase.instance.client.auth.currentUser == null) {
      return const Scaffold(
        appBar: null,
        body: Center(
          child: Text('Inicia sesión para ver tu historial.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Escaneos'),
      ),
      body: FutureBuilder<List<ScanResultModel>>(
        future: HistoryService().getHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar el historial: ${snapshot.error}'));
          }

          final history = snapshot.data ?? [];

          if (history.isEmpty) {
            return const Center(
              child: Text('No tienes escaneos en tu historial.', style: TextStyle(fontSize: 16)),
            );
          }

          return ListView.builder(
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              final riskColor = _getRiskColor(item.riskLevel);

              final formattedDate =
                  '${item.createdAt.day.toString().padLeft(2, '0')}/'
                  '${item.createdAt.month.toString().padLeft(2, '0')}/'
                  '${item.createdAt.year} '
                  '${item.createdAt.hour.toString().padLeft(2, '0')}:'
                  '${item.createdAt.minute.toString().padLeft(2, '0')}';

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: riskColor,
                  child: Icon(
                    item.riskLevel.toLowerCase() == 'safe' ? Icons.check : Icons.warning_amber,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text(
                  item.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Riesgo: ${item.riskLevel}', style: TextStyle(color: riskColor, fontWeight: FontWeight.w500)),
                    Text('Fecha: $formattedDate'),
                  ],
                ),
                onTap: () {
                  context.goNamed('history_detail', pathParameters: {'id': item.id.toString()});
                },
              );
            },
          );
        },
      ),
    );
  }
}