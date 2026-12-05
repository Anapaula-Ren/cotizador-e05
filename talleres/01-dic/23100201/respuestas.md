# Taller 9 · Elegir el modelo correcto

Nombre: Anapaula Rendon Montalvo  
Número de control: 23100201  
Equipo: 05

## Escenario 1: agregar un recargo

Elegiría las reglas declarativas porque el recargo es principalmente una decisión tarifaria: se
puede describir con el tipo de carga, un porcentaje y una cuota fija, sin cambiar el cálculo
general.

En `reglas/variante.pl`, el proyecto representa estos valores con hechos `recargo/3`. Por
ejemplo, el tipo `peligrosa` tiene un porcentaje y una cuota fija. `reglas/cotizador.pl` consulta
esos hechos al calcular el precio. Así, si se agrega un tipo con los mismos datos, se añade su
hecho correspondiente en vez de duplicar el algoritmo.

| Enfoque | Aplicación al escenario | Decisión |
|---|---|---|
| Funciones puras e inmutables | Una función podría recibir el tipo y una configuración de recargos y producir el importe sin modificar los datos. | No lo elegiría como primera opción: es claro y comprobable, pero expresar tarifas como datos separados del cálculo facilita cambiarlas sin editar la función. |
| Reglas declarativas | Un hecho `recargo(Tipo, Porcentaje, CuotaFija)` expresa la tarifa, y el predicado de cotización lo consulta. | Elegido: el dato tarifario queda separado de la lógica que calcula el embarque. |
| Procesos concurrentes | Se podría delegar el cálculo del recargo a otro proceso. | Descartado: añadir un tipo de tarifa no requiere paralelismo ni coordinación entre procesos. |

**Limitación:** si el nuevo recargo depende de consultas externas o de muchas condiciones con
prioridades, un hecho simple ya no bastaría; habría que ampliar y probar las reglas que deciden
cuándo se aplica.

## Escenario 2: procesar mil embarques y conservar el orden de los rechazos

Elegiría procesos concurrentes para cotizar embarques independientes en paralelo y mantendría
los resultados ordenados según la entrada. En Elixir se puede usar `Task.async_stream/3` con
`ordered: true`:

```elixir
rechazados =
  embarques
  |> Task.async_stream(
    fn embarque -> {embarque.id, Cotizador.cotizar(embarque, reglas)} end,
    ordered: true,
    max_concurrency: System.schedulers_online()
  )
  |> Enum.flat_map(fn
    {:ok, {id, {:error, motivo}}} -> [{id, motivo}]
    {:ok, {_id, {:ok, _cotizacion}}} -> []
    {:exit, motivo} -> raise "falló la cotización concurrente: #{inspect(motivo)}"
  end)
```

`Task.async_stream/3` entrega sus resultados en el orden de entrada por `ordered: true`; el
`flat_map` conserva ese orden y solo agrega los rechazos. Si una tarea termina con error, el
ejemplo lo hace explícito en vez de tratarlo como un rechazo normal. En el repositorio,
`motor/lib/cotizador.ex` ya ofrece `Cotizador.cotizar/2`; `motor/test/carrera_test.exs` usa tareas
para probar trabajo concurrente. La función `resumen/2` recorre actualmente la lista
secuencialmente, así que el procesamiento concurrente sería una extensión, no algo que ya haga
ese resumen.

| Enfoque | Aplicación al escenario | Decisión |
|---|---|---|
| Funciones puras e inmutables | `Cotizador.cotizar/2` recibe un embarque y las reglas y devuelve una cotización o un motivo de rechazo, sin alterar el embarque. | Es una buena base para que cada resultado sea independiente, pero por sí sola no ejecuta los mil cálculos a la vez. |
| Reglas declarativas | Se pueden describir condiciones de rechazo como las de `rechazo/2` en `reglas/cotizador.pl`. | No resuelve la distribución del trabajo: las reglas expresan decisiones, no coordinan tareas concurrentes ni su orden. |
| Procesos concurrentes | Cada embarque se cotiza en una tarea; `ordered: true` hace que el flujo entregue los resultados en el orden de entrada. | Elegido: permite trabajar en paralelo y conservar el orden al recoger los rechazos. |

**Limitación:** crear tareas tiene un costo y demasiadas tareas simultáneas pueden consumir
recursos. Además, `ordered: true` puede hacer que resultados rápidos esperen a uno lento que
apareció antes; conviene limitar la concurrencia y tratar explícitamente los errores de las
tareas.

## Conclusión

Usaría reglas declarativas para representar tarifas que cambian, funciones puras para mantener
el cálculo de cada embarque fácil de probar y procesos concurrentes para repartir un lote grande.
No son enfoques excluyentes: la concurrencia puede ejecutar la función pura de cotización, y esa
función puede consultar reglas o datos tarifarios declarativos.
