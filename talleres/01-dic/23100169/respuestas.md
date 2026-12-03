# Taller 9 · Elegir el modelo correcto

Nombre: Karely Guadalupe Hernández Navarro
Número de control: 23100169
Equipo: 5

## Escenario 1: agregar un recargo

Elegiría el modelo declarativo.

Los recargos cambian con frecuencia y corresponden a datos tarifarios, no a un nuevo algoritmo.
En el proyecto, `reglas/variante.pl` contiene hechos como:

```prolog
recargo(refrigerada, 12, 0).
recargo(peligrosa, 25, 90000).
recargo(sobredimensionada, 35, 120000).
```

Para agregar otro tipo de carga, bastaría añadir o modificar un hecho `recargo/3`. El cálculo
general puede seguir usando `recargo(Tipo, Porcentaje, CuotaFija)` en
`reglas/cotizador.pl`, sin cambiar su estructura.

| Enfoque | Aplicación al escenario | Decisión |
|---|---|---|
| Funciones puras e inmutables | Una función recibiría el tipo y las reglas y devolvería el nuevo recargo sin modificar los datos. | Descartada: también sería clara y segura, pero agregar la regla aún exigiría modificar o ampliar la función si el dato no estuviera separado del control. |
| Reglas declarativas | El porcentaje y la cuota fija quedarían como hechos `recargo(Tipo, Porcentaje, CuotaFija)`, separados del algoritmo `cotizar/2`. | Elegida: permite cambiar la configuración del cobro sin reescribir la lógica principal. |
| Procesos concurrentes | Cada embarque podría calcular su recargo en un proceso independiente. | Descartada: el cambio es uno solo y no hay trabajo que necesite repartirse; agregar concurrencia sería innecesaria complejidad. |

**Limitación:** una regla declarativa es menos directa para implementar decisiones que dependan
de mucho control secuencial o efectos externos. También puede ser menos fácil depurar porque el
orden de resolución no siempre es evidente.

## Escenario 2: procesar mil embarques conservando el orden de los rechazos

Elegiría procesos concurrentes, pero necesitaría recuperar los resultados en el orden de entrada.

En Elixir podría procesar los embarques con `Task.async_stream/3` y `ordered: true`:

```elixir
embarques
|> Task.async_stream(fn embarque ->
  Cotizador.cotizar(embarque, reglas)
end, ordered: true)
|> Enum.to_list()
```

La concurrencia reduce el tiempo de procesamiento, y `ordered: true` mantiene cada resultado
asociado a la posición original del embarque. Después se pueden filtrar los resultados
`{:error, motivo}` en ese mismo orden.

En nuestro repositorio ya usamos procesos en `motor/lib/cotizador/contador.ex`: `nuevo/0`
mantiene el estado dentro de un proceso propietario y atiende solicitudes secuencialmente.
También usamos tareas concurrentes en `motor/test/carrera_test.exs` con `Task.async/1`.

| Enfoque | Aplicación al escenario | Decisión |
|---|---|---|
| Funciones puras e inmutables | Cada embarque podría cotizarse con `Cotizador.cotizar/2` y `resumen/2` podría unir los resultados sin mutar el lote original. | Descartada como enfoque principal: es segura y facilita pruebas, pero no aprovecha varios núcleos para mil embarques independientes. |
| Reglas declarativas | Las causas de rechazo podrían describirse como relaciones o hechos, como ocurre en `rechazo/2` de `reglas/cotizador.pl`. | Descartada: sirve para decidir si rechazar, pero no para planificar ni conservar eficientemente mil tareas concurrentes. |
| Procesos concurrentes | Las cotizaciones pueden ejecutarse en tareas independientes y la opción `ordered: true` conserva la posición original de cada rechazo. | Elegida: divide el lote sin compartir estado mutable y conserva el orden solicitado. |

**Limitación:** la concurrencia agrega costo de procesos y mensajes, y puede consumir demasiados
recursos si no se limita el nivel de concurrencia. Además, ordenar los resultados no corrige
errores propios del procesamiento; solo garantiza que el lote final conserve el orden de entrada.

## Conclusión

Para datos que cambian como configuraciones, elegiría reglas declarativas. Para trabajo
independiente con muchos elementos, elegiría concurrencia. Las funciones puras siguen siendo
importantes como base: por ejemplo, `Cotizador.calcular/2` recibe un embarque y las reglas y
devuelve un mapa sin modificar los datos originales.
