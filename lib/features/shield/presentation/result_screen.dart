import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final String result;
  final bool isSafe;

  const ResultScreen({
    super.key,
    required this.result,
    required this.isSafe,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSafe ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Resultado"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSafe ? Icons.check_circle : Icons.warning_amber,
                  size: 80,
                  color: color,
                ),
                const SizedBox(height: 20),
                Text(
                  isSafe ? "Código seguro" : "Código potencialmente peligroso",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Text(
                  result,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Volver a escanear"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
