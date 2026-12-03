import 'package:flutter/material.dart';

import '../dominio/negocio.dart';
import 'negocios_viewmodel.dart';

/// La pantalla solo dibuja según el estado del ViewModel (el switch cubre los 5 casos).
class PantallaNegocios extends StatefulWidget {
  final NegociosViewModel vm;
  const PantallaNegocios({super.key, required this.vm});

  @override
  State<PantallaNegocios> createState() => _PantallaNegociosState();
}

class _PantallaNegociosState extends State<PantallaNegocios> {
  @override
  void initState() {
    super.initState();
    widget.vm.cargar();
  }

  Future<void> _nuevo() async {
    final nombre = TextEditingController();
    final categoria = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nuevo negocio'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              key: const Key('campo_nombre'),
              controller: nombre,
              decoration: const InputDecoration(labelText: 'Nombre')),
          TextField(
              key: const Key('campo_categoria'),
              controller: categoria,
              decoration: const InputDecoration(labelText: 'Categoría')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok == true) {
      await widget.vm.agregar(Negocio(nombre: nombre.text, categoria: categoria.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return AnimatedBuilder(
      animation: vm,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
          title: const Text('Directorio · Dolores Hidalgo'),
          backgroundColor: Colors.deepOrange.shade100,
        ),
        floatingActionButton: FloatingActionButton(onPressed: _nuevo, child: const Icon(Icons.add)),
        body: switch (vm.estado) {
          Estado.inicial || Estado.cargando => const Center(child: CircularProgressIndicator()),
          Estado.error => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.cloud_off, size: 64),
                  const SizedBox(height: 12),
                  Text(vm.mensajeError ?? 'Error', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: vm.cargar, child: const Text('Reintentar')),
                ]),
              ),
            ),
          Estado.vacio => const Center(child: Text('Aún no hay negocios. ¡Agrega el primero!')),
          Estado.listo => RefreshIndicator(
              onRefresh: vm.cargar,
              child: ListView(children: [
                for (final n in vm.negocios)
                  Dismissible(
                    key: ValueKey(n.id),
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => vm.eliminar(n),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(n.nombre.substring(0, 1))),
                      title: Text(n.nombre),
                      subtitle: Text('${n.categoria} · ${n.telefono}'),
                      trailing: IconButton(
                        key: Key('favorito_${n.id}'),
                        icon: Icon(n.favorito ? Icons.star : Icons.star_border,
                            color: n.favorito ? Colors.amber : null),
                        onPressed: () => vm.alternarFavorito(n),
                      ),
                    ),
                  ),
              ]),
            ),
        },
      ),
    );
  }
}
