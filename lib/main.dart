import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'datos/config_api.dart';
import 'datos/negocios_api.dart';
import 'presentacion/negocios_viewmodel.dart';
import 'presentacion/pantalla_negocios.dart';

void main() {
  final api = NegociosApi(http.Client(), urlBaseApi()); // composition root
  runApp(DirectorioApp(vm: NegociosViewModel(api)));
}

class DirectorioApp extends StatelessWidget {
  final NegociosViewModel vm;
  const DirectorioApp({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Directorio Dolores',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: PantallaNegocios(vm: vm),
    );
  }
}
