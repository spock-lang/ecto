defmodule Ecto.UUIDV7MonotonicDstTest do
  use ExUnit.Case, async: false

  test "UUID v7 monotonic always advances the 64-bit timestamp+clock_precision prefix on consecutive calls" do
    ref = :persistent_term.get({Ecto.UUID, :nanosecond})
    saved = :atomics.get(ref, 1)

    try do
      base_ms = div(System.system_time(:nanosecond), 1_000_000) + 10_000
      :atomics.put(ref, 1, base_ms * 1_000_000 - 244)

      <<p1::64, _::64>> = Ecto.UUID.bingenerate(version: 7, precision: :monotonic)
      <<p2::64, _::64>> = Ecto.UUID.bingenerate(version: 7, precision: :monotonic)

      assert p2 > p1
    after
      :atomics.put(ref, 1, saved)
    end
  end
end
