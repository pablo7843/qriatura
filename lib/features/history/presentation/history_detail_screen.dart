import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/scan_result_model.dart';
import '../../../service/history_service.dart';

class HistoryDetailScreen extends StatelessWidget {
  final int scanId;

  const HistoryDetailScreen({super.key, required this.scanId});

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'safe':
        return Colors.green.shade600;
      case 'warning':
        return Colors.amber.shade700;
      case 'dangerous':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  Future<ScanResultModel?> _fetchScanDetail() async {
    return HistoryService().getScanById(scanId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Escaneo'),
      ),
      body: FutureBuilder<ScanResultModel?>(
        future: _fetchScanDetail(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Text(
                snapshot.hasError
                    ? 'Error al cargar: ${snapshot.error}'
                    : 'No se encontró el historial ID: $scanId',
              ),
            );
          }

          final item = snapshot.data!;
          final color = _getRiskColor(item.riskLevel);
          // Formatea la fecha usando intl
          final formattedDate = DateFormat('dd/MM/yyyy HH:mm:ss').format(item.createdAt.toLocal());

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- SECCIÓN DE RIESGO Y ESTADO ---
                Center(
                  child: Column(
                    children: [
                      Icon(
                        item.riskLevel.toLowerCase() == 'safe' ? Icons.verified_user : Icons.security_sharp,
                        size: 80,
                        color: color,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Estado de Riesgo: ${item.riskLevel.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 40),

                // --- INFORMACIÓN BÁSICA ---
                _buildInfoTile(
                  title: 'ID de Escaneo',
                  content: '#${item.id}',
                  icon: Icons.fingerprint,
                ),
                _buildInfoTile(
                  title: 'Fecha y Hora',
                  content: formattedDate,
                  icon: Icons.access_time,
                ),
                _buildInfoTile(
                  title: 'Tipo de Contenido',
                  content: item.contentType,
                  icon: Icons.category,
                ),

                const SizedBox(height: 30),

                // --- CONTENIDO COMPLETO ---
                Text(
                  'Contenido Escaneado (Ruta Completa):',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: SelectableText(
                    item.content,
                    style: const TextStyle(fontSize: 15, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget para mostrar información en filas
  Widget _buildInfoTile({required String title, required String content, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blueGrey, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: const TextStyle(fontSize: 15, color: Colors.black87),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}