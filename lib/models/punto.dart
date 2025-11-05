// modelo de clase para cada punto de cordenada de los sitios
class Punto {
  final String id;
  final String nombre;
  final double lat;
  final double lng;
  final String? descripcion;
  final String? imagenUrl;

  Punto({
    required this.id,
    required this.nombre,
    required this.lat,
    required this.lng,
    this.descripcion,
    this.imagenUrl,
  });

  factory Punto.fromJson(Map<String, dynamic> j) => Punto(
    id: j['id'] as String,
    nombre: j['nombre'] as String,
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    descripcion: j['descripcion'] as String?,
    imagenUrl: j['imagen_url'] as String?,
  );
}
