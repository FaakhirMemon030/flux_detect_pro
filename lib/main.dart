import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/sensor_service.dart';
import 'ui/scanner_painter.dart';

void main() {
  runApp(const FluxDetectApp());
}

class FluxDetectApp extends StatelessWidget {
  const FluxDetectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flux-Detect Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E12),
        primaryColor: Colors.redAccent,
        textTheme: GoogleFonts.orbitronTextTheme(ThemeData.dark().textTheme),
        colorScheme: const ColorScheme.dark(
          primary: Colors.redAccent,
          secondary: Colors.blueAccent,
          surface: Color(0xFF1C252E),
        ),
      ),
      home: const ScannerScreen(),
    );
  }
}

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final SensorService _sensorService = SensorService();
  double _currentFlux = 0.0;
  final List<Offset> _points = [];
  final List<double> _fluxHistory = [];
  bool _isFaultFound = false;

  @override
  void initState() {
    super.initState();
    _sensorService.startListening();
    _sensorService.fluxStream.listen((flux) {
      if (mounted) {
        setState(() {
          _currentFlux = flux;
          _fluxHistory.add(flux);
          
          if (_fluxHistory.length > 50) _fluxHistory.removeAt(0);
          
          // Logic for Fault Detection (X blink)
          _isFaultFound = _sensorService.isFaultDetected(_fluxHistory);
        });
      }
    });
  }

  @override
  void dispose() {
    _sensorService.stopListening();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _points.add(details.localPosition);
      if (_points.length > 30) _points.removeAt(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background UI
          Positioned.fill(
            child: GestureDetector(
              onPanUpdate: _onPanUpdate,
              child: CustomPaint(
                painter: ScannerPainter(
                  points: _points,
                  intensities: List.filled(_points.length, _currentFlux),
                ),
              ),
            ),
          ),

          // HUD Overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "FLUX-DETECT PRO",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                          color: Colors.redAccent,
                        ),
                      ),
                      Icon(
                        _isFaultFound ? Icons.warning_amber_rounded : Icons.radar,
                        color: _isFaultFound ? Colors.yellow : Colors.blueAccent,
                        size: 32,
                      ),
                    ],
                  ),
                  const Spacer(),
                  _buildStatusCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C252E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("MAGNETIC FLUX", style: TextStyle(color: Colors.white60)),
              Text(
                "${_currentFlux.toStringAsFixed(1)} µT",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_currentFlux / 200).clamp(0, 1),
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(
              _currentFlux > 100 ? Colors.red : Colors.blue,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _isFaultFound ? "⚠️ POTENTIAL FAULT DETECTED" : "SCAN STATUS: NORMAL",
            style: TextStyle(
              color: _isFaultFound ? Colors.yellow : Colors.greenAccent,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
