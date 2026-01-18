/// KisanForge AI - Bluetooth Soil Sensor Service
/// Integration with soil sensors via Bluetooth LE

import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Soil Sensor Reading Model
class SoilReading {
  final double moisture; // Percentage 0-100
  final double temperature; // Celsius
  final double ph; // pH value 0-14
  final double nitrogen; // mg/kg
  final double phosphorus; // mg/kg
  final double potassium; // mg/kg
  final double conductivity; // EC in mS/cm
  final DateTime timestamp;
  final String? sensorId;

  SoilReading({
    required this.moisture,
    required this.temperature,
    required this.ph,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.conductivity,
    required this.timestamp,
    this.sensorId,
  });

  /// Get NPK summary
  String get npkSummary =>
      'N:${nitrogen.toStringAsFixed(0)} P:${phosphorus.toStringAsFixed(0)} K:${potassium.toStringAsFixed(0)}';

  /// Get moisture status
  String get moistureStatus {
    if (moisture < 20) return 'Very Dry';
    if (moisture < 40) return 'Dry';
    if (moisture < 60) return 'Optimal';
    if (moisture < 80) return 'Moist';
    return 'Waterlogged';
  }

  /// Get pH status
  String get phStatus {
    if (ph < 5.5) return 'Acidic';
    if (ph < 6.5) return 'Slightly Acidic';
    if (ph < 7.5) return 'Neutral';
    if (ph < 8.5) return 'Slightly Alkaline';
    return 'Alkaline';
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'moisture': moisture,
    'temperature': temperature,
    'ph': ph,
    'nitrogen': nitrogen,
    'phosphorus': phosphorus,
    'potassium': potassium,
    'conductivity': conductivity,
    'timestamp': timestamp.toIso8601String(),
    'sensorId': sensorId,
  };

  factory SoilReading.fromJson(Map<String, dynamic> json) => SoilReading(
    moisture: json['moisture']?.toDouble() ?? 0,
    temperature: json['temperature']?.toDouble() ?? 0,
    ph: json['ph']?.toDouble() ?? 7,
    nitrogen: json['nitrogen']?.toDouble() ?? 0,
    phosphorus: json['phosphorus']?.toDouble() ?? 0,
    potassium: json['potassium']?.toDouble() ?? 0,
    conductivity: json['conductivity']?.toDouble() ?? 0,
    timestamp: DateTime.parse(json['timestamp']),
    sensorId: json['sensorId'],
  );
}

/// Bluetooth Sensor Service UUID Constants
class SensorUUIDs {
  static const String serviceUUID = '12345678-1234-5678-1234-56789abcdef0';
  static const String moistureCharacteristic =
      '12345678-1234-5678-1234-56789abcdef1';
  static const String temperatureCharacteristic =
      '12345678-1234-5678-1234-56789abcdef2';
  static const String phCharacteristic = '12345678-1234-5678-1234-56789abcdef3';
  static const String npkCharacteristic =
      '12345678-1234-5678-1234-56789abcdef4';
  static const String conductivityCharacteristic =
      '12345678-1234-5678-1234-56789abcdef5';
}

/// Sensor Connection State
enum SensorConnectionState {
  disconnected,
  scanning,
  connecting,
  connected,
  reading,
  error,
}

/// Bluetooth Soil Sensor Service
class BluetoothSoilService {
  FlutterBluePlus? _flutterBlue;
  BluetoothDevice? _connectedDevice;
  StreamSubscription? _scanSubscription;
  StreamSubscription? _connectionSubscription;

  final _connectionStateController =
      StreamController<SensorConnectionState>.broadcast();
  Stream<SensorConnectionState> get connectionState =>
      _connectionStateController.stream;

  final _readingsController = StreamController<SoilReading>.broadcast();
  Stream<SoilReading> get readings => _readingsController.stream;

  SensorConnectionState _currentState = SensorConnectionState.disconnected;
  SensorConnectionState get currentState => _currentState;

  final List<BluetoothDevice> _discoveredDevices = [];
  List<BluetoothDevice> get discoveredDevices =>
      List.unmodifiable(_discoveredDevices);

  /// Initialize Bluetooth
  Future<bool> initialize() async {
    try {
      if (await FlutterBluePlus.isSupported == false) {
        debugPrint('Bluetooth not supported on this device');
        return false;
      }

      // Check if Bluetooth is on
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        debugPrint('Bluetooth is not enabled');
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Bluetooth initialization error: $e');
      return false;
    }
  }

