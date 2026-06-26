import 'package:flutter_test/flutter_test.dart';
import 'package:farma_home/models/receta.dart';
import 'package:farma_home/models/medicamento.dart';
import 'package:farma_home/models/inventario.dart';

void main() {
  group('RecetaModel.fromJson', () {
    test('parses complete JSON', () {
      final json = {
        'id': 1,
        'medicamentoId': 10,
        'cn': '123456',
        'nombreMedicamento': 'Ibuprofeno',
        'principioActivo': 'Ibuprofeno',
        'dosisCantidad': 2,
        'dosisUnidad': 'PASTILLA',
        'dosisNota': 'Tomar con comida',
        'frecuenciaHoras': 8,
        'horaPrimeraToma': '08:00:00',
        'activa': true,
        'fechaInicio': '2025-01-01',
        'fechaFin': '2025-06-01',
        'notas': 'Tratamiento completo',
        'fechaRegistro': '2025-01-01T10:00:00',
        'proximaToma': '16:00:00',
      };

      final receta = RecetaModel.fromJson(json);

      expect(receta.id, 1);
      expect(receta.medicamentoId, 10);
      expect(receta.cn, '123456');
      expect(receta.nombreMedicamento, 'Ibuprofeno');
      expect(receta.dosisCantidad, 2);
      expect(receta.dosisUnidad, 'PASTILLA');
      expect(receta.dosisNota, 'Tomar con comida');
      expect(receta.frecuenciaHoras, 8);
      expect(receta.activa, true);
      expect(receta.fechaInicio, '2025-01-01');
      expect(receta.fechaFin, '2025-06-01');
      expect(receta.notas, 'Tratamiento completo');
      expect(receta.proximaToma, '16:00:00');
    });

    test('defaults activa to true when missing', () {
      final json = {
        'id': 1,
        'medicamentoId': 10,
        'cn': '123',
        'nombreMedicamento': 'Test',
        'principioActivo': 'Test',
        'dosisCantidad': 1,
        'dosisUnidad': 'PASTILLA',
        'frecuenciaHoras': 8,
        'horaPrimeraToma': '08:00:00',
        'fechaRegistro': '2025-01-01',
      };

      final receta = RecetaModel.fromJson(json);
      expect(receta.activa, true);
    });

    test('handles null optional fields', () {
      final json = {
        'id': 1,
        'medicamentoId': 10,
        'cn': '123',
        'nombreMedicamento': 'Test',
        'principioActivo': 'Test',
        'dosisCantidad': 1,
        'dosisUnidad': 'PASTILLA',
        'frecuenciaHoras': 8,
        'horaPrimeraToma': '08:00:00',
        'fechaRegistro': '2025-01-01',
      };

      final receta = RecetaModel.fromJson(json);
      expect(receta.dosisNota, isNull);
      expect(receta.fechaInicio, isNull);
      expect(receta.fechaFin, isNull);
      expect(receta.notas, isNull);
      expect(receta.proximaToma, isNull);
    });
  });

  group('MedicamentoModel.fromJson', () {
    test('parses complete JSON', () {
      final json = {
        'id': 1,
        'cn': '654321',
        'nombre': 'Paracetamol',
        'principioActivo': 'Paracetamol',
        'laboratorio': 'LabTest',
        'formaFarmaceutica': 'Tableta',
        'viaAdministracion': 'Oral',
        'dosis': '500mg',
        'tipoPrescripcion': 'General',
        'requiereReceta': true,
      };

      final med = MedicamentoModel.fromJson(json);

      expect(med.id, 1);
      expect(med.cn, '654321');
      expect(med.nombre, 'Paracetamol');
      expect(med.laboratorio, 'LabTest');
      expect(med.formaFarmaceutica, 'Tableta');
      expect(med.requiereReceta, true);
    });

    test('defaults requiereReceta to false', () {
      final json = {
        'id': 1,
        'cn': '123',
        'nombre': 'Test',
        'principioActivo': 'Test',
        'laboratorio': 'Lab',
      };

      final med = MedicamentoModel.fromJson(json);
      expect(med.requiereReceta, false);
    });

    test('handles null optional fields', () {
      final json = {
        'id': 1,
        'cn': '123',
        'nombre': 'Test',
        'principioActivo': 'Test',
        'laboratorio': 'Lab',
      };

      final med = MedicamentoModel.fromJson(json);
      expect(med.formaFarmaceutica, isNull);
      expect(med.viaAdministracion, isNull);
      expect(med.dosis, isNull);
      expect(med.tipoPrescripcion, isNull);
    });
  });

  group('InventarioModel.fromJson', () {
    test('parses complete JSON', () {
      final json = {
        'id': 1,
        'medicamentoId': 10,
        'cn': '111222',
        'nombreMedicamento': 'Aspirina',
        'principioActivo': 'Acido acetilsalicilico',
        'laboratorio': 'Bayer',
        'cantidad': 20,
        'unidadMedida': 'PASTILLA',
        'caducidad': '2026-12-31',
        'notas': 'Guardar en lugar fresco',
        'fechaRegistro': '2025-01-01',
        'estado': 'ok',
      };

      final inv = InventarioModel.fromJson(json);

      expect(inv.id, 1);
      expect(inv.cantidad, 20);
      expect(inv.unidadMedida.name, 'pastilla');
      expect(inv.estado.name, 'ok');
      expect(inv.caducidad, '2026-12-31');
      expect(inv.notas, 'Guardar en lugar fresco');
    });

    test('parses different estados', () {
      for (final estado in ['ok', 'stockBajo', 'proximoCaducar', 'caducado']) {
        final json = {
          'id': 1,
          'medicamentoId': 1,
          'cn': '1',
          'nombreMedicamento': 'Test',
          'principioActivo': 'Test',
          'cantidad': 1,
          'unidadMedida': 'PASTILLA',
          'fechaRegistro': '2025-01-01',
          'estado': estado,
        };
        final inv = InventarioModel.fromJson(json);
        expect(inv.estado.name, estado);
      }
    });

    test('handles null optional fields', () {
      final json = {
        'id': 1,
        'medicamentoId': 1,
        'cn': '1',
        'nombreMedicamento': 'Test',
        'principioActivo': 'Test',
        'cantidad': 1,
        'unidadMedida': 'PASTILLA',
        'fechaRegistro': '2025-01-01',
        'estado': 'ok',
      };

      final inv = InventarioModel.fromJson(json);
      expect(inv.laboratorio, isNull);
      expect(inv.caducidad, isNull);
      expect(inv.notas, isNull);
    });
  });
}
