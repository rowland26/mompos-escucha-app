import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OpinionesScreen extends StatelessWidget {
  final String? sitioId;

  const OpinionesScreen({super.key, this.sitioId});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    final stream = sitioId == null
        ? supabase
              .from('opiniones')
              .stream(primaryKey: ['id'])
              .order('creado_en', ascending: false)
        : supabase
              .from('opiniones')
              .stream(primaryKey: ['id'])
              .eq('sitio_id', sitioId!)
              .order('creado_en', ascending: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Opiniones")),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final comentarios = snapshot.data ?? [];

          if (comentarios.isEmpty) {
            return const Center(
              child: Text(
                "Aún no hay comentarios",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: comentarios.length,
            itemBuilder: (context, index) {
              final c = comentarios[index];
              final usuarioRaw = c['usuario'] ?? "Anónimo";

              final usuario = usuarioRaw.toString().contains('@')
                  ? usuarioRaw.toString().split('@')[0]
                  : usuarioRaw.toString();
              final contenido = c['contenido'] ?? '';
              final fecha = c['creado_en']?.toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// usuario
                    Row(
                      children: [
                        Container(
                          width: 57,
                          height: 57,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                          child: const Center(child: Text("Img")),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Text(
                            usuario,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// comentario
                    Text(
                      contenido,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // fecha
                    Text(
                      fecha != null && fecha.length >= 16
                          ? fecha.substring(0, 16)
                          : '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),

                    // divisor
                    Container(
                      margin: const EdgeInsets.only(top: 15),
                      width: double.infinity,
                      height: 1,
                      color: Colors.grey,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
