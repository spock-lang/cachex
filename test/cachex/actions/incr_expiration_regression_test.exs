defmodule Cachex.Actions.IncrExpirationRegressionTest do
  use Cachex.Test.Case

  test "incr respects lazy expiration instead of incrementing expired entries" do
    cache = TestUtils.create_cache()

    assert Cachex.put(cache, "counter", 50, expire: 1) == :ok
    assert Cachex.put(cache, "stale_str", "not_a_number", expire: 1) == :ok
    :timer.sleep(10)

    assert Cachex.incr(cache, "counter", 1) == 1
    assert Cachex.get(cache, "counter") == 1

    assert Cachex.incr(cache, "stale_str", 1) == 1
    assert Cachex.get(cache, "stale_str") == 1
  end
end
