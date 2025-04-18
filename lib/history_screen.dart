import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return Scaffold(body: Center(child: Text(l10n.pleaseLogin)));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.history,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        actions: [
          // Language toggle button
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: "Switch Language",
            onPressed: () {
              final languageProvider = Provider.of<LanguageProvider>(
                context,
                listen: false,
              );
              languageProvider.toggleLanguage();
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('bmi_records')
                .where('userId', isEqualTo: currentUser.uid)
                .orderBy('date', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Erreur Firestore: ${snapshot.error}');
            // Détection spécifique de l'erreur d'index manquant
            if (snapshot.error.toString().contains('index')) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Configuration de la base de données en cours...'),
                    SizedBox(height: 10),
                    CircularProgressIndicator(color: Colors.green),
                  ],
                ),
              );
            }
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          }

          final docs = snapshot.data?.docs;
          if (docs == null || docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    l10n.historyEmpty,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          // Préparer les données pour le graphique
          final bmiData =
              docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return {
                  'bmi': data['bmi'] as double,
                  'date': DateTime.parse(data['date'] as String),
                };
              }).toList();

          // Trier les données par date (plus ancienne à plus récente)
          bmiData.sort(
            (a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime),
          );

          // Limiter à 7 entrées maximum pour le graphique
          final chartData =
              bmiData.length > 7
                  ? bmiData.sublist(bmiData.length - 7)
                  : bmiData;

          return Column(
            children: [
              // Ajouter le graphique BMI
              if (bmiData.length > 1)
                Card(
                  margin: const EdgeInsets.all(16),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.bmiEvolution,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 180,
                          width: double.infinity,
                          child: BmiRangeGauge(data: chartData),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildLegendItem(l10n.underweight, Colors.orange),
                            _buildLegendItem(l10n.normalWeight, Colors.green),
                            _buildLegendItem(l10n.overweight, Colors.orange),
                            _buildLegendItem(l10n.obese, Colors.red),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              // Liste des mesures
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final date = DateTime.parse(data['date'] as String);
                    final bmi = data['bmi'] as double;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'IMC: ${bmi.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStateColor(data['state']),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Text(
                                    _getLocalizedState(context, data['state']),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Add mini BMI gauge
                            Container(
                              height: 60,
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: MiniBmiGauge(
                                bmi: bmi,
                                stateColor: _getStateColor(data['state']),
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Column(
                                    children: [
                                      const Icon(
                                        Icons.monitor_weight,
                                        color: Colors.green,
                                        size: 20,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${data['weight']} ${l10n.kg}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      const Icon(
                                        Icons.height,
                                        color: Colors.green,
                                        size: 20,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${data['height']} cm',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        color: Colors.green,
                                        size: 20,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${date.day}/${date.month}/${date.year}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Convert state values to localized strings
  String _getLocalizedState(BuildContext context, String state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state) {
      case 'Underweight':
        return l10n.underweight;
      case 'Normal weight':
        return l10n.normalWeight;
      case 'Overweight':
        return l10n.overweight;
      case 'Obese':
        return l10n.obese;
      default:
        return state;
    }
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Color _getStateColor(String state) {
    switch (state) {
      case 'Underweight':
        return Colors.orange;
      case 'Normal weight':
        return Colors.green;
      case 'Overweight':
        return Colors.orange;
      case 'Obese':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// Keep the rest of the file intact (BmiRangeGauge, etc.)
class BmiRangeGauge extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const BmiRangeGauge({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: BmiRangeGaugePainter(data: data),
    );
  }
}

class BmiRangeGaugePainter extends CustomPainter {
  final List<Map<String, dynamic>> data;

  BmiRangeGaugePainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final width = size.width;
    final height = size.height;
    final bottomPadding =
        30.0; // Pour laisser de la place aux étiquettes de date
    final leftPadding = 40.0; // Pour laisser de la place à l'axe Y
    final rightPadding = 10.0; // Marge à droite
    final topPadding = 10.0; // Marge en haut

    final chartWidth = width - leftPadding - rightPadding;
    final chartHeight = height - bottomPadding - topPadding;

    // Dessiner les plages BMI
    final rangeRect = Rect.fromLTWH(
      leftPadding,
      topPadding,
      chartWidth,
      chartHeight,
    );

    // Plages BMI
    final underweightPaint =
        Paint()
          ..color = Colors.orange.withAlpha(51)
          ..style = PaintingStyle.fill;
    final normalPaint =
        Paint()
          ..color = Colors.green.withAlpha(51)
          ..style = PaintingStyle.fill;
    final overweightPaint =
        Paint()
          ..color = Colors.orange.withAlpha(51)
          ..style = PaintingStyle.fill;
    final obesePaint =
        Paint()
          ..color = Colors.red.withAlpha(51)
          ..style = PaintingStyle.fill;

    // Max BMI pour l'échelle est 40
    const maxBmi = 40.0;

    // Calculer les hauteurs pour chaque plage
    final underweightHeight = (18.5 / maxBmi) * chartHeight;
    final normalHeight = ((25.0 - 18.5) / maxBmi) * chartHeight;
    final overweightHeight = ((30.0 - 25.0) / maxBmi) * chartHeight;
    final obeseHeight =
        chartHeight - underweightHeight - normalHeight - overweightHeight;

    // Dessiner les rectangles pour chaque plage du bas vers le haut
    canvas.drawRect(
      Rect.fromLTWH(
        leftPadding,
        topPadding + chartHeight - underweightHeight,
        chartWidth,
        underweightHeight,
      ),
      underweightPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        leftPadding,
        topPadding + chartHeight - underweightHeight - normalHeight,
        chartWidth,
        normalHeight,
      ),
      normalPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        leftPadding,
        topPadding +
            chartHeight -
            underweightHeight -
            normalHeight -
            overweightHeight,
        chartWidth,
        overweightHeight,
      ),
      overweightPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(leftPadding, topPadding, chartWidth, obeseHeight),
      obesePaint,
    );

    // Dessiner les lignes de séparation des plages
    final linePaint =
        Paint()
          ..color = Colors.grey.withAlpha(128)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;

    // Ligne pour séparation sous-poids / normal (18.5)
    canvas.drawLine(
      Offset(leftPadding, topPadding + chartHeight - underweightHeight),
      Offset(
        width - rightPadding,
        topPadding + chartHeight - underweightHeight,
      ),
      linePaint,
    );

    // Ligne pour séparation normal / surpoids (25)
    canvas.drawLine(
      Offset(
        leftPadding,
        topPadding + chartHeight - underweightHeight - normalHeight,
      ),
      Offset(
        width - rightPadding,
        topPadding + chartHeight - underweightHeight - normalHeight,
      ),
      linePaint,
    );

    // Ligne pour séparation surpoids / obésité (30)
    canvas.drawLine(
      Offset(
        leftPadding,
        topPadding +
            chartHeight -
            underweightHeight -
            normalHeight -
            overweightHeight,
      ),
      Offset(
        width - rightPadding,
        topPadding +
            chartHeight -
            underweightHeight -
            normalHeight -
            overweightHeight,
      ),
      linePaint,
    );

    // Textes pour l'axe Y
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
    );

    void drawYAxisText(double value, double y) {
      textPainter.text = TextSpan(
        text: value.toString(),
        style: const TextStyle(color: Colors.grey, fontSize: 10),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(leftPadding - textPainter.width - 5, y - textPainter.height / 2),
      );
    }

    // Étiquettes pour l'axe Y
    drawYAxisText(0, topPadding + chartHeight);
    drawYAxisText(18.5, topPadding + chartHeight - underweightHeight);
    drawYAxisText(
      25,
      topPadding + chartHeight - underweightHeight - normalHeight,
    );
    drawYAxisText(
      30,
      topPadding +
          chartHeight -
          underweightHeight -
          normalHeight -
          overweightHeight,
    );
    drawYAxisText(40, topPadding);

    // Trouver min et max BMI pour l'échelle
    double minBmi = double.infinity;
    double maxRecordedBmi = 0;
    for (var point in data) {
      final bmi = point['bmi'] as double;
      minBmi = math.min(minBmi, bmi);
      maxRecordedBmi = math.max(maxRecordedBmi, bmi);
    }

    // Dessiner le graphique des mesures BMI
    final pointWidth = chartWidth / (data.length - 1).clamp(1, double.infinity);

    // Points et lignes
    final pointPaint =
        Paint()
          ..color = Colors.blue
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round;

    final lineBmiPaint =
        Paint()
          ..color = Colors.blue
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke;

    final path = Path();
    bool firstPoint = true;

    // Calculer les points pour la ligne BMI
    for (int i = 0; i < data.length; i++) {
      final bmi = data[i]['bmi'] as double;
      final date = data[i]['date'] as DateTime;

      // Calculer la position x en fonction de l'indice
      final x = leftPadding + i * pointWidth;

      // Calculer la position y en fonction du BMI (inversé car l'origine de l'axe Y est en haut)
      final y = topPadding + chartHeight - (bmi / maxBmi) * chartHeight;

      // Dessiner le point
      canvas.drawCircle(Offset(x, y), 4, pointPaint);

      // Ajouter au chemin pour la ligne
      if (firstPoint) {
        path.moveTo(x, y);
        firstPoint = false;
      } else {
        path.lineTo(x, y);
      }

      // Ajouter la date en bas
      if (i % math.max(1, (data.length / 5).floor()) == 0 ||
          i == data.length - 1) {
        textPainter.text = TextSpan(
          text: '${date.day}/${date.month}',
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(x - textPainter.width / 2, height - textPainter.height),
        );
      }
    }

    // Dessiner la ligne connectant les points
    canvas.drawPath(path, lineBmiPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class MiniBmiGauge extends StatelessWidget {
  final double bmi;
  final Color stateColor;

  const MiniBmiGauge({super.key, required this.bmi, required this.stateColor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: MiniBmiGaugePainter(
        bmi: bmi,
        color: stateColor,
        context: context,
      ),
    );
  }
}

class MiniBmiGaugePainter extends CustomPainter {
  final double bmi;
  final Color color;
  final BuildContext context;

  MiniBmiGaugePainter({
    required this.bmi,
    required this.color,
    required this.context,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final l10n = AppLocalizations.of(context)!;
    final width = size.width;
    final height = size.height;
    final center = Offset(
      width / 2,
      height * 0.8,
    ); // Position the gauge towards the bottom
    final radius =
        math.min(width / 2, height) * 0.8; // Use 80% of available space

    // Définir l'arc de fond avec des couleurs pour les différentes plages
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Dessiner le fond du cadran avec un dégradé
    final gradient = SweepGradient(
      center: Alignment.center,
      startAngle: math.pi,
      endAngle: 2 * math.pi,
      colors: [
        Colors.orange.withAlpha(76), // Underweight
        Colors.green.withAlpha(76), // Normal
        Colors.orange.withAlpha(76), // Overweight
        Colors.red.withAlpha(76), // Obese
      ],
      stops: [
        0.0,
        0.46,
        0.625,
        0.75,
      ], // Correspond aux valeurs BMI 18.5, 25, 30
    );

    final arcPaint =
        Paint()
          ..shader = gradient.createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.25
          ..strokeCap = StrokeCap.round;

    // Dessiner uniquement le demi-cercle supérieur
    canvas.drawArc(rect, math.pi, math.pi, false, arcPaint);

    // Dessiner l'arrière-plan pour le demi-cercle (bordure grise)
    final bgPaint =
        Paint()
          ..color = Colors.grey.withAlpha(51)
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.25 + 2
          ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, bgPaint);

    // Tracer l'aiguille pour la valeur BMI actuelle
    // Limiter la progression à 1.0 (demi-cercle)
    final progress = math.min(bmi / 40.0, 1.0);
    final angle = math.pi + (math.pi * progress);

    // Longueur de l'aiguille légèrement plus courte que le rayon
    final needleLength = radius * 0.8;
    final needleEnd = Offset(
      center.dx + needleLength * math.cos(angle),
      center.dy + needleLength * math.sin(angle),
    );

    // Ombre de l'aiguille
    canvas.drawLine(
      center,
      needleEnd,
      Paint()
        ..color = Colors.black26
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Aiguille
    canvas.drawLine(
      center,
      needleEnd,
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Point central
    canvas.drawCircle(center, 6, Paint()..color = color);

    // Texte de la valeur BMI
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    textPainter.text = TextSpan(
      text: bmi.toStringAsFixed(1),
      style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - radius * 0.5 - textPainter.height,
      ),
    );

    // Ajouter les marques principales
    final markRadius = radius + 2;
    final markThresholds = [0, 18.5, 25, 30, 40];
    final markLabels = ['0', '18.5', '25', '30', '40'];

    for (int i = 0; i < markThresholds.length; i++) {
      final threshold = markThresholds[i];
      final label = markLabels[i];

      // Calculer la position de la marque
      final markProgress = math.min(threshold / 40.0, 1.0);
      final markAngle = math.pi + (math.pi * markProgress);

      final markX = center.dx + markRadius * math.cos(markAngle);
      final markY = center.dy + markRadius * math.sin(markAngle);

      // Dessiner une petite marque
      if (i > 0 && i < markThresholds.length - 1) {
        final start = Offset(
          center.dx + (radius - 5) * math.cos(markAngle),
          center.dy + (radius - 5) * math.sin(markAngle),
        );

        final end = Offset(
          center.dx + (radius + 5) * math.cos(markAngle),
          center.dy + (radius + 5) * math.sin(markAngle),
        );

        canvas.drawLine(
          start,
          end,
          Paint()
            ..color = Colors.grey
            ..strokeWidth = 1.5,
        );
      }
    }

    // Ajouter des étiquettes pour les plages
    final categoryLabels = [
      {
        'text': l10n.underweight,
        'angle': 0.15,
        'color': Colors.orange.withAlpha(179),
      },
      {
        'text': l10n.normalWeight,
        'angle': 0.38,
        'color': Colors.green.withAlpha(179),
      },
      {
        'text': l10n.overweight,
        'angle': 0.55,
        'color': Colors.orange.withAlpha(179),
      },
      {'text': l10n.obese, 'angle': 0.85, 'color': Colors.red.withAlpha(179)},
    ];

    for (var label in categoryLabels) {
      final labelAngle = math.pi + (math.pi * (label['angle'] as double));
      final distance = radius * 0.6;

      final labelX = center.dx + distance * math.cos(labelAngle);
      final labelY = center.dy + distance * math.sin(labelAngle);

      textPainter.text = TextSpan(
        text: label['text'] as String,
        style: TextStyle(
          color: label['color'] as Color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      );

      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(labelX - textPainter.width / 2, labelY - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
