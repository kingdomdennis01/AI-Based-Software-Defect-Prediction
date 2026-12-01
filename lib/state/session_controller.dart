import 'package:flutter/foundation.dart';

import '../models/prediction_history_item.dart';
import '../models/prediction_result.dart';
import '../services/api_client.dart';

class SessionController extends ChangeNotifier {
  SessionController({
    ApiClient? apiClient,
    bool bootstrap = true,
  }) : _api = apiClient ?? ApiClient() {
    if (bootstrap) {
      restoreSession();
    } else {
      _ready = true;
    }
  }

  final ApiClient _api;

  bool _ready = false;
  bool _busy = false;
  String? _email;
  String? _error;
  List<PredictionHistoryItem> _history = [];

  bool get ready => _ready;
  bool get busy => _busy;
  bool get isSignedIn => _email != null;
  String? get email => _email;
  String? get error => _error;
  List<PredictionHistoryItem> get history => List.unmodifiable(_history);

  int get totalPredictions => _history.length;

  int get defectiveCount =>
      _history.where((item) => item.predictedDefect).length;

  int get cleanCount => totalPredictions - defectiveCount;

  double get averageProbability {
    if (_history.isEmpty) {
      return 0;
    }
    final sum = _history.fold<double>(
      0,
      (total, item) => total + item.probabilityOfDefect,
    );
    return sum / _history.length;
  }

  Future<void> restoreSession() async {
    _email = await _api.currentEmail();
    if (_email != null) {
      await _refreshHistoryQuietly();
    }
    _ready = true;
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    return _run(() async {
      await _api.register(email: email, password: password);
      await _api.login(email: email, password: password);
      _email = email.trim().toLowerCase();
      await _refreshHistoryQuietly();
    });
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    return _run(() async {
      await _api.login(email: email, password: password);
      _email = await _api.currentEmail() ?? email.trim().toLowerCase();
      await _refreshHistoryQuietly();
    });
  }

  Future<void> logout() async {
    await _api.logout();
    _email = null;
    _history = [];
    _error = null;
    notifyListeners();
  }

  Future<PredictionResult?> predict(Map<String, double> features) async {
    PredictionResult? result;
    final ok = await _run(() async {
      result = await _api.predict(features);
      await _refreshHistoryQuietly();
    });
    return ok ? result : null;
  }

  Future<void> refreshHistory() async {
    await _run(_refreshHistoryQuietly);
  }

  Future<void> _refreshHistoryQuietly() async {
    _history = await _api.history();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
