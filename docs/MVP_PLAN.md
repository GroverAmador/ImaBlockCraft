# Plan del MVP de ImaBlockCraft

**Periodo:** 2 al 9 de diciembre de 2026, hora de Bolivia.  
**Meta:** convertir una imagen local en arte construible para mapas de Minecraft Java y, como opción secundaria, en un mosaico para ver de frente. Los proyectos se pueden volver a inspeccionar sin conexión.

**Plataforma de entrega:** Android. Se validará en un dispositivo o emulador Android.

## Alcance

- Importar una imagen PNG o JPEG con el selector del dispositivo. Aplicar la orientación de la imagen antes de calcular la cuadrícula.
- Permitir cualquier número entero entre 1 y 1024 bloques en el lado mayor, con 64 como valor inicial. Redondear el lado menor al entero más cercano, con un mínimo de una celda. Centrar la cuadrícula en una superficie con la proporción original y representar cada bloque como un cuadrado.
- Elegir el destino antes de convertir. **Mapa** es el modo predeterminado y usa los colores de mapa de Minecraft Java a escala 1:1. **De frente** usa un color representativo de la textura de la cara visible.
- Ajustar la saturación y el matiz de la imagen antes de buscar los bloques más cercanos. Componer la transparencia sobre blanco antes de comparar colores.
- Ofrecer mapas planos y con relieve limitado. El mapa plano usa el tono normal. En el modo con relieve, subir respecto del bloque del norte da un tono más claro, mantener la altura da el tono normal y bajar da uno más oscuro. La vista previa indica el norte y el inspector muestra la altura relativa por celda.
- Empaquetar una paleta de 171 bloques para **De frente**, entre ellos concreto, lana, terracota esmaltada, madera, piedra y minerales. **Mapa** usa 53 colores base distintos. El generador combina identificadores, propiedades y texturas de PrismarineJS para Minecraft Java 1.21.1 con tonos de mapa de una revisión fijada de MapartCraft. La conversión elige automáticamente el bloque más cercano al color de cada celda desde el primer arranque, sin descargas.
- Mostrar el total de bloques y un desglose descendente con textura, nombre, identificador de Minecraft, cantidad y porcentaje. Las texturas se empaquetan para consulta sin conexión.
- Permitir zoom, paneo y selección por toque. El inspector fijo muestra nombre, muestra de color y coordenadas desde (0, 0), arriba a la izquierda.
- Abrir la app en **Proyectos guardados**. Mostrar «Aún no hay proyectos guardados» cuando la lista esté vacía. El botón **+** de la esquina inferior derecha abre el editor para crear un proyecto. Tocar un proyecto guardado lo abre en el editor.
- Guardar en SQLite el nombre, la fecha, las dimensiones, el modo, la matriz y el desglose. Cada celda referencia una ficha de bloque con su identificador, nombre y color para el modo elegido. Solo se guardan fichas de los bloques que usa el mosaico. En mapas con relieve, guardar las alturas relativas para reproducir los tonos y el plano de construcción. Listar, abrir y eliminar proyectos locales. Los proyectos nuevos se pueden reabrir sin la imagen original ni la paleta de conversión, y se mantiene la lectura de proyectos anteriores.
- Mostrar estados de carga, selección cancelada y errores recuperables de lectura, conversión y guardado.

Para v2 quedan los filtros editables de materiales, más paletas y versiones de Minecraft, compensación por textura o iluminación, dithering, exportación, sincronización y publicación en otras plataformas, incluida la web. La conversión recibe una lista de bloques para permitir futuras paletas filtradas.

## Responsable y roles

Grover Reynaldo Amador Escobar es el único integrante. Trabajará en una tarea principal por jornada y reservará el cierre diario para probar el flujo que haya tocado.

| Rol | Responsabilidad |
| --- | --- |
| Producto y UX | Definir el flujo importar, convertir, inspeccionar y guardar. Priorizar la entrega Android y resolver errores sin perder la imagen seleccionada. |
| Arquitectura Flutter y UI | Integrar pantallas y estado Riverpod. Mantener las transformaciones y selección del lienzo en la UI. |
| Procesamiento y color | Aplicar orientación y nearest-neighbor, convertir sRGB a CIELAB D65, seleccionar por CIE76 y ejecutar la conversión en un isolate. |
| Base de datos y persistencia | Sembrar el catálogo desde JSON, conservar sus identificadores y almacenar cada proyecto en una sola operación. |
| QA | Probar resultados con imágenes controladas, ejecutar análisis estático y confirmar el flujo sin conexión tras reiniciar la app. |

## Cronograma

