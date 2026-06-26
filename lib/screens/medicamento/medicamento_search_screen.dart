import 'package:flutter/material.dart';
import '../../services/medicamento_service.dart';
import '../../models/medicamento.dart';

class MedicamentoSearchScreen extends StatefulWidget {
  const MedicamentoSearchScreen({super.key});

  @override
  State<MedicamentoSearchScreen> createState() => _MedicamentoSearchScreenState();
}

class _MedicamentoSearchScreenState extends State<MedicamentoSearchScreen> {
  final _searchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<MedicamentoModel> _results = [];
  MedicamentoModel? _selected;
  bool _isLoading = false;
  String? _error;
  bool _searched = false;
  bool _searchByCn = true;

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) return;
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _results = [];
      _selected = null;
      _searched = true;
    });

    final result = _searchByCn
        ? await MedicamentoService.buscar(query)
        : await MedicamentoService.buscarPorNombre(query);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success']) {
        if (result['medicamentos'] != null) {
          _results = List<MedicamentoModel>.from(result['medicamentos']);
        } else if (result['medicamento'] != null) {
          _results = [result['medicamento']];
        }
        if (_results.isEmpty) {
          _error = 'No se encontraron medicamentos';
        }
      } else {
        _error = result['error'];
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar medicamento')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Codigo CN'), icon: Icon(Icons.tag)),
                ButtonSegment(value: false, label: Text('Nombre'), icon: Icon(Icons.abc)),
              ],
              selected: {_searchByCn},
              onSelectionChanged: (selected) {
                setState(() {
                  _searchByCn = selected.first;
                  _results = [];
                  _selected = null;
                  _error = null;
                  _searched = false;
                  _searchController.clear();
                });
              },
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _searchController,
                      keyboardType: _searchByCn ? TextInputType.number : TextInputType.text,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: _searchByCn ? 'Codigo Nacional' : 'Nombre del medicamento',
                        hintText: _searchByCn ? 'Ej: 123456' : 'Ej: Paracetamol',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.search),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Introduce un valor';
                        return null;
                      },
                      onFieldSubmitted: (_) => _search(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _search,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Buscar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_error!, style: TextStyle(color: Colors.red[700])),
                      ),
                    ],
                  ),
                ),
              )
            else if (_selected != null)
              Expanded(
                child: ListView(
                  children: [
                    _buildDetailCard(_selected!),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              '/receta-form',
                              arguments: _selected,
                            ),
                            icon: const Icon(Icons.receipt_long),
                            label: const Text('Anadir receta'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              '/inventario-form',
                              arguments: _selected,
                            ),
                            icon: const Icon(Icons.inventory_2),
                            label: const Text('Anadir inventario'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else if (_results.length == 1)
              Expanded(
                child: ListView(
                  children: [
                    _buildDetailCard(_results.first),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              '/receta-form',
                              arguments: _results.first,
                            ),
                            icon: const Icon(Icons.receipt_long),
                            label: const Text('Anadir receta'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              '/inventario-form',
                              arguments: _results.first,
                            ),
                            icon: const Icon(Icons.inventory_2),
                            label: const Text('Anadir inventario'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else if (_results.length > 1)
              Expanded(
                child: ListView.separated(
                  itemCount: _results.length,
                  separatorBuilder: (_, i) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final m = _results[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.medication, color: Theme.of(context).colorScheme.primary),
                        ),
                        title: Text(m.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(m.principioActivo),
                        trailing: m.requiereReceta
                            ? const Icon(Icons.receipt_long, size: 20, color: Colors.orange)
                            : null,
                        onTap: () => setState(() => _selected = m),
                      ),
                    );
                  },
                ),
              )
            else if (!_searched)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text(
                        _searchByCn
                            ? 'Busca por Codigo Nacional del medicamento'
                            : 'Busca por nombre del medicamento',
                        style: TextStyle(color: Colors.grey[500], fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(MedicamentoModel m) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.nombre,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _infoRow('Principio activo', m.principioActivo),
            _infoRow('CN', m.cn),
            _infoRow('Laboratorio', m.laboratorio),
            _infoRow('Forma farmaceutica', m.formaFarmaceutica ?? '-'),
            _infoRow('Via de administracion', m.viaAdministracion ?? '-'),
            _infoRow('Dosis', m.dosis ?? '-'),
            _infoRow('Requiere receta', m.requiereReceta ? 'Si' : 'No'),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
