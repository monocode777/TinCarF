import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'home_screen.dart';
import '../../services/api_service.dart';

class CreateParkingScreen extends StatefulWidget {

  final int userId;
  final VoidCallback? onCreated;
const CreateParkingScreen({

  super.key,

  required this.userId,

  this.onCreated,

});

  @override
  State<CreateParkingScreen> createState() =>
      _CreateParkingScreenState();

}

class _CreateParkingScreenState
    extends State<CreateParkingScreen> {

  final precio = TextEditingController();

  final descripcion =
      TextEditingController();

  final direccion =
      TextEditingController();

  final FocusNode direccionFocus =
      FocusNode();

  double lat = 4.60971;
  double lng = -74.08175;

  File? imagen;

  bool loading = false;

  LatLng get ubicacion =>
      LatLng(lat, lng);

  @override
  void dispose() {

    precio.dispose();

    descripcion.dispose();

    direccion.dispose();

    direccionFocus.dispose();

    super.dispose();

  }

  // 📸 SELECCIONAR IMAGEN
  Future<void> seleccionarImagen() async {

    final picker = ImagePicker();

    final picked =
        await picker.pickImage(

      source: ImageSource.gallery,

      imageQuality: 70,

    );

    if (picked != null) {

      setState(() {

        imagen = File(picked.path);

      });

    }

  }

  // 🔥 LIMPIAR DIRECCIÓN
  String limpiarDireccion(
    String texto,
  ) {

    return texto
        .replaceAll('#', '')
        .replaceAll('-', ' ')
        .replaceAll('/', ' ')
        .replaceAll(',', '')
        .trim();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          Colors.grey.shade100,

      appBar: AppBar(

        title: const Text(
          "Publicar Parqueadero",
        ),

        centerTitle: true,

        elevation: 0,

        backgroundColor:
            const Color(0xFFFFC107),

      ),

      body: SingleChildScrollView(

        padding:
            const EdgeInsets.all(20),

        child: Column(

          children: [

            // 💰 PRECIO
            Container(

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(18),

              ),

              child: TextField(

                controller: precio,

                keyboardType:
                    TextInputType.number,

                decoration: InputDecoration(

                  hintText: "Precio",

                  prefixIcon: const Icon(

                    Icons.attach_money,

                    color: Colors.orange,

                  ),

                  border: OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(18),

                    borderSide:
                        BorderSide.none,

                  ),

                ),

              ),

            ),

            const SizedBox(height: 18),

            // 📝 DESCRIPCIÓN
            Container(

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(18),

              ),

              child: TextField(

                controller: descripcion,

                maxLines: 3,

                decoration: InputDecoration(

                  hintText: "Descripción",

                  prefixIcon: const Padding(

                    padding:
                        EdgeInsets.only(
                      bottom: 45,
                    ),

                    child: Icon(

                      Icons.description,

                      color: Colors.orange,

                    ),

                  ),

                  border: OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(18),

                    borderSide:
                        BorderSide.none,

                  ),

                ),

              ),

            ),

            const SizedBox(height: 18),

            // 📍 DIRECCIÓN
            Container(

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(18),

              ),

              child:
                  GooglePlaceAutoCompleteTextField(

                textEditingController:
                    direccion,

                focusNode:
                    direccionFocus,

                googleAPIKey:
                    "AIzaSyDI0nrkw2oLnwwx-WBalrENRBFfpQ11STU",

                inputDecoration:
                    InputDecoration(

                  hintText:
                      "Ej: Calle 174 # 8 - 90",

                  prefixIcon:
                      const Icon(

                    Icons.location_on,

                    color: Colors.orange,

                  ),

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(18),

                    borderSide:
                        BorderSide.none,

                  ),

                ),

                debounceTime: 800,

                countries:
                    const ["co"],

                isLatLngRequired: true,

                getPlaceDetailWithLatLng:
                    (prediction) {

                  if (prediction.lat != null &&
                      prediction.lng != null) {

                    setState(() {

                      lat = double.parse(
                        prediction.lat!,
                      );

                      lng = double.parse(
                        prediction.lng!,
                      );

                    });

                  }

                },

                itemClick: (prediction) {

                  direccion.text =
                      prediction.description!;

                  direccion.selection =
                      TextSelection.fromPosition(

                    TextPosition(

                      offset:
                          prediction
                              .description!
                              .length,

                    ),

                  );

                  direccionFocus
                      .requestFocus();

                },

              ),

            ),

            const SizedBox(height: 20),

            // 🗺️ MAPA
            ClipRRect(

              borderRadius:
                  BorderRadius.circular(22),

              child: SizedBox(

                height: 230,

                child: GoogleMap(
                  liteModeEnabled: true,
                  initialCameraPosition:
                      CameraPosition(

                    target: ubicacion,

                    zoom: 14,

                  ),

                  markers: {

                    Marker(

                      markerId:
                          const MarkerId(
                        "ubicacion",
                      ),

                      position:
                          ubicacion,

                    ),

                  },

                  onTap: (LatLng pos) {

                    setState(() {

                      lat =
                          pos.latitude;

                      lng =
                          pos.longitude;

                    });

                  },

                  myLocationEnabled:
                      true,

                  myLocationButtonEnabled:
                      true,

                ),

              ),

            ),

            const SizedBox(height: 25),

            // 📸 FOTO
            GestureDetector(

              onTap:
                  seleccionarImagen,

              child: Container(

                height: 200,

                width: double.infinity,

                decoration:
                    BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(22),

                  border: Border.all(

                    color:
                        Colors.grey.shade300,

                  ),

                ),

                child: imagen != null

                    ? ClipRRect(

                        borderRadius:
                            BorderRadius.circular(22),

                        child: Image.file(

                          imagen!,

                          fit: BoxFit.cover,

                        ),

                      )

                    : Column(

                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: const [

                          Icon(

                            Icons.add_a_photo,

                            size: 55,

                            color: Colors.grey,

                          ),

                          SizedBox(height: 12),

                          Text(

                            "Agregar foto",

                            style: TextStyle(

                              fontSize: 16,

                              color: Colors.grey,

                            ),

                          ),

                        ],

                      ),

              ),

            ),

            const SizedBox(height: 30),

            // 🚀 BOTÓN PUBLICAR
            SizedBox(

              width: double.infinity,

              height: 58,

              child: ElevatedButton(

                onPressed: loading

                    ? null

                    : () async {

                        // ✅ VALIDACIONES
                        if (precio.text.isEmpty ||
                            descripcion.text.isEmpty ||
                            direccion.text.isEmpty) {

                          ScaffoldMessenger.of(context)
                              .showSnackBar(

                            const SnackBar(

                              content: Text(
                                "Completa todos los campos",
                              ),

                            ),

                          );

                          return;

                        }

                        int? precioInt =
                            int.tryParse(
                          precio.text,
                        );

                        if (precioInt == null ||
                            precioInt <= 0) {

                          ScaffoldMessenger.of(context)
                              .showSnackBar(

                            const SnackBar(

                              content: Text(
                                "Precio inválido",
                              ),

                            ),

                          );

                          return;

                        }

                        try {

                          setState(() {

                            loading = true;

                          });

                          await ApiService.createParking(

                            descripcion.text,

                            lat,

                            lng,

                            precioInt,

                            widget.userId,

                            limpiarDireccion(
                              direccion.text,
                            ),

                            imagen,

                          );

                          if (!mounted) return;

                          ScaffoldMessenger.of(context)
                              .showSnackBar(

                            const SnackBar(

                              content: Text(
                                "Parqueadero creado 🚗",
                              ),

                              duration:
                                  Duration(
                                seconds: 1,
                              ),

                            ),

                          );

                          await Future.delayed(

                            const Duration(
                              milliseconds: 700,
                            ),

                          );
                            widget.onCreated?.call();

                            if (!mounted) return;

                            Navigator.pop(context);

                        } catch (e) {

                          print(e);

                          if (!mounted) return;

                          ScaffoldMessenger.of(context)
                              .showSnackBar(

                            SnackBar(

                              content: Text(
                                "Error: $e",
                              ),

                            ),

                          );

                        } finally {

                          if (mounted) {

                            setState(() {

                              loading = false;

                            });

                          }

                        }

                      },

                style:
                    ElevatedButton.styleFrom(

                  backgroundColor:
                      const Color(0xFFFF9800),

                  shape:
                      RoundedRectangleBorder(

                    borderRadius:
                        BorderRadius.circular(18),

                  ),

                ),

                child: loading

                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )

                    : const Text(

                        "Publicar Parqueadero",

                        style: TextStyle(

                          fontSize: 17,

                          fontWeight:
                              FontWeight.bold,

                          color: Colors.white,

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

}