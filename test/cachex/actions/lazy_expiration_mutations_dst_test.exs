defmodule Cachex.Actions.LazyExpirationMutationsDstTest do
  use Cachex.Test.Case

  test "expire, persist, refresh, and update must not resurrect or mutate lazily expired entries" do
    cache = TestUtils.create_cache(expiration: expiration(interval: nil, lazy: true))

    assert Cachex.put(cache, :k_expire, :v1, expire: 5) == :ok
    assert Cachex.put(cache, :k_persist, :v1, expire: 5) == :ok
    assert Cachex.put(cache, :k_refresh, :v1, expire: 5) == :ok
    assert Cachex.put(cache, :k_update, :v1, expire: 5) == :ok

    :timer.sleep(20)

    assert Cachex.expire(cache, :k_expire, 60_000) == false
    assert Cachex.get(cache, :k_expire) == nil

    assert Cachex.persist(cache, :k_persist) == false
    assert Cachex.get(cache, :k_persist) == nil

    assert Cachex.refresh(cache, :k_refresh) == false
    assert Cachex.get(cache, :k_refresh) == nil

    assert Cachex.update(cache, :k_update, :v2) == false
    assert Cachex.get(cache, :k_update) == nil
  end
end
