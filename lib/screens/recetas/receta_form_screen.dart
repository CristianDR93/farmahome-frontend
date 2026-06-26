import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/receta_provider.dart';
import '../../models/receta.dart';
import '../../models/medicamento.dart';
import '../../utils/form_validators.dart';

class RecetaFormScreen extends StatefulWidget {
  const RecetaFormScreen({super.key});

  @override
  State<RecetaFormScreen> createState() => _RecetaFormScreenState();
}

class _RecetaFormScreenState extends State<RecetaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cnController = TextEditingController();
  final _dosisCantidadController = TextEditingController(text: '1');
  final _dosisUnidadController = TextEditingController(text: 'PASTILLA');
  final _dosisNotaController = TextEditingController();
  final _frecuenciaController = TextEditingController(text: '8');
  final _notasController = TextEditingController();

  TimeOfDay _horaPrimeraToma = TimeOfDay.now();
  DateTime _fechaInicio = DateTime.now();
  DateTime? _fechaFin;
  MedicamentoModel? _medicamento;
  RecetaModel? _editingReceta;

  bool get _isEditing => _editingReceta != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is RecetaModel) {
        _loadRecetaForEdit(args);
      } else if (args is MedicamentoModel) {
        setState(() {
          _medicamento = args;
          _cnController.text = args.cn;
        });
      }
    });
  }

  void _loadRecetaForEdit(RecetaModel receta) {
    _editingReceta = receta;
    _cnController.text = receta.cn;
    _dosisCantidadController.text = receta.dosisCantidad.toString();
    _dosisUnidadController.text = receta.dosisUnidad;
    _dosisNotaController.text = receta.dosisNota ?? '';
    _frecuenciaController.text = receta.frecuenciaHoras.toString();
    _notasController.text = receta.notas ?? '';

    final horaParts = receta.horaPrimeraToma.split(':');
    _horaPrimeraToma = TimeOfDay(
      hour: int.parse(horaParts[0]),
      minute: int.parse(horaParts[1]),
    );

    if (receta.fechaInicio != null) {
      _fechaInicio = DateTime.parse(receta.fechaInicio!);
    }
    if (receta.fechaFin != null) {
      _fechaFin = DateTime.parse(receta.fechaFin!);
    }

    setState(() {
      _medicamento = MedicamentoModel(
        id: receta.medicamentoId,
        cn: receta.cn,
        nombre: receta.nombreMedicamento,
        principioActivo: receta.principioActivo,
        laboratorio: '',
        requiereReceta: false,
      );
    });
  }

  @override
  void dispose() {
    _cnController.dispose();
    _dosisCantidadController.dispose();
    _dosisUnidadController.dispose();
    _dosisNotaController.dispose();
    _frecuenciaController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _horaPrimeraToma,
    );
    if (picked != null) {
      setState(() => _horaPrimeraToma = picked);
    }
  }

  Future<void> _selectFechaInicio() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _fechaInicio = picked);
    }
  }

  Future<void> _selectFechaFin() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _fechaFin = picked);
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

    final horaStr =
        '${_horaPrimeraToma.hour.toString().padLeft(2, '0')}:${_horaPrimeraToma.minute.toString().padLeft(2, '0')}:00';

    final data = {
      'cn': _medicamento!.cn,
      'dosisCantidad': int.parse(_dosisCantidadController.text),
      'dosisUnidad': _dosisUnidadController.text,
      'dosisNota': _dosisNotaController.text.isEmpty ? null : _dosisNotaController.text,
      'frecuenciaHoras': int.parse(_frecuenciaController.text),
      'horaPrimeraToma': horaStr,
      'fechaInicio': DateFormat('yyyy-MM-dd').format(_fechaInicio),
      'fechaFin': _fechaFin != null ? DateFormat('yyyy-MM-dd').format(_fechaFin!) : null,
      'notas': _notasController.text.isEmpty ? null : _notasController.text,
    };

    final receta = context.read<RecetaProvider>();
    final success = _isEditing
        ? await receta.update(_editingReceta!.id, data)
        : await receta.create(data);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditing ? 'Receta actualizada' : 'Receta creada')),
      );
      Navigator.pop(context);
    } else if (mounted && receta.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(receta.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar receta' : 'Nueva receta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_medicamento != null)
              Card(
                color: Colors.blue[50],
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
            const Text(
              'Dosis',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dosisCantidadController,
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
                    initialValue: _dosisUnidadController.text,
                    decoration: const InputDecoration(
                      labelText: 'Unidad',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      'PASTILLA', 'CAPSULA', 'SOBRE', 'ML', 'GOTAS',
                      'GRAMOS', 'INYECCION', 'CREMA', 'SPRAY',
                    ].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                    onChanged: (v) => _dosisUnidadController.text = v ?? 'PASTILLA',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dosisNotaController,
              decoration: const InputDecoration(
                labelText: 'Nota (ej: tomar con comida)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Frecuencia',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Cada '),
                Expanded(
                  child: TextFormField(
                    controller: _frecuenciaController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    validator: (v) => FormValidators.positiveInt(v, 'Frecuencia'),
                  ),
                ),
                const Text(' horas'),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Hora primera toma'),
              subtitle: Text(_horaPrimeraToma.format(context)),
              onTap: _selectTime,
            ),
            const SizedBox(height: 24),
            const Text(
              'Fechas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Fecha inicio'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(_fechaInicio)),
              onTap: _selectFechaInicio,
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Fecha fin (opcional)'),
              subtitle: Text(
                _fechaFin != null ? DateFormat('dd/MM/yyyy').format(_fechaFin!) : 'Sin limite',
              ),
              onTap: _selectFechaFin,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notasController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notas adicionales',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(_isEditing ? 'Guardar cambios' : 'Crear receta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
