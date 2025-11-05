//modelo de clase que utilizaremos en supabase para audio
class AudioGuide {
  final String id;
  final String sitioId;
  final String titulo;
  final String? descripcion;
  final String audioUrl;
  final String transcripcion;

  AudioGuide({
    required this.id,
    required this.sitioId,
    required this.titulo,
    this.descripcion,
    required this.audioUrl,
    required this.transcripcion,
  });

  factory AudioGuide.fromJson(Map<String, dynamic> j) => AudioGuide(
    id: j['id'] as String,
    sitioId: j['sitio_id'] as String,
    titulo: j['titulo'] as String,
    descripcion: j['descripcion'] as String?,
    audioUrl: j['audio_url'] as String,
    transcripcion: j['transcripcion'] as String,
  );
}
