import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'follow_paws_provider.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

bool _cargando = false;

  Future<void> _iniciarSesion() async {
    final correo = _correoController.text.trim();
    final password = _passwordController.text.trim();
    final provider = context.read<FollowPawsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (correo.isEmpty || password.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa tu correo y contraseña'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _cargando = true);
    // Llama a POST /api/login de Laravel
    final error = await provider.login(correo, password);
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Cabecera con huellita y marca arriba de la imagen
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

            const SizedBox(height: 16),

          const Text(
              'Bienvenido!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A334D),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'La salud de tus mascotas, en un solo lugar.',
              style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 49, 57, 85)),
            ),

            const SizedBox(height: 20),

            // Imagen del perrito y el gatico
            Container(
              height: 170,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                'assets/perro_gato.png',
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 22),

          const Text(
              'Iniciar sesión',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Correo electrónico'),
            const SizedBox(height: 6),
            TextField(
              controller: _correoController,
            decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
              ),
            ),
            ),

            const SizedBox(height: 14),
            const Text('Contraseña'),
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

            const SizedBox(height: 20),

            SizedBox(
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D6B),
                  foregroundColor: Colors.white,
                ),
                onPressed: _cargando ? null : _iniciarSesion,
                child: _cargando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Ingresar',
                        style:
                            TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('¿Aún no tienes una cuenta? '),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/registro');
                  },
                  child: const Text(
                    'Crear cuenta',
                    style: TextStyle(
                      color: Color(0xFF2E7D6B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Center(
              child: TextButton(
                onPressed: () {
                  _correoController.text = 'tutor@followpaws';
                  _passwordController.text = 'paws2026';
                },
                child: const Text(
                  'Demo: tutor@followpaws · paws2026',
                  style: TextStyle(fontSize: 12, color: Color(0xFF5A7D74)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}