// lib/services/history_service.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/scan_result_model.dart';

class HistoryService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final String _tableName = 'scan_history';

  // --- FUNCIÓN PARA GUARDAR UN NUEVO ESCANEO ---
  Future<void> saveScanResult({
    required String content,
    required String contentType,
    required String riskLevel,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      await _supabase.from(_tableName).insert({
        'user_uuid': user.id,
        'scanned_content': content,
        'content_type': contentType,
        'risk_level': riskLevel,
      });
    } catch (e) {
      debugPrint('Error al guardar el escaneo en el historial: $e');
      rethrow;
    }
  }

  // --- FUNCIÓN PARA OBTENER TODO EL HISTORIAL ---
  Future<List<ScanResultModel>> getHistory() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    try {
      final List<dynamic> response = await _supabase
          .from(_tableName)
          .select('id, scanned_content, content_type, created_at, risk_level')
          .eq('user_uuid', user.id)
          .order('created_at', ascending: false);

      return response.map((json) => ScanResultModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error al obtener el historial: $e');
      return [];
    }
  }

  // --- FUNCIÓN PARA OBTENER RESUMEN DE ESTADÍSTICAS ---
  Future<Map<String, int>> getStatsSummary() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return {};

    try {
      final List<dynamic> response = await _supabase
          .from(_tableName)
          .select('risk_level')
          .eq('user_uuid', user.id);

      int safe = 0, warning = 0, dangerous = 0;
      for (final row in response) {
        switch ((row['risk_level'] as String).toLowerCase()) {
          case 'safe':
            safe++;
            break;
          case 'warning':
            warning++;
            break;
          case 'dangerous':
            dangerous++;
            break;
        }
      }
      return {
        'total': safe + warning + dangerous,
        'safe': safe,
        'warning': warning,
        'dangerous': dangerous,
      };
    } catch (e) {
      debugPrint('Error al obtener estadísticas: $e');
      return {};
    }
  }

  // --- FUNCIÓN PARA OBTENER UN ESCANEO POR ID (NUEVA) ---
  Future<ScanResultModel?> getScanById(int id) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await _supabase
          .from(_tableName)
          .select('id, scanned_content, content_type, created_at, risk_level')
          .eq('user_uuid', user.id)
          .eq('id', id)
          .single(); // Esperamos solo un resultado

      return ScanResultModel.fromJson(response);
    } on PostgrestException catch (e) {
      // Código de error de Postgrest para "no rows found" (típico en consultas .single())
      if (e.code == 'PGRST116') {
        return null;
      }
      debugPrint('Error al obtener el detalle del escaneo: $e');
      return null;
    } catch (e) {
      debugPrint('Error desconocido al obtener el detalle del escaneo: $e');
      return null;
    }
  }
}