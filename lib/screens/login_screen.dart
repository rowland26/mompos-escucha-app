import 'package:flutter/material.dart';
import 'package:mompos_escucha/screens/register_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main_map_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final supabase = Supabase.instance.client;

  Future<void> login() async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (response.session != null) {
        //  Inicio de sesión exitoso
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inicio de sesión exitoso ✅'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Navegar a la pantalla principal
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainMapScreen()),
        );
      } else {
        //  Credenciales incorrectas
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Credenciales incorrectas ❌'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      //  Error inesperado
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al iniciar sesión: ${e.toString()}'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F0),
      body: Stack(
        children: [
          // Título
          const Positioned(
            left: 63,
            top: 33,
            child: Text(
              'Inicio de sesión',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),

          // Campo de correo
          Positioned(
            left: 28,
            top: 152,
            child: Container(
              width: 324,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xCCE6D8B4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF556B2F)),
              ),
              child: TextField(
                controller: emailController,
                style: const TextStyle(color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Introduce tu correo',
                  hintStyle: TextStyle(color: Colors.black45),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),

          // Campo de contraseña
          Positioned(
            left: 28,
            top: 227,
            child: Container(
              width: 324,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xCCE6D8B4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF556B2F)),
              ),
              child: TextField(
                controller: passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Introduce tu contraseña',
                  hintStyle: TextStyle(color: Colors.black54),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),

          // enlace ¿Olvidaste tu contraseña?
          const Positioned(
            left: 150,
            top: 302,
            child: Text(
              '¿Olvidaste tu contraseña?',
              style: TextStyle(
                color: Colors.black,
                decoration: TextDecoration.underline,
              ),
            ),
          ),

          // boton iniciar sesión
          Positioned(
            left: 52,
            top: 390,
            child: SizedBox(
              width: 267,
              height: 58,
              child: ElevatedButton(
                onPressed: login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Color(0xFFD88C7A)),
                  ),
                ),
                child: const Text(
                  'Iniciar sesión',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
          ),

          // botón registrarse
          Positioned(
            left: 52,
            top: 472,
            child: SizedBox(
              width: 267,
              height: 58,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF98FB98),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Color(0xFFC2A878)),
                  ),
                ),
                child: const Text(
                  'Registrarse',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
          ),

          Positioned(
            left: 0,
            top: 590,
            child: Image.asset(
              'assets/cementerio_mompox.jpg',
              width: MediaQuery.of(context).size.width,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
