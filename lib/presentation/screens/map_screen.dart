import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../services/api_service.dart';
import 'create_parking_screen.dart';

class MapScreen extends StatefulWidget {
  final String tipo;
  final int userId;

  const MapScreen({
    super.key,
    required this.tipo,
    required this.userId,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  GoogleMapController? mapController;

  final LatLng initialPosition =
      const LatLng(4.60971, -74.08175);

  Set<Marker> markers = {};

  List parqueaderos = [];

  bool isLoading = true;

  bool get isArrendador =>
      widget.tipo.trim().toLowerCase() ==
      "arrendador";

  @override
  void initState() {
    super.initState();
    cargarParqueaderos();

    Future.delayed(
      const Duration(seconds: 1),
      () {
        if (mounted) {
          cargarParqueaderos();
        }
      },
    );
  }

  // =========================================
  // CARGAR PARQUEADEROS
  // =========================================

  Future<void> cargarParqueaderos() async {

    try {

      final data =
          await ApiService.obtenerParqueaderos();

      Set<Marker> nuevosMarkers = {};

      for (var p in data) {

        try {

          final lat = double.parse(
            p['lat'].toString(),
          );

          final lng = double.parse(
            p['lng'].toString(),
          );

          nuevosMarkers.add(

            Marker(

              markerId: MarkerId(
                p['id'].toString(),
              ),

              position: LatLng(lat, lng),

              onTap: () {
                _mostrarReserva(p);
              },

              infoWindow: InfoWindow(
                title:
                    p['descripcion'] ??
                    'Parqueadero',

                snippet:
                    "💰 \$${p['precio']}",
              ),
            ),
          );

        } catch (e) {
          debugPrint("ERROR MARKER: $e");
        }
      }

      if (!mounted) return;

      setState(() {

        parqueaderos = data;

        markers = nuevosMarkers;

        isLoading = false;
      });

    } catch (e) {

      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // =========================================
  // MODAL RESERVA + PAGO
  // =========================================

  void _mostrarReserva(dynamic p) {

    if (isArrendador) return;

    int horas = 1;

    TimeOfDay horaSeleccionada =
        TimeOfDay.now();

    String metodoPago = "Efectivo";

    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.transparent,

      builder: (_) {

        return StatefulBuilder(

          builder: (
            context,
            setModalState,
          ) {

            double precio = double.parse(
              p["precio"].toString(),
            );

            double total = precio * horas;

            return Container(

              padding: const EdgeInsets.all(24),

              decoration: const BoxDecoration(

                color: Colors.white,

                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(35),
                  topRight: Radius.circular(35),
                ),
              ),

              child: SingleChildScrollView(

                child: Column(

                  mainAxisSize: MainAxisSize.min,

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // BARRA
                    Center(
                      child: Container(
                        width: 80,
                        height: 6,

                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,

                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // HEADER
                    Row(

                      children: [

                        Container(

                          padding:
                              const EdgeInsets.all(14),

                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,

                            borderRadius:
                                BorderRadius.circular(18),
                          ),

                          child: const Icon(
                            Icons.local_parking,
                            size: 35,
                            color: Colors.orange,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Text(

                            p["descripcion"] ??
                                "Parqueadero",

                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Row(

                      children: [

                        const Icon(
                          Icons.location_on,
                          color: Colors.red,
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(

                            p["direccion"] ??
                                "Sin dirección",

                            style: TextStyle(
                              fontSize: 15,
                              color:
                                  Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // PRECIO
                    Container(

                      padding:
                          const EdgeInsets.all(18),

                      decoration: BoxDecoration(

                        gradient: LinearGradient(
                          colors: [
                            Colors.orange.shade400,
                            Colors.orange.shade700,
                          ],
                        ),

                        borderRadius:
                            BorderRadius.circular(22),
                      ),

                      child: Row(

                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [

                          const Text(
                            "Precio por hora",

                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          Text(
                            "\$${precio.toStringAsFixed(0)}",

                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // HORAS
                    const Text(
                      "Horas",

                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(

                      padding:
                          const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,

                        borderRadius:
                            BorderRadius.circular(20),
                      ),

                      child: Row(

                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [

                          IconButton(

                            onPressed: () {

                              if (horas > 1) {

                                setModalState(() {
                                  horas--;
                                });
                              }
                            },

                            icon: const Icon(
                              Icons.remove_circle,
                              color: Colors.red,
                              size: 38,
                            ),
                          ),

                          Text(
                            "$horas hora(s)",

                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          IconButton(

                            onPressed: () {

                              setModalState(() {
                                horas++;
                              });
                            },

                            icon: const Icon(
                              Icons.add_circle,
                              color: Colors.green,
                              size: 38,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // HORA
                    const Text(
                      "Hora de llegada",

                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    InkWell(

                      onTap: () async {

                        final picked =
                            await showTimePicker(
                          context: context,
                          initialTime:
                              horaSeleccionada,
                        );

                        if (picked != null) {

                          setModalState(() {
                            horaSeleccionada = picked;
                          });
                        }
                      },

                      child: Container(

                        padding:
                            const EdgeInsets.all(18),

                        decoration: BoxDecoration(

                          border: Border.all(
                            color: Colors.orange,
                            width: 2,
                          ),

                          borderRadius:
                              BorderRadius.circular(18),
                        ),

                        child: Row(

                          children: [

                            const Icon(
                              Icons.access_time,
                              color: Colors.orange,
                            ),

                            const SizedBox(width: 12),

                            Text(

                              horaSeleccionada
                                  .format(context),

                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // MÉTODO PAGO
                    const Text(
                      "Método de pago",

                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(

                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,

                        borderRadius:
                            BorderRadius.circular(18),
                      ),

                      child: DropdownButtonHideUnderline(

                        child: DropdownButton<String>(

                          value: metodoPago,

                          isExpanded: true,

                          items: const [

                            DropdownMenuItem(
                              value: "Efectivo",
                              child: Text("💵 Efectivo"),
                            ),

                            DropdownMenuItem(
                              value: "Tarjeta",
                              child: Text("💳 Tarjeta"),
                            ),

                            DropdownMenuItem(
                              value: "Nequi",
                              child: Text("📱 Nequi"),
                            ),

                            DropdownMenuItem(
                              value: "Daviplata",
                              child: Text("🏦 Daviplata"),
                            ),
                          ],

                          onChanged: (value) {

                            setModalState(() {
                              metodoPago = value!;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // TOTAL
                    Container(

                      padding:
                          const EdgeInsets.all(20),

                      decoration: BoxDecoration(
                        color: Colors.green.shade50,

                        borderRadius:
                            BorderRadius.circular(22),
                      ),

                      child: Row(

                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [

                          const Text(
                            "TOTAL",

                            style: TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          Text(
                            "\$${total.toStringAsFixed(0)}",

                            style: const TextStyle(
                              fontSize: 34,
                              color: Colors.green,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "Pago con: $metodoPago",

                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // BOTÓN RESERVAR
                    SizedBox(

                      width: double.infinity,
                      height: 60,

                      child: ElevatedButton(

                        onPressed: () async {

                          try {

                            await ApiService.abrirPago(
                              "Reserva TinCar",
                              total,
                            );

                            // 🔥 GUARDAR RESERVA
                            await ApiService.reservar(
                              widget.userId,
                              p["id"],
                              horas,
                              horaSeleccionada.format(context),
                            );

                            Navigator.pop(context);

                            ScaffoldMessenger.of(context)
                                .showSnackBar(

                              SnackBar(

                                backgroundColor:
                                    Colors.green,

                                content: Text(
                                  "Reserva realizada con $metodoPago 🚗",
                                ),
                              ),
                            );

                          } catch (e) {

                            ScaffoldMessenger.of(context)
                                .showSnackBar(

                              SnackBar(
                                content:
                                    Text("Error: $e"),
                              ),
                            );
                          }
                        },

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

                        child: const Text(

                          "Reservar Ahora",

                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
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
      },
    );
  }

  // =========================================
  // CARD PARQUEADERO
  // =========================================

  Widget parkingCard(dynamic p) {

    double precio = double.parse(
      p["precio"].toString(),
    );

    return GestureDetector(

      onTap: () async {

        final lat = double.parse(
          p['lat'].toString(),
        );

        final lng = double.parse(
          p['lng'].toString(),
        );

        await mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(lat, lng),
            17,
          ),
        );

        _mostrarReserva(p);
      },

      child: Container(

        margin:
            const EdgeInsets.only(bottom: 16),

        decoration: BoxDecoration(

          borderRadius:
              BorderRadius.circular(26),

          gradient: LinearGradient(
            colors: [
              Colors.orange.shade400,
              Colors.orange.shade700,
            ],
          ),

          boxShadow: const [

            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),

        child: Padding(

          padding:
              const EdgeInsets.all(18),

          child: Row(

            children: [

              Container(

                height: 70,
                width: 70,

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(18),
                ),

                child: const Icon(
                  Icons.local_parking,
                  size: 38,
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

                      p["descripcion"] ??
                          "Parqueadero",

                      maxLines: 1,

                      overflow:
                          TextOverflow.ellipsis,

                      style: const TextStyle(
                        fontSize: 19,
                        color: Colors.white,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(

                      p["direccion"] ??
                          "Sin dirección",

                      maxLines: 1,

                      overflow:
                          TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              Column(

                crossAxisAlignment:
                    CrossAxisAlignment.end,

                children: [

                  Text(
                    "\$${precio.toStringAsFixed(0)}",

                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================
  // BUILD
  // =========================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF5F5F5),

      appBar: AppBar(

        elevation: 0,

        backgroundColor: Colors.orange,

        centerTitle: true,

        title: Text(

          isArrendador
              ? "Mis Parqueaderos"
              : "Explorar Parqueaderos",

          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [

          IconButton(
            onPressed: cargarParqueaderos,

            icon: const Icon(
              Icons.refresh,
              color: Colors.white,
            ),
          ),
        ],
      ),

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(
                color: Colors.orange,
              ),
            )

          : Column(

              children: [

                // MAPA
                Expanded(

                  flex: 5,

                  child: ClipRRect(

                    borderRadius:
                        const BorderRadius.only(
                      bottomLeft:
                          Radius.circular(30),

                      bottomRight:
                          Radius.circular(30),
                    ),

                    child: GoogleMap(

                      onMapCreated:
                          (controller) {
                        mapController =
                            controller;
                      },

                      initialCameraPosition:
                          CameraPosition(
                        target: initialPosition,
                        zoom: 14,
                      ),

                      markers: markers,

                      myLocationEnabled: true,

                      myLocationButtonEnabled:
                          true,

                      zoomControlsEnabled:
                          false,
                    ),
                  ),
                ),

                // LISTA
                Expanded(

                  flex: 4,

                  child: Padding(

                    padding:
                        const EdgeInsets.all(18),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        const Text(
                          "Parqueaderos cercanos",

                          style: TextStyle(
                            fontSize: 24,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Expanded(

                          child: ListView.builder(

                            itemCount:
                                parqueaderos.length,

                            itemBuilder:
                                (context, index) {

                              return parkingCard(
                                parqueaderos[index],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

      floatingActionButton:
          isArrendador

              ? FloatingActionButton.extended(

                  backgroundColor:
                      Colors.black,

                  icon: const Icon(
                    Icons.add,
                    color: Colors.white,
                  ),

                  label: const Text(
                    "Publicar",

                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),

                  onPressed: () async {

                    await Navigator.push(

                      context,

                      MaterialPageRoute(
                        builder: (_) =>
                            CreateParkingScreen(
                          userId:
                              widget.userId,
                        ),
                      ),
                    );

                    cargarParqueaderos();
                  },
                )

              : null,
    );
  }
}