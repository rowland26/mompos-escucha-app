import 'package:flutter/material.dart';
import 'package:mompos_escucha/screens/login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fondo con imagen oscurecida
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/iglesia-de-la-inmaculada.jpg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.8),
                  BlendMode.darken,
                ),
              ),
            ),
          ),

          // titulo de la app
          Positioned(
            left: 46,
            top: 51,
            child: Text(
              'Mompos Escucha',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          // imagen decorativa
          Positioned(
            left: 25,
            top: 123,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(
                'assets/atardecer_mompos.png',
                width: 326,
                height: 266,
                fit: BoxFit.cover,
              ),
            ),
          ),

          // frase inspiradora
          Positioned(
            left: 40,
            top: 430,
            child: SizedBox(
              width: MediaQuery.of(context).size.width - 60,
              child: Text(
                'Mompox no existe. A veces soñamos con ella, pero no existe',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            ),
          ),

          // boton empezar
          Positioned(
            left: 30,
            top: 625,
            child: SizedBox(
              width: 309,
              height: 59,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFFD700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                    side: BorderSide(color: Color(0xFFD88C74)),
                  ),
                ),
                child: Text(
                  'Empezar',
                  style: TextStyle(fontSize: 30, color: Colors.black),
                ),
              ),
            ),
          ),

          // boton de idioma con icono
          Positioned(
            left: 290,
            top: 725,
            child: IconButton(
              onPressed: () {
                // accion para cambiar idioma
              },
              icon: Icon(Icons.language, color: Colors.white),
              iconSize: 32,
            ),
          ),
        ],
      ),
    );
  }
}
