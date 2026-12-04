# 📒 Directorio Dolorense: consumo de una API local con TDD

**Actividad 4. Directorio Dolorense** · Desarrollo de Aplicaciones Móviles · UTNG
Prof. Anastacio Rodríguez García · Alumno: Cristopher Gerardo Villanueva Ramírez

Un directorio de negocios de Dolores Hidalgo. Una **API REST local en Node** (`api/server.js`) guarda la lista; la app Flutter la consulta, agrega, marca favoritos y elimina. El cliente HTTP se probó con **MockClient** (sin red ni servidor) y la pantalla maneja los **5 estados**: inicial, cargando, listo, vacío y error. Todo con el ciclo **🔴 Rojo → 🟢 Verde → 🔵 Refactor**.

## La API (la "cocina")

| Verbo | Ruta | Qué hace | Respuesta |
|---|---|---|---|
| GET | `/negocios?q=texto` | Lista (con búsqueda opcional) | 200 |
| GET | `/negocios/3` | Un negocio | 200 · 404 |
| POST | `/negocios` | Crea (nombre y categoría obligatorios) | 201 · 400 |
| PUT | `/negocios/3` | Actualiza (p. ej. favorito) | 200 · 404 |
| DELETE | `/negocios/3` | Elimina | 204 · 404 |

```bash
cd api
node server.js                       # API lista en http://localhost:3000/negocios
curl localhost:3000/salud
curl -X POST localhost:3000/negocios -H "Content-Type: application/json" -d '{"nombre":"Mi tienda","categoria":"Abarrotes"}'
```

## Cómo ejecutar la app

```bash
flutter pub get
flutter test -r expanded           # todas las pruebas (sin red)
flutter run                        # emulador Android -> http://10.0.2.2:3000
flutter run --dart-define=API_URL=http://192.168.1.50:3000   # celular real en la misma Wi-Fi
```

En Android se agregó el permiso `INTERNET` y `android:usesCleartextTraffic="true"` (solo para desarrollo, porque la API local es `http://`).

## Estructura

```
api/server.js                      la API en Node (sin dependencias)
lib/
  dominio/       negocio (desdeJson / aJson / copiarCon) · excepciones con nombre propio
  datos/         negocios_api (cliente HTTP con timeout y traducción de errores) · config_api (URL por plataforma)
  presentacion/  negocios_viewmodel (5 estados) · pantalla_negocios
  main.dart      composition root
test/            negocio_test · negocios_api_test · viewmodel_test
integration_test/capturas_test.dart   recorrido en el emulador con capturas
```

---

## Pruebas por fase (ejecutadas en el cmd)

Cada fase se ejecutó en la terminal de Windows con `flutter test -r expanded`. En la fase **roja** la prueba se corre con el archivo de producción vacío (`// TODO: falta implementar`) y falla; en la **verde** se corre con el código implementado y pasa.

### Fase 1. El modelo Negocio (`test/negocio_test.dart`)

Traductor JSON en las dos direcciones, valores por omisión para campos que faltan, `aJson` sin id cuando es nuevo y `copiarCon`.

**🔴 Fase roja**

![Fase 1 roja](capturas/fases/fase_01_roja.png)

**🟢 Fase verde**

![Fase 1 verde](capturas/fases/fase_01_verde.png)

### Fase 2. El cliente HTTP con MockClient (`test/negocios_api_test.dart`)

Listar, error 500, sin red, *timeout*, JSON roto (`<html>` de un Wi-Fi con login), búsqueda con `q` codificado, POST con `Content-Type`, DELETE y el reto del PUT.

**🔴 Fase roja**

![Fase 2 roja](capturas/fases/fase_02_roja.png)

**🟢 Fase verde**

![Fase 2 verde](capturas/fases/fase_02_verde.png)

### Fase 3. El ViewModel y los 5 estados (`test/viewmodel_test.dart`)

La secuencia exacta `[cargando, listo]`, lista vacía, error con mensaje, eliminar, favorito con la respuesta del servidor y el reto del 400 al agregar.

**🔴 Fase roja**

![Fase 3 roja](capturas/fases/fase_03_roja.png)

**🟢 Fase verde**

![Fase 3 verde](capturas/fases/fase_03_verde.png)

### Fase 4. Todas las pruebas juntas

![Todas las pruebas](capturas/fases/fase_04_verde.png)

---

## App corriendo en el emulador

La prueba de integración usa un doble de `server.js` (mismas rutas, códigos y datos) para que las capturas siempre salgan iguales; la captura de la ventana del emulador es la app real conectada a `http://10.0.2.2:3000`.

<!-- APP_INICIO -->
Capturas tomadas en el emulador de Android con `flutter drive` (prueba de integraci&oacute;n `integration_test/capturas_test.dart`, que recorre la app y toma una foto de cada pantalla).

**La app abierta en el emulador**

<img src="capturas/app/00_emulador.png" width="380">

| | | |
|:-:|:-:|:-:|
| <img src="capturas/app/01_lista_de_negocios.png" width="230"><br>Lista de negocios | <img src="capturas/app/02_favorito_marcado.png" width="230"><br>Favorito marcado | <img src="capturas/app/03_nuevo_negocio.png" width="230"><br>Nuevo negocio |
| <img src="capturas/app/04_negocio_agregado.png" width="230"><br>Negocio agregado | <img src="capturas/app/05_deslizar_para_borrar.png" width="230"><br>Deslizar para borrar | <img src="capturas/app/06_error_sin_conexion.png" width="230"><br>Error sin conexion |
| <img src="capturas/app/07_lista_vacia.png" width="230"><br>Lista vacia |   |   |

**La prueba de integraci&oacute;n ejecutada desde el cmd**

![Prueba de integraci&oacute;n en el cmd](capturas/app/prueba_integracion_cmd.png)

<!-- APP_FIN -->

---

## Checklist de calidad

- [x] La URL base no está escrita "a fuego": se configura por plataforma y con `--dart-define`
- [x] Todos los fallos técnicos se traducen a excepciones con mensajes comprensibles
- [x] Hay *timeout* en cada petición
- [x] Se revisa el `statusCode`: un 404 o 500 nunca se trata como datos
- [x] Las pruebas usan `MockClient`: no dependen de red ni de servidor
- [x] La pantalla cubre los cinco estados
- [x] El tráfico HTTP sin cifrar está habilitado solo para desarrollo
