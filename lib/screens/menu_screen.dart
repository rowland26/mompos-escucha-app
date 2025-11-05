import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mompos_escucha/screens/favoritos_screen.dart';
import 'package:mompos_escucha/screens/opiniones_screen.dart';
import 'package:mompos_escucha/screens/perfil_screen.dart';
import 'package:mompos_escucha/screens/recomendaciones_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? profile;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        setState(() => cargando = false);
        return;
      }

      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      setState(() {
        profile = data;
        cargando = false;
      });
    } catch (e) {
      setState(() => cargando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error cargando perfil: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F0),
      body: Stack(
        children: [
          Positioned(
            left: 29,
            top: 58,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PerfilScreen()),
                );
              },
              child: Container(
                width: 95,
                height: 105,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.grey[300],
                  backgroundImage: profile?['avatar_url'] != null
                      ? NetworkImage(profile!['avatar_url'])
                      : const AssetImage("assets/placeholder.png")
                            as ImageProvider,
                ),
              ),
            ),
          ),

          // nombre de usuario
          Positioned(
            left: 140,
            top: 70,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PerfilScreen()),
                );
              },
              child: Text(
                profile?['username'] ?? user?.email ?? "Usuario",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),

          /// boton ver perfil
          Positioned(
            left: 162,
            top: 118,
            child: SizedBox(
              width: 134,
              height: 42,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PerfilScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xCCE6D8B4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Color(0xFF556B2F)),
                  ),
                ),
                child: const Text(
                  "Ver perfil",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ),

          // favoritos
          Positioned(
            left: 40,
            top: 251,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritosScreen()),
                );
              },
              child: Row(
                children: const [
                  Icon(Icons.favorite, color: Colors.red),
                  SizedBox(width: 8),
                  Text(
                    "Favoritos",
                    style: TextStyle(fontSize: 18, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),

          // recomendaciones
          Positioned(
            left: 40,
            top: 333,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RecomendacionesScreen(),
                  ),
                );
              },
              child: Row(
                children: const [
                  Icon(Icons.thumb_up, color: Colors.blueAccent),
                  SizedBox(width: 8),
                  Text(
                    "Recomendaciones",
                    style: TextStyle(fontSize: 18, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),

          // opiniones
          Positioned(
            left: 40,
            top: 415,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OpinionesScreen()),
                );
              },
              child: Row(
                children: const [
                  Icon(Icons.comment, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    "Opiniones",
                    style: TextStyle(fontSize: 18, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
