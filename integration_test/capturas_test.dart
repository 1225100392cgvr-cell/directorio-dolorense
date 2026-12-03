import 'dart:convert';
import 'dart:io';

import 'package:directorio_dolores/datos/negocios_api.dart';
import 'package:directorio_dolores/main.dart';
import 'package:directorio_dolores/presentacion/negocios_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';

/// Un doble del api/server.js: mismas rutas, mismos códigos y los mismos 5 negocios.
MockClient servidorFalso() {
  var siguienteId = 6;
  final negocios = <Map<String, dynamic>>[
    {'id': 1, 'nombre': 'Nieves de la Plaza', 'categoria': 'Nevería', 'telefono': '418-100-0001', 'favorito': true},
    {'id': 2, 'nombre': 'Talavera La Esperanza', 'categoria': 'Artesanías', 'telefono': '418-100-0002', 'favorito': false},
    {'id': 3, 'nombre': 'Tacos Don Chema', 'categoria': 'Comida', 'telefono': '418-100-0003', 'favorito': false},
    {'id': 4, 'nombre': 'Dulces Cajeta Real', 'categoria': 'Dulcería', 'telefono': '418-100-0004', 'favorito': true},
    {'id': 5, 'nombre': 'Papelería El Cura', 'categoria': 'Papelería', 'telefono': '418-100-0005', 'favorito': false},
  ];
  http.Response json(int status, Object? datos) => http.Response.bytes(
      datos == null ? [] : utf8.encode(jsonEncode(datos)), status,
      headers: {'content-type': 'application/json; charset=utf-8'});
  return MockClient((req) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final partes = req.url.pathSegments;
    final id = partes.length > 1 ? int.parse(partes[1]) : null;
    if (req.method == 'GET') {
      final q = (req.url.queryParameters['q'] ?? '').toLowerCase();
      return json(200, negocios.where((n) => (n['nombre'] as String).toLowerCase().contains(q)).toList());
    }
    if (req.method == 'POST') {
      final d = jsonDecode(req.body) as Map<String, dynamic>;
      if ((d['nombre'] ?? '') == '' || (d['categoria'] ?? '') == '') return json(400, {'error': 'x'});
      final nuevo = {...d, 'id': siguienteId++};
      negocios.add(nuevo);
      return json(201, nuevo);
    }
    final i = negocios.indexWhere((n) => n['id'] == id);
    if (i < 0) return json(404, {'error': 'No existe'});
    if (req.method == 'PUT') {
      negocios[i] = {...negocios[i], ...jsonDecode(req.body) as Map<String, dynamic>, 'id': id};
      return json(200, negocios[i]);
    }
    negocios.removeAt(i);
    return json(204, null);
  });
}

/// Recorre el Directorio en el emulador y toma una captura de cada estado.
/// Se corre con: flutter drive --driver=test_driver/integration_test.dart --target=integration_test/capturas_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('directorio con los 5 estados', (tester) async {
    Future<void> foto(String nombre) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(nombre);
    }

    final vm = NegociosViewModel(NegociosApi(servidorFalso(), 'http://10.0.2.2:3000'));
    await tester.pumpWidget(DirectorioApp(vm: vm));
    await binding.convertFlutterSurfaceToImage();
    await foto('01_lista_de_negocios');

    await tester.tap(find.byKey(const Key('favorito_2')));
    await foto('02_favorito_marcado');

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo_nombre')), 'Cajeta Coronado');
    await tester.enterText(find.byKey(const Key('campo_categoria')), 'Dulcería');
    await foto('03_nuevo_negocio');
    await tester.tap(find.text('Guardar'));
    await foto('04_negocio_agregado');

    await tester.drag(find.text('Tacos Don Chema'), const Offset(500, 0));
    await foto('05_deslizar_para_borrar');

    // Sin servidor: el estado de error con botón Reintentar.
    final sinRed = NegociosViewModel(
        NegociosApi(MockClient((_) async => throw const SocketException('apagado')), 'http://10.0.2.2:3000'));
    await tester.pumpWidget(DirectorioApp(key: UniqueKey(), vm: sinRed));
    await foto('06_error_sin_conexion');

    // Lista vacía: mensaje amable.
    final vacio = NegociosViewModel(NegociosApi(MockClient((_) async => http.Response('[]', 200)), 'http://x'));
    await tester.pumpWidget(DirectorioApp(key: UniqueKey(), vm: vacio));
    await foto('07_lista_vacia');
  });
}
