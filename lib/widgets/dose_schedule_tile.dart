import 'package:flutter/material.dart';
import '../models/receta.dart';
import '../utils/date_helpers.dart';

class DoseScheduleTile extends StatelessWidget {
  final RecetaModel receta;
  final VoidCallback? onTap;

  const DoseScheduleTile({
    super.key,
    required this.receta,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final proximaToma = receta.proximaToma;
    final timeUntil = proximaToma != null ? DateHelpers.timeUntil(proximaToma) : null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.medication,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
        title: Text(
          receta.nombreMedicamento,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${receta.dosisCantidad} ${receta.dosisUnidad} cada ${receta.frecuenciaHoras}h',
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        trailing: timeUntil != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  timeUntil,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
