import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/receta.dart';
import '../../providers/receta_provider.dart';
import '../../utils/date_helpers.dart';

class RecetaDetailScreen extends StatelessWidget {
  const RecetaDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final receta = ModalRoute.of(context)!.settings.arguments as RecetaModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(receta.nombreMedicamento),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar',
            onPressed: () => Navigator.pushNamed(
              context,
              '/receta-form',
              arguments: receta,
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _onMenuSelected(context, value, receta),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'toggle',
                child: Row(
                  children: [
                    Icon(
                      receta.activa ? Icons.pause : Icons.play_arrow,
                      color: receta.activa ? Colors.orange : Colors.green,
                    ),
                    const SizedBox(width: 12),
                    Text(receta.activa ? 'Desactivar' : 'Activar'),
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
          _buildStatusCard(context, receta),
          const SizedBox(height: 16),
          _buildInfoSection(context, receta),
          const SizedBox(height: 16),
          _buildDosisSection(context, receta),
          const SizedBox(height: 16),
          _buildScheduleSection(context, receta),
          if (receta.notas != null && receta.notas!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildNotesSection(context, receta),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, RecetaModel receta) {
    return Card(
      color: receta.activa ? Colors.green[50] : Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              receta.activa ? Icons.check_circle : Icons.pause_circle,
              color: receta.activa ? Colors.green : Colors.grey,
              size: 40,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receta.activa ? 'Receta activa' : 'Receta desactivada',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: receta.activa ? Colors.green[800] : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'CN: ${receta.cn}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Switch(
              value: receta.activa,
              onChanged: (_) => _toggleReceta(context, receta),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, RecetaModel receta) {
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
            _infoRow(Icons.medication, 'Nombre', receta.nombreMedicamento),
            _infoRow(Icons.science, 'Principio activo', receta.principioActivo),
            _infoRow(Icons.calendar_today, 'Fecha de registro', DateHelpers.formatDate(receta.fechaRegistro)),
            if (receta.fechaInicio != null)
              _infoRow(Icons.event, 'Fecha inicio', DateHelpers.formatDate(receta.fechaInicio)),
            if (receta.fechaFin != null)
              _infoRow(Icons.event_busy, 'Fecha fin', DateHelpers.formatDate(receta.fechaFin)),
          ],
        ),
      ),
    );
  }

  Widget _buildDosisSection(BuildContext context, RecetaModel receta) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dosis y frecuencia',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _infoRow(Icons.medication_liquid, 'Dosis', '${receta.dosisCantidad} ${receta.dosisUnidad}'),
            if (receta.dosisNota != null && receta.dosisNota!.isNotEmpty)
              _infoRow(Icons.note, 'Nota dosis', receta.dosisNota!),
            _infoRow(Icons.schedule, 'Frecuencia', 'Cada ${receta.frecuenciaHoras} horas'),
            _infoRow(Icons.access_time, 'Primera toma', DateHelpers.formatTime(receta.horaPrimeraToma)),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleSection(BuildContext context, RecetaModel receta) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Proxima toma',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (receta.proximaToma != null && receta.activa)
              _infoRow(
                Icons.alarm,
                'Proxima toma',
                '${DateHelpers.formatTime(receta.proximaToma)} (${DateHelpers.timeUntil(receta.proximaToma)})',
              )
            else if (!receta.activa)
              _infoRow(Icons.pause, 'Estado', 'Desactivada - sin proxima toma')
            else
              _infoRow(Icons.question_mark, 'Proxima toma', 'No programada'),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context, RecetaModel receta) {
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
            Text(
              receta.notas!,
              style: const TextStyle(fontSize: 15),
            ),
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

  void _onMenuSelected(BuildContext context, String value, RecetaModel receta) {
    switch (value) {
      case 'toggle':
        _toggleReceta(context, receta);
        break;
      case 'delete':
        _confirmDelete(context, receta);
        break;
    }
  }

  Future<void> _toggleReceta(BuildContext context, RecetaModel receta) async {
    final recetaProvider = context.read<RecetaProvider>();
    final success = await recetaProvider.toggle(receta.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (receta.activa ? 'Receta desactivada' : 'Receta activada')
              : (recetaProvider.errorMessage ?? 'Error al cambiar estado'),
        ),
        backgroundColor: success ? null : Theme.of(context).colorScheme.error,
      ),
    );
    if (success && context.mounted) {
      Navigator.pop(context);
    }
  }

  void _confirmDelete(BuildContext context, RecetaModel receta) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar receta'),
        content: Text(
          '¿Eliminar la receta de "${receta.nombreMedicamento}"? Esta accion no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<RecetaProvider>().delete(receta.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success ? 'Receta eliminada' : (context.read<RecetaProvider>().errorMessage ?? 'Error al eliminar la receta'),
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
