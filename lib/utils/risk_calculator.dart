class RiskCalculator {
  // LÓGICA INTERNA DE CLASIFICACIÓN DE RIESGO
  // Los resultados deben ser 'Safe', 'Warning' o 'Dangerous'.
  static String calculateRisk(String content) {
    final lowerContent = content.toLowerCase();

    // Lógica de ejemplo:
    if (lowerContent.contains('peligroso') || lowerContent.contains('bad-link')) {
      return 'Peligroso';
    } else if (lowerContent.contains('alerta') || content.length > 50) {
      return 'Sospechoso';
    } else {
      return 'Seguro';
    }
  }
}