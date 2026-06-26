import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/receta_provider.dart';
import '../../providers/inventario_provider.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/dose_schedule_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecetaProvider>().loadRecetas();
      context.read<RecetaProvider>().loadProximas();
      context.read<InventarioProvider>().loadInventario();
      context.read<InventarioProvider>().loadAlertas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final recetas = context.watch<RecetaProvider>();
    final inventario = context.watch<InventarioProvider>();

    final pages = [
      _buildDashboard(context, auth, recetas, inventario),
      _buildRecetasSection(context, recetas),
      _buildInventarioSection(context, inventario),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FarmaHome'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.pushNamed(context, '/medicamento-search'),
            tooltip: 'Buscar medicamento',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            tooltip: 'Cerrar sesion',
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Recetas'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Inventario'),
        ],
      ),
      floatingActionButton: _buildFab(context, _currentIndex),
    );
  }

  Widget? _buildFab(BuildContext context, int index) {
    switch (index) {
      case 1:
        return FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/receta-form'),
          child: const Icon(Icons.add),
        );
      case 2:
        return FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, '/inventario-form'),
          child: const Icon(Icons.add),
        );
      default:
        return null;
    }
  }

  Widget _buildDashboard(
    BuildContext context,
    AuthProvider auth,
    RecetaProvider recetas,
    InventarioProvider inventario,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        await recetas.loadProximas();
        await inventario.loadAlertas();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola, ${auth.userEmail ?? 'Usuario'}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Resumen de tu medicacion',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (recetas.proximas.isNotEmpty) ...[
            Text(
              'Proximas tomas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...recetas.proximas.map((r) => DoseScheduleTile(receta: r)),
            const SizedBox(height: 16),
          ],
          if (inventario.alertas.isNotEmpty) ...[
            Text(
              'Alertas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.orange[800],
              ),
            ),
            const SizedBox(height: 8),
            ...inventario.alertas.map((inv) => Card(
              child: ListTile(
                leading: Icon(
                  inv.estado.name == 'caducado'
                      ? Icons.error
                      : inv.estado.name == 'stockBajo'
                          ? Icons.warning
                          : Icons.info_outline,
                  color: inv.estado.name == 'caducado'
                      ? Colors.red
                      : inv.estado.name == 'stockBajo'
                          ? Colors.orange
                          : Colors.amber,
                ),
                title: Text(inv.nombreMedicamento),
                subtitle: Text(
                  inv.estado.name == 'caducado'
                      ? 'Caducado'
                      : inv.estado.name == 'stockBajo'
                          ? 'Stock bajo: ${inv.cantidad} ${inv.unidadMedida.name}'
                          : 'Proximo a caducar',
                ),
              ),
            )),
          ] else ...[
            const SizedBox(height: 40),
            Center(
              child: Column(
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.green[300]),
                  const SizedBox(height: 12),
                  Text(
                    'Todo correcto!',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecetasSection(BuildContext context, RecetaProvider recetas) {
    if (recetas.isLoading) {
      return const LoadingIndicator(message: 'Cargando recetas...');
    }

    if (recetas.recetas.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long,
        title: 'No tienes recetas aun',
        subtitle: 'Pulsa + para anadir una',
      );
    }

    return RefreshIndicator(
      onRefresh: () => recetas.loadRecetas(),
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: recetas.recetas.length,
        itemBuilder: (context, index) {
          final r = recetas.recetas[index];
          return Card(
            child: ListTile(
              leading: Icon(
                Icons.medication,
                color: r.activa ? Colors.green : Colors.grey,
              ),
              title: Text(
                r.nombreMedicamento,
                style: TextStyle(
                  decoration: r.activa ? null : TextDecoration.lineThrough,
                ),
              ),
              subtitle: Text('${r.dosisCantidad} ${r.dosisUnidad} cada ${r.frecuenciaHoras}h'),
              onTap: () => Navigator.pushNamed(context, '/receta-detail', arguments: r),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: r.activa,
                    onChanged: (_) => recetas.toggle(r.id),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDeleteReceta(context, recetas, r.id, r.nombreMedicamento);
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInventarioSection(BuildContext context, InventarioProvider inventario) {
    if (inventario.isLoading) {
      return const LoadingIndicator(message: 'Cargando inventario...');
    }

    if (inventario.inventario.isEmpty) {
      return const EmptyState(
        icon: Icons.inventory_2,
        title: 'Tu inventario esta vacio',
        subtitle: 'Pulsa + para anadir medicamentos',
      );
    }

    Color estadoColor(String estado) {
      switch (estado) {
        case 'caducado':
          return Colors.red;
        case 'proximoCaducar':
          return Colors.orange;
        case 'stockBajo':
          return Colors.amber;
        default:
          return Colors.green;
      }
    }

    return RefreshIndicator(
      onRefresh: () => inventario.loadInventario(),
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: inventario.inventario.length,
        itemBuilder: (context, index) {
          final inv = inventario.inventario[index];
          final color = estadoColor(inv.estado.name);
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.2),
                child: Icon(Icons.medication, color: color),
              ),
              title: Text(inv.nombreMedicamento),
              subtitle: Text(
                '${inv.cantidad} ${inv.unidadMedida.name}'
                '${inv.caducidad != null ? ' - Cad: ${inv.caducidad}' : ''}',
              ),
              onTap: () => Navigator.pushNamed(context, '/inventario-detail', arguments: inv),
              trailing: PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'consumir', child: Text('Consumir')),
                  const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                ],
                onSelected: (value) {
                  if (value == 'consumir') {
                    _showConsumirDialog(context, inv.id, inventario);
                  } else if (value == 'delete') {
                    _confirmDeleteInventario(context, inventario, inv.id, inv.nombreMedicamento);
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDeleteReceta(BuildContext context, RecetaProvider recetas, int id, String nombre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar receta'),
        content: Text('¿Eliminar la receta de "$nombre"? Esta accion no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await recetas.delete(id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Receta eliminada' : (recetas.errorMessage ?? 'Error al eliminar la receta')),
                  backgroundColor: success ? null : Theme.of(context).colorScheme.error,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteInventario(BuildContext context, InventarioProvider inventario, int id, String nombre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar del inventario'),
        content: Text('¿Eliminar "$nombre" del inventario? Esta accion no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await inventario.delete(id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Medicamento eliminado del inventario' : (inventario.errorMessage ?? 'Error al eliminar del inventario')),
                  backgroundColor: success ? null : Theme.of(context).colorScheme.error,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showConsumirDialog(BuildContext context, int id, InventarioProvider inventario) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Consumir stock'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Cantidad a restar',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              final qty = int.tryParse(controller.text);
              if (qty != null && qty > 0) {
                inventario.consumir(id, qty).then((success) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Stock actualizado' : (inventario.errorMessage ?? 'Error al consumir stock')),
                      backgroundColor: success ? null : Theme.of(context).colorScheme.error,
                    ),
                  );
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
}
