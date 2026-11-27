import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/// Matches the BLE service exposed by firmware/petmate_esp32/petmate_esp32.ino.
const _serviceUuid = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
const _provisionUuid = '6e400002-b5a3-f393-e0a9-e50e24dcca9e';

class DeviceSetupPage extends StatefulWidget {
  const DeviceSetupPage({super.key});
  @override
  State<DeviceSetupPage> createState() => _DeviceSetupPageState();
}

class _DeviceSetupPageState extends State<DeviceSetupPage> {
  final _ssid = TextEditingController();
  final _password = TextEditingController();
  BluetoothDevice? _device;
  BluetoothCharacteristic? _provisionCharacteristic;
  bool _scanning = false;
  String _status = 'Find your PetMate feeder using Bluetooth.';

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final permissions = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
    if (permissions.values.any((status) => !status.isGranted)) {
      setState(
        () => _status = 'Bluetooth permission is required to find the feeder.',
      );
      return;
    }
    setState(() {
      _scanning = true;
      _status = 'Scanning for PetMate feeders…';
    });
    await FlutterBluePlus.startScan(
      withServices: [Guid(_serviceUuid)],
      timeout: const Duration(seconds: 10),
    );
    FlutterBluePlus.scanResults.listen((results) async {
      for (final result in results) {
        if (result.device.platformName.startsWith('PetMate-')) {
          await FlutterBluePlus.stopScan();
          await _connect(result.device);
          return;
        }
      }
    });
    await Future<void>.delayed(const Duration(seconds: 10));
    if (mounted && _device == null) {
      setState(() {
        _scanning = false;
        _status = 'No PetMate feeder found. Check that it is powered on.';
      });
    }
  }

  Future<void> _connect(BluetoothDevice device) async {
    try {
      setState(() => _status = 'Connecting to ${device.platformName}…');
      await device.connect(timeout: const Duration(seconds: 12));
      final services = await device.discoverServices();
      final service = services.firstWhere(
        (item) => item.uuid == Guid(_serviceUuid),
      );
      final characteristic = service.characteristics.firstWhere(
        (item) => item.uuid == Guid(_provisionUuid),
      );
      setState(() {
        _device = device;
        _provisionCharacteristic = characteristic;
        _scanning = false;
        _status = 'Connected. Enter the Wi-Fi network for your feeder.';
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _scanning = false;
          _status = 'Connection failed. Try again near the feeder.';
        });
      }
    }
  }

  Future<void> _sendWifi() async {
    final characteristic = _provisionCharacteristic;
    if (characteristic == null || _ssid.text.trim().isEmpty) return;
    final payload = utf8.encode(
      jsonEncode({'ssid': _ssid.text.trim(), 'password': _password.text}),
    );
    await characteristic.write(payload, withoutResponse: false);
    if (mounted) {
      setState(
        () => _status =
            'Wi-Fi details sent. The feeder is connecting and will appear online shortly.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Connect PetMate feeder')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(
          Icons.bluetooth_connected,
          size: 62,
          color: Color(0xffef7b55),
        ),
        const SizedBox(height: 16),
        const Text(
          'Bluetooth setup',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(_status, textAlign: TextAlign.center),
        const SizedBox(height: 25),
        FilledButton.icon(
          onPressed: _scanning ? null : _scan,
          icon: const Icon(Icons.bluetooth_searching),
          label: Text(
            _scanning
                ? 'Scanning…'
                : _device == null
                ? 'Find feeder'
                : 'Connected to ${_device!.platformName}',
          ),
        ),
        if (_device != null) ...[
          const SizedBox(height: 30),
          const Text(
            'Connect to Wi-Fi',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ssid,
            decoration: const InputDecoration(
              labelText: 'Wi-Fi network name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Wi-Fi password',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _sendWifi,
            child: const Text('Send Wi-Fi details to feeder'),
          ),
        ],
        const SizedBox(height: 24),
        const Text(
          'Bluetooth is used for local setup. Once configured, the ESP32 sends feeding and sensor data over Wi-Fi to Supabase.',
          style: TextStyle(color: Color(0xff6b6e6b)),
        ),
      ],
    ),
  );
}
