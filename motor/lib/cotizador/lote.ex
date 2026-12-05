defmodule Cotizador.Lote do
  def resumen(embarques, reglas) do
    inicial =
      reglas.cuota_puente
      |> Map.keys()
      |> Map.new(&{&1, 0})
      |> then(fn por_puente ->
        %{
          cotizados: 0,
          rechazados: [],
          total: 0,
          por_puente: por_puente
        }
      end)

    embarques
    |> Task.async_stream(
      fn embarque -> {embarque, Cotizador.cotizar(embarque, reglas)} end,
      ordered: true
    )
    |> Enum.reduce(inicial, &acumular/2)
    |> Map.update!(:rechazados, &Enum.reverse/1)
  end

  defp acumular({:ok, {embarque, {:ok, cotizacion}}}, acumulado) do
    puente = embarque.puente

    acumulado
    |> Map.update!(:cotizados, &(&1 + 1))
    |> Map.update!(:total, &(&1 + cotizacion.total))
    |> Map.update!(:por_puente, fn totales ->
      Map.update!(totales, puente, &(&1 + cotizacion.total))
    end)
  end

  defp acumular({:ok, {embarque, {:error, motivo}}}, acumulado) do
    Map.update!(acumulado, :rechazados, &[{embarque.id, motivo} | &1])
  end

  defp acumular({:exit, motivo}, _acumulado) do
    exit({:tarea_lote_fallo, motivo})
  end
end
