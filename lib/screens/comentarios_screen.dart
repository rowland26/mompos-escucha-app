import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'opiniones_screen.dart';

class ComentariosScreen extends StatefulWidget {
  final String sitioId;
  final String? sitioImagen;
  final String? sitioNombre;

  const ComentariosScreen({
    super.key,
    required this.sitioId,
    this.sitioImagen,
    this.sitioNombre,
  });

  @override
  State<ComentariosScreen> createState() => _ComentariosScreenState();
}

class _ComentariosScreenState extends State<ComentariosScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController _controller = TextEditingController();
  bool enviando = false;

  int _rating = 0;

  Future<void> _enviarComentario() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Escribe un comentario antes de enviar.")),
      );
      return;
    }
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Selecciona una puntuación (1 a 5 estrellas)."),
        ),
      );
      return;
    }

    setState(() => enviando = true);
    try {
      final user = supabase.auth.currentUser;
      final usuario = user?.email ?? 'Anónimo';

      await supabase.from('opiniones').insert({
        'sitio_id': widget.sitioId,
        'usuario': usuario,
        'contenido': texto,
        'puntuacion': _rating,
      });

      _controller.clear();
      setState(() => _rating = 0);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OpinionesScreen(sitioId: widget.sitioId),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al enviar: $e")));
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Título dejar tu comentario
          const Positioned(
            left: 85,
            top: 40,
            child: Text(
              "Dejar tu comentario",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          // Imagen del sitio
          Positioned(
            left: 99,
            top: 108,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: SizedBox(
                width: 207,
                height: 152,
                child:
                    widget.sitioImagen != null && widget.sitioImagen!.isNotEmpty
                    ? Image.network(
                        widget.sitioImagen!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[300],
                          alignment: Alignment.center,
                          child: const Text("Imagen no disponible"),
                        ),
                      )
                    : Container(
                        color: Colors.grey[300],
                        alignment: Alignment.center,
                        child: const Text("Imagen sitio"),
                      ),
              ),
            ),
          ),

          // Comentario del lugar para enviar
          const Positioned(
            left: 47,
            top: 279,
            child: Text(
              "Comenta de este lugar",
              style: TextStyle(fontSize: 18, color: Colors.black),
            ),
          ),

          // Texto puntuación
          const Positioned(
            left: 25,
            top: 344,
            child: Text(
              "Puntuación",
              style: TextStyle(fontSize: 18, color: Colors.black),
            ),
          ),

          // Campo de estrellas
          Positioned(
            left: 25,
            top: 380,
            child: Container(
              width: 324,
              height: 53,
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (i) {
                    final starIndex = i + 1;
                    final isFilled = _rating >= starIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _rating = starIndex),
                      child: Icon(
                        isFilled ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 28,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),

          // Texto de comentarios
          const Positioned(
            left: 25,
            top: 460,
            child: Text(
              "Comentarios",
              style: TextStyle(fontSize: 18, color: Colors.black),
            ),
          ),

          // Campo de texto para comentario
          Positioned(
            left: 25,
            top: 500,
            child: Container(
              width: 324,
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  decoration: const InputDecoration(
                    hintText: "Escribe tu comentario...",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),

          // Botón enviar comentario
          Positioned(
            left: 60,
            top: 700,
            child: SizedBox(
              width: 267,
              height: 58,
              child: ElevatedButton(
                onPressed: enviando ? null : _enviarComentario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Color(0xFFD88C7A)),
                  ),
                ),
                child: Text(
                  enviando ? "Enviando..." : "Enviar comentario",
                  style: const TextStyle(fontSize: 20, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
