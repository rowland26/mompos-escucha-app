import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mompos_escucha/screens/audio_guide_screen.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> favoritos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarFavoritos();
  }

  Future<void> _cargarFavoritos() async {
    try {
      final user = supabase.auth.currentUser;
      final usuario = user?.email ?? 'anonimo';

      final data = await supabase
          .from('favoritos')
          .select('sitio_id, puntos(nombre, imagen_url, descripcion)')
          .eq('usuario', usuario);

      setState(() {
        favoritos = List<Map<String, dynamic>>.from(data);
        cargando = false;
      });
    } catch (e) {
      setState(() => cargando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error cargando favoritos: $e")));
    }
  }

  Future<void> _abrirAudioDeFavorito(Map<String, dynamic> fav) async {
    try {
      final sitioId = fav['sitio_id'] as String;
      final punto = fav['puntos'] as Map<String, dynamic>?;

      // Consulta el audio del sitio
      final data = await supabase
          .from('audios')
          .select()
          .eq('sitio_id', sitioId)
          .limit(1);

      final List<Map<String, dynamic>> audios = List<Map<String, dynamic>>.from(
        data,
      );

      if (audios.isNotEmpty) {
        final audio = audios.first;

        // Datos para la pantalla
        final titulo = audio['titulo'] as String;
        final audioUrl = audio['audio_url'] as String;
        final transcripcion = audio['transcripcion'] as String;
        final descripcionAudio = audio['descripcion'] as String?;
        final descripcionSitio = punto?['descripcion'] as String?;
        final imagenUrl = punto?['imagen_url'] as String?;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AudioGuideScreen(
              sitioId: sitioId,
              titulo: titulo,
              descripcion: descripcionAudio ?? (descripcionSitio ?? ''),
              audioUrl: audioUrl,
              transcripcion: transcripcion,
              imagenUrl: imagenUrl,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Este favorito no tiene audio disponible"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error abriendo audio: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Título favoritos
          const Positioned(
            left: 132,
            top: 40,
            child: Text(
              "Favoritos",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          if (cargando) const Center(child: CircularProgressIndicator()),

          if (!cargando && favoritos.isEmpty)
            const Center(
              child: Text(
                "No tienes favoritos aún",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ),

          if (!cargando && favoritos.isNotEmpty) ...[
            if (favoritos.length > 0)
              Positioned(
                left: 15,
                top: 125,
                child: _favoritoCard(
                  favoritos[0],
                  onTap: () => _abrirAudioDeFavorito(favoritos[0]),
                ),
              ),
            if (favoritos.length > 1)
              Positioned(
                left: 195,
                top: 125,
                child: _favoritoCard(
                  favoritos[1],
                  onTap: () => _abrirAudioDeFavorito(favoritos[1]),
                ),
              ),
            if (favoritos.length > 2)
              Positioned(
                left: 15,
                top: 388,
                child: _favoritoCard(
                  favoritos[2],
                  onTap: () => _abrirAudioDeFavorito(favoritos[2]),
                ),
              ),
            if (favoritos.length > 3)
              Positioned(
                left: 195,
                top: 388,
                child: _favoritoCard(
                  favoritos[3],
                  onTap: () => _abrirAudioDeFavorito(favoritos[3]),
                ),
              ),
            if (favoritos.length > 4)
              Positioned(
                left: 15,
                top: 665,
                child: _favoritoCard(
                  favoritos[4],
                  onTap: () => _abrirAudioDeFavorito(favoritos[4]),
                ),
              ),
            if (favoritos.length > 5)
              Positioned(
                left: 195,
                top: 665,
                child: _favoritoCard(
                  favoritos[5],
                  onTap: () => _abrirAudioDeFavorito(favoritos[5]),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

Widget _favoritoCard(Map<String, dynamic> fav, {required VoidCallback onTap}) {
  final sitio = fav['puntos'] as Map<String, dynamic>?;
  final titulo = sitio?['nombre'] as String? ?? 'Sin nombre';
  final imagenUrl = sitio?['imagen_url'] as String?;

  return GestureDetector(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 160,
          height: 140,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(20),
            image: imagenUrl != null
                ? DecorationImage(
                    image: NetworkImage(imagenUrl),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: Stack(
            children: [
              // Corazón en la esquina superior derecha
              const Positioned(
                right: 8,
                top: 8,
                child: Icon(Icons.favorite, color: Colors.red, size: 28),
              ),

              if (imagenUrl == null) const Center(child: Text("Imagen")),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ],
    ),
  );
}