| Fecha | Trabajo y entregable |
| --- | --- |
| 2 dic. | Cerrar alcance y criterios de aceptación. Crear estructura Flutter, modelos y esquema inicial. |
| 3 dic. | Generar Drift y comprobar catálogo precargado desde una instalación limpia. |
| 4 dic. | Completar y empaquetar la paleta generada con PrismarineJS y los colores de mapa. Integrar los dos modos y los ajustes de saturación y matiz con la conversión asíncrona. Validar formatos, orientación y proporción. |
| 5 dic. | Integrar el relieve limitado de mapas Java, la vista previa y el inspector con altura relativa. Verificar tonos y selección tras zoom y paneo. |
| 6 dic. | Completar guardado, lista, apertura y eliminación. Probar la reapertura de proyectos anteriores y nuevos con sus colores y alturas. |
| 7 dic. | Probar el flujo completo en Android sin conexión. Cubrir instalación limpia, mapa plano, mapa con relieve, vista frontal, transparencia, cancelación, archivos inválidos y resolución máxima. |
| **8 dic.** | **Corregir incidencias que bloqueen la entrega, ejecutar análisis y preparar APK de prueba.** |
| **9 dic.** | **Repetir prueba de aceptación desde instalación limpia y desde una con proyectos guardados. Entregar APK y registrar limitaciones conocidas.** |

### Avance al 3 de diciembre de 2026

- **2 dic.** Quedaron definidos el alcance y los criterios de aceptación. El repositorio ya incluye la estructura Flutter, los modelos y el esquema inicial.
- **3 dic.** Se regeneró Drift con Flutter 3.50.1 y el código coincide con la versión del repositorio. En el primer arranque tras una instalación limpia en un emulador con Android 35, la base SQLite contenía los 16 bloques del JSON y cero proyectos. El análisis estático y las cinco pruebas pasaron. La prueba del catálogo también comprobó que los registros se conservan al reabrir la base.
- **Ampliación del MVP.** Hay cambios parciales en los modos de conversión, los ajustes de color, el relieve y la persistencia. Falta generar y empaquetar la nueva paleta que esos cambios esperan. El análisis y las pruebas citados arriba corresponden a la versión previa a esta ampliación.

### Avance al 4 de diciembre de 2026

- **4 dic.** Se generó y empaquetó la paleta de 16 concretos para Mapa y De frente. Se eligió Minecraft Java 1.21.1 para los datos de bloques y texturas de PrismarineJS. Los tonos de los concretos se obtienen de una revisión fijada de MapartCraft, cuya tabla los documenta hasta Java 1.20. El generador comprueba los tonos normal y oscuro a partir del tono claro.
- **5 dic. (adelantado).** La vista previa identifica el norte y el inspector muestra la altura relativa de la celda seleccionada. La referencia para la primera fila del mosaico es una fila al norte a altura 0.

La paleta se regenera desde la raíz con `dart run tool/generate_palette.dart`. El generador descarga sus fuentes fijadas. La aplicación carga el JSON empaquetado.

- **Resolución y materiales.** Se sustituyó la lista de tamaños fijos por un campo de 1 a 1024 bloques y se amplió la paleta inicial de concretos con nuevas familias. El motor omite colores de mapa duplicados al comparar candidatos. La vista previa genera una imagen de un píxel por bloque y la reutiliza al hacer zoom, desplazar o seleccionar una celda.
- **Pantalla de inicio.** Se convirtió la lista de proyectos guardados en la pantalla inicial, con un estado vacío y el botón flotante **+** para crear. Se verificó por pruebas de interfaz la navegación desde la lista hacia un proyecto nuevo o guardado y el regreso a la lista.
- **Compilación y prueba en teléfono.** Gradle instaló el NDK 28.2.13676358, las plataformas Android 35 y 36 y CMake 3.22.1. Se desactivó la compilación incremental de Kotlin en la configuración Android para evitar el fallo de caché del selector de imágenes en Windows con el proyecto y la caché de Pub en unidades distintas. En HyperOS se habilitó **Instalar vía USB**. Se compiló el APK de depuración, se actualizó la app en el teléfono conectado y se confirmó el arranque.

`flutter analyze --no-pub` terminó sin incidencias y pasaron las 12 pruebas de `flutter test --no-pub`. La suite cubre ambos modos, saturación y matiz, PNG y JPEG, orientación EXIF, tamaños personalizados, una conversión a 1024 × 512, selección automática de materiales fuera del concreto, tonos y límites del relieve, inspección con zoom y paneo, persistencia y navegación. La prueba integral sin conexión en Android sigue programada para el 7 de diciembre.

### Avance al 7 de diciembre de 2026

