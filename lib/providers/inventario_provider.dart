import 'package:flutter/material.dart';
import '../models/inventario.dart';
import '../services/inventario_service.dart';

class InventarioProvider extends ChangeNotifier {
  List<InventarioModel> _inventario = [];
  List<InventarioModel> _alertas = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<InventarioModel> get inventario => _inventario;
  List<InventarioModel> get alertas => _alertas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalItems => _inventario.length;

  Future<void> loadInventario() async {
    _isLoading = true;
    notifyListeners();

    try {
      _inventario = await InventarioService.getInventario();
    } catch (e) {
      _errorMessage = 'Error al cargar inventario';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAlertas() async {
    try {
      _alertas = await InventarioService.getAlertas();
      notifyListeners();
    } catch (e) {
      _alertas = [];
    }
  }

  Future<bool> add(Map<String, dynamic> data) async {
    try {
      final result = await InventarioService.add(data);
      if (result['success']) {
        await loadInventario();
        await loadAlertas();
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

  Future<bool> consumir(int id, int cantidad) async {
    try {
      final result = await InventarioService.consumir(id, cantidad);
      if (result['success']) {
        await loadInventario();
        await loadAlertas();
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
      final success = await InventarioService.delete(id);
      if (success) {
        await loadInventario();
        await loadAlertas();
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
