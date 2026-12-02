# Taller 8 · Actualización perdida

## Prueba de carrera

Primero reproduje la carrera lanzando dos procesos que leen el mismo contador antes de escribir.
Cada proceso avisa a la prueba después de leer y espera un mensaje antes de continuar.
La prueba libera ambos procesos solo después de recibir los dos avisos y espera su finalización
con límites de tiempo.

La prueba falla en la versión sin serialización porque ambos procesos calculan su nuevo valor
a partir del mismo total inicial. Al liberarlos, la última escritura reemplaza el valor del otro
incremento y el resultado es `1` en lugar de `2`.

## Corrección

La corrección conserva `nuevo/0`, `total/1` e `incrementar/2`. El contador usa un proceso
propietario que recibe cada incremento y actualiza el total dentro de una operación serializada.

El callback opcional se ejecuta fuera de esa operación, después de que el incremento ya fue
procesado. De este modo el callback no bloquea al proceso que posee el total.

## Evidencia

- Commit de la prueba que falla: `8ba7d5c`
- Commit de la corrección: `8864056`
