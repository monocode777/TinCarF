import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import 'mensajes_screen.dart';

class ReservaDetalleScreen extends StatefulWidget {

  final dynamic reserva;
  final int userId;

  const ReservaDetalleScreen({
    super.key,
    required this.reserva,
    required this.userId,
  });

  @override
  State<ReservaDetalleScreen> createState() =>
      _ReservaDetalleScreenState();
}

class _ReservaDetalleScreenState
    extends State<ReservaDetalleScreen> {

  late dynamic reserva;

  @override
  void initState() {

    super.initState();

    reserva = widget.reserva;
  }

  @override
  Widget build(BuildContext context) {
    print(widget.reserva);
    return Scaffold(

      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(

        backgroundColor: Colors.orange,

        elevation: 0,

        centerTitle: true,

        title: const Text(

          "Detalle Reserva",

          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // 📸 FOTO


              ClipRRect(

                borderRadius:
                    BorderRadius.circular(24),

                child: reserva['foto'] != null

                    ? Image.network(

                        reserva['foto'],

                        width: double.infinity,
                        height: 240,
                        fit: BoxFit.cover,

                        errorBuilder:
                            (
                              context,
                              error,
                              stackTrace,
                            ) {

                          return Container(

                            height: 240,

                            color:
                                Colors.grey.shade300,

                            child: const Center(

                              child: Icon(

                                Icons.image_not_supported,

                                size: 60,
                                color: Colors.grey,

                              ),
                            ),
                          );
                        },
                      )

                    : Container(

                        height: 240,

                        color:
                            Colors.grey.shade300,

                        child: const Center(

                          child: Icon(

                            Icons.local_parking,

                            size: 70,
                            color: Colors.grey,

                          ),
                        ),
                      ),
              ),
            const SizedBox(height: 25),

            // 🚗 TITULO
            Text(

              reserva['descripcion'] ??
                  'Parqueadero',

              style: const TextStyle(

                fontSize: 28,

                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // 📍 DIRECCIÓN
            info(
              Icons.location_on,
              "Dirección",
              reserva['direccion'] ?? '',
            ),

            // 🕒 HORA
            info(
              Icons.access_time,
              "Hora inicio",
              reserva['hora_inicio'] ?? '',
            ),

            // ⏳ HORAS
            info(
              Icons.timer,
              "Horas reservadas",
              "${reserva['horas'] ?? 0}",
            ),

            // 💰 TOTAL
            info(
              Icons.attach_money,
              "Total pagado",
              "\$${reserva['total'] ?? 0}",
            ),

            // 👤 USUARIO
            info(
              Icons.person,
              "Arrendador",
              reserva['nombre'] ??
                  reserva['arrendador_nombre'] ??
                  'Usuario',
            ),

            // 🆔 RESERVA
            info(
              Icons.confirmation_number,
              "Reserva",
              "#${reserva['id']}",
            ),

            const SizedBox(height: 35),

            // 💬 BOTON CHAT
            SizedBox(

              width: double.infinity,
              height: 60,

              child: ElevatedButton.icon(

                onPressed: () {
                  print(reserva);
                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) => MensajesScreen(

                      reservaId:
                          reserva['id'],

                      userId:
                          widget.userId,

                      nombre:
                          reserva['nombre']
                              ?? 'Chat',

                    ),
                    ),
                  );
                },

                style:
                    ElevatedButton.styleFrom(

                  backgroundColor:
                      Colors.orange,

                  elevation: 4,

                  shape:
                      RoundedRectangleBorder(

                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),
                ),

                icon: const Icon(

                  Icons.chat,

                  color: Colors.white,
                ),

                label: const Text(

                  "Abrir chat",

                  style: TextStyle(

                    color: Colors.white,

                    fontSize: 18,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // =========================
  // INFO ITEM
  // =========================

  Widget info(
    IconData icon,
    String title,
    String value,
  ) {

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(20),

        boxShadow: const [

          BoxShadow(

            color: Colors.black12,

            blurRadius: 8,

            offset: Offset(0, 3),
          ),
        ],
      ),

      child: Row(

        children: [

          Container(

            padding:
                const EdgeInsets.all(12),

            decoration: BoxDecoration(

              color:
                  Colors.orange.shade100,

              borderRadius:
                  BorderRadius.circular(
                15,
              ),
            ),

            child: Icon(

              icon,

              color: Colors.orange,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(

                  title,

                  style: TextStyle(

                    color:
                        Colors.grey.shade700,

                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 4),

                Text(

                  value,

                  style: const TextStyle(

                    fontWeight:
                        FontWeight.bold,

                    fontSize: 16,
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