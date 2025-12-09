import 'package:flutter/material.dart';
import '../../../styles/styles.dart';
import '../../shield/domain/risk_level.dart';
import 'package:go_router/go_router.dart';

class ResultScreen extends StatefulWidget {
  final String result;
  final RiskLevel risk;

  const ResultScreen({super.key, required this.result, required this.risk});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color getColor() {
    switch (widget.risk) {
      case RiskLevel.safe:
        return Colors.green;
      case RiskLevel.warning:
        return Colors.orange;
      case RiskLevel.dangerous:
        return Colors.red;
    }
  }

  IconData getIcon() {
    switch (widget.risk) {
      case RiskLevel.safe:
        return Icons.check_circle;
      case RiskLevel.warning:
        return Icons.warning_amber;
      case RiskLevel.dangerous:
        return Icons.error;
    }
  }

  String getTitle() {
    switch (widget.risk) {
      case RiskLevel.safe:
        return "Sitio seguro";
      case RiskLevel.warning:
        return "Posible phishing";
      case RiskLevel.dangerous:
        return "Cuidado extremo";
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = getColor();

    return WillPopScope(
      onWillPop: () async {
        // Mejor manejar el pop o la navegación explícita aquí
        if (context.canPop()) {
          context.pop();
        } else {
          context.goNamed('scan');
        }
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Resultado"),
          // ⬅️ FLECHA DE RETROCESO AÑADIDA
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              // Manejo seguro del pop
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed('scan');
              }
            },
          ),
        ),
        body: AnimatedContainer(
          duration: const Duration(seconds: 1),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.15),
                Colors.white,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.all(Styles.screenPadding),
                child: Container(
                  padding: const EdgeInsets.all(Styles.screenPadding),
                  decoration: Styles.card(color),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(getIcon(), size: 80, color: color),
                      const SizedBox(height: 20),
                      Text(getTitle(), style: Styles.title.copyWith(color: color), textAlign: TextAlign.center),
                      const SizedBox(height: 15),
                      Text(widget.result, style: Styles.subtitle, textAlign: TextAlign.center),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () => context.goNamed('scan'),
                        style: Styles.elevatedButton(color),
                        child: const Text("Volver a escanear"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}