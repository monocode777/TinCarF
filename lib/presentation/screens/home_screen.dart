import 'dart:io';
import 'login_screen.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notifications_screen.dart';
import '../../services/api_service.dart';
import 'ganancias_screen.dart';
import 'mensajes_screen.dart';
import 'map_screen.dart';
import 'create_parking_screen.dart';
import 'reservas_screen.dart';
import 'mis_parqueaderos_screen.dart';

class HomeScreen extends StatefulWidget {

  final String tipo;
  final int userId;

  const HomeScreen({
    super.key,
    required this.tipo,
    required this.userId,
    
  });

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {

  int _index = 0;

  File? profileImage;

  final ImagePicker picker = ImagePicker();

  String nombreUsuario = "";
  String correoUsuario = "";

  bool notifications = true;
  bool darkMode = false;

  bool get isArrendador =>

      widget.tipo
          .trim()
          .toLowerCase() ==

      "arrendador";

  @override
  void initState() {

    super.initState();

    cargarImagen();
    cargarUsuario();
  }

  // 👤 CARGAR USUARIO
  Future<void> cargarUsuario() async {

    try {

      final data =
          await ApiService
              .obtenerUsuario(
        widget.userId,
      );

      setState(() {

        nombreUsuario =
            data["nombre"] ??
                "Usuario";

        correoUsuario =
            data["email"] ?? "";
      });

    } catch (e) {

      print(e);
    }
  }

  // 📸 CARGAR FOTO
  Future<void> cargarImagen() async {

    final prefs =
        await SharedPreferences
            .getInstance();

    String? path =
        prefs.getString(
      'profile_image_${widget.userId}',
    );

    if (path != null) {

      setState(() {

        profileImage = File(path);
      });
    }
  }

  // 📷 SELECCIONAR FOTO
  Future<void> seleccionarImagen() async {

    final XFile? picked =
        await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (picked == null) return;

    final prefs =
        await SharedPreferences
            .getInstance();

    await prefs.setString(
      'profile_image_${widget.userId}',
      picked.path,
    );

    setState(() {

      profileImage =
          File(picked.path);
    });
  }

  // 📱 PANTALLAS
  List<Widget> get _screens {

    if (isArrendador) {

      return [

        MapScreen(
          tipo: widget.tipo,
          userId: widget.userId,
        ),

        CreateParkingScreen(

          userId: widget.userId,

          onCreated: () {

            setState(() {

              _index = 0;

            });

          },

        ),

        MisParqueaderosScreen(
          userId: widget.userId,
        ),

        _buildPerfil(),
      ];
    }

    return [

      MapScreen(
        tipo: widget.tipo,
        userId: widget.userId,
      ),

      ReservasScreen(
        userId: widget.userId,
      ),

      _buildPerfil(),
    ];
  }

  // 👤 PERFIL
  Widget _buildPerfil() {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF5F5F5),

      body: SingleChildScrollView(

        child: Column(

          children: [

            // 🔥 HEADER
            Container(

              width: double.infinity,

              padding:
                  const EdgeInsets.only(
                top: 70,
                bottom: 35,
              ),

              decoration:
                  const BoxDecoration(

                gradient:
                    LinearGradient(
                  colors: [

                    Color(
                      0xFFFFC107,
                    ),

                    Color(
                      0xFFFF9800,
                    ),
                  ],
                ),

                borderRadius:
                    BorderRadius.only(

                  bottomLeft:
                      Radius.circular(
                    35,
                  ),

                  bottomRight:
                      Radius.circular(
                    35,
                  ),
                ),
              ),

              child: Column(

                children: [

                  // 📸 FOTO
                  Stack(

                    children: [

                      Container(

                        decoration:
                            BoxDecoration(

                          shape:
                              BoxShape.circle,

                          border:
                              Border.all(
                            color:
                                Colors.white,
                            width: 4,
                          ),
                        ),

                        child:
                            CircleAvatar(

                          radius: 60,

                          backgroundColor:
                              Colors.white,

                          backgroundImage:
                              profileImage !=
                                      null

                                  ? FileImage(
                                      profileImage!,
                                    )

                                  : null,

                          child:
                              profileImage ==
                                      null

                                  ? const Icon(

                                      Icons.person,

                                      size: 70,

                                      color:
                                          Colors.orange,
                                    )

                                  : null,
                        ),
                      ),

                      Positioned(

                        bottom: 0,
                        right: 0,

                        child:
                            GestureDetector(

                          onTap:
                              seleccionarImagen,

                          child:
                              Container(

                            padding:
                                const EdgeInsets
                                    .all(
                              10,
                            ),

                            decoration:
                                BoxDecoration(

                              color:
                                  Colors.black,

                              borderRadius:
                                  BorderRadius
                                      .circular(
                                15,
                              ),
                            ),

                            child:
                                const Icon(
                              Icons.camera_alt,
                              color:
                                  Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  Text(

                    nombreUsuario,

                    style:
                        const TextStyle(

                      fontSize: 28,

                      fontWeight:
                          FontWeight.bold,

                      color:
                          Colors.black,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(

                    correoUsuario,

                    style:
                        const TextStyle(
                      color:
                          Colors.black87,
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  Container(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),

                    decoration:
                        BoxDecoration(

                      color:
                          Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        30,
                      ),
                    ),

                    child: Text(

                      isArrendador

                          ? "ARRENDADOR"

                          : "CONDUCTOR",

                      style:
                          const TextStyle(

                        fontWeight:
                            FontWeight.bold,

                        color:
                            Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(

              padding:
                  const EdgeInsets.all(
                20,
              ),

              child: Column(

                children: [

                  // 📊 STATS
                  Row(

                    children: [

                      Expanded(

                        child: _statCard(

                          icon:
                              Icons.local_parking,

                          title:
                              "Reservas",

                          value:
                              "12",
                        ),
                      ),

                      const SizedBox(
                        width: 15,
                      ),

                      Expanded(

                        child: _statCard(

                          icon:
                              Icons.star,

                          title:
                              "Puntos",

                          value:
                              "4.9",
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  // 📜 HISTORIAL
                  _itemPerfil(

                    icono:
                        Icons.history,

                    titulo:
                        "Historial",

                    subtitulo:
                        "Reservas y movimientos",

                    onTap: () {

                      setState(() {

                        _index = 1;
                      });
                    },
                  ),

                  // 🔔 NOTIFICACIONES
                        _itemPerfil(

                          icono: Icons.notifications,

                          titulo: "Notificaciones",

                          subtitulo: notifications
                              ? "Activadas"
                              : "Desactivadas",

                          onTap: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder: (_) =>
                                    NotificationsScreen(
                                  userId: widget.userId,
                                ),
                              ),
                            );
                          },
                        ),
                                          _itemPerfil(
                          icono: Icons.attach_money,
                          titulo: "Ganancias",
                          subtitulo: "Ingresos y pagos",
                          onTap: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(
                                builder: (_) => GananciasScreen(
                                  userId: widget.userId,
                                ),
                              ),
                            );
                          },
                        ),

                    _itemPerfil(
                      icono: Icons.chat,
                      titulo: "Mensajes",
                      subtitulo: "Tus chats aparecen en reservas",
                      onTap: () {

                        ScaffoldMessenger.of(context).showSnackBar(

                          const SnackBar(
                            content: Text(
                              "Abre una reserva para acceder al chat 💬",
                            ),
                          ),
                        );
                      },
                    ),
                  // 🌙 DARK MODE
                  _itemPerfil(

                    icono:
                        Icons.dark_mode,

                    titulo:
                        "Modo oscuro",

                    subtitulo:
                        darkMode

                            ? "Activado"

                            : "Desactivado",

                    onTap: () {

                      setState(() {

                        darkMode =
                            !darkMode;
                      });
                    },
                  ),

                  // ⚙️ CONFIG
                  _itemPerfil(

                    icono:
                        Icons.settings,

                    titulo:
                        "Configuración",

                    subtitulo:
                        "Preferencias de la app",

                    onTap: () {

                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(

                        const SnackBar(

                          content: Text(
                            "Configuración próximamente ⚙️",
                          ),
                        ),
                      );
                    },
                  ),

                  // ❓ AYUDA
                  _itemPerfil(

                    icono:
                        Icons.help_outline,

                    titulo:
                        "Ayuda",

                    subtitulo:
                        "Soporte y contacto",

                    onTap: () {

                      showDialog(

                        context:
                            context,

                        builder: (_) {

                          return AlertDialog(

                            title:
                                const Text(
                              "Soporte TinCar",
                            ),

                            content:
                                const Text(
                              "Contacto:\nsoporte@tincar.com",
                            ),

                            actions: [

                              TextButton(

                                onPressed: () {

                                  Navigator.pop(
                                    context,
                                  );
                                },

                                child:
                                    const Text(
                                  "OK",
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  // 🚪 LOGOUT
                  SizedBox(

                    width:
                        double.infinity,

                    height: 58,

                    child:
                        ElevatedButton.icon(

                        onPressed: () async {

                          final prefs =
                              await SharedPreferences
                                  .getInstance();

                          await prefs.clear();

                          Navigator.pushAndRemoveUntil(

                            context,

                            MaterialPageRoute(

                              builder: (_) =>
                                  const LoginScreen(),

                            ),

                            (route) => false,
                          );
                        },

                      icon:
                          const Icon(
                        Icons.logout,
                      ),

                      label:
                          const Text(

                        "Cerrar Sesión",

                        style:
                            TextStyle(

                          fontSize: 17,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      style:
                          ElevatedButton
                              .styleFrom(

                        backgroundColor:
                            Colors.red,

                        foregroundColor:
                            Colors.white,

                        shape:
                            RoundedRectangleBorder(

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 ITEM PERFIL
Widget _itemPerfil({

  required IconData icono,
  required String titulo,
  required String subtitulo,

  VoidCallback? onTap,
}) {

  return Container(

    margin:
        const EdgeInsets.only(
      bottom: 16,
    ),

    decoration: BoxDecoration(

      color: Colors.white,

      borderRadius:
          BorderRadius.circular(22),

      boxShadow: const [

        BoxShadow(
          color: Colors.black12,
          blurRadius: 10,
          offset: Offset(0, 5),
        )
      ],
    ),

    child: ListTile(

      onTap: onTap,

      contentPadding:
          const EdgeInsets.all(18),

      leading: Container(

        padding:
            const EdgeInsets.all(12),

        decoration: BoxDecoration(

          color: Colors.amber.shade100,

          borderRadius:
              BorderRadius.circular(16),
        ),

        child: Icon(
          icono,
          color: Colors.orange,
        ),
      ),

      title: Text(

        titulo,

        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),

      subtitle: Text(subtitulo),

      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
      ),
    ),
  );
}

  // 📊 STATS
  Widget _statCard({

    required IconData icon,
    required String title,
    required String value,
  }) {

    return Container(

      padding:
          const EdgeInsets.all(
        20,
      ),

      decoration:
          BoxDecoration(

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

      child: Column(

        children: [

          Icon(

            icon,

            size: 40,

            color:
                Colors.orange,
          ),

          const SizedBox(
            height: 10,
          ),

          Text(

            title,

            style:
                const TextStyle(

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 5,
          ),

          Text(

            value,

            style:
                const TextStyle(

              fontSize: 28,

              fontWeight:
                  FontWeight.bold,

              color:
                  Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body:
          _screens[_index],

      // 🔥 NAVBAR
      bottomNavigationBar:
          Container(

        margin:
            const EdgeInsets.all(
          15,
        ),

        decoration:
            BoxDecoration(

          color:
              Colors.black,

          borderRadius:
              BorderRadius.circular(
            30,
          ),

          boxShadow: const [

            BoxShadow(
              color: Colors.black26,
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),

        child: ClipRRect(

          borderRadius:
              BorderRadius.circular(
            30,
          ),

          child:
              BottomNavigationBar(

            backgroundColor:
                Colors.black,

            selectedItemColor:
                Colors.amber,

            unselectedItemColor:
                Colors.grey.shade500,

            currentIndex:
                _index,

            onTap: (i) {

              setState(() {

                _index = i;
              });
            },

            type:
                BottomNavigationBarType.fixed,

            elevation: 0,

            selectedLabelStyle:
                const TextStyle(

              fontWeight:
                  FontWeight.bold,

              fontSize: 13,
            ),

            unselectedLabelStyle:
                const TextStyle(
              fontSize: 12,
            ),

            items:
                isArrendador

                    ? const [

                        BottomNavigationBarItem(

                          icon:
                              Icon(
                            Icons.map_rounded,
                          ),

                          label:
                              "Mapa",
                        ),

                        BottomNavigationBarItem(

                          icon:
                              Icon(
                            Icons.add_circle_outline,
                          ),

                          label:
                              "Publicar",
                        ),

                        BottomNavigationBarItem(

                          icon:
                              Icon(
                            Icons.local_parking,
                          ),

                          label:
                              "Mis",
                        ),

                        BottomNavigationBarItem(

                          icon:
                              Icon(
                            Icons.person,
                          ),

                          label:
                              "Perfil",
                        ),
                      ]

                    : const [

                        BottomNavigationBarItem(

                          icon:
                              Icon(
                            Icons.map_rounded,
                          ),

                          label:
                              "Mapa",
                        ),

                        BottomNavigationBarItem(

                          icon:
                              Icon(
                            Icons.book_online,
                          ),

                          label:
                              "Reservas",
                        ),

                        BottomNavigationBarItem(

                          icon:
                              Icon(
                            Icons.person,
                          ),

                          label:
                              "Perfil",
                        ),
                      ],
          ),
        ),
      ),
    );
  }
}