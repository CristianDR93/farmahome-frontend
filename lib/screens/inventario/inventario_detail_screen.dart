import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/inventario.dart';
import '../../models/enums/estado_medicamento.dart';
import '../../providers/inventario_provider.dart';
import '../../utils/date_helpers.dart';

class InventarioDetailScreen extends StatelessWidget {
  const InventarioDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as InventarioModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.nombreMedicamento),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => _onMenuSelected(context, value, item),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'consumir',
                child: Row(
                  children: [
                    Icon(Icons.remove_circle_outline, color: Colors.orange),
                    SizedBox(width: 12),
                    Text('Consumir stock'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Eliminar', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatusCard(context, item),
          const SizedBox(height: 16),
          _buildInfoSection(context, item),
          const SizedBox(height: 16),
          _buildStockSection(context, item),
          const SizedBox(height: 16),
          _buildDatesSection(context, item),
          if (item.notas != null && item.notas!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildNotesSection(context, item),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, InventarioModel item) {
    final (color, label, icon) = _estadoInfo(item.estado);

    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CN: ${item.cn}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, InventarioModel item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informacion del medicamento',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _infoRow(Icons.medication, 'Nombre', item.nombreMedicamento),
            _infoRow(Icons.science, 'Principio activo', item.principioActivo),
            if (item.laboratorio != null && item.laboratorio!.isNotEmpty)
              _infoRow(Icons.business, 'Laboratorio', item.laboratorio!),
          ],
        ),
      ),
    );
  }

  Widget _buildStockSection(BuildContext context, InventarioModel item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock actual',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _infoRow(
                    Icons.inventory_2,
                    'Cantidad',
                    '${item.cantidad} ${item.unidadMedida.name}',
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showConsumirDialog(context, item),
                  icon: const Icon(Icons.remove_circle_outline),
                  label: const Text('Consumir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatesSection(BuildContext context, InventarioModel item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fechas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _infoRow(Icons.calendar_today, 'Fecha de registro', DateHelpers.formatDate(item.fechaRegistro)),
            if (item.caducidad != null)
              _infoRow(
                Icons.event_busy,
                'Caducidad',
                DateHelpers.formatDate(item.caducidad),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context, InventarioModel item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(item.notas!, style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (Color, String, IconData) _estadoInfo(EstadoMedicamento estado) {
    switch (estado) {
      case EstadoMedicamento.caducado:
        return (Colors.red, 'Caducado', Icons.error);
      case EstadoMedicamento.stockBajo:
        return (Colors.orange, 'Stock bajo', Icons.warning);
      case EstadoMedicamento.proximoCaducar:
        return (Colors.amber, 'Proximo a caducar', Icons.info_outline);
      case EstadoMedicamento.ok:
        return (Colors.green, 'Estado correcto', Icons.check_circle);
    }
  }

  void _onMenuSelected(BuildContext context, String value, InventarioModel item) {
    switch (value) {
      case 'consumir':
        _showConsumirDialog(context, item);
        break;
      case 'delete':
        _confirmDelete(context, item);
        break;
    }
  }

  void _showConsumirDialog(BuildContext context, InventarioModel item) {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Consumir stock'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stock actual: ${item.cantidad} ${item.unidadMedida.name}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Cantidad a restar',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Introduce una cantidad';
                  final n = int.tryParse(v);
                  if (n == null || n < 1) return 'Debe ser un numero positivo';
                  if (n > item.cantidad) return 'No puedes consumir mas de ${item.cantidad}';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final qty = int.parse(controller.text);
              Navigator.pop(context);
              final success = await context.read<InventarioProvider>().consumir(item.id, qty);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success
                        ? 'Stock actualizado: ${item.cantidad - qty} ${item.unidadMedida.name}'
                        : (context.read<InventarioProvider>().errorMessage ?? 'Error al consumir stock'),
                  ),
                  backgroundColor: success ? null : Theme.of(context).colorScheme.error,
                ),
              );
              if (success && context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, InventarioModel item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar del inventario'),
        content: Text(
          '¿Eliminar "${item.nombreMedicamento}" del inventario? Esta accion no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<InventarioProvider>().delete(item.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success
                        ? 'Medicamento eliminado del inventario'
                        : (context.read<InventarioProvider>().errorMessage ?? 'Error al eliminar del inventario'),
                  ),
                  backgroundColor: success ? null : Theme.of(context).colorScheme.error,
                ),
              );
              if (success && context.mounted) {
                Navigator.pop(context);
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
