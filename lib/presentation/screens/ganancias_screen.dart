import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class GananciasScreen extends StatefulWidget {

  final int userId;

  const GananciasScreen({
    super.key,
    required this.userId,
  });

  @override
  State<GananciasScreen> createState() =>
      _GananciasScreenState();
}

class _GananciasScreenState
    extends State<GananciasScreen> {

  List ganancias = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future cargar() async {

    final data =
        await ApiService.obtenerGanancias(
      widget.userId,
    );

    setState(() {

      ganancias = data;
      isLoading = false;

    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Ganancias"),
      ),

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : ganancias.isEmpty

              ? const Center(
                  child: Text(
                    "No hay ganancias",
                  ),
                )

              : ListView.builder(

                  itemCount:
                      ganancias.length,

                  itemBuilder:
                      (context, index) {

                    final g =
                        ganancias[index];

                    return Card(

                      margin:
                          const EdgeInsets.all(
                        12,
                      ),

                      child: ListTile(

                        leading: const Icon(
                          Icons.attach_money,
                          color: Colors.green,
                        ),

                        title: Text(
                          "Ganancia: \$${g['ganancia_arrendador']}",
                        ),

                        subtitle: Text(
                          "Comisión: \$${g['comision']}",
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}