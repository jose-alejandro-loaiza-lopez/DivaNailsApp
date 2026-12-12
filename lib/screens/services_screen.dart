import 'package:flutter/material.dart';

import '../../application/app_container.dart';
import '../../domain/entities/service.dart';
import '../../domain/services/validators.dart';
import '../../services/app_data.dart';
import '../../utils/error_handler.dart';
import '../../utils/formatters.dart';
import '../../widgets/error_retry_view.dart';
import 'services/service_row.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _catalog = AppContainer.instance.catalog;
  final _changes = DataChangeTracker();

  List<Service> _services = [];
  bool _loading = true;
  String? _loadError;
  int _loadRequest = 0;
  final List<ServiceRowControllers> _rowControllers = [];
  final _newCtrl = ServiceRowControllers();
  String _search = '';

  List<Service> get _filteredServices {
    if (_search.isEmpty) return _services;
    final query = _search.toLowerCase();
    return _services
        .where((service) => service.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    AppData.instance.addListener(_onAppDataChanged);
    _loadServices();
  }

  @override
  void dispose() {
    AppData.instance.removeListener(_onAppDataChanged);
    _newCtrl.dispose();
    for (final controller in _rowControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onAppDataChanged() {
    final changed = _changes.poll();
    if (changed.contains(DataDomain.services)) {
      _loadServices();
    }
  }

  Future<void> _loadServices() async {
    final request = ++_loadRequest;
    _loadError = null;
    try {
      final services = await _catalog.loadSorted();
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _services = services;
        _loading = false;
        _syncControllers();
      });
    } catch (error) {
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _loading = false;
        _loadError = error.toString();
      });
    }
  }

  void _syncControllers() {
    while (_rowControllers.length < _services.length) {
      _rowControllers.add(ServiceRowControllers());
    }
    while (_rowControllers.length > _services.length) {
      _rowControllers.removeLast().dispose();
    }
    for (var i = 0; i < _services.length; i++) {
      final controller = _rowControllers[i];
      if (controller.name.text != _services[i].name) {
        controller.name.text = _services[i].name;
      }
      final priceText = formatPrice(_services[i].price);
      if (controller.price.text != priceText) {
        controller.price.text = priceText;
      }
    }
  }

  Future<void> _saveNew() async {
    try {
      await _catalog.create(
        name: _newCtrl.name.text,
        priceInput: _newCtrl.price.text,
      );
      _newCtrl.name.clear();
      _newCtrl.price.clear();
      AppData.instance.notifyChanged([
        DataDomain.services,
        DataDomain.appointments,
      ]);
      await _loadServices();
      ErrorHandler.showMessage('Servicio guardado');
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _saveRow(int index) async {
    if (index >= _rowControllers.length || index >= _services.length) return;
    final controller = _rowControllers[index];
    try {
      await _catalog.update(
        _services[index],
        name: controller.name.text,
        priceInput: controller.price.text,
      );
      AppData.instance.notifyChanged([
        DataDomain.services,
        DataDomain.appointments,
      ]);
      await _loadServices();
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  Future<void> _deleteService(int index) async {
    if (index >= _services.length) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar servicio'),
        content: Text('¿Eliminar "${_services[index].name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _catalog.delete(_services[index].id!);
      AppData.instance.notifyChanged([
        DataDomain.services,
        DataDomain.appointments,
      ]);
      await _loadServices();
      ErrorHandler.showMessage('Eliminado correctamente');
    } catch (error) {
      ErrorHandler.show(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Servicios'), centerTitle: true),
        body: ErrorRetryView(
          message: 'No se pudieron cargar los servicios',
          onRetry: _loadServices,
        ),
      );
    }
    final theme = Theme.of(context);
    final filteredServices = _filteredServices;
    return Scaffold(
      appBar: AppBar(title: const Text('Servicios'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar servicios...',
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          if (_search.isEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: TextField(
                        controller: _newCtrl.name,
                        focusNode: _newCtrl.nameFocus,
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'Servicio',
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: TextField(
                        controller: _newCtrl.price,
                        focusNode: _newCtrl.priceFocus,
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'Precio',
                          prefixText: '\$ ',
                        ),
                        style: const TextStyle(fontSize: 14),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Center(
                      child: IconButton(
                        icon: const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        onPressed: _saveNew,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_search.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Divider(height: 16, color: theme.dividerColor),
            ),
          if (_search.isNotEmpty) const SizedBox(height: 8),
          const ServiceHeaderRow(
            columns: ['Servicio', 'Precio (\$)'],
            flexes: [4, 1],
          ),
          Expanded(
            child: filteredServices.isEmpty
                ? Center(
                    child: Text(
                      _search.isEmpty ? 'Sin servicios' : 'Sin resultados',
                      style: TextStyle(color: theme.hintColor),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredServices.length,
                    itemExtent: 48,
                    itemBuilder: (context, index) {
                      final serviceIndex = _services.indexOf(
                        filteredServices[index],
                      );
                      final service = _services[serviceIndex];
                      return ServiceRow(
                        key: ValueKey('svc_${service.id}'),
                        controllers: _rowControllers[serviceIndex],
                        even: serviceIndex.isEven,
                        onDelete: () => _deleteService(serviceIndex),
                        onSave: () => _saveRow(serviceIndex),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
