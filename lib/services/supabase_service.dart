// servicios para supabase y tenga mejor manejo
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/punto.dart';
import '../models/audio_guide.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  Future<List<Punto>> getPuntos() async {
    final data = await _client.from('puntos').select();
    return (data as List).map((e) => Punto.fromJson(e)).toList();
  }

  Future<AudioGuide?> getAudioBySitioId(String sitioId) async {
    final data = await _client
        .from('audios')
        .select()
        .eq('sitio_id', sitioId)
        .limit(1);

    final list = (data as List);
    if (list.isEmpty) return null;
    return AudioGuide.fromJson(list.first);
  }

  Future<List<Map<String, dynamic>>> getComentarios(String sitioId) async {
    final data = await _client
        .from('comentarios')
        .select()
        .eq('sitio_id', sitioId)
        .order('creado_en', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> insertarComentario({
    required String sitioId,
    required String usuario,
    required String contenido,
  }) async {
    await _client.from('comentarios').insert({
      'sitio_id': sitioId,
      'usuario': usuario,
      'contenido': contenido,
    });
  }
}
