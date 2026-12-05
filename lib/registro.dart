import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'follow_paws_provider.dart';

class Registro extends StatefulWidget {
  const Registro({super.key});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  String _ciudadSeleccionada = 'Bogotá';
  bool _aceptaTerminos = false;

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmarController = TextEditingController();
  bool _cargando = false;

  Future<void> _crearCuenta() async {
    final nombre = _nombreController.text.trim();
    final correo = _correoController.text.trim();
    final password = _passwordController.text;
    final confirmar = _confirmarController.text;
    final provider = context.read<FollowPawsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    String? problema;
    if (nombre.isEmpty || correo.isEmpty || password.isEmpty) {
      problema = 'Completa nombre, correo y contraseña';
    } else if (password != confirmar) {
      problema = 'Las contraseñas no coinciden';
    } else if (!_aceptaTerminos) {
      problema = 'Debes aceptar los términos y condiciones';
    }
    if (problema != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(problema), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _cargando = true);
    // Llama a POST /api/register de Laravel
    final error = await provider.registrar(nombre, correo, password, confirmar);
    if (!mounted) return;
    setState(() => _cargando = false);

    if (error == null) {
      Navigator.pushReplacementNamed(context, '/inicio');
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F9),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Cabecera con huellita y marca
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.pets,
                    size: 40,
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
            const SizedBox(height: 18),

            // Título y subtítulo en tono azulito
            const Text(
              'Crea tu cuenta',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tu primer paso para cuidar de quienes amas.',
              style: TextStyle(fontSize: 14, color: Color(0xFF4A6B82)),
            ),
            const SizedBox(height: 18),

            const Text(
              'Nombre completo *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nombreController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Documento *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Fecha de nacimiento *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Celular *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Correo electrónico *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _correoController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Ciudad *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _ciudadSeleccionada,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'Bogotá', child: Text('Bogotá')),
                DropdownMenuItem(value: 'Medellín', child: Text('Medellín')),
                DropdownMenuItem(value: 'Cali', child: Text('Cali')),
                DropdownMenuItem(
                    value: 'Barranquilla', child: Text('Barranquilla')),
              ],
              onChanged: (valor) {
                setState(() {
                  _ciudadSeleccionada = valor!;
                });
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'Contraseña *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mayúscula, minúscula, número y carácter especial.',
              style: TextStyle(fontSize: 11, color: Color(0xFF4A6B82)),
            ),
            const SizedBox(height: 12),
            const Text(
              'Confirmar contraseña *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _confirmarController,
              obscureText: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _aceptaTerminos,
              onChanged: (valor) {
                setState(() {
                  _aceptaTerminos = valor ?? false;
                });
              },
              title: const Text(
                'Acepto los términos y condiciones y el tratamiento de mis datos personales.',
                style: TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D6B),
                  foregroundColor: Colors.white,
                ),
                onPressed: _cargando ? null : _crearCuenta,
                child: _cargando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Crear cuenta',
                        style:
                            TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('¿Ya tienes cuenta? '),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Inicia sesión',
                    style: TextStyle(
                      color: Color(0xFF2E7D6B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}