import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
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

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // titulo perfil
          const Positioned(
            left: 165,
            top: 40,
            child: Text(
              "Perfil",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          if (cargando) const Center(child: CircularProgressIndicator()),

          if (!cargando && user != null) ...[
            // foto del usuario
            Positioned(
              left: 129,
              top: 102,
              child: Container(
                width: 142,
                height: 139,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(2, 2),
                    ),
                  ],
                  image: profile?['avatar_url'] != null
                      ? DecorationImage(
                          image: NetworkImage(profile!['avatar_url']),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: profile?['avatar_url'] == null
                    ? const Center(child: Text("Foto"))
                    : null,
              ),
            ),

            // nombre del usuario
            Positioned(
              left: 145,
              top: 260,
              child: Text(
                profile?['username'] ?? 'Sin nombre',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),

            // correo electronico
            Positioned(
              left: 64,
              top: 315,
              child: Text(
                user.email ?? '',
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
            ),

            // opcion editar perfil
            Positioned(
              left: 35,
              top: 421,
              child: GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Editar perfil próximamente")),
                  );
                },
                child: Container(
                  width: 59,
                  height: 59,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(29),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.person, color: Colors.black54),
                ),
              ),
            ),
            const Positioned(
              left: 122,
              top: 439,
              child: Text(
                "Editar Perfil",
                style: TextStyle(fontSize: 18, color: Colors.black),
              ),
            ),

            // opcion cerrar sesion
            Positioned(
              left: 35,
              top: 508,
              child: GestureDetector(
                onTap: _logout,
                child: Container(
                  width: 59,
                  height: 59,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(29),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.logout, color: Colors.black54),
                ),
              ),
            ),
            const Positioned(
              left: 122,
              top: 526,
              child: Text(
                "Cerrar Sesión",
                style: TextStyle(fontSize: 18, color: Colors.black),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
