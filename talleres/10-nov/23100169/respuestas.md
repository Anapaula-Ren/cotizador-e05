# Taller 6 · Unificación paso a paso

Número de control: 23100169
Equipo: cotizador-e05

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general` |
| 2 | No | Regla 3: mismo nombre (`cotizacion`), pero distinta aridad (2 argumentos contra 3). |
| 3 | Sí | `X = a`, `R = [b, c]` |
| 4 | No | Regla 3 y 4: `[X, Y]` exige exactamente 2 elementos, mientras que `[a, b, c]` tiene 3. |
| 5 | Sí | `Colombia = colombia` (`Colombia` empieza con mayúscula, así que es variable y se liga al átomo `colombia`). |
| 6 | No | Regla 2 y 1: en el primer argumento `X` se liga a `a`; en el segundo, `X` ya vale `a` y la constante `a` no unifica con `b`. |
| 7 | Sí | `X = a`, `Y = a` (en el primer argumento `X = Y`, y en el segundo `Y` se liga a `a`, propagándose a `X`). |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150` (la variable anónima `_` unifica con `950150` sin guardar ligadura). |
| 9 | No | Regla 2 y 1: `T` se liga a `1` en el primer argumento de `cotizacion`, y en el segundo `1` no unifica con `2`. |
| 10 | No | Regla 4 y 3: `[C \| R]` es una lista no vacía (requiere al menos cabeza y cola) y `[]` es el átomo de lista vacía. |

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta:
`aplica_descuento(Peso, descuento(Umbral, _, a_partir_de)) :- Peso >= Umbral.`

Qué pasa en su cabeza:
1. El primer argumento `Peso` unifica con `8000` (`Peso = 8000`).
2. En el segundo argumento, ambos términos compuestos tienen nombre `descuento` y 3 argumentos: `Umbral` unifica con `8000` (`Umbral = 8000`), `_` unifica con `5`, pero el tercer argumento intenta unificar la constante `a_partir_de` con `mas_de`.
3. Por la **Regla 1** (una constante solo unifica consigo misma), la unificación de la cabeza falla inmediatamente, sin llegar a evaluar el cuerpo (`Peso >= Umbral`).

Segunda cláusula:
`aplica_descuento(Peso, descuento(Umbral, _, mas_de)) :- Peso > Umbral.`

Qué pasa en su cabeza y en su cuerpo:
1. **En la cabeza:** `Peso` se liga a `8000`, `Umbral` se liga a `8000`, `_` unifica con `5`, y la constante `mas_de` unifica consigo misma (`mas_de = mas_de`). La cabeza tiene éxito.
2. **En el cuerpo:** Prolog pasa a evaluar la meta `Peso > Umbral`, es decir, `8000 > 8000`. Como `8000` no es estrictamente mayor que `8000`, la comparación aritmética falla y no quedan más cláusulas por intentar.

Respuesta final de Prolog:
`false.`