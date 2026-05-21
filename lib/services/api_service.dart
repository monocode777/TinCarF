import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ApiService {

  static const String baseUrl =
      "https://tincar-backend-production.up.railway.app";

  // =========================
  // LOGIN
  // =========================
  static Future login(
    String email,
    String password,
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/login"),

      headers: {
        "Content-Type": "application/json",
      },

      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // REGISTER
  // =========================
  static Future register(
    String nombre,
    String email,
    String password,
    String tipo,
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/register"),

      headers: {
        "Content-Type": "application/json",
      },

      body: jsonEncode({
        "nombre": nombre,
        "email": email,
        "password": password,
        "tipo": tipo,
      }),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // RESERVAR
  // =========================
  static Future reservar(
    int usuarioId,
    int parqueaderoId,
    int horas,
    String horaInicio,
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/reservas"),

      headers: {
        "Content-Type": "application/json",
      },

      body: jsonEncode({

        "usuario_id": usuarioId,
        "parqueadero_id": parqueaderoId,
        "horas": horas,
        "hora_inicio": horaInicio,

      }),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // CREAR PAGO
  // =========================
  static Future<String> crearPago(
    String titulo,
    double precio,
  ) async {

    final response = await http.post(

      Uri.parse("$baseUrl/crear-pago"),

      headers: {
        "Content-Type": "application/json",
      },

      body: jsonEncode({

        "titulo": titulo,
        "precio": precio,

      }),
    );

    final data = jsonDecode(response.body);

    return data["url"];
  }

  // =========================
  // ABRIR PAGO
  // =========================
  static Future abrirPago(
    String titulo,
    double precio,
  ) async {

    final urlPago =
        await crearPago(
      titulo,
      precio,
    );

    await launchUrl(

      Uri.parse(urlPago),

      mode:
          LaunchMode.externalApplication,
    );
  }

  // =========================
  // OBTENER RESERVAS
  // =========================
  static Future<List<dynamic>>
  obtenerReservas(
    int usuarioId,
  ) async {

    final response = await http.get(
      Uri.parse(
        "$baseUrl/reservas/$usuarioId",
      ),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // CREAR PARQUEADERO
  // =========================
  static Future createParking(
    String descripcion,
    double lat,
    double lng,
    int precio,
    int userId,
    String direccion,
    File? imagen,
  ) async {

    var uri = Uri.parse(
      '$baseUrl/parqueaderos',
    );

    var request = http.MultipartRequest(
      'POST',
      uri,
    );

    request.fields['descripcion'] =
        descripcion;

    request.fields['lat'] =
        lat.toString();

    request.fields['lng'] =
        lng.toString();

    request.fields['precio'] =
        precio.toString();

    request.fields['usuarioId'] =
        userId.toString();

    request.fields['direccion'] =
        direccion;

    // FOTO
    if (imagen != null) {

      request.files.add(

        await http.MultipartFile
            .fromPath(
          'foto',
          imagen.path,
        ),
      );
    }

    var streamedResponse =
        await request.send();

    var response =
        await http.Response.fromStream(
      streamedResponse,
    );

    return jsonDecode(response.body);
  }

  // =========================
  // OBTENER PARQUEADEROS
  // =========================
  static Future<List<dynamic>>
  obtenerParqueaderos() async {

    final response = await http.get(
      Uri.parse(
        "$baseUrl/parqueaderos",
      ),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // MIS PARQUEADEROS
  // =========================
  static Future<List<dynamic>>
  obtenerMisParqueaderos(
    int userId,
  ) async {

    final response = await http.get(
      Uri.parse(
        "$baseUrl/mis-parqueaderos/$userId",
      ),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // ELIMINAR PARQUEADERO
  // =========================
  static Future eliminarParqueadero(
    int id,
  ) async {

    final response = await http.delete(
      Uri.parse(
        "$baseUrl/parqueaderos/$id",
      ),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // EDITAR PARQUEADERO
  // =========================
  static Future editarParqueadero(
    int id,
    String descripcion,
    int precio,
    String direccion,
  ) async {

    final response = await http.put(

      Uri.parse(
        "$baseUrl/parqueaderos/$id",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({

        "descripcion":
            descripcion,

        "precio":
            precio,

        "direccion":
            direccion,
      }),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // OBTENER USUARIO
  // =========================
  static Future<Map<String, dynamic>>
  obtenerUsuario(
    int userId,
  ) async {

    final response = await http.get(
      Uri.parse(
        '$baseUrl/usuarios/$userId',
      ),
    );

    if (response.statusCode == 200) {

      return jsonDecode(
        response.body,
      );

    } else {

      throw Exception(
        'Error obteniendo usuario',
      );
    }
  }

  // =========================
  // OBTENER NOTIFICACIONES
  // =========================
  static Future<List<dynamic>>
  obtenerNotificaciones(
    int userId,
  ) async {

    final response = await http.get(
      Uri.parse(
        '$baseUrl/notificaciones/$userId',
      ),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // OBTENER GANANCIAS
  // =========================
  static Future<List<dynamic>>
  obtenerGanancias(
    int userId,
  ) async {

    final response = await http.get(
      Uri.parse(
        '$baseUrl/ganancias/$userId',
      ),
    );

    return jsonDecode(response.body);
  }

  // =========================
  // ENVIAR MENSAJE
  // =========================
static Future enviarMensaje(

  int reservaId,
  int emisorId,
  String mensaje,

) async {

  final response =
      await http.post(

    Uri.parse(
      '$baseUrl/mensajes',
    ),

    headers: {

      'Content-Type':
          'application/json',

    },

    body: jsonEncode({

      'reserva_id':
          reservaId,

      'emisor_id':
          emisorId,

      'mensaje':
          mensaje,

    }),
  );

  return jsonDecode(
    response.body,
  );
}

  // =========================
  // OBTENER MENSAJES
  // =========================
  static Future<List<dynamic>>
  obtenerMensajes(
    int reservaId,
  ) async {

    final response = await http.get(
      Uri.parse(
        '$baseUrl/mensajes/$reservaId',
      ),
    );

    return jsonDecode(response.body);
  }
static Future obtenerDetalleReserva(
  int reservaId,
) async {

  final response = await http.get(

    Uri.parse(
      '$baseUrl/reserva-detalle/$reservaId',
    ),
  );

  return jsonDecode(response.body);
}
  // =========================
  // OBTENER COORDENADAS
  // =========================
  static Future<
      Map<String, dynamic>?>
      obtenerCoordenadas(
    String direccion,
  ) async {

    final url = Uri.parse(

      "https://maps.googleapis.com/maps/api/geocode/json?address=$direccion&key=TU_API_KEY",
    );

    final response =
        await http.get(url);

    final data =
        jsonDecode(response.body);

    if (data["results"].isNotEmpty) {

      return data["results"][0]
          ["geometry"]["location"];
    }

    return null;
  }
}
