defmodule Cachex.Actions.GetAndUpdateDefaultRegressionTest do
  use Cachex.Test.Case

  test "get_and_update with non-nil default persists committed value for missing and expired keys" do
    cache = TestUtils.create_cache()

    assert Cachex.get_and_update(cache, "missing_list", &[1 | &1], []) == {:commit, [1]}
    assert Cachex.get(cache, "missing_list") == [1]

    assert Cachex.get_and_update(cache, "missing_int", &(&1 + 1), 0) == {:commit, 1}
    assert Cachex.get(cache, "missing_int") == 1

    assert Cachex.put(cache, "nil_val", nil, expire: 5_000) == :ok
    assert Cachex.get_and_update(cache, "nil_val", fn nil -> {:commit, :updated} end) == {:commit, :updated}
    assert Cachex.get(cache, "nil_val") == :updated
    ttl = Cachex.ttl(cache, "nil_val")
    assert is_integer(ttl) and ttl > 0
  end
end
