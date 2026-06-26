import 'package:flutter/material.dart';
import '../models/receta.dart';
import '../services/receta_service.dart';
import '../services/notification_service.dart';

class RecetaProvider extends ChangeNotifier {
  List<RecetaModel> _recetas = [];
  List<RecetaModel> _proximas = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<RecetaModel> get recetas => _recetas;
  List<RecetaModel> get proximas => _proximas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<RecetaModel> get recetasActivas =>
      _recetas.where((r) => r.activa).toList();

  List<RecetaModel> get recetasInactivas =>
      _recetas.where((r) => !r.activa).toList();

  Future<void> loadRecetas() async {
    _isLoading = true;
    notifyListeners();

    try {
      _recetas = await RecetaService.getRecetas();
      for (final r in recetasActivas) {
        await NotificationService.scheduleReceta(r);
      }
    } catch (e) {
      _errorMessage = 'Error al cargar recetas';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadProximas() async {
    try {
      _proximas = await RecetaService.getProximas();
      notifyListeners();
    } catch (e) {
      _proximas = [];
    }
  }

  Future<bool> create(Map<String, dynamic> data) async {
    try {
      final result = await RecetaService.create(data);
      if (result['success']) {
        await loadRecetas();
        await loadProximas();
        final receta = result['receta'] as RecetaModel;
        await NotificationService.scheduleReceta(receta);
        return true;
      } else {
        _errorMessage = result['error'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexion';
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(int id, Map<String, dynamic> data) async {
    try {
      final result = await RecetaService.update(id, data);
      if (result['success']) {
        await loadRecetas();
        await loadProximas();
        final receta = result['receta'] as RecetaModel;
        await NotificationService.scheduleReceta(receta);
        return true;
      } else {
        _errorMessage = result['error'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexion';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggle(int id) async {
    try {
      final result = await RecetaService.toggle(id);
      if (result['success']) {
        await loadRecetas();
        await loadProximas();
        final receta = result['receta'] as RecetaModel;
        if (receta.activa) {
          await NotificationService.scheduleReceta(receta);
        } else {
          await NotificationService.cancelReceta(receta.id);
        }
        return true;
      } else {
        _errorMessage = result['error'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexion';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      final success = await RecetaService.delete(id);
      if (success) {
        await NotificationService.cancelReceta(id);
        await loadRecetas();
        await loadProximas();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Error de conexion';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
