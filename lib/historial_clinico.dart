import 'package:flutter/material.dart';

class HistorialClinico extends StatefulWidget {
  const HistorialClinico({super.key});

  @override
  State<HistorialClinico> createState() => _HistorialClinicoState();
}

class _HistorialClinicoState extends State<HistorialClinico> {
  String _filtroMascota = 'Todas las mascotas';

  final List _registros = [
    {
      'fecha': '8 sept 2026',
      'titulo': 'Desparasitación interna',
      'tipo': 'Tratamiento',
      'detalle': 'Dosis única según peso (29,5 kg). Repetir en 3 meses.',
      'mascota': 'Max',
      'veterinario': 'Dr. Andrés Mejía',
    },
    {
      'fecha': '25 jul 2026',
      'titulo': 'Control de peso',
      'tipo': 'Consulta',
      'detalle': 'Peso estable en 4,2 kg. Se recomienda mantener la dieta actual.',
      'mascota': 'Luna',
      'veterinario': 'Dra. Sofía Rivas',
    },
    {
      'fecha': '10 jul 2026',
      'titulo': 'Mixomatosis y hemorrágica',
      'tipo': 'Vacuna',
      'detalle': 'Refuerzo anual aplicado sin reacciones adversas.',
      'mascota': 'Coco',
      'veterinario': 'Dra. Sofía Rivas',
    },
  ];

  @override
  Widget build(BuildContext context) {
    List listaMostrar = [];
    for (var registro in _registros) {
      if (_filtroMascota == 'Todas las mascotas' ||
          registro['mascota'] == _filtroMascota) {
        listaMostrar.add(registro);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Follow paws',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E4D42),
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Historial clínico',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF16332C),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Consultas y cuidados, del más reciente al antiguo.',
            style: TextStyle(fontSize: 14, color: Color(0xFF5A7D74)),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _filtroMascota,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(
                  value: 'Todas las mascotas',
                  child: Text('Todas las mascotas')),
              DropdownMenuItem(value: 'Max', child: Text('Max')),
              DropdownMenuItem(value: 'Luna', child: Text('Luna')),
              DropdownMenuItem(value: 'Coco', child: Text('Coco')),
            ],
            onChanged: (valor) {
              setState(() {
                _filtroMascota = valor!;
              });
            },
          ),
          const SizedBox(height: 10),
          Text(
            '${listaMostrar.length} registros',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D6B),
            ),
          ),
          const SizedBox(height: 14),
          for (var item in listaMostrar)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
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
                        item['fecha']!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5A7D74),
                        ),
                      ),
                      Text(
                        item['tipo']!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D6B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['titulo']!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16332C),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item['detalle']!,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${item['mascota']} · ${item['veterinario']}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5A7D74),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}