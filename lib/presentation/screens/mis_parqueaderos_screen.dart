import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class MisParqueaderosScreen extends StatefulWidget {

  final int userId;

  const MisParqueaderosScreen({
    super.key,
    required this.userId,
  });

  @override
  State<MisParqueaderosScreen> createState() =>
      _MisParqueaderosScreenState();
}

class _MisParqueaderosScreenState
    extends State<MisParqueaderosScreen> {

  List parqueaderos = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  // 🔥 CARGAR PARQUEADEROS
  Future cargar() async {

    try {

      var data =
          await ApiService.obtenerMisParqueaderos(
        widget.userId,
      );

      setState(() {

        parqueaderos = data;
        loading = false;

      });

    } catch (e) {

      print(e);

      setState(() {
        loading = false;
      });
    }
  }

  // 🗑️ ELIMINAR
  void eliminar(int id) async {

    bool? confirmar = await showDialog(

      context: context,

      builder: (_) => AlertDialog(

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),

        title: const Text("Eliminar"),

        content: const Text(
          "¿Seguro que deseas eliminar este parqueadero?",
        ),

        actions: [

          TextButton(

            onPressed: () =>
                Navigator.pop(context, false),

            child: const Text("Cancelar"),
          ),

          ElevatedButton(

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),

            onPressed: () =>
                Navigator.pop(context, true),

            child: const Text(
              "Eliminar",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {

      await ApiService.eliminarParqueadero(id);

      // 🔥 ELIMINA DE LA LISTA
      setState(() {

        parqueaderos.removeWhere(
          (p) => p["id"] == id,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(
          content: Text(
            "Parqueadero eliminado 🚗",
          ),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(
          content: Text(
            "Error al eliminar: $e",
          ),
        ),
      );
    }
  }

  // ✏️ EDITAR
  void editar(parqueadero) {

    TextEditingController desc =
        TextEditingController(
      text: parqueadero["descripcion"],
    );

    TextEditingController precio =
        TextEditingController(
      text: parqueadero["precio"].toString(),
    );

    TextEditingController dir =
        TextEditingController(
      text: parqueadero["direccion"] ?? "",
    );

    showDialog(

      context: context,

      builder: (_) => Dialog(

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),

        child: Padding(

          padding: const EdgeInsets.all(20),

          child: SingleChildScrollView(

            child: Column(

              mainAxisSize: MainAxisSize.min,

              children: [

                const Icon(
                  Icons.edit_location_alt,
                  size: 60,
                  color: Color(0xFFFF9800),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Editar Parqueadero",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),

                TextField(

                  controller: desc,

                  decoration: InputDecoration(

                    labelText: "Descripción",

                    prefixIcon:
                        const Icon(Icons.description),

                    filled: true,

                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(

                      borderRadius:
                          BorderRadius.circular(16),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(

                  controller: precio,

                  keyboardType:
                      TextInputType.number,

                  decoration: InputDecoration(

                    labelText: "Precio",

                    prefixIcon:
                        const Icon(Icons.attach_money),

                    filled: true,

                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(

                      borderRadius:
                          BorderRadius.circular(16),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(

                  controller: dir,

                  decoration: InputDecoration(

                    labelText: "Dirección",

                    prefixIcon:
                        const Icon(Icons.location_on),

                    filled: true,

                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(

                      borderRadius:
                          BorderRadius.circular(16),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(

                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(

                    style: ElevatedButton.styleFrom(

                      backgroundColor:
                          const Color(0xFFFF9800),

                      shape: RoundedRectangleBorder(

                        borderRadius:
                            BorderRadius.circular(18),
                      ),
                    ),

                    onPressed: () async {

                      try {

                        await ApiService.editarParqueadero(

                          parqueadero["id"],

                          desc.text,

                          int.parse(precio.text),

                          dir.text,
                        );

                        Navigator.pop(context);

                        cargar();

                        ScaffoldMessenger.of(context)
                            .showSnackBar(

                          const SnackBar(
                            content: Text(
                              "Parqueadero actualizado 🚗",
                            ),
                          ),
                        );

                      } catch (e) {

                        ScaffoldMessenger.of(context)
                            .showSnackBar(

                          SnackBar(
                            content: Text(
                              "Error: $e",
                            ),
                          ),
                        );
                      }
                    },

                    child: const Text(

                      "Guardar cambios",

                      style: TextStyle(

                        fontSize: 16,

                        fontWeight: FontWeight.bold,

                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {

      return const Scaffold(

        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(

        elevation: 0,

        centerTitle: true,

        backgroundColor: const Color(0xFFFFC107),

        title: const Text(

          "Mis Parqueaderos",

          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),

      body: parqueaderos.isEmpty

          ? Center(

              child: Column(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Icon(
                    Icons.local_parking,
                    size: 90,
                    color: Colors.orange.shade300,
                  ),

                  const SizedBox(height: 20),

                  const Text(

                    "No tienes parqueaderos aún",

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(

                    "Publica uno desde la pestaña Publicar 🚗",

                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            )

          : ListView.builder(

              padding: const EdgeInsets.all(18),

              itemCount: parqueaderos.length,

              itemBuilder: (context, i) {

                var p = parqueaderos[i];

                return Container(

                  margin:
                      const EdgeInsets.only(bottom: 18),

                  decoration: BoxDecoration(

                    borderRadius:
                        BorderRadius.circular(25),

                    gradient: const LinearGradient(

                      colors: [
                        Color(0xFFFFC107),
                        Color(0xFFFF9800),
                      ],

                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),

                    boxShadow: const [

                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),

                  child: Padding(

                    padding: const EdgeInsets.all(20),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Row(

                          children: [

                            Container(

                              padding:
                                  const EdgeInsets.all(12),

                              decoration: BoxDecoration(

                                color: Colors.white,

                                borderRadius:
                                    BorderRadius.circular(15),
                              ),

                              child: const Icon(

                                Icons.local_parking,

                                color: Colors.orange,

                                size: 30,
                              ),
                            ),

                            const SizedBox(width: 15),

                            Expanded(

                              child: Text(

                                p["descripcion"],

                                style: const TextStyle(

                                  fontSize: 20,

                                  fontWeight:
                                      FontWeight.bold,

                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Container(

                          padding:
                              const EdgeInsets.all(16),

                          decoration: BoxDecoration(

                            color: Colors.white,

                            borderRadius:
                                BorderRadius.circular(18),
                          ),

                          child: Column(

                            children: [

                              Row(

                                children: [

                                  const Icon(
                                    Icons.attach_money,
                                    color: Colors.green,
                                  ),

                                  const SizedBox(width: 10),

                                  Text(

                                    "\$${p["precio"]}",

                                    style: const TextStyle(

                                      fontSize: 18,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              Row(

                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [

                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(

                                    child: Text(

                                      p["direccion"] ??
                                          "Sin dirección",

                                      style: const TextStyle(
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        Row(

                          children: [

                            Expanded(

                              child: ElevatedButton.icon(

                                style:
                                    ElevatedButton.styleFrom(

                                  backgroundColor:
                                      Colors.white,

                                  foregroundColor:
                                      Colors.blue,

                                  shape:
                                      RoundedRectangleBorder(

                                    borderRadius:
                                        BorderRadius.circular(15),
                                  ),
                                ),

                                onPressed: () =>
                                    editar(p),

                                icon:
                                    const Icon(Icons.edit),

                                label:
                                    const Text("Editar"),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(

                              child: ElevatedButton.icon(

                                style:
                                    ElevatedButton.styleFrom(

                                  backgroundColor:
                                      Colors.red,

                                  foregroundColor:
                                      Colors.white,

                                  shape:
                                      RoundedRectangleBorder(

                                    borderRadius:
                                        BorderRadius.circular(15),
                                  ),
                                ),

                                onPressed: () =>
                                    eliminar(p["id"]),

                                icon: const Icon(
                                  Icons.delete,
                                ),

                                label:
                                    const Text("Eliminar"),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}