- **Persistencia del 6 dic.** Pasaron las 14 pruebas de Flutter. Las dos pruebas nuevas comprobaron la apertura de proyectos del formato anterior y la reapertura desde disco de un mapa con relieve. El mapa conservó el modo, la matriz, los colores, las alturas y los conteos. También se verificaron el listado y la eliminación.
- **Pruebas del 7 dic.** Con el APK de depuración del 4 de diciembre, el emulador Pixel 9 con Android 17 pasó las pruebas en modo avión y con Wi‑Fi apagado. Se verificaron la instalación limpia, el mapa plano, el mapa con relieve, la vista frontal, la transparencia, la cancelación del selector y el rechazo recuperable de un PNG truncado. La conversión con el tamaño máximo produjo 1024 × 512 celdas y el desglose sumó 524.288 bloques. Se guardó un mapa con relieve, se reinició la app, se reabrió el mapa y se eliminó.
- **APK actualizado y móvil.** Se compiló un APK de depuración nuevo. Android rechazó la actualización en el móvil con Android 16 porque la firma difiere de la instalación existente. Se instaló una copia de prueba independiente que abrió con la lista vacía y preservó la instalación original y sus datos. Esa misma copia convirtió un PNG a 64 × 32 en el emulador en modo avión.
- **Pendiente.** Completar el flujo de importación, conversión y persistencia en el móvil. La conexión USB se perdió después de verificar el arranque. Para actualizar la instalación original conservando sus proyectos hace falta la firma con la que se instaló.

### Cierre del 8 y 9 de diciembre de 2026

- **8 dic.** Se restauraron las dependencias fijadas desde la caché local. `flutter analyze --no-pub` terminó sin incidencias, pasaron las 14 pruebas y `flutter build apk --debug --no-pub` generó el [APK de prueba](../build/app/outputs/flutter-apk/app-debug.apk). SHA-256: `3a360d1aed8308e74e0a64e67ce1d99183aa1cdbc9716453581ff51fce0e86c0`.
- **9 dic.** Se instaló el APK recién compilado en el emulador Pixel 9 con Android 17. En modo avión y con Wi‑Fi apagado, el primer arranque mostró la lista vacía. La importación de un PNG de 400 × 200 produjo 64 × 32 celdas y 2048 bloques en Mapa plano, Mapa con relieve y De frente. Tras guardar el mapa con relieve y reiniciar la app, la lista conservó el proyecto y el editor recuperó sus dimensiones, el relieve y los conteos. El inspector mostró la altura relativa y el desglose sumó 2048 bloques. Eliminar el proyecto de prueba devolvió la lista al estado vacío.
- **Cobertura adicional.** En Android se verificó que cancelar el selector devuelve al editor y que el tamaño máximo produce 1024 × 512 celdas con 524.288 bloques en el desglose. La suite de Flutter comprobó también la orientación EXIF, el rechazo de un PNG truncado, los ajustes de color, la selección con zoom y paneo y la apertura de proyectos del formato anterior.
- **Limitaciones de la entrega.** El APK es de depuración y se validó en un emulador. Sigue pendiente la prueba integral en el teléfono físico. Para actualizar la instalación original del teléfono conservando sus proyectos se requiere la firma de esa instalación.

## Aceptación

- Para una imagen de 400 × 200 con definición 64, el resultado tiene 64 × 32 celdas. Para 200 × 400, tiene 32 × 64. Una imagen muy estrecha conserva al menos una celda en cada eje.
- Una imagen con proporción 2:1 produce 333 × 167 celdas con el tamaño 333 y 1024 × 512 con el tamaño 1024. El editor valida el rango de 1 a 1024. Una imagen con un color representable más fielmente por otro material puede seleccionar un bloque distinto del concreto sin ajustes adicionales.
- Al iniciar, se muestran los proyectos guardados o el aviso de lista vacía. El botón **+** abre un proyecto nuevo y tocar un proyecto de la lista lo abre.
- El total coincide con el área de la matriz y con la suma de cantidades del desglose. Los porcentajes pueden diferir de 100 % por redondeo visual.
- Con zoom y paneo activos, tocar una celda conocida muestra el bloque y las coordenadas esperados en el inspector fijo.
- Tras guardar, reiniciar y abrir en modo avión, se conservan dimensiones, matriz y conteos. Eliminar retira el proyecto de la lista.
- Desde una instalación limpia y sin conexión, ambos modos convierten una imagen. Ajustar saturación o matiz cambia la entrada de la comparación de colores.
- Con una imagen de prueba en modo Mapa, el plano conserva una sola altura. Con relieve, los tonos coinciden con la altura respecto del norte y ninguna celda supera el límite elegido.
- Al reabrir un proyecto nuevo, se conservan el modo, los colores de sus bloques y las alturas relativas aunque cambie la paleta. Un proyecto del formato anterior sigue abriendo.

## Estructura

- `lib/core/` contiene tipos compartidos, color y acceso a datos.
- `lib/features/conversion/` contiene el motor de conversión y el lienzo.
- `lib/ima_block_craft.dart` contiene la pantalla inicial de proyectos y el flujo del editor.
- `assets/blocks/` contiene el catálogo inicial de SQLite y el JSON generado para la conversión de ambos modos.
- `tool/generate_palette.dart` regenera la paleta desde las revisiones fijadas de PrismarineJS y MapartCraft.
- `android/` contiene la plataforma de entrega.
