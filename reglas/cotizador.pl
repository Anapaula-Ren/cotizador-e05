:- consult(variante).

% rechazo(+Embarque, -Motivo): una clausula por motivo, en orden de prioridad.
% calcular(+Embarque, -Cotizacion)

cotizar(E, error(Id, Motivo)) :-
    E = embarque(Id, _, _, _, _, _, _),
    once(rechazo(E, Motivo)),
    !.
cotizar(E, ok(Id, Cotizacion)) :-
    E = embarque(Id, _, _, _, _, _, _),
    \+ rechazo(E, _),
    calcular(E, Cotizacion).

rechazo(embarque(_, Peso, _, _, _, _, _), peso_invalido) :-
    Peso =< 0.
rechazo(embarque(_, _, Distancia, _, _, _, _), distancia_invalida) :-
    Distancia =< 0.
rechazo(embarque(_, _, _, Tipo, _, _, _), tipo_desconocido) :-
    \+ recargo(Tipo, _, _).
rechazo(embarque(_, _, _, _, Puente, _, _), puente_desconocido) :-
    \+ cuota_puente(Puente, _).
rechazo(embarque(_, _, _, peligrosa, _, none, _), falta_numero_un).
rechazo(embarque(_, _, _, sobredimensionada, _, _, none), falta_permiso).
rechazo(embarque(_, Peso, _, Tipo, _, _, _), excede_peso_maximo) :-
    Tipo \== sobredimensionada,
    peso_maximo(Maximo),
    Peso > Maximo.

aplica_descuento(Peso) :-
    descuento(Umbral, _, a_partir_de),
    Peso >= Umbral.
aplica_descuento(Peso) :-
    descuento(Umbral, _, mas_de),
    Peso > Umbral.

monto_descuento(Peso, FleteBruto, Descuento) :-
    aplica_descuento(Peso),
    !,
    descuento(_, Porcentaje, _),
    pct(FleteBruto, Porcentaje, Descuento).
monto_descuento(_, _, 0).

pct(Monto, Porcentaje, Resultado) :-
    Resultado is (Monto * Porcentaje + 50) // 100.

base_recargo(flete, Flete, _, Flete).
base_recargo(subtotal, Flete, Cuota, Base) :-
    Base is Flete + Cuota.

calcular(
    embarque(_, Peso, Distancia, Tipo, Puente, _, _),
    cotizacion(FleteBruto, Descuento, Flete, CuotaPuente, Recargo, AjusteMinimo, Total)
) :-
    tarifa_km(Tarifa),
    FleteBruto is Distancia * Tarifa,
    monto_descuento(Peso, FleteBruto, Descuento),
    Flete is FleteBruto - Descuento,
    cuota_puente(Puente, CuotaPuente),
    recargo(Tipo, PorcentajeRecargo, CuotaFija),
    base_recargo(BaseTipo),
    base_recargo(BaseTipo, Flete, CuotaPuente, Base),
    pct(Base, PorcentajeRecargo, RecargoPorcentual),
    Recargo is RecargoPorcentual + CuotaFija,
    Subtotal is Flete + CuotaPuente + Recargo,
    minimo(Minimo),
    AjusteMinimo is max(Minimo - Subtotal, 0),
    Total is Subtotal + AjusteMinimo.

resumen(Embarques, resumen(Cotizados, Rechazados, Total, PorPuente)) :-
    maplist(cotizar, Embarques, Resultados),
    contar_cotizados(Resultados, Cotizados),
    obtener_rechazados(Resultados, Rechazados),
    sumar_totales(Resultados, Total),
    findall(
        Puente-Suma,
        (
            cuota_puente(Puente, _),
            sumar_puente(Embarques, Resultados, Puente, Suma)
        ),
        PorPuente
    ).

contar_cotizados([], 0).
contar_cotizados([ok(_, _) | Resto], Cantidad) :-
    contar_cotizados(Resto, Parcial),
    Cantidad is Parcial + 1.
contar_cotizados([error(_, _) | Resto], Cantidad) :-
    contar_cotizados(Resto, Cantidad).

obtener_rechazados([], []).
obtener_rechazados([ok(_, _) | Resto], Rechazados) :-
    obtener_rechazados(Resto, Rechazados).
obtener_rechazados([error(Id, Motivo) | Resto], [Id-Motivo | Rechazados]) :-
    obtener_rechazados(Resto, Rechazados).

sumar_totales([], 0).
sumar_totales([ok(_, cotizacion(_, _, _, _, _, _, Importe)) | Resto], Total) :-
    sumar_totales(Resto, Parcial),
    Total is Parcial + Importe.
sumar_totales([error(_, _) | Resto], Total) :-
    sumar_totales(Resto, Total).

sumar_puente([], [], _, 0).
sumar_puente(
    [embarque(_, _, _, _, Puente, _, _) | Embarques],
    [ok(_, cotizacion(_, _, _, _, _, _, Importe)) | Resultados],
    PuenteBuscado,
    Total
) :-
    sumar_puente(Embarques, Resultados, PuenteBuscado, Parcial),
    aporte_puente(Puente, PuenteBuscado, Importe, Aporte),
    Total is Parcial + Aporte.
sumar_puente(
    [embarque(_, _, _, _, _Puente, _, _) | Embarques],
    [error(_, _) | Resultados],
    PuenteBuscado,
    Total
) :-
    sumar_puente(Embarques, Resultados, PuenteBuscado, Total).

aporte_puente(Puente, PuenteBuscado, Importe, Importe) :-
    Puente == PuenteBuscado,
    !.
aporte_puente(_, _, _, 0).
