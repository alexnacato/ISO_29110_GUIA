# Demostración local con Docker Compose

## Requisitos

- Docker Desktop instalado y en ejecución.
- Windows con PowerShell.

## Iniciar la aplicación

Abre PowerShell en la raíz del repositorio, donde están `compose.yaml` y `Dockerfile`, y ejecuta:

```powershell
docker compose up --build -d
docker compose ps
```

La primera ejecución descarga Flutter y Dart y compila la aplicación web, por lo que puede tardar varios minutos. Las siguientes ejecuciones reutilizan la imagen construida.

## Crear el administrador inicial

Solo en una instalación nueva, ejecuta:

```powershell
docker compose exec -it app dart run bin/init_admin.dart /data/datos.sqlite admin@ejemplo.org "Administrador de prueba"
```

Introduce una contraseña de al menos 12 caracteres cuando la solicite. No guardes la contraseña en el repositorio. Después abre [http://localhost:8080](http://localhost:8080) e inicia sesión con `admin@ejemplo.org` y la contraseña elegida. Las cuentas antiguas conservan acceso con su identificador anterior hasta que el administrador lo cambie por un correo.

El puerto se publica únicamente en `127.0.0.1`, así que esta configuración está pensada para una demostración desde el mismo equipo.

## Detener y conservar los datos

```powershell
docker compose down
```

La base de datos y las evidencias permanecen en el volumen `iso29110_data`. `docker compose down -v` elimina ese volumen y sus datos. Para consultar los registros del servicio:

```powershell
docker compose logs -f app
```
