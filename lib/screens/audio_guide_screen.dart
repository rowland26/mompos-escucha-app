import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mompos_escucha/screens/comentarios_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AudioGuideScreen extends StatefulWidget {
  final String titulo;
  final String? sitioNombre;
  final String descripcion;
  final String audioUrl;
  final String transcripcion;
  final String? imagenUrl;
  final String sitioId;

  const AudioGuideScreen({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.audioUrl,
    required this.transcripcion,
    this.imagenUrl,
    required this.sitioId,
    this.sitioNombre,
  });

  @override
  State<AudioGuideScreen> createState() => _AudioGuideScreenState();
}

class _AudioGuideScreenState extends State<AudioGuideScreen> {
  bool isFavorite = false;
  late AudioPlayer _player;
  bool reproduciendo = false;

  // 👇 Transcripción segmentada
  List<Map<String, dynamic>> _segments = [];
  int _currentIndex = 0;
  bool _isSegmented = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initAudio();
    _parseTranscripcion();
    _listenToAudioProgress();
    _checkIfFavorite();
  }

  Future<void> _initAudio() async {
    try {
      await _player.setUrl(widget.audioUrl);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error cargando audio: $e")));
    }
  }

  void _parseTranscripcion() {
    try {
      final dynamic parsed = jsonDecode(widget.transcripcion);
      if (parsed is List) {
        _segments = List<Map<String, dynamic>>.from(parsed);
        _isSegmented = true;
      }
    } catch (_) {
      _isSegmented = false;
    }
  }

  void _listenToAudioProgress() {
    _player.positionStream.listen((pos) {
      if (!_isSegmented) return;
      for (int i = 0; i < _segments.length; i++) {
        final seg = _segments[i];
        final start = Duration(seconds: (seg['start'] as num).toInt());
        final end = Duration(seconds: (seg['end'] as num).toInt());
        if (pos >= start && pos <= end) {
          if (_currentIndex != i && mounted) {
            setState(() => _currentIndex = i);
          }
          break;
        }
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (reproduciendo) {
      await _player.pause();
    } else {
      await _player.play();
    }
    setState(() => reproduciendo = !reproduciendo);
  }

  Future<void> _toggleFavorito() async {
    final user = Supabase.instance.client.auth.currentUser;
    final usuario = user?.email ?? 'Anónimo';

    if (isFavorite) {
      await Supabase.instance.client
          .from('favoritos')
          .delete()
          .eq('sitio_id', widget.sitioId)
          .eq('usuario', usuario);
    } else {
      await Supabase.instance.client.from('favoritos').insert({
        'sitio_id': widget.sitioId,
        'usuario': usuario,
      });
    }

    setState(() => isFavorite = !isFavorite);
  }

  Future<void> _checkIfFavorite() async {
    final user = Supabase.instance.client.auth.currentUser;
    final usuario = user?.email ?? 'anonimo';

    final data = await Supabase.instance.client
        .from('favoritos')
        .select()
        .eq('sitio_id', widget.sitioId)
        .eq('usuario', usuario);

    if (mounted) {
      setState(() {
        isFavorite = data.isNotEmpty;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F0),
      body: Stack(
        children: [
          // Título
          const Positioned(
            left: 120,
            top: 40,
            child: Text(
              "Audio guía",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          // Imagen principal
          Positioned(
            left: 0,
            top: 80,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: widget.imagenUrl != null && widget.imagenUrl!.isNotEmpty
                  ? Image.network(
                      widget.imagenUrl!,
                      width: 370,
                      height: 200,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 390,
                      height: 200,
                      color: Colors.grey[300],
                      child: const Center(child: Text("Imagen del sitio")),
                    ),
            ),
          ),

          // Título del sitio
          Positioned(
            left: 13,
            top: 300,
            child: Text(
              widget.titulo,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          // Tarjeta con audio
          Positioned(
            left: 5,
            top: 330,
            child: Container(
              width: 360,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0x80E6D8B4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Barra de progreso
                  StreamBuilder<Duration>(
                    stream: _player.positionStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data ?? Duration.zero;
                      final total = _player.duration ?? Duration.zero;
                      return Slider(
                        value: position.inSeconds.toDouble(),
                        max: total.inSeconds.toDouble() > 0
                            ? total.inSeconds.toDouble()
                            : 1,
                        onChanged: (v) async {
                          await _player.seek(Duration(seconds: v.toInt()));
                        },
                        activeColor: Colors.amber,
                        inactiveColor: Colors.grey,
                      );
                    },
                  ),

                  // Controles de reproducción
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Retroceder 10s
                      IconButton(
                        icon: const Icon(
                          Icons.replay_10,
                          size: 36,
                          color: Colors.black,
                        ),
                        onPressed: () async {
                          final current = await _player.position;
                          final newPos = current - const Duration(seconds: 10);
                          _player.seek(
                            newPos < Duration.zero ? Duration.zero : newPos,
                          );
                        },
                      ),

                      // Play/Pause
                      IconButton(
                        icon: Icon(
                          reproduciendo
                              ? Icons.pause_circle
                              : Icons.play_circle,
                          size: 64,
                          color: Colors.amber,
                        ),
                        onPressed: _togglePlay,
                      ),

                      // Adelantar 10s
                      IconButton(
                        icon: const Icon(
                          Icons.forward_10,
                          size: 36,
                          color: Colors.black,
                        ),
                        onPressed: () async {
                          final current = await _player.position;
                          final duration =
                              await _player.duration ?? Duration.zero;
                          final newPos = current + const Duration(seconds: 10);
                          _player.seek(newPos > duration ? duration : newPos);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Título transcripción
          const Positioned(
            left: 12,
            top: 490,
            child: Text(
              "Transcripción",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          // Transcripción dinámica o texto plano
          Positioned(
            left: 14,
            top: 520,
            child: SizedBox(
              width: 360,
              height: 200,
              child: _isSegmented
                  ? ListView.builder(
                      itemCount: _segments.length,
                      itemBuilder: (context, i) {
                        final seg = _segments[i];
                        final isActive = i == _currentIndex;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            seg['text'],
                            style: TextStyle(
                              fontSize: 16,
                              color: isActive ? Colors.blue : Colors.black87,
                              fontWeight: isActive
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      },
                    )
                  : SingleChildScrollView(
                      child: Text(
                        widget.transcripcion,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ),
            ),
          ),

          // Botón de favoritos
          Positioned(
            left: 20,
            top: 750,
            child: SizedBox(
              width: 140,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: _toggleFavorito,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xCCE6D8B4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: Icon(
                  Icons.favorite,
                  color: isFavorite ? Colors.red : Colors.black54,
                ),
                label: const Text(
                  "Favoritos",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ),

          // Botón de comentarios
          Positioned(
            left: 203,
            top: 750,
            child: SizedBox(
              width: 155,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ComentariosScreen(
                        sitioId: widget.sitioId,
                        sitioImagen: widget.imagenUrl,
                        sitioNombre: widget.sitioNombre,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xCCE6D8B4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.comment, color: Colors.black54),
                label: const Text(
                  "Comentarios",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
