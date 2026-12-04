import 'package:flutter/material.dart';
import 'models/microred_resumen.dart';
import 'models/establecimiento_resumen.dart';
import 'models/nino_seguimiento.dart';
import 'services/api_service.dart';

void main() {
  runApp(const SeguimientoAnemiaApp());
}

class SeguimientoAnemiaApp extends StatelessWidget {
  const SeguimientoAnemiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seguimiento Anemia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MicroredesScreen(),
    );
  }
}

class MicroredesScreen extends StatefulWidget {
  const MicroredesScreen({super.key});

  @override
  State<MicroredesScreen> createState() => _MicroredesScreenState();
}

class _MicroredesScreenState extends State<MicroredesScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<MicroredResumen>> _futureMicroredes;

  @override
  void initState() {
    super.initState();
    _futureMicroredes = _apiService.obtenerMicroredes();
  }

  void _recargar() {
    setState(() {
      _futureMicroredes = _apiService.obtenerMicroredes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Microredes'),
        actions: [
          IconButton(
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: FutureBuilder<List<MicroredResumen>>(
        future: _futureMicroredes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Cargando microredes...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _recargar,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('No hay microredes registradas'));
          }

          final totalEstablecimientos = items.fold<int>(
            0,
            (acc, m) => acc + m.totalEstablecimientos,
          );
          final totalNinos = items.fold<int>(
            0,
            (acc, m) => acc + m.totalNinos,
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: Column(
                            children: [
                              Text(
                                '${items.length}',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const Text('Microredes'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: Column(
                            children: [
                              Text(
                                '$totalEstablecimientos',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const Text('Establecimientos'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: Column(
                            children: [
                              Text(
                                '$totalNinos',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const Text('Niños'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      title: Text(
                        item.microRed,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Establecimientos: ${item.totalEstablecimientos} • Niños: ${item.totalNinos}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EstablecimientosScreen(microRed: item.microRed),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class EstablecimientosScreen extends StatefulWidget {
  final String microRed;

  const EstablecimientosScreen({super.key, required this.microRed});

  @override
  State<EstablecimientosScreen> createState() => _EstablecimientosScreenState();
}

class _EstablecimientosScreenState extends State<EstablecimientosScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<EstablecimientoResumen> _todos = [];
  List<EstablecimientoResumen> _filtrados = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarEstablecimientos();
    _searchController.addListener(_filtrar);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargarEstablecimientos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final datos = await _apiService.obtenerEstablecimientos(widget.microRed);
      if (!mounted) return;
      setState(() {
        _todos = datos;
        _filtrados = datos;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  void _filtrar() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filtrados = _todos;
      } else {
        _filtrados = _todos.where((item) {
          return item.nombreEstablecimiento.toLowerCase().contains(query) ||
              item.idEstablecimiento.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.microRed)),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Error: $_error', textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _cargarEstablecimientos,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Buscar establecimiento o ID...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => _searchController.clear(),
                                ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _filtrados.isEmpty
                          ? const Center(child: Text('No hay coincidencias'))
                          : ListView.separated(
                              itemCount: _filtrados.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final item = _filtrados[index];
                                return ListTile(
                                  title: Text(
                                    item.nombreEstablecimiento,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(
                                    'ID: ${item.idEstablecimiento} • Niños: ${item.totalNinos}',
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => NinosScreen(
                                          idEstablecimiento: item.idEstablecimiento,
                                          nombreEstablecimiento: item.nombreEstablecimiento,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class NinosScreen extends StatefulWidget {
  final String idEstablecimiento;
  final String nombreEstablecimiento;

  const NinosScreen({
    super.key,
    required this.idEstablecimiento,
    required this.nombreEstablecimiento,
  });

  @override
  State<NinosScreen> createState() => _NinosScreenState();
}

class _NinosScreenState extends State<NinosScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<NinoSeguimiento> _todos = [];
  List<NinoSeguimiento> _filtrados = [];
  String _filtroEstado = 'TODOS'; // 'TODOS', 'RECUPERADOS', 'NO_RECUPERADOS'
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarNinos();
    _searchController.addListener(_filtrar);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _esRecuperado(NinoSeguimiento item) {
    final estado = item.estadoPr.toUpperCase();
    return estado.contains('RECUPERADO') && !estado.contains('NO HA');
  }

  Future<void> _cargarNinos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final datos = await _apiService.obtenerNinos(widget.idEstablecimiento);
      if (!mounted) return;
      setState(() {
        _todos = datos;
        _cargando = false;
      });
      _filtrar();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  void _filtrar() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filtrados = _todos.where((item) {
        final coincideTexto = query.isEmpty ||
            item.nombreCompleto.toLowerCase().contains(query) ||
            item.dni.toLowerCase().contains(query);

        final recuperado = _esRecuperado(item);
        final coincideEstado = _filtroEstado == 'TODOS' ||
            (_filtroEstado == 'RECUPERADOS' && recuperado) ||
            (_filtroEstado == 'NO_RECUPERADOS' && !recuperado);

        return coincideTexto && coincideEstado;
      }).toList();
    });
  }

  void _cambiarFiltro(String nuevoFiltro) {
    _filtroEstado = nuevoFiltro;
    _filtrar();
  }

  @override
  Widget build(BuildContext context) {
    final totalRecuperados = _todos.where(_esRecuperado).length;
    final totalNoRecuperados = _todos.length - totalRecuperados;

    return Scaffold(
      appBar: AppBar(title: Text(widget.nombreEstablecimiento)),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Error: $_error', textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _cargarNinos,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Buscar niño por nombre o DNI...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => _searchController.clear(),
                                ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text('Todos (${_todos.length})'),
                            selected: _filtroEstado == 'TODOS',
                            onSelected: (_) => _cambiarFiltro('TODOS'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text('Recuperados ($totalRecuperados)'),
                            selected: _filtroEstado == 'RECUPERADOS',
                            onSelected: (_) => _cambiarFiltro('RECUPERADOS'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text('No recuperados ($totalNoRecuperados)'),
                            selected: _filtroEstado == 'NO_RECUPERADOS',
                            onSelected: (_) => _cambiarFiltro('NO_RECUPERADOS'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _filtrados.isEmpty
                          ? const Center(child: Text('No hay coincidencias'))
                          : ListView.separated(
                              itemCount: _filtrados.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final item = _filtrados[index];
                                final colorEstado =
                                    _esRecuperado(item) ? Colors.green : Colors.red;

                                return ListTile(
                                  title: Text(
                                    item.nombreCompleto,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(
                                    'DNI: ${item.dni} • ${item.etapaPorTiempo}',
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorEstado.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: colorEstado),
                                    ),
                                    child: Text(
                                      item.estadoPr.isEmpty ? 'SIN ESTADO' : item.estadoPr,
                                      style: TextStyle(
                                        color: colorEstado,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => NinoDetalleScreen(nino: item),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class NinoDetalleScreen extends StatelessWidget {
  final NinoSeguimiento nino;

  const NinoDetalleScreen({super.key, required this.nino});

  bool get _esRecuperado {
    final estado = nino.estadoPr.toUpperCase();
    return estado.contains('RECUPERADO') && !estado.contains('NO HA');
  }

  @override
  Widget build(BuildContext context) {
    final colorEstado = _esRecuperado ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del paciente')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nino.nombreCompleto,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colorEstado.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colorEstado),
                    ),
                    child: Text(
                      nino.estadoPr.isEmpty ? 'SIN ESTADO' : nino.estadoPr,
                      style: TextStyle(
                        color: colorEstado,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('DNI'),
                  subtitle: Text(nino.dni.isEmpty ? '-' : nino.dni),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tag),
                  title: const Text('ID Paciente'),
                  subtitle: Text(nino.idPaciente.isEmpty ? '-' : nino.idPaciente),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Etapa por tiempo'),
                  subtitle: Text(nino.etapaPorTiempo.isEmpty ? '-' : nino.etapaPorTiempo),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.local_hospital_outlined),
                  title: const Text('Establecimiento'),
                  subtitle: Text(
                    nino.nombreEstablecimiento.isEmpty ? '-' : nino.nombreEstablecimiento,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.hub_outlined),
                  title: const Text('Microred'),
                  subtitle: Text(nino.microRed.isEmpty ? '-' : nino.microRed),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}