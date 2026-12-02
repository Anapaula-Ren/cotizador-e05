# Taller 8 · Actualización perdida

## Intercalado que pierde una actualización

Supongamos que el total empieza en `0` y dos procesos incrementan al mismo tiempo:

```text
Proceso 1                 Proceso 2                 Total compartido
lee 0                                                0
                          lee 0                      0
calcula 0 + 1 = 1                                    0
                          calcula 0 + 1 = 1          0
escribe 1                                            1
                          escribe 1                  1
```

El resultado es `1` aunque se solicitaron dos incrementos. Cada proceso calculó el nuevo
valor a partir de la misma lectura y la última escritura sobrescribió la anterior.

## Prueba de carrera

La versión inicial guarda el total en ETS. `incrementar/2` lee el total y luego ejecuta el
callback antes de escribir. La prueba lanza dos tareas; cada callback avisa que llegó a ese
punto y espera autorización. La prueba espera ambos avisos antes de liberar las tareas, así
las dos ya leyeron `0` cuando cualquiera escribe. El total termina en `1`, por lo que falla
la expectativa de `2`. Los límites de tiempo evitan que la prueba quede esperando
indefinidamente.

## Corrección

El contador ahora es dueño de un proceso que mantiene el total en su estado. Las solicitudes
de incremento se atienden una a una: el proceso calcula y guarda el nuevo valor antes de
recibir la siguiente solicitud. Se conserva la API pública `nuevo/0`, `total/1` e
`incrementar/2`.

El proceso que llama a `incrementar/2` espera la confirmación del incremento y después
ejecuta el callback. Así, una espera dentro del callback no bloquea al proceso propietario
ni su sección serializada.

## Evidencia

- [Commit de la prueba que reproduce la carrera](https://github.com/Anapaula-Ren/cotizador-e05/commit/8ba7d5c564191c433990bd410acbd5ae51c8e3e8)
- [Commit de la corrección](https://github.com/Anapaula-Ren/cotizador-e05/commit/8864056899a5a6ee797b46ced3b821cf01b99228)