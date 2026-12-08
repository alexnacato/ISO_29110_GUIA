# Prueba de arranque local de la versión candidata

| Campo | Registro |
|---|---|
| Fecha | 2026-12-07 |
| Ejecutor | Alexander Ñacato, con terminal automatizada |
| Base de código | `feat/deployment-candidate`, creada desde `eda8c8b` |
| Entorno | Windows, PowerShell, Flutter Web y Dart instalados |
| Datos | Base SQLite temporal sin usuarios, fuera del repositorio |
| Alcance | Compilación web, inicio del servicio y respuesta HTTP local |

## Pasos y resultados observados

1. Se ejecutó `scripts/run-local.ps1` con un directorio temporal y el puerto `18080`. Para aislar esta prueba, la base vacía ya existía; el script no pidió crear el primer administrador.
2. `flutter build web` terminó con `Built build\web`.
3. `dart run bin/serve.dart` inició el servicio en `http://127.0.0.1:18080`.
4. `GET /` devolvió **200** y contenido HTML, como se esperaba.
5. `GET /api/session` sin cookie devolvió **401**, como se esperaba.
6. Se detuvo el servicio al terminar la prueba.

La prueba confirma el arranque local y que la API exige sesión para consultar `/api/session`. **No comprueba** la creación interactiva del administrador, inicio de sesión, persistencia tras reiniciar ni acceso desde otro equipo. El inicializador requiere una terminal interactiva para introducir la contraseña sin mostrarla; Ariel o Jerson deben ejecutar y registrar ese paso en una instalación real. Tampoco se ha publicado una URL externa.
