# Aplicación Flutter Web

La pantalla inicial muestra las 14 partes individuales de la Tabla 6 de la guía ESPE, agrupadas y con búsqueda por código o título. El mapa presenta los grupos de la familia y permite abrir cada parte. Los datos se cargan desde `assets/catalog.json`, separados de la interfaz. Las fichas detalladas, ediciones y enlaces requieren revisión de fuentes antes de incorporarse en cambios posteriores.

Desde esta carpeta:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```
