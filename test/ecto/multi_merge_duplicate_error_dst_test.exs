defmodule Ecto.MultiMergeDuplicateErrorDstTest do
  use ExUnit.Case, async: true

  test "Ecto.Multi.merge/2 raises when the merged Multi fails on an operation name already declared in the outer Multi" do
    multi =
      Ecto.Multi.new()
      |> Ecto.Multi.put(:a, 1)
      |> Ecto.Multi.merge(fn _ -> Ecto.Multi.new() |> Ecto.Multi.error(:a, :boom) end)

    wrap = fn fun ->
      try do
        {:ok, fun.()}
      catch
        :throw, {:rollback, value} -> {:error, value}
      end
    end

    return = fn value -> throw({:rollback, value}) end

    assert_raise RuntimeError, ~r/cannot merge Multi.*:a/, fn ->
      Ecto.Multi.__apply__(multi, :fake_repo, wrap, return)
    end
  end
end
