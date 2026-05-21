import 'package:flutter/material.dart';

import 'mensajes_screen.dart';

class ReservaConductorScreen
    extends StatelessWidget {

  final dynamic reserva;
  final int conductorId;

  const ReservaConductorScreen({

    super.key,

    required this.reserva,
    required this.conductorId,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Detalle Reserva",
        ),
      ),

      body: SingleChildScrollView(

        padding:
            const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Container(

              padding:
                  const EdgeInsets.all(22),

              decoration: BoxDecoration(

                color: Colors.orange.shade50,

                borderRadius:
                    BorderRadius.circular(
                  24,
                ),
              ),

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  const Text(

                    "🚗 Reserva Activa",

                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    "Parqueadero: ${reserva['descripcion']}",
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Dirección: ${reserva['direccion']}",
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Horas: ${reserva['horas']}",
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Hora llegada: ${reserva['hora_inicio']}",
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Total pagado: \$${reserva['total']}",
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Estado: ${reserva['estado']}",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(

              width: double.infinity,
              height: 60,

              child: ElevatedButton.icon(

                icon: const Icon(
                  Icons.chat,
                  color: Colors.white,
                ),

                label: const Text(

                  "Hablar con arrendador",

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),

                style:
                    ElevatedButton.styleFrom(

                  backgroundColor:
                      Colors.black,

                  shape:
                      RoundedRectangleBorder(

                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),
                ),

                onPressed: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) => MensajesScreen(

                        reservaId:
                            reserva['id'],

                        userId:
                            conductorId,

                        nombre:
                            reserva['nombre']
                                ?? 'Arrendador',

                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}