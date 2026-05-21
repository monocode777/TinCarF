import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import 'reserva_detalle_screen.dart';

class NotificationsScreen extends StatefulWidget {

  final int userId;

  const NotificationsScreen({
    super.key,
    required this.userId,
  });

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {

  List notifications = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future cargar() async {

    try {

      final data =
          await ApiService.obtenerNotificaciones(
        widget.userId,
      );

      setState(() {

        notifications = data;
        isLoading = false;

      });

    } catch (e) {

      print(e);

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(

        backgroundColor: Colors.orange,

        title: const Text(

          "Notificaciones",

          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : notifications.isEmpty

              ? const Center(
                  child: Text(
                    "No hay notificaciones",
                  ),
                )

              : ListView.builder(

                  padding:
                      const EdgeInsets.all(16),

                  itemCount:
                      notifications.length,

                  itemBuilder:
                      (context, index) {

                    final n =
                        notifications[index];

                    return GestureDetector(

                      onTap: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) =>
                                ReservaDetalleScreen(

                              reserva: n,

                              userId:
                                  widget.userId,
                            ),
                          ),
                        );
                      },

                      child: Container(

                        margin:
                            const EdgeInsets.only(
                          bottom: 16,
                        ),

                        padding:
                            const EdgeInsets.all(
                          18,
                        ),

                        decoration: BoxDecoration(

                          color: Colors.white,

                          borderRadius:
                              BorderRadius.circular(
                            22,
                          ),

                          boxShadow: const [

                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),

                        child: Row(

                          children: [

                            Container(

                              padding:
                                  const EdgeInsets.all(
                                14,
                              ),

                              decoration: BoxDecoration(

                                color: Colors.orange
                                    .shade100,

                                borderRadius:
                                    BorderRadius.circular(
                                  18,
                                ),
                              ),

                              child: const Icon(

                                Icons.notifications,

                                color: Colors.orange,
                                size: 30,
                              ),
                            ),

                            const SizedBox(width: 16),

                            Expanded(

                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  Text(

                                    n['titulo'] ??
                                        'Notificación',

                                    style:
                                        const TextStyle(

                                      fontWeight:
                                          FontWeight.bold,

                                      fontSize: 17,
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 6),

                                  Text(
                                    n['mensaje'] ?? '',
                                  ),
                                ],
                              ),
                            ),

                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}