  /// Start scanning for soil sensors
  Future<void> startScan({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    _updateState(SensorConnectionState.scanning);
    _discoveredDevices.clear();

    try {
      await FlutterBluePlus.startScan(
        timeout: timeout,
        withServices: [Guid(SensorUUIDs.serviceUUID)],
      );

      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (final result in results) {
          if (!_discoveredDevices.any(
            (d) => d.remoteId == result.device.remoteId,
          )) {
            _discoveredDevices.add(result.device);
            debugPrint('Found sensor: ${result.device.platformName}');
          }
        }
      });

      // Wait for scan to complete
      await Future.delayed(timeout);
      await stopScan();
    } catch (e) {
      debugPrint('Scan error: $e');
      _updateState(SensorConnectionState.error);
    }
  }

  /// Stop scanning
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
    _scanSubscription = null;

    if (_currentState == SensorConnectionState.scanning) {
      _updateState(SensorConnectionState.disconnected);
    }
  }

  /// Connect to a sensor
  Future<bool> connectToSensor(BluetoothDevice device) async {
    _updateState(SensorConnectionState.connecting);

    try {
      await device.connect(timeout: const Duration(seconds: 15));
      _connectedDevice = device;

      // Listen for disconnection
      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _handleDisconnection();
        }
      });

      _updateState(SensorConnectionState.connected);
      debugPrint('Connected to sensor: ${device.platformName}');
      return true;
    } catch (e) {
      debugPrint('Connection error: $e');
      _updateState(SensorConnectionState.error);
      return false;
    }
  }

  /// Disconnect from sensor
  Future<void> disconnect() async {
    try {
      await _connectedDevice?.disconnect();
    } catch (e) {
      debugPrint('Disconnect error: $e');
    }
    _handleDisconnection();
  }

  /// Handle disconnection
  void _handleDisconnection() {
    _connectedDevice = null;
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
    _updateState(SensorConnectionState.disconnected);
  }

  /// Read soil data from connected sensor
  Future<SoilReading?> readSoilData() async {
    if (_connectedDevice == null) {
      debugPrint('No sensor connected');
      return null;
    }

    _updateState(SensorConnectionState.reading);

    try {
      // Discover services
      final services = await _connectedDevice!.discoverServices();

      BluetoothService? sensorService;
      for (final service in services) {
        if (service.uuid.toString() == SensorUUIDs.serviceUUID) {
          sensorService = service;
          break;
        }
      }

      if (sensorService == null) {
        debugPrint('Sensor service not found');
        _updateState(SensorConnectionState.error);
        return null;
      }

      // Read characteristics
      double moisture = 0;
      double temperature = 0;
      double ph = 7;
      double nitrogen = 0;
      double phosphorus = 0;
      double potassium = 0;
      double conductivity = 0;

      for (final characteristic in sensorService.characteristics) {
        final uuid = characteristic.uuid.toString();
        final value = await characteristic.read();

        if (uuid == SensorUUIDs.moistureCharacteristic) {
          moisture = _parseFloat(value);
        } else if (uuid == SensorUUIDs.temperatureCharacteristic) {
          temperature = _parseFloat(value);
        } else if (uuid == SensorUUIDs.phCharacteristic) {
          ph = _parseFloat(value);
        } else if (uuid == SensorUUIDs.npkCharacteristic) {
          final npk = _parseNPK(value);
          nitrogen = npk[0];
          phosphorus = npk[1];
          potassium = npk[2];
        } else if (uuid == SensorUUIDs.conductivityCharacteristic) {
          conductivity = _parseFloat(value);
        }
      }

      final reading = SoilReading(
        moisture: moisture,
        temperature: temperature,
        ph: ph,
        nitrogen: nitrogen,
        phosphorus: phosphorus,
        potassium: potassium,
        conductivity: conductivity,
        timestamp: DateTime.now(),
        sensorId: _connectedDevice!.remoteId.toString(),
      );

      _readingsController.add(reading);
      _updateState(SensorConnectionState.connected);

      debugPrint('Soil reading: ${reading.toJson()}');
      return reading;
    } catch (e) {
      debugPrint('Read error: $e');
      _updateState(SensorConnectionState.error);
      return null;
    }
  }

  /// Subscribe to continuous readings
  Future<void> startContinuousReading({
    Duration interval = const Duration(seconds: 30),
  }) async {
    if (_connectedDevice == null) return;

    // Set up periodic reading
    Timer.periodic(interval, (timer) async {
      if (_connectedDevice == null) {
        timer.cancel();
        return;
      }
      await readSoilData();
    });
  }

  /// Parse float from bytes
  double _parseFloat(List<int> bytes) {
    if (bytes.length < 4) return 0;
    final buffer = Uint8List.fromList(bytes).buffer;
    return ByteData.view(buffer).getFloat32(0, Endian.little);
  }

  /// Parse NPK values from bytes
  List<double> _parseNPK(List<int> bytes) {
    if (bytes.length < 12) return [0, 0, 0];
    final buffer = Uint8List.fromList(bytes).buffer;
    final byteData = ByteData.view(buffer);
    return [
      byteData.getFloat32(0, Endian.little), // N
      byteData.getFloat32(4, Endian.little), // P
      byteData.getFloat32(8, Endian.little), // K
    ];
  }

  /// Update connection state
  void _updateState(SensorConnectionState state) {
    _currentState = state;
    _connectionStateController.add(state);
  }

  /// Generate mock reading for testing
  SoilReading generateMockReading() {
    return SoilReading(
      moisture: 45 + (DateTime.now().millisecond % 20),
      temperature: 25 + (DateTime.now().millisecond % 10),
      ph: 6.5 + (DateTime.now().millisecond % 100) / 100,
      nitrogen: 120 + (DateTime.now().millisecond % 50),
      phosphorus: 45 + (DateTime.now().millisecond % 30),
      potassium: 180 + (DateTime.now().millisecond % 40),
      conductivity: 1.2 + (DateTime.now().millisecond % 50) / 100,
      timestamp: DateTime.now(),
      sensorId: 'MOCK_SENSOR_001',
    );
  }

  /// Dispose resources
  void dispose() {
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _connectionStateController.close();
    _readingsController.close();
    _connectedDevice?.disconnect();
  }
}
