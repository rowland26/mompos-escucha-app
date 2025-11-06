import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:mompos_escucha/screens/audio_guide_screen.dart';
import 'package:mompos_escucha/screens/menu_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';

/// Modelo de punto para los sitios
class Punto {
  final String id;
  final String nombre;
  final double lat;
  final double lng;
  final String? descripcion;
  final String? imagenUrl;
  final String? horarioAbierto;
  final String? horarioCerrado;
  final int? calificacionPromedio;

  Punto({
    required this.id,
    required this.nombre,
    required this.lat,
    required this.lng,
    this.descripcion,
    this.imagenUrl,
    this.horarioAbierto,
    this.horarioCerrado,
    this.calificacionPromedio,
  });

  factory Punto.fromJson(Map<String, dynamic> json) {
    return Punto(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      descripcion: json['descripcion'] as String?,
      imagenUrl: json['imagen_url'] as String?,
      horarioAbierto: json['horario_abierto'] as String?,
      horarioCerrado: json['horario_cerrado'] as String?,
      calificacionPromedio: json['calificacion_promedio'] as int?,
    );
  }
}

/// Modelo de audio guía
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

class MainMapScreen extends StatefulWidget {
  const MainMapScreen({super.key});

  @override
  State<MainMapScreen> createState() => _MainMapScreenState();
}

class _MainMapScreenState extends State<MainMapScreen> {
  final supabase = Supabase.instance.client;

  List<Punto> puntos = [];
  Punto? seleccionado;
  bool cargando = true;

  // Variables de geolocalización
  StreamSubscription<Position>? _posSub;
  Position? _currentPos;
  final double _umbralMetros = 50;
  bool _yaNotifiqueCerca = false;

  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _cargarPuntos();
    _initLocation();
  }

  Future<void> _cargarPuntos() async {
    try {
      final data = await supabase.from('puntos').select();
      final list = (data as List).map((e) => Punto.fromJson(e)).toList();
      setState(() {
        puntos = list;
        cargando = false;
      });
    } catch (e) {
      setState(() => cargando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error cargando puntos: $e')));
    }
  }

  Future<AudioGuide?> _getAudioBySitioId(String sitioId) async {
    final data = await supabase
        .from('audios')
        .select()
        .eq('sitio_id', sitioId)
        .limit(1);
    final list = (data as List);
    if (list.isEmpty) return null;
    return AudioGuide.fromJson(list.first);
  }

  // Inicializar ubicación
  Future<void> _initLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activa el GPS para usar proximidad')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permiso de ubicación denegado')),
      );
      return;
    }

    _posSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((pos) {
          setState(() => _currentPos = pos);

          _mapController.move(
            LatLng(pos.latitude, pos.longitude),
            _mapController.camera.zoom,
          );

          _evaluarProximidad();
        });
  }

  void _evaluarProximidad() {
    if (seleccionado == null || _currentPos == null) return;

    final distancia = Geolocator.distanceBetween(
      _currentPos!.latitude,
      _currentPos!.longitude,
      seleccionado!.lat,
      seleccionado!.lng,
    );

    if (distancia <= _umbralMetros && !_yaNotifiqueCerca) {
      _yaNotifiqueCerca = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Estás a ${distancia.toStringAsFixed(0)} m de ${seleccionado!.nombre} ✅',
          ),
        ),
      );
    } else if (distancia > _umbralMetros) {
      _yaNotifiqueCerca = false;
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isNear = false;
    if (seleccionado != null && _currentPos != null) {
      final distancia = Geolocator.distanceBetween(
        _currentPos!.latitude,
        _currentPos!.longitude,
        seleccionado!.lat,
        seleccionado!.lng,
      );
      isNear = distancia <= _umbralMetros;
    }

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(9.2419, -74.4260),
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                subdomains: const ['a', 'b', 'c'],
              ),

              if (!cargando)
                MarkerLayer(
                  markers: puntos.map((p) {
                    return Marker(
                      point: LatLng(p.lat, p.lng),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => seleccionado = p);
                        },
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    );
                  }).toList(),
                ),

              if (_currentPos != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(
                        _currentPos!.latitude,
                        _currentPos!.longitude,
                      ),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 30,
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Título superior
          Positioned(
            left: 15,
            top: 50,
            child: Container(
              width: 277,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3F0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.black),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                "Mompox escucha",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),

          // Botón de menú
          Positioned(
            left: 310,
            top: 50,
            child: Container(
              width: 52,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3F0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.menu, color: Colors.black),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MenuScreen()),
                  );
                },
              ),
            ),
          ),

          // Tarjeta emergente
          if (seleccionado != null)
            Positioned(
              left: 0,
              top: 540,
              child: Container(
                width: 370,
                height: 300,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F0),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 240,
                      top: 50,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: seleccionado!.imagenUrl != null
                            ? Image.network(
                                seleccionado!.imagenUrl!,
                                width: 103,
                                height: 112,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 103,
                                height: 112,
                                color: Colors.grey[300],
                                child: const Center(child: Text("Sin imagen")),
                              ),
                      ),
                    ),

                    // Nombre del sitio
                    Positioned(
                      left: 9,
                      top: 20,
                      child: Text(
                        seleccionado!.nombre,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    // Descripción
                    Positioned(
                      left: 9,
                      top: 50,
                      right: 120,
                      child: Text(
                        seleccionado!.descripcion ?? "Sin descripción",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Horario
                    Positioned(
                      left: 9,
                      top: 90,
                      right: 120,
                      child: Text(
                        "Horario: ${seleccionado!.horarioAbierto ?? '08:00'} - ${seleccionado!.horarioCerrado ?? '18:00'}",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Calificación
                    Positioned(
                      left: 9,
                      top: 120,
                      child: Row(
                        children: List.generate(5, (i) {
                          final rating =
                              seleccionado!.calificacionPromedio ?? 0;
                          return Icon(
                            i < rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 20,
                          );
                        }),
                      ),
                    ),

                    // Distancia al sitio
                    if (_currentPos != null)
                      Positioned(
                        left: 9,
                        top: 150,
                        right: 120,
                        child: Text(
                          'Distancia: ${Geolocator.distanceBetween(_currentPos!.latitude, _currentPos!.longitude, seleccionado!.lat, seleccionado!.lng).toStringAsFixed(0)} m',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),

                    // Botón Audio Guía
                    Positioned(
                      left: 125,
                      top: 189,
                      child: SizedBox(
                        width: 220,
                        height: 59,
                        child: ElevatedButton(
                          onPressed: () async {
                            final audio = await _getAudioBySitioId(
                              seleccionado!.id,
                            );
                            if (audio == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Sin audio disponible para este sitio',
                                  ),
                                ),
                              );
                              return;
                            }

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AudioGuideScreen(
                                  sitioId: seleccionado!.id,
                                  sitioNombre: seleccionado!.nombre,
                                  imagenUrl: seleccionado!.imagenUrl,
                                  titulo: audio.titulo,
                                  descripcion:
                                      audio.descripcion ??
                                      (seleccionado!.descripcion ?? ''),
                                  audioUrl: audio.audioUrl,
                                  transcripcion: audio.transcripcion,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isNear
                                ? Colors.greenAccent
                                : Colors.amber,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            isNear ? "¡Estás cerca! Audio guía" : "Audio guía",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Botón cerrar tarjeta
                    Positioned(
                      right: 12,
                      top: 10,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.black54),
                        onPressed: () => setState(() => seleccionado = null),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (cargando)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 30,
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
