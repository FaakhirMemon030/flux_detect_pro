import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  static final SensorService _instance = SensorService._internal();
  factory SensorService() => _instance;
  SensorService._internal();

  StreamSubscription<MagnetometerEvent>? _subscription;
  final StreamController<double> _fluxController = StreamController<double>.broadcast();
  
  double _lastMagnitude = 0.0;
  final double _filterFactor = 0.2; // Low-pass filter smoothing

  Stream<double> get fluxStream => _fluxController.stream;

  void startListening() {
    _subscription = magnetometerEventStream().listen((MagnetometerEvent event) {
      // Calculate Vector Magnitude: B = sqrt(x^2 + y^2 + z^2)
      double magnitude = sqrt(
        pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2)
      );

      // Apply Low-Pass Filter to eliminate shake noise
      _lastMagnitude = (_lastMagnitude * (1 - _filterFactor)) + (magnitude * _filterFactor);
      
      _fluxController.add(_lastMagnitude);
    });
  }

  void stopListening() {
    _subscription?.cancel();
  }

  // Logic for Fault Detection (Section 2.B)
  bool isFaultDetected(List<double> traceHistory) {
    if (traceHistory.length < 5) return false;
    
    double current = traceHistory.last;
    double previousMax = traceHistory.sublist(0, traceHistory.length - 1).reduce(max);
    
    // Trigger if drop is > 70%
    if (previousMax > 40 && current < (previousMax * 0.3)) {
      return true;
    }
    return false;
  }
}
