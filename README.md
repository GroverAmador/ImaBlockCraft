# ImaBlockCraft

Aplicación Flutter para Android que convierte imágenes PNG y JPEG en mosaicos de bloques de Minecraft y guarda proyectos en el dispositivo. La app incluye 171 bloques para el modo De frente y 53 colores base distintos para el modo Mapa. Las tarjetas de materiales usan texturas empaquetadas y disponibles sin conexión.

El [plan del MVP](docs/MVP_PLAN.md) recoge alcance, responsables, cronograma y criterios de aceptación.

## Desarrollo

Con Flutter y el SDK de Android instalados, ejecuta desde la raíz:

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter run
```

En la app, toca el botón de tamaño y escribe entre 1 y 1024 bloques para el lado mayor. Importa una imagen para que la app elija los bloques según sus colores. Usa el gesto de pinza para acercar o alejar, arrastra para desplazar y toca una celda para inspeccionarla. La opción **Materiales** muestra las cantidades. **Guardar** crea una copia local que se puede abrir o eliminar desde el icono de carpeta.

