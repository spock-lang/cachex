defmodule Cachex.Services.LocksmithQueueLeakRegressionTest do
  use Cachex.Test.Case

  test "throw or exit inside transaction releases key locks and keeps Locksmith.Queue usable" do
    cache = TestUtils.create_cache(transactions: true)
    state = Services.Overseer.lookup(cache)

    assert {:error, :abort_tx} ==
             Cachex.transaction(cache, [:k_throw], fn _ ->
               throw(:abort_tx)
             end)

    assert Services.Locksmith.locked(state) == []

    assert {:error, :tx_timeout} ==
             Cachex.transaction(cache, [:k_exit], fn _ ->
               exit(:tx_timeout)
             end)

    assert Services.Locksmith.locked(state) == []

    assert :ok ==
             Cachex.transaction(cache, [:k_throw, :k_exit], fn worker ->
               Cachex.put(worker, :k_throw, 1)
               Cachex.put(worker, :k_exit, 2)
               :ok
             end)

    assert Cachex.get(cache, :k_throw) == 1
    assert Cachex.get(cache, :k_exit) == 2
    assert Services.Locksmith.locked(state) == []
  end
end
