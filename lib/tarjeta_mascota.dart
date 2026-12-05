import 'package:flutter/material.dart';

class TarjetaMascota extends StatelessWidget {
  final String nombre;
  final String especieRaza;
  final String edad;
  final String sexo;
  final String peso;

  const TarjetaMascota({
    super.key,
    required this.nombre,
    required this.especieRaza,
    required this.edad,
    required this.sexo,
    required this.peso,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mis mascotas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E4D42),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD5E5E1)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFFDFF2ED),
                      child: Text(
                        nombre[0],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D6B),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombre,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF16332C),
                          ),
                        ),
                        Text(
                          especieRaza,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF5A7D74),
                          ),
                        ),
                        const Text(
                          'Tutora: Laura Gomez',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5A7D74),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Edad', style: TextStyle(fontSize: 12)),
                        Text(
                          edad,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Sexo', style: TextStyle(fontSize: 12)),
                        Text(
                          sexo,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Peso', style: TextStyle(fontSize: 12)),
                        Text(
                          peso,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Salud y cuidados',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF16332C),
            ),
          ),
          const SizedBox(height: 12),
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
                  Icon(Icons.medical_services, color: Color(0xFF2E7D6B)),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Historial clínico',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Consultas, exámenes y tratamientos',
                        style: TextStyle(fontSize: 12, color: Color(0xFF5A7D74)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD5E5E1)),
            ),
            child: const Row(
              children: [
                Icon(Icons.vaccines, color: Color(0xFF2E7D6B)),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vacunas',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Esquema y próximas dosis',
                      style: TextStyle(fontSize: 12, color: Color(0xFF5A7D74)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD5E5E1)),
            ),
            child: const Row(
              children: [
                Icon(Icons.calendar_today, color: Color(0xFF2E7D6B)),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Agendar cita',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Organiza su próxima visita',
                      style: TextStyle(fontSize: 12, color: Color(0xFF5A7D74)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}