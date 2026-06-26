import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/inventario_provider.dart';
import '../../models/medicamento.dart';
import '../../utils/form_validators.dart';

class InventarioFormScreen extends StatefulWidget {
  const InventarioFormScreen({super.key});

  @override
  State<InventarioFormScreen> createState() => _InventarioFormScreenState();
}

class _InventarioFormScreenState extends State<InventarioFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cnController = TextEditingController();
  final _cantidadController = TextEditingController(text: '1');
  final _notasController = TextEditingController();

  String _unidadMedida = 'PASTILLA';
  DateTime? _caducidad;
  MedicamentoModel? _medicamento;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is MedicamentoModel) {
        setState(() {
          _medicamento = args;
          _cnController.text = args.cn;
        });
      }
    });
  }

  @override
  void dispose() {
    _cnController.dispose();
    _cantidadController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _selectFechaCaducidad() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _caducidad ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _caducidad = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_medicamento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Busca un medicamento primero')),
      );
      return;
    }

    final data = {
      'cn': _medicamento!.cn,
      'cantidad': int.parse(_cantidadController.text),
      'unidadMedida': _unidadMedida,
      'caducidad': _caducidad != null ? DateFormat('yyyy-MM-dd').format(_caducidad!) : null,
      'notas': _notasController.text.isEmpty ? null : _notasController.text,
    };

    final inventario = context.read<InventarioProvider>();
    final success = await inventario.add(data);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicamento anadido al inventario')),
      );
      Navigator.pop(context);
    } else if (mounted && inventario.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(inventario.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anadir al inventario')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_medicamento != null)
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _medicamento!.nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(_medicamento!.principioActivo),
                      Text(_medicamento!.laboratorio),
                    ],
                  ),
                ),
              )
            else ...[
              TextField(
                controller: _cnController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Codigo Nacional',
                  border: OutlineInputBorder(),
                ),
                enabled: _medicamento == null,
              ),
              const SizedBox(height: 8),
              Text(
                'Busca el medicamento primero en "Buscar medicamento"',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cantidadController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cantidad',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => FormValidators.positiveInt(v, 'Cantidad'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _unidadMedida,
                    decoration: const InputDecoration(
                      labelText: 'Unidad',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      'PASTILLA', 'CAPSULA', 'SOBRE', 'ML', 'GOTAS',
                      'GRAMOS', 'INYECCION', 'CREMA', 'SPRAY',
                    ].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                    onChanged: (v) => setState(() => _unidadMedida = v ?? 'PASTILLA'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Fecha caducidad'),
              subtitle: Text(
                _caducidad != null
                    ? DateFormat('dd/MM/yyyy').format(_caducidad!)
                    : 'Sin fecha',
              ),
              onTap: _selectFechaCaducidad,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notasController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notas',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Anadir al inventario'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
