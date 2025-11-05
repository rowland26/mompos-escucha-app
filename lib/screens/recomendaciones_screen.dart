import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RecomendacionesScreen extends StatefulWidget {
  const RecomendacionesScreen({super.key});

  @override
  State<RecomendacionesScreen> createState() => _RecomendacionesScreenState();
}

class _RecomendacionesScreenState extends State<RecomendacionesScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> recomendaciones = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarRecomendaciones();
  }

  Future<void> _cargarRecomendaciones() async {
    try {
      final data = await supabase
          .from('recomendaciones')
          .select('id, sitio_id, titulo, descripcion, imagen_url')
          .limit(3);

      setState(() {
        recomendaciones = List<Map<String, dynamic>>.from(data);
        cargando = false;
      });
    } catch (e) {
      setState(() => cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error cargando recomendaciones: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // titulo recomendaciones
          const Positioned(
            left: 98,
            top: 30,
            child: Text(
              "Recomendaciones",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          if (cargando) const Center(child: CircularProgressIndicator()),

          if (!cargando && recomendaciones.isEmpty)
            const Center(
              child: Text(
                "No hay recomendaciones disponibles",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ),

          if (!cargando && recomendaciones.isNotEmpty) ...[
            if (recomendaciones.length > 0)
              Positioned(
                left: 5,
                top: 98,
                child: _recomendacionCard(recomendaciones[0]),
              ),
            if (recomendaciones.length > 1)
              Positioned(
                left: 5,
                top: 334,
                child: _recomendacionCard(recomendaciones[1]),
              ),
            if (recomendaciones.length > 2)
              Positioned(
                left: 5,
                top: 567,
                child: _recomendacionCard(recomendaciones[2]),
              ),
          ],
        ],
      ),
    );
  }
}

Widget _recomendacionCard(Map<String, dynamic> rec) {
  final titulo = rec['titulo'] ?? 'Sin título';
  final descripcion = rec['descripcion'] ?? 'Sin descripción';
  final imagenUrl = rec['imagen_url'];

  return Container(
    width: 360,
    height: 196,
    decoration: BoxDecoration(
      color: const Color(0x80E6D8B4),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Stack(
      children: [
        // titulo
        Positioned(
          left: 25,
          top: 21,
          child: Text(
            titulo,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),

        // descripcion
        Positioned(
          left: 15,
          top: 63,
          child: SizedBox(
            width: 200,
            child: Text(
              descripcion,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),

        // imagen
        Positioned(
          left: 240,
          top: 21,
          child: Container(
            width: 112,
            height: 141,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(15),
              image: imagenUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imagenUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: imagenUrl == null
                ? const Center(child: Text("Imagen"))
                : null,
          ),
        ),
      ],
    ),
  );
}
