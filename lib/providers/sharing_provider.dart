// /lib/providers/sharing_provider.dart
// Agent C: ChangeNotifier wrapper around SharingService for UI state.

import 'package:flutter/foundation.dart';

import '../services/sharing_service.dart';

class SharingProvider extends ChangeNotifier {
  final SharingService _svc;

  SharingProvider(this._svc);

  SharingState get state => _svc.state;
  String? get statusMessage => _svc.statusMessage;
  double? get progress => _svc.transferProgress;
  String? get error => _svc.lastError;

  Future<void> initialize() async {
    await _svc.initialize();
  }

  Future<void> createGroup() async {
    await _svc.createSharingGroup();
    notifyListeners();
  }

  Future<void> sendProfile() async {
    await _svc.sendProfile();
    notifyListeners();
  }

  Future<void> receivePackage() async {
    await _svc.receivePackage();
    notifyListeners();
  }

  Future<void> importPackage() async {
    final package = await _svc.receivePackage();
    if (package != null) {
      await _svc.importPackage(package);
    }
    notifyListeners();
  }

  void reset() {
    _svc.resetState();
    notifyListeners();
  }
}
