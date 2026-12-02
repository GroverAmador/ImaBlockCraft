# ImaBlockCraft

Aplicación Flutter para Android que convierte imágenes PNG y JPEG en mosaicos de bloques de Minecraft y guarda proyectos en el dispositivo. El catálogo inicial tiene 16 colores aproximados de concreto.

El [plan del MVP](docs/MVP_PLAN.md) recoge alcance, responsables, cronograma y criterios de aceptación.

## Desarrollo

Con Flutter y el SDK de Android instalados, ejecuta desde la raíz:

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter run
```

En la app, elige el número de bloques del lado mayor e importa una imagen. Usa el gesto de pinza para acercar o alejar, arrastra para desplazar y toca una celda para inspeccionarla. La opción **Materiales** muestra las cantidades. **Guardar** crea una copia local que se puede abrir o eliminar desde el icono de carpeta.

