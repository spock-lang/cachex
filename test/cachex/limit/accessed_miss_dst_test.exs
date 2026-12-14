defmodule Cachex.Limit.AccessedMissDstTest do
  use Cachex.Test.Case

  test "cache miss does not crash Cachex.Limit.Accessed hook or break subsequent LRU touch tracking" do
    hook_name = :"accessed_miss_hook_#{:erlang.unique_integer([:positive])}"
    cache = TestUtils.create_cache(hooks: [hook(module: Cachex.Limit.Accessed, name: hook_name)])

    pid_before = Process.whereis(hook_name)
    assert is_pid(pid_before)

    assert Cachex.put(cache, "present", 1) == :ok
    entry(modified: mod1) = Cachex.inspect!(cache, {:entry, "present"})

    assert Cachex.get(cache, "missing_1") == nil
    assert Cachex.exists?(cache, "missing_2") == false
    assert Cachex.ttl(cache, "missing_3") == nil
    :timer.sleep(50)

    assert Process.whereis(hook_name) == pid_before

    assert Cachex.get(cache, "present") == 1
    TestUtils.poll(250, true, fn ->
      cache
      |> Cachex.inspect!({:entry, "present"})
      |> entry(:modified) != mod1
    end)
  end
end
