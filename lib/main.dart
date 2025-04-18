import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'firebase_options.dart';
import 'auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'history_screen.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser Firebase avant Firestore
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Configuration Firestore
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    debugPrint('Firestore initialisé avec succès');
  } catch (e) {
    debugPrint('Erreur initialisation Firestore: $e');
  }

  runApp(
    ChangeNotifierProvider(
      create: (context) => LanguageProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Configure localization
      locale: languageProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('fr'), // French
        Locale('ar'), // Arabic
      ],

      initialRoute: '/',
      routes: {
        '/': (context) => const AuthScreen(),
        '/bmi': (context) => const BmiCalculator(),
      },
    );
  }
}

class BmiCalculator extends StatefulWidget {
  const BmiCalculator({super.key});

  @override
  State<BmiCalculator> createState() => _BmiCalculatorState();
}

class _BmiCalculatorState extends State<BmiCalculator> {
  final inputWeight = TextEditingController();
  final inputHeight = TextEditingController();
  double bmi = 0;
  String bmiState = '';
  double idealWeight = 0;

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
        return Colors.black;
    }
  }

  void _saveBmiRecord() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('Erreur: Utilisateur non connecté');
        throw Exception('Utilisateur non connecté');
      }

      final data = {
        'userId': user.uid,
        'bmi': double.parse(bmi.toStringAsFixed(2)),
        'weight': double.parse(inputWeight.text),
        'height': double.parse(inputHeight.text),
        'state': bmiState,
        'date': DateTime.now().toIso8601String(),
      };

      debugPrint('Tentative de sauvegarde avec données: $data');

      await FirebaseFirestore.instance
          .collection('bmi_records')
          .add(data)
          .timeout(const Duration(seconds: 10));

      debugPrint('Données sauvegardées avec succès');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.recordSaved),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Erreur détaillée lors de la sauvegarde: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  void _resetFields() {
    setState(() {
      inputWeight.clear();
      inputHeight.clear();
      bmi = 0;
      bmiState = '';
      idealWeight = 0;
    });
  }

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        elevation: 0,
        title: Text(
          l10n.bmiCalculator,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        actions: [
          // Language toggle button
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: l10n.switchLanguage,
            onPressed: () {
              final languageProvider = Provider.of<LanguageProvider>(
                context,
                listen: false,
              );
              languageProvider.toggleLanguage();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Card(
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
                      l10n.enterYourMeasurements,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: inputWeight,
                      style: const TextStyle(fontSize: 16),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey[50],
                        hintText: l10n.weightInKg,
                        prefixIcon: const Icon(
                          Icons.monitor_weight,
                          color: Colors.green,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.green),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: inputHeight,
                      style: const TextStyle(fontSize: 16),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey[50],
                        hintText: l10n.heightInCm,
                        prefixIcon: const Icon(
                          Icons.height,
                          color: Colors.green,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.green),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: calculateBmi,
                        child: Text(
                          l10n.calculate,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (bmi > 0) ...[
              const SizedBox(height: 24),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 200,
                        child: CustomPaint(
                          painter: SemiCircleIndicator(
                            progress: bmi / 40,
                            color: _getStateColor(bmiState),
                            isRtl: isRtl,
                            context: context,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  bmi.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.bold,
                                    color: _getStateColor(bmiState),
                                  ),
                                ),
                                Text(
                                  _getLocalizedState(context, bmiState),
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: _getStateColor(bmiState),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  const Text(
                                    'Poids actuel',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${double.parse(inputWeight.text)} ${l10n.kg}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 40,
                              width: 1,
                              color: Colors.grey[300],
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    l10n.idealWeight,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${idealWeight.toStringAsFixed(1)} ${l10n.kg}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              spreadRadius: 1,
              blurRadius: 10,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: BottomNavigationBar(
            elevation: 8,
            backgroundColor: Colors.white,
            selectedItemColor: Colors.green,
            unselectedItemColor: Colors.grey,
            currentIndex: 0,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.calculate_outlined),
                activeIcon: const Icon(Icons.calculate),
                label: l10n.calculator,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.history_outlined),
                activeIcon: const Icon(Icons.history),
                label: l10n.history,
              ),
            ],
            onTap: (index) {
              if (index == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryScreen(),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  void calculateBmi() {
    try {
      double height = double.parse(inputHeight.text) / 100; // convert cm to m
      double weight = double.parse(inputWeight.text);

      if (height <= 0 || weight <= 0) {
        throw Exception('Les valeurs doivent être positives');
      }

      setState(() {
        bmi = weight / (height * height);
        idealWeight = 22 * height * height; // BMI of 22 is considered ideal

        if (bmi < 18.5) {
          bmiState = 'Underweight';
        } else if (bmi < 25) {
          bmiState = 'Normal weight';
        } else if (bmi < 30) {
          bmiState = 'Overweight';
        } else {
          bmiState = 'Obese';
        }
      });

      // Appeler la sauvegarde après la mise à jour du state
      _saveBmiRecord();
    } catch (e) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.enterValidValues),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class SemiCircleIndicator extends CustomPainter {
  final double progress;
  final Color color;
  final bool isRtl;
  final BuildContext context;

  SemiCircleIndicator({
    required this.progress,
    required this.color,
    required this.context,
    this.isRtl = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final l10n = AppLocalizations.of(context)!;
    final center = Offset(size.width / 2, size.height); // Déplacé au bas
    final radius = math.min(
      size.width * 0.8,
      size.height - 40,
    ); // Ajusté pour le demi-cercle

    // If RTL, mirror the canvas horizontally for proper RTL rendering
    if (isRtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    // Dessiner l'arc de fond avec un dégradé
    final gradient = SweepGradient(
      center: Alignment.bottomCenter,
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

    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint =
        Paint()
          ..shader = gradient.createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 25
          ..strokeCap = StrokeCap.round;

    // Dessiner uniquement le demi-cercle supérieur
    canvas.drawArc(rect, math.pi, math.pi, false, paint);

    // Limiter la progression à 1.0 (demi-cercle)
    final limitedProgress = math.min(progress, 1.0);
    final angle = math.pi + (math.pi * limitedProgress);

    // Aiguille avec limitation
    final needleLength = radius - 10;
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
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    // Aiguille
    canvas.drawLine(
      center,
      needleEnd,
      Paint()
        ..color = color
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Point central
    canvas.drawCircle(center, 8, Paint()..color = color);

    // Labels ajustés avec localization
    final labels = [
      {'text': l10n.underweight, 'angle': 0.125, 'color': Colors.orange},
      {'text': l10n.normalWeight, 'angle': 0.375, 'color': Colors.green},
      {'text': l10n.overweight, 'angle': 0.625, 'color': Colors.orange},
      {'text': l10n.obese, 'angle': 0.875, 'color': Colors.red},
    ];

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    // Dessiner les labels avec position ajustée
    for (var label in labels) {
      final labelAngle = math.pi + (math.pi * (label['angle'] as double));
      textPainter.text = TextSpan(
        text: label['text'] as String,
        style: TextStyle(
          color: label['color'] as Color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();

      final x = center.dx + (radius + 30) * math.cos(labelAngle);
      final y = center.dy + (radius + 30) * math.sin(labelAngle);

      if (y <= center.dy) {
        // Ne dessiner que si au-dessus de la ligne centrale
        textPainter.paint(
          canvas,
          Offset(x - textPainter.width / 2, y - textPainter.height / 2),
        );
      }
    }

    // Graduations
    for (var i = 0; i <= 40; i++) {
      final markAngle = math.pi + (math.pi * (i / 40));
      final isMainMark = i % 5 == 0;
      final markLength = isMainMark ? 15.0 : 8.0;
      final markWidth = isMainMark ? 2.0 : 1.0;

      if (markAngle <= 2 * math.pi) {
        // Ne dessiner que dans la plage du demi-cercle
        final startRadius = radius - 5;
        final start = Offset(
          center.dx + startRadius * math.cos(markAngle),
          center.dy + startRadius * math.sin(markAngle),
        );
        final end = Offset(
          center.dx + (startRadius - markLength) * math.cos(markAngle),
          center.dy + (startRadius - markLength) * math.sin(markAngle),
        );

        canvas.drawLine(
          start,
          end,
          Paint()
            ..color = Colors.grey.shade400
            ..strokeWidth = markWidth,
        );
      }
    }
  }

  @override
  bool shouldRepaint(SemiCircleIndicator oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.isRtl != isRtl;
  }
}
