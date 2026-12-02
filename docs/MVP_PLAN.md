# Plan del MVP de ImaBlockCraft

**Periodo:** 2 al 9 de diciembre de 2026, hora de Bolivia.  
**Meta:** convertir una imagen local en un mosaico construible con bloques de Minecraft y volver a inspeccionarlo sin conexión.  
**Plataforma de entrega:** Android. Se validará en un dispositivo o emulador Android.

## Alcance

- Importar una imagen PNG o JPEG con el selector del dispositivo. Aplicar la orientación de la imagen antes de calcular la cuadrícula.
- Ofrecer 16, 32, 64, 96 y 128 bloques en el lado mayor. Redondear el lado menor al entero más cercano, con un mínimo de una celda. Centrar la cuadrícula en una superficie con la proporción original y representar cada bloque como un cuadrado.
- Usar un catálogo local inicial de bloques opacos con un color representativo por bloque. Componer la transparencia sobre blanco antes de comparar colores.
- Mostrar total de bloques y desglose descendente con nombre, identificador de Minecraft, cantidad y porcentaje.
- Permitir zoom, paneo y selección por toque. El inspector fijo muestra nombre, muestra de color y coordenadas desde (0, 0), arriba a la izquierda.
- Guardar nombre, fecha, dimensiones, matriz de bloques y desglose en SQLite. Listar, abrir y eliminar proyectos locales. La matriz permite reconstruir el lienzo sin la imagen original.
- Mostrar estados de carga, selección cancelada y errores recuperables de lectura, conversión y guardado.

Para v2 quedan los filtros editables de materiales, más paletas y versiones de Minecraft, compensación por textura o iluminación, dithering, exportación, sincronización y publicación en otras plataformas. La conversión recibe una lista de bloques para permitir futuras paletas filtradas.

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
| 4 dic. | Conectar importación, resoluciones y conversión asíncrona. Validar formatos, orientación y proporción. |
| 5 dic. | Integrar lienzo, inspector fijo y desglose. Verificar selección tras zoom y paneo. |
| 6 dic. | Conectar guardado, lista, apertura y eliminación. Comprobar que cada proyecto abre sin el archivo original. |
| 7 dic. | Probar el flujo completo en Android sin conexión. Cubrir transparencia, cancelación, archivos inválidos y resolución máxima. |
| 8 dic. | Corregir incidencias que bloqueen la entrega, ejecutar análisis y preparar APK de prueba. |
| 9 dic. | Repetir prueba de aceptación desde instalación limpia y desde una con proyectos guardados. Entregar APK y registrar limitaciones conocidas. |

## Aceptación

- Para una imagen de 400 × 200 con definición 64, el resultado tiene 64 × 32 celdas. Para 200 × 400, tiene 32 × 64. Una imagen muy estrecha conserva al menos una celda en cada eje.
- El total coincide con el área de la matriz y con la suma de cantidades del desglose. Los porcentajes pueden diferir de 100 % por redondeo visual.
- Con zoom y paneo activos, tocar una celda conocida muestra el bloque y las coordenadas esperados en el inspector fijo.
- Tras guardar, reiniciar y abrir en modo avión, se conservan dimensiones, matriz y conteos. Eliminar retira el proyecto de la lista.

## Estructura

- `lib/core/` contiene tipos compartidos, color y acceso a datos.
- `lib/features/conversion/` contiene el motor de conversión y el lienzo.
- `lib/features/projects/` alojará la pantalla de proyectos cuando se extraiga del flujo inicial en `lib/ima_block_craft.dart`.
- `assets/blocks/` contiene el catálogo JSON inicial.
- `android/` contiene la plataforma de entrega.
