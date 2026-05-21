import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MensajesScreen extends StatefulWidget {

  final int reservaId;
  final int userId;
  final String nombre;

  const MensajesScreen({

    super.key,

    required this.reservaId,
    required this.userId,
    required this.nombre,

  });

  @override
  State<MensajesScreen> createState() =>
      _MensajesScreenState();
}

class _MensajesScreenState
    extends State<MensajesScreen> {

  List mensajes = [];

  final TextEditingController
      mensajeController =
      TextEditingController();

  Timer? timer;

  final String baseUrl =
      'https://tincar-backend-production.up.railway.app';

  // =========================
  // 🚀 INIT
  // =========================

  @override
  void initState() {

    super.initState();

    cargarMensajes();

    timer = Timer.periodic(

      const Duration(seconds: 2),

      (_) => cargarMensajes(),

    );
  }

  // =========================
  // ❌ DISPOSE
  // =========================

  @override
  void dispose() {

    timer?.cancel();

    mensajeController.dispose();

    super.dispose();
  }

  // =========================
  // 📥 CARGAR MENSAJES
  // =========================

  Future<void> cargarMensajes()
  async {

    try {

      final response =
          await http.get(

        Uri.parse(
          '$baseUrl/mensajes/${widget.reservaId}',
        ),
      );

      if (
        response.statusCode == 200
      ) {

        final data =
            jsonDecode(response.body);
        print(data);
        setState(() {

          mensajes = data;

        });
      }

    } catch (e) {

      print(
        'Error cargando mensajes: $e',
      );
    }
  }

  // =========================
  // 📤 ENVIAR MENSAJE
  // =========================

  Future<void> enviarMensaje() async {

    final texto =
        mensajeController.text.trim();

    if (texto.isEmpty) return;

    try {

      print('==========');
      print('ENVIANDO...');
      print('reservaId: ${widget.reservaId}');
      print('userId: ${widget.userId}');
      print('mensaje: $texto');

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
              widget.reservaId,

          'emisor_id':
              widget.userId,

          'mensaje':
              texto,

        }),
      );

      print(
        'STATUS: ${response.statusCode}',
      );

      print(
        'BODY: ${response.body}',
      );

      if (
        response.statusCode == 200
      ) {

        mensajeController.clear();

        cargarMensajes();

        print(
          'MENSAJE ENVIADO',
        );
      }

    } catch (e) {

      print(
        'ERROR ENVIANDO MENSAJE:',
      );

      print(e);
    }
  }

  // =========================
  // 🖥️ UI
  // =========================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: Text(
          widget.nombre,
        ),

        centerTitle: true,
      ),

      body: Column(

        children: [

          // =====================
          // 💬 MENSAJES
          // =====================

          Expanded(

            child:
                mensajes.isEmpty

                    ? const Center(

                        child: Text(
                          'No hay mensajes',
                        ),
                      )

                    : ListView.builder(

                        padding:
                            const EdgeInsets
                                .all(10),

                        itemCount:
                            mensajes.length,

                        itemBuilder:
                            (
                              context,
                              index,
                            ) {

                          final mensaje =
                              mensajes[index];

                          final isMe =

                              mensaje[
                                      'emisor_id']
                                  .toString() ==

                              widget.userId
                                  .toString();

                          return Align(

                            alignment:

                                isMe
                                    ? Alignment
                                        .centerRight
                                    : Alignment
                                        .centerLeft,

                            child: Container(

                              margin:
                                  const EdgeInsets
                                      .symmetric(
                                vertical: 5,
                              ),

                              padding:
                                  const EdgeInsets
                                      .all(12),

                              constraints:
                                  BoxConstraints(

                                maxWidth:

                                    MediaQuery.of(
                                      context,
                                    ).size.width *

                                        0.75,
                              ),

                              decoration:
                                  BoxDecoration(

                                color:
                                    isMe
                                        ? Colors.blue
                                        : Colors
                                            .grey[300],

                                borderRadius:
                                    BorderRadius.circular(
                                  12,
                                ),
                              ),

                              child: Column(

                                crossAxisAlignment:

                                    isMe
                                        ? CrossAxisAlignment
                                            .end
                                        : CrossAxisAlignment
                                            .start,

                                children: [

                                  Text(

                                    mensaje[
                                            'mensaje'] ??
                                        '',

                                    style:
                                        TextStyle(

                                      color:
                                          isMe
                                              ? Colors
                                                  .white
                                              : Colors
                                                  .black,

                                      fontSize: 16,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 4,
                                  ),

                                  Text(

                                    mensaje[
                                            'nombre'] ??
                                        '',

                                    style:
                                        TextStyle(

                                      color:
                                          isMe
                                              ? Colors
                                                  .white70
                                              : Colors
                                                  .black54,

                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // =====================
          // ✍️ INPUT
          // =====================

          Container(

            padding:
                const EdgeInsets
                    .all(10),

            child: Row(

              children: [

                Expanded(

                  child: TextField(

                    controller:
                        mensajeController,

                    decoration:
                        InputDecoration(

                      hintText:
                          'Escribe un mensaje',

                      border:
                          OutlineInputBorder(

                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                CircleAvatar(

                  child: IconButton(

                    onPressed:
                        enviarMensaje,

                    icon: const Icon(
                      Icons.send,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}