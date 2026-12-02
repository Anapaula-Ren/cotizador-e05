defmodule CarreraTest do
  use ExUnit.Case, async: true

  alias Cotizador.Contador

  test "dos incrementos concurrentes producen el total 2" do
    contador = Contador.nuevo()
    prueba = self()

    tareas =
      for _ <- 1..2 do
        Task.async(fn ->
          Contador.incrementar(contador, fn ->
            send(prueba, {:leido, self()})

            receive do
              :continuar -> :ok
            after
              1_000 -> flunk("el proceso no recibió la autorización para continuar")
            end
          end)
        end)
      end

    lectores =
      for _ <- 1..2 do
        assert_receive {:leido, lector}, 1_000
        lector
      end

    Enum.each(lectores, fn lector ->
      send(lector, :continuar)
    end)

    Enum.each(tareas, fn tarea ->
      assert Task.await(tarea, 1_000) == :ok
    end)

    assert Contador.total(contador) == 2
  end
end
