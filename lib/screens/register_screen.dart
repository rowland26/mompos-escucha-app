import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final supabase = Supabase.instance.client;

  Future<void> register() async {
    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return;
    }

    try {
      final response = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        data: {'nombre': nameController.text.trim()},
      );

      if (response.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cuenta creada con éxito')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Widget buildInputField({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
  }) {
    return Container(
      width: 324,
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xCCE6D8B4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF556B2F)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black45),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F0),
      body: Stack(
        children: [
          // imagen superior
          Positioned(
            left: 0,
            top: 0,
            child: Image.asset(
              'assets/calle_medio.jpeg',
              width: 390,
              height: 194,
              fit: BoxFit.cover,
            ),
          ),

          // texto crear tu cuenta
          const Positioned(
            left: 17,
            top: 205,
            child: Text(
              'Crear tu cuenta',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),

          // texto nombres
          const Positioned(
            left: 19,
            top: 285,
            child: Text(
              'Nombres',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),

          // campo nombre
          Positioned(
            left: 19,
            top: 329,
            child: buildInputField(
              controller: nameController,
              hint: 'Introduce tu nombre',
            ),
          ),

          // texto correo
          const Positioned(
            left: 19,
            top: 400,
            child: Text(
              'Correo',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),

          // Campo correo
          Positioned(
            left: 19,
            top: 440,
            child: buildInputField(
              controller: emailController,
              hint: 'Introduce tu correo',
            ),
          ),

          // texto contraseña
          const Positioned(
            left: 19,
            top: 510,
            child: Text(
              'Contraseña',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),

          // campo contraseña
          Positioned(
            left: 19,
            top: 550,
            child: buildInputField(
              controller: passwordController,
              hint: 'Introduce tu contraseña',
              obscure: true,
            ),
          ),

          // texto confirmar contraseña
          const Positioned(
            left: 19,
            top: 620,
            child: Text(
              'Confirmar contraseña',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),

          // Campo confirmar contraseña
          Positioned(
            left: 19,
            top: 660,
            child: buildInputField(
              controller: confirmPasswordController,
              hint: 'Confirma tu contraseña',
              obscure: true,
            ),
          ),

          // boton crear cuenta
          Positioned(
            left: 48,
            top: 747,
            child: SizedBox(
              width: 267,
              height: 58,
              child: ElevatedButton(
                onPressed: register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Color(0xFFD88C7A)),
                  ),
                ),
                child: const Text(
                  'Crear cuenta',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
