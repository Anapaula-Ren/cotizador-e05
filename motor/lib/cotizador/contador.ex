defmodule Cotizador.Contador do
  @moduledoc "Contador de práctica con una actualización perdida."

  def nuevo do
    spawn(fn -> propietario(0) end)
  end

  def total(propietario) do
    send(propietario, {:total, self()})

    receive do
      {:total, total} -> total
    after
      1_000 -> exit(:timeout_en_total)
    end
  end

  def incrementar(propietario, despues_de_leer \\ fn -> :ok end) do
    send(propietario, {:incrementar, self()})

    receive do
      :incrementado -> :ok
    after
      1_000 -> exit(:timeout_en_incremento)
    end

    despues_de_leer.()
    :ok
  end

  defp propietario(total) do
    receive do
      {:total, solicitante} ->
        send(solicitante, {:total, total})
        propietario(total)

      {:incrementar, solicitante} ->
        nuevo_total = total + 1
        send(solicitante, :incrementado)
        propietario(nuevo_total)
    end
  end
end
