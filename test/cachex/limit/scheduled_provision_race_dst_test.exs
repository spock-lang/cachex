defmodule Cachex.Limit.ScheduledProvisionRaceDstTest do
  use Cachex.Test.Case

  test "Limit.Scheduled does not crash or fire :policy_check before cache is provisioned" do
    {:ok, pid} = GenServer.start(Cachex.Limit.Scheduled, {10, [], [frequency: 0]})
    on_exit(fn -> if Process.alive?(pid), do: GenServer.stop(pid, :normal) end)

    :timer.sleep(25)
    assert Process.alive?(pid)

    assert {:ok, {nil, _}} = Cachex.Limit.Scheduled.init({10, [], [frequency: 1]})
    refute_receive :policy_check, 25
  end
end
