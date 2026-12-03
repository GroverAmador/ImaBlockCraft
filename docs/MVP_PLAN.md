# Plan del MVP de ImaBlockCraft

**Periodo:** 2 al 9 de diciembre de 2026, hora de Bolivia.  
**Meta:** convertir una imagen local en arte construible para mapas de Minecraft Java y, como opción secundaria, en un mosaico para ver de frente. Los proyectos se pueden volver a inspeccionar sin conexión.

**Plataforma de entrega:** Android. Se validará en un dispositivo o emulador Android.

## Alcance

- Importar una imagen PNG o JPEG con el selector del dispositivo. Aplicar la orientación de la imagen antes de calcular la cuadrícula.
- Ofrecer 16, 32, 64, 96 y 128 bloques en el lado mayor. Redondear el lado menor al entero más cercano, con un mínimo de una celda. Centrar la cuadrícula en una superficie con la proporción original y representar cada bloque como un cuadrado.
- Elegir el destino antes de convertir. **Mapa** es el modo predeterminado y usa los colores de mapa de Minecraft Java a escala 1:1. **De frente** usa un color representativo de la textura de la cara visible.
- Ajustar la saturación y el matiz de la imagen antes de buscar los bloques más cercanos. Componer la transparencia sobre blanco antes de comparar colores.
- Ofrecer mapas planos y con relieve limitado. El mapa plano usa el tono normal. En el modo con relieve, subir respecto del bloque del norte da un tono más claro, mantener la altura da el tono normal y bajar da uno más oscuro. La vista previa indica el norte y el inspector muestra la altura relativa por celda.
- Generar una paleta compacta durante el desarrollo a partir de una versión fijada de Minecraft Java y empaquetarla con la app. Usar PrismarineJS para los identificadores, las propiedades y las texturas necesarias para calcular el color frontal. Incorporar los colores de mapa desde una fuente versionada por separado. Empezar con los 16 bloques de concreto opaco. La app puede convertir desde el primer arranque sin descargar una base de datos ni texturas.
- Mostrar total de bloques y desglose descendente con nombre, identificador de Minecraft, cantidad y porcentaje.
- Permitir zoom, paneo y selección por toque. El inspector fijo muestra nombre, muestra de color y coordenadas desde (0, 0), arriba a la izquierda.
- Guardar en SQLite el nombre, la fecha, las dimensiones, el modo, la matriz y el desglose. Cada celda referencia una ficha de bloque con su identificador, nombre y color para el modo elegido. Solo se guardan fichas de los bloques que usa el mosaico. En mapas con relieve, guardar las alturas relativas para reproducir los tonos y el plano de construcción. Listar, abrir y eliminar proyectos locales. Los proyectos nuevos se pueden reabrir sin la imagen original ni la paleta de conversión, y se mantiene la lectura de proyectos anteriores.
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
| 4 dic. | Completar y empaquetar la paleta generada con PrismarineJS y los colores de mapa. Integrar los dos modos y los ajustes de saturación y matiz con la conversión asíncrona. Validar formatos, orientación y proporción. |
| 5 dic. | Integrar el relieve limitado de mapas Java, la vista previa y el inspector con altura relativa. Verificar tonos y selección tras zoom y paneo. |
| 6 dic. | Completar guardado, lista, apertura y eliminación. Probar la reapertura de proyectos anteriores y nuevos con sus colores y alturas. |
| 7 dic. | Probar el flujo completo en Android sin conexión. Cubrir instalación limpia, mapa plano, mapa con relieve, vista frontal, transparencia, cancelación, archivos inválidos y resolución máxima. |
| 8 dic. | Corregir incidencias que bloqueen la entrega, ejecutar análisis y preparar APK de prueba. |
| 9 dic. | Repetir prueba de aceptación desde instalación limpia y desde una con proyectos guardados. Entregar APK y registrar limitaciones conocidas. |

### Avance al 3 de diciembre de 2026

- **2 dic.** Quedaron definidos el alcance y los criterios de aceptación. El repositorio ya incluye la estructura Flutter, los modelos y el esquema inicial.
- **3 dic.** Se regeneró Drift con Flutter 3.50.1 y el código coincide con la versión del repositorio. En el primer arranque tras una instalación limpia en un emulador con Android 35, la base SQLite contenía los 16 bloques del JSON y cero proyectos. El análisis estático y las cinco pruebas pasaron. La prueba del catálogo también comprobó que los registros se conservan al reabrir la base.
- **Ampliación del MVP.** Hay cambios parciales en los modos de conversión, los ajustes de color, el relieve y la persistencia. Falta generar y empaquetar la nueva paleta que esos cambios esperan. El análisis y las pruebas citados arriba corresponden a la versión previa a esta ampliación.

## Aceptación

- Para una imagen de 400 × 200 con definición 64, el resultado tiene 64 × 32 celdas. Para 200 × 400, tiene 32 × 64. Una imagen muy estrecha conserva al menos una celda en cada eje.
- El total coincide con el área de la matriz y con la suma de cantidades del desglose. Los porcentajes pueden diferir de 100 % por redondeo visual.
- Con zoom y paneo activos, tocar una celda conocida muestra el bloque y las coordenadas esperados en el inspector fijo.
- Tras guardar, reiniciar y abrir en modo avión, se conservan dimensiones, matriz y conteos. Eliminar retira el proyecto de la lista.
- Desde una instalación limpia y sin conexión, ambos modos convierten una imagen. Ajustar saturación o matiz cambia la entrada de la comparación de colores.
- Con una imagen de prueba en modo Mapa, el plano conserva una sola altura. Con relieve, los tonos coinciden con la altura respecto del norte y ninguna celda supera el límite elegido.
- Al reabrir un proyecto nuevo, se conservan el modo, los colores de sus bloques y las alturas relativas aunque cambie la paleta. Un proyecto del formato anterior sigue abriendo.

## Estructura

- `lib/core/` contiene tipos compartidos, color y acceso a datos.
- `lib/features/conversion/` contiene el motor de conversión y el lienzo.
- `lib/features/projects/` alojará la pantalla de proyectos cuando se extraiga del flujo inicial en `lib/ima_block_craft.dart`.
- `assets/blocks/` contiene el catálogo JSON inicial y alojará la paleta compacta generada para ambos modos.
- `android/` contiene la plataforma de entrega.
