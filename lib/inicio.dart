import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'follow_paws_provider.dart';
import 'tarjeta_mascota.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int _indiceActual = 0;

  // Datos en memoria de las mascotas
  final List _mascotas = [
    {
      'nombre': 'Max',
      'especieRaza': 'Perro · Golden Retriever',
      'edad': '5 años',
      'sexo': 'Macho',
      'peso': '29,5 kg',
    },
    {
      'nombre': 'Luna',
      'especieRaza': 'Gato · Atigrado europeo',
      'edad': '4 años',
      'sexo': 'Hembra',
      'peso': '4,2 kg',
    },
    {
      'nombre': 'Coco',
      'especieRaza': 'Conejo · Cabeza de león',
      'edad': '2 años',
      'sexo': 'Macho',
      'peso': '1,6 kg',
    },
  ];

  // Variables para la pestaña de Agendar cita
  String _mascotaCita = 'Max';
  String _motivoCita = 'Control general';
  String _veterinarioCita = 'Dra. Sofía Rivas';
  String _horaSeleccionada = '09:30';
  DateTime? _fechaCita;
  bool _agendando = false;
  final TextEditingController _fechaController = TextEditingController();

  // Controladores para Mi perfil
  late TextEditingController _nombrePerfilController;
  late TextEditingController _correoPerfilController;
  final TextEditingController _celularPerfilController =
      TextEditingController();
  final TextEditingController _ciudadPerfilController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    final fpProvider = context.read<FollowPawsProvider>();
    _nombrePerfilController = TextEditingController(
      text: fpProvider.nombreUsuario.isNotEmpty
          ? fpProvider.nombreUsuario
          : 'Laura Gomez',
    );
    _correoPerfilController = TextEditingController(
      text: fpProvider.correoUsuario.isNotEmpty
          ? fpProvider.correoUsuario
          : 'tutor@followpaws',
    );
    // Trae las vacunas desde Laravel (GET /api/vacunas)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) fpProvider.cargarVacunas();
    });
  }

  String _formatoFecha(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fechaCita ?? hoy,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
    );
    if (elegida != null) {
      setState(() {
        _fechaCita = elegida;
        _fechaController.text = _formatoFecha(elegida);
      });
    }
  }

  Future<void> _confirmarCita() async {
    final messenger = ScaffoldMessenger.of(context);
    if (_fechaCita == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Elige la fecha de la cita'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    final provider = context.read<FollowPawsProvider>();
    setState(() => _agendando = true);
    // Llama a POST /api/citas de Laravel
    final error = await provider.crearCita(
      mascota: _mascotaCita,
      fecha: _formatoFecha(_fechaCita!),
      hora: _horaSeleccionada,
      motivo: _motivoCita,
      veterinario: _veterinarioCita,
    );
    if (!mounted) return;
    setState(() => _agendando = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
            error ?? 'Cita confirmada para $_mascotaCita a las $_horaSeleccionada'),
        backgroundColor: error == null ? null : Colors.redAccent,
      ),
    );
    if (error == null) {
      setState(() {
        _fechaCita = null;
        _fechaController.clear();
      });
    }
  }

  // Cuenta vacunas por estado para las tarjetas resumen
  int _contarVacunas(FollowPawsProvider p, {required bool alDia}) {
    return p.vacunas.where((v) => (v['estado'] == 'Al día') == alDia).length;
  }

  @override
  Widget build(BuildContext context) {
    final fpProvider = context.watch<FollowPawsProvider>();

    List<Widget> vistas = [
      _vistaPanelTutor(fpProvider),
      _vistaMisMascotas(),
      _vistaAgendarCita(),
      _vistaVacunas(fpProvider),
      _vistaMiPerfil(fpProvider),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE1EDF1),
      body: SafeArea(
        child: Column(
          children: [
            // Franja blanca de marca de lado a lado
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: const Row(
                children: [
                  Icon(
                    Icons.pets,
                    size: 42,
                    color: Color(0xFF1E8E6E),
                  ),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Follow ',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A334D),
                            ),
                          ),
                          Text(
                            'paws',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E8E6E),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'salud, cuidado. siempre',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Contenido de la pestaña activa
            Expanded(
              child: vistas[_indiceActual],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceActual,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2E7D6B),
        unselectedItemColor: const Color(0xFF5A7D74),
        onTap: (nuevoIndice) {
          setState(() {
            _indiceActual = nuevoIndice;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Mascotas'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today), label: 'Citas'),
          BottomNavigationBarItem(icon: Icon(Icons.vaccines), label: 'Vacunas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Mi perfil'),
        ],
      ),
    );
  }

  // PESTAÑA 1: PANEL DEL TUTOR
  Widget _vistaPanelTutor(FollowPawsProvider fpProvider) {
    final nombreMostrar = fpProvider.nombreUsuario.isNotEmpty
        ? fpProvider.nombreUsuario
        : 'Laura';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Panel del tutor',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E8E6E),
          ),
        ),
        Text(
          '¡Hola de nuevo, $nombreMostrar!',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A334D),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EE),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Su salud, tu tranquilidad.',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A334D),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Citas, vacunas e historial siempre a mano.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF4A6B82),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Image.asset(
                      'assets/gato_perro.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _tarjetaResumen('3', 'Mascotas'),
            _tarjetaResumen('${_contarVacunas(fpProvider, alDia: true)}', 'Vacunas al día'),
            _tarjetaResumen('${_contarVacunas(fpProvider, alDia: false)}', 'Por renovar'),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Próxima cita',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _indiceActual = 2;
                });
              },
              child: const Text(
                'Ver todas',
                style: TextStyle(color: Color(0xFF1E8E6E)),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD5E5E1)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Max · Control general',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    'Confirmada',
                    style: TextStyle(
                      color: Color(0xFF2E7D6B),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text('10 oct 2026 - 09:30'),
              Text(
                'Dra. Sofía Rivas',
                style: TextStyle(fontSize: 12, color: Color(0xFF5A7D74)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/historial');
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD5E5E1)),
            ),
            child: const Row(
              children: [
                Icon(Icons.history_edu, color: Color(0xFF2E7D6B)),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Historial clínico',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Consultas y tratamientos',
                      style: TextStyle(fontSize: 12, color: Color(0xFF5A7D74)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tarjetaResumen(String numero, String texto) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD5E5E1)),
      ),
      child: Column(
        children: [
          Text(
            numero,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D6B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF5A7D74)),
          ),
        ],
      ),
    );
  }

  // PESTAÑA 2: MIS MASCOTAS
  Widget _vistaMisMascotas() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Mis mascotas',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A334D),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Toda su información, siempre contigo.',
          style: TextStyle(fontSize: 14, color: Color(0xFF4A6B82)),
        ),
        const SizedBox(height: 14),
        TextField(
          decoration: InputDecoration(
            hintText: 'Nombre, especie o raza',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '3 mascotas registradas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF2E7D6B),
          ),
        ),
        const SizedBox(height: 12),
        for (var mascota in _mascotas)
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TarjetaMascota(
                    nombre: mascota['nombre']!,
                    especieRaza: mascota['especieRaza']!,
                    edad: mascota['edad']!,
                    sexo: mascota['sexo']!,
                    peso: mascota['peso']!,
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFD5E5E1)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFFDFF2ED),
                    child: Text(
                      mascota['nombre']![0],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF2E7D6B),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mascota['nombre']!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        mascota['especieRaza']!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5A7D74),
                        ),
                      ),
                      Text(
                        '${mascota['edad']} · ${mascota['sexo']} · ${mascota['peso']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // PESTAÑA 3: AGENDAR CITA
  Widget _vistaAgendarCita() {
    List<String> horas = ['09:30', '11:00', '15:00'];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Agendar cita',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A334D),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Reserva su próxima visita al veterinario.',
          style: TextStyle(fontSize: 14, color: Color(0xFF4A6B82)),
        ),
        const SizedBox(height: 16),
        const Text('Mascota'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _mascotaCita,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          items: const [
            DropdownMenuItem(value: 'Max', child: Text('Max · Golden Retriever')),
            DropdownMenuItem(
                value: 'Luna', child: Text('Luna · Atigrado europeo')),
            DropdownMenuItem(
                value: 'Coco', child: Text('Coco · Cabeza de león')),
          ],
          onChanged: (valor) {
            setState(() {
              _mascotaCita = valor!;
            });
          },
        ),
        const SizedBox(height: 12),
        const Text('Motivo de la consulta'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _motivoCita,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          items: const [
            DropdownMenuItem(
                value: 'Control general', child: Text('Control general')),
            DropdownMenuItem(value: 'Vacunación', child: Text('Vacunación')),
            DropdownMenuItem(
                value: 'Desparasitación', child: Text('Desparasitación')),
          ],
          onChanged: (valor) {
            setState(() {
              _motivoCita = valor!;
            });
          },
        ),
        const SizedBox(height: 12),
        const Text('Veterinario'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _veterinarioCita,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          items: const [
            DropdownMenuItem(
                value: 'Dra. Sofía Rivas', child: Text('Dra. Sofía Rivas')),
            DropdownMenuItem(
                value: 'Dr. Andrés Mejía', child: Text('Dr. Andrés Mejía')),
          ],
          onChanged: (valor) {
            setState(() {
              _veterinarioCita = valor!;
            });
          },
        ),
        const SizedBox(height: 12),
        const Text('Fecha seleccionada'),
        const SizedBox(height: 6),
        TextField(
          controller: _fechaController,
          readOnly: true,
          onTap: _elegirFecha,
          decoration: InputDecoration(
            hintText: 'Toca para elegir la fecha',
            prefixIcon: const Icon(Icons.calendar_today),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Hora disponible'),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var hora in horas)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _horaSeleccionada == hora
                      ? const Color(0xFF2E7D6B)
                      : Colors.white,
                  foregroundColor: _horaSeleccionada == hora
                      ? Colors.white
                      : const Color(0xFF16332C),
                ),
                onPressed: () {
                  setState(() {
                    _horaSeleccionada = hora;
                  });
                },
                child: Text(hora),
              ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D6B),
              foregroundColor: Colors.white,
            ),
            onPressed: _agendando ? null : _confirmarCita,
            child: _agendando
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Confirmar cita',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ],
    );
  }

  // PESTAÑA 4: VACUNAS (datos reales desde Laravel)
  Widget _vistaVacunas(FollowPawsProvider fpProvider) {
    return RefreshIndicator(
      onRefresh: fpProvider.cargarVacunas,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Vacunas',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A334D),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Su protección, siempre al día.',
            style: TextStyle(fontSize: 14, color: Color(0xFF4A6B82)),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _tarjetaResumen(
                  '${_contarVacunas(fpProvider, alDia: true)}', 'Al día'),
              _tarjetaResumen(
                  '${_contarVacunas(fpProvider, alDia: false)}', 'Por renovar'),
            ],
          ),
          const SizedBox(height: 16),
          if (fpProvider.cargandoVacunas && fpProvider.vacunas.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
          if (fpProvider.errorVacunas != null)
            Column(
              children: [
                Text(
                  fpProvider.errorVacunas!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
                TextButton(
                  onPressed: fpProvider.cargarVacunas,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          if (!fpProvider.cargandoVacunas &&
              fpProvider.errorVacunas == null &&
              fpProvider.vacunas.isEmpty)
            const Center(child: Text('Aún no hay vacunas registradas.')),
          for (var vacuna in fpProvider.vacunas)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFD5E5E1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${vacuna['mascota_nombre']} · ${vacuna['vacuna']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${vacuna['estado']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF2E7D6B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Última aplicación: ${vacuna['ultima_aplicacion']}'),
                  Text('Próxima dosis: ${vacuna['proxima_dosis']}'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // PESTAÑA 5: MI PERFIL
  Widget _vistaMiPerfil(FollowPawsProvider fpProvider) {
    final nombreActual = fpProvider.nombreUsuario.isNotEmpty
        ? fpProvider.nombreUsuario
        : 'Laura Gomez';
    final inicial = nombreActual[0].toUpperCase();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Mi perfil',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A334D),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tu cuenta y tus datos de contacto.',
          style: TextStyle(fontSize: 14, color: Color(0xFF4A6B82)),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF2E7D6B),
              child: Text(
                inicial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombreActual,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Tutora Follow Paws',
                  style: TextStyle(color: Color(0xFF5A7D74)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text('Nombre completo'),
        const SizedBox(height: 6),
        TextField(
          controller: _nombrePerfilController,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Correo electrónico'),
        const SizedBox(height: 6),
        TextField(
          controller: _correoPerfilController,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Celular'),
        const SizedBox(height: 6),
        TextField(
          controller: _celularPerfilController,
          decoration: InputDecoration(
            hintText: 'Sin registrar',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Ciudad'),
        const SizedBox(height: 6),
        TextField(
          controller: _ciudadPerfilController,
          decoration: InputDecoration(
            hintText: 'Sin registrar',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D6B),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<FollowPawsProvider>().registrarUsuario(
                    _nombrePerfilController.text.trim(),
                    _correoPerfilController.text.trim(),
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cambios guardados')),
              );
            },
            child: const Text(
              'Guardar cambios',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {
            context.read<FollowPawsProvider>().cerrarSesion();
            Navigator.pushReplacementNamed(context, '/login');
          },
          child: const Text(
            'Cerrar sesión',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}