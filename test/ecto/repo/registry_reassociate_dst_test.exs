defmodule Ecto.Repo.RegistryReassociateDstTest do
  use ExUnit.Case, async: false

  test "re-associating the same pid does not crash Ecto.Repo.Registry when the pid exits" do
    reg_pid = Process.whereis(Ecto.Repo.Registry)
    reg_ref = Process.monitor(reg_pid)

    other = spawn(fn -> receive do :stop -> :ok end end)
    Ecto.Repo.Registry.associate(other, nil, :other_meta)

    target = spawn(fn -> receive do :stop -> :ok end end)
    Ecto.Repo.Registry.associate(target, nil, :v1)
    Ecto.Repo.Registry.associate(target, nil, :v2)
    assert Ecto.Repo.Registry.lookup(target) == :v2

    target_ref = Process.monitor(target)
    send(target, :stop)
    assert_receive {:DOWN, ^target_ref, :process, ^target, :normal}

    refute_receive {:DOWN, ^reg_ref, :process, ^reg_pid, _}, 100
    assert Process.whereis(Ecto.Repo.Registry) == reg_pid
    assert Ecto.Repo.Registry.lookup(other) == :other_meta
    send(other, :stop)
  end
end
