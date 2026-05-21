import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import 'mensajes_screen.dart';

class ReservasScreen extends StatefulWidget {
  final int userId;

  const ReservasScreen({
    super.key,
    required this.userId,
  });

  @override
  State<ReservasScreen> createState() =>
      _ReservasScreenState();
}

class _ReservasScreenState
    extends State<ReservasScreen> {

  List reservas = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargarReservas();
  }

  Future<void> cargarReservas() async {

    try {

      var data =
          await ApiService.obtenerReservas(
        widget.userId,
      );

      setState(() {

        reservas = data;
        loading = false;

      });

    } catch (e) {

      print(e);

      setState(() {
        loading = false;
      });
    }
  }

  // =========================
  // DETALLE RESERVA
  // =========================

  void abrirDetalle(dynamic r) {

    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.transparent,

      builder: (_) {

        return Container(

          padding: const EdgeInsets.all(24),

          decoration: const BoxDecoration(

            color: Colors.white,

            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),

          child: SingleChildScrollView(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              mainAxisSize: MainAxisSize.min,

              children: [

                Center(
                  child: Container(
                    width: 70,
                    height: 6,

                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Detalle de reserva",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),

                // FOTO
                ClipRRect(

                  borderRadius:
                      BorderRadius.circular(20),

                  child: r['foto'] != null &&
                          r['foto']
                              .toString()
                              .isNotEmpty

                      ? Image.network(

                          r['foto'],

                          width: double.infinity,
                          height: 220,
                          fit: BoxFit.cover,

                          errorBuilder:
                              (
                            context,
                            error,
                            stackTrace,
                          ) {

                            return Container(
                              height: 220,
                              color: Colors.grey.shade300,
                              child: const Center(
                                child: Icon(
                                  Icons.image,
                                  size: 60,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                        )

                      : Container(
                          height: 220,
                          color: Colors.grey.shade300,

                          child: const Center(
                            child: Icon(
                              Icons.image,
                              size: 60,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                ),

                const SizedBox(height: 25),

                Text(
                  r['descripcion'] ??
                      "Parqueadero",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                infoItem(
                  Icons.location_on,
                  "Dirección",
                  r['direccion'] ?? '',
                ),

                infoItem(
                  Icons.access_time,
                  "Hora llegada",
                  r['hora_inicio'] ?? '',
                ),

                infoItem(
                  Icons.timer,
                  "Horas",
                  "${r['horas']} horas",
                ),

                infoItem(
                  Icons.attach_money,
                  "Total pagado",
                  "\$${r['total']}",
                ),

                infoItem(
                  Icons.confirmation_number,
                  "Reserva",
                  "#${r['id']}",
                ),

                const SizedBox(height: 30),

                // CHAT
                SizedBox(

                  width: double.infinity,
                  height: 58,

                  child: ElevatedButton.icon(

                    onPressed: () {

                      Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (_) => MensajesScreen(

                            reservaId:
                                r['id'],

                            userId:
                                widget.userId,

                            nombre:
                                r['nombre']
                                    ?? 'Chat',

                          ),
                        ),
                      );
                    },

                    style:
                        ElevatedButton.styleFrom(

                      backgroundColor:
                          Colors.orange,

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

                      "Hablar con arrendador",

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
      },
    );
  }

  // =========================
  // ITEM INFO
  // =========================

  Widget infoItem(
    IconData icon,
    String title,
    String value,
  ) {

    return Container(

      margin: const EdgeInsets.only(
        bottom: 16,
      ),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.grey.shade100,

        borderRadius:
            BorderRadius.circular(18),
      ),

      child: Row(

        children: [

          Container(

            padding:
                const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius:
                  BorderRadius.circular(14),
            ),

            child: Icon(
              icon,
              color: Colors.orange,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(

        backgroundColor: Colors.orange,

        centerTitle: true,

        title: const Text(

          "Mis Reservas",

          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : reservas.isEmpty

              ? const Center(
                  child: Text(
                    "No tienes reservas",
                  ),
                )

              : ListView.builder(

                  padding:
                      const EdgeInsets.all(18),

                  itemCount:
                      reservas.length,

                  itemBuilder:
                      (context, index) {

                    final r =
                        reservas[index];

                    return GestureDetector(

                      onTap: () {
                        abrirDetalle(r);
                      },

                      child: Container(

                        margin:
                            const EdgeInsets.only(
                          bottom: 18,
                        ),

                        decoration: BoxDecoration(

                          color: Colors.white,

                          borderRadius:
                              BorderRadius.circular(
                            24,
                          ),

                          boxShadow: const [

                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            )
                          ],
                        ),

                        child: Padding(

                          padding:
                              const EdgeInsets.all(
                            18,
                          ),

                          child: Row(

                            children: [

                              // FOTO
                              ClipRRect(

                                borderRadius:
                                    BorderRadius.circular(
                                  18,
                                ),

                                child:
                                    r['foto'] != null &&
                                            r['foto']
                                                .toString()
                                                .isNotEmpty

                                        ? Image.network(

                                            r['foto'],

                                            width: 90,
                                            height: 90,

                                            fit: BoxFit.cover,

                                            errorBuilder:
                                                (
                                              context,
                                              error,
                                              stackTrace,
                                            ) {

                                              return Container(
                                                width: 90,
                                                height: 90,
                                                color: Colors
                                                    .grey
                                                    .shade300,
                                              );
                                            },
                                          )

                                        : Container(
                                            width: 90,
                                            height: 90,
                                            color: Colors
                                                .grey
                                                .shade300,
                                          ),
                              ),

                              const SizedBox(
                                  width: 18),

                              // INFO
                              Expanded(

                                child: Column(

                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Text(
                                      r['descripcion'] ??
                                          '',
                                      style:
                                          const TextStyle(
                                        fontSize: 18,
                                        fontWeight:
                                            FontWeight
                                                .bold,
                                      ),
                                    ),

                                    const SizedBox(
                                        height: 10),

                                    Text(
                                      r['direccion'] ??
                                          '',
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                    ),

                                    const SizedBox(
                                        height: 10),

                                    Text(
                                      "\$${r['total']}",
                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.green,
                                        fontSize: 18,
                                        fontWeight:
                                            FontWeight
                                                .bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(
                                Icons
                                    .arrow_forward_ios,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}