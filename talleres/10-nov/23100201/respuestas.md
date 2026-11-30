# Taller 6 · Unificación paso a paso

Nombre: Anapaula Rendon Montalvo
Número de control: 23100201
Equipo: 05

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general` |
| 2 | No | Mismo nombre, pero `cotizacion/2` tiene 2 argumentos y `cotizacion/3` tiene 3 |
| 3 | Sí | `X = a`, `R = [b, c]` |
| 4 | No | `[X, Y]` tiene exactamente 2 elementos y `[a, b, c]` tiene 3 |
| 5 | Sí | `Colombia = colombia` |
| 6 | No | `X` se liga a `a` y después `a` no unifica con `b` |
| 7 | Sí | `X = Y`, luego `Y = a`; por transitividad, `X = a` y `Y = a` |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150`; `_` unifica sin guardar ligadura |
| 9 | No | `T = 1` falla después al unificarse con `2` |
| 10 | No | La lista `[C | R]` necesita al menos un elemento y `[]` no tiene ninguno |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta:

`aplica_descuento(PesoKg, descuento(UmbralKg, _, a_partir_de)) :- PesoKg >= UmbralKg.`

Qué pasa en su cabeza:

Primero unifican `8000` con `PesoKg`; después el descuento unifica con `UmbralKg = 8000`,
`Criterio = mas_de` y `a_partir_de` con `mas_de` falla en la cabeza. Por eso no se ejecuta su cuerpo.

Segunda cláusula:

`aplica_descuento(PesoKg, descuento(UmbralKg, _, mas_de)) :- PesoKg > UmbralKg.`

Qué pasa en su cabeza y en su cuerpo:

La cabeza une `PesoKg = 8000` y `UmbralKg = 8000`. En el cuerpo, `8000 > 8000` se evalúa como
falso, así que esta cláusula tampoco tiene éxito.

Respuesta final de Prolog:

`false.` No se aplica el descuento porque el criterio `mas_de` exige que el peso sea estrictamente
mayor que el umbral.
