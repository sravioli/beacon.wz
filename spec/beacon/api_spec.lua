local wezterm = require "wezterm"

describe("beacon", function()
  local beacon, window, notices, options, release, branch, installed_tag, remote_tip
  local merged, fail_command, yield_command

  local function state_key()
    local cfg = beacon.config()
    return ("__beacon:%s:%s"):format(cfg.repository, cfg.channel)
  end

  local function state()
    return wezterm.GLOBAL[state_key()]
  end

  ---Simulate a config reload: fresh modules, same GLOBAL.
  local function reload()
    local global = wezterm.GLOBAL
    local timers, responder = wezterm._timers, wezterm._respond
    wezterm._reset()
    wezterm.GLOBAL = global
    wezterm._timers, wezterm._respond = timers, responder
    beacon = require "beacon.api"
    assert.is_true(beacon.setup(options))
  end

  local function status()
    wezterm._emit("update-status", window)
  end

  local function check()
    status()
    wezterm._fire()
  end

  local function find_command(predicate)
    for _, args in ipairs(wezterm._commands) do
      if predicate(args) then
        return args
      end
    end
  end

  local function is_curl(args)
    return args[1] == "curl"
  end

  local function respond(args)
    if args[1] == yield_command then
      coroutine.yield()
    end
    if args[1] == fail_command then
      return false, "", "test failure"
    end
    if args[1] == "curl" then
      wezterm._json["release response"] = release
      return true, "release response", ""
    end
    assert.equals("git", args[1])
    local sub = args[6] == "ls-remote" and "ls-remote" or args[4]
    if sub == "ls-remote" then
      return true, remote_tip .. "\trefs/heads/" .. args[#args]:sub(12) .. "\n", ""
    end
    assert.equals(beacon.config().dir, args[3])
    if sub == "rev-parse" then
      return true, string.rep("a", 40) .. "\n", ""
    elseif sub == "describe" then
      return true, installed_tag .. "\n", ""
    elseif sub == "branch" then
      return true, branch .. "\n", ""
    elseif sub == "merge-base" then
      return merged, "", ""
    end
    error("unexpected git command " .. tostring(sub))
  end

  before_each(function()
    notices = {}
    options = { repository = "sravioli/wezterm", name = "WezTerm config" }
    branch, installed_tag = "feat/v7.0.0", "6.3.4"
    remote_tip, merged = string.rep("b", 40), false
    fail_command, yield_command = nil, nil
    release = {
      tag_name = "6.4.0",
      html_url = "https://github.com/sravioli/wezterm/releases/tag/6.4.0",
    }
    window = {
      toast_notification = function(_, ...)
        notices[#notices + 1] = { ... }
      end,
    }
    wezterm._reset()
    wezterm._timers = {}
    reload()
    wezterm._respond = respond
  end)

  -- ── Setup ─────────────────────────────────────────────────────────────────

  describe("setup", function()
    it("logs invalid options instead of raising and stays inactive", function()
      wezterm._reset()
      beacon = require "beacon.api"
      assert.is_false(beacon.setup { repository = "not a repo" })
      assert.matches("repository", wezterm._logs.error[1], 1, true)
      assert.is_nil(wezterm._handlers["update-status"])
    end)

    it("registers the handler once across repeated setup calls", function()
      assert.is_true(beacon.setup { repository = "someone/fork" })
      assert.equals(1, #wezterm._handlers["update-status"])
      assert.equals("someone/fork", beacon.config().repository)
    end)

    it("stays inactive when warp.wz cannot be loaded", function()
      wezterm._reset()
      wezterm._warp = nil
      beacon = require "beacon.api"
      assert.is_false(beacon.setup { repository = "sravioli/wezterm" })
      assert.matches("unable to load dependency", wezterm._logs.error[1], 1, true)
      assert.is_nil(wezterm._handlers["update-status"])
    end)

    it("logs through warp.log when it is available", function()
      local entries = {}
      wezterm._reset()
      local log = {
        new = function(tag)
          return {
            warn = function(_, fmt, message)
              entries[#entries + 1] = { tag, fmt:format(message) }
            end,
          }
        end,
      }
      wezterm._warp = setmetatable({ log = log }, { __index = wezterm._warp })
      beacon = require "beacon.api"
      assert.is_true(beacon.setup(options))
      wezterm._respond = respond
      fail_command = "curl"
      check()
      assert.same({ "beacon", "curl failed: test failure" }, entries[1])
      assert.equals(0, #wezterm._logs.warn)
    end)
  end)

  -- ── Scheduling ────────────────────────────────────────────────────────────

  describe("scheduling", function()
    it("does no work until a live window event and the startup delay", function()
      assert.same({}, wezterm._commands)
      assert.same({}, wezterm._timers)
      status()
      assert.same({}, wezterm._commands)
      assert.equals(5, wezterm._timers[1].delay)
      wezterm._fire()
      assert.equals(1, #notices)
    end)

    it("honours delay_seconds", function()
      options.delay_seconds = 30
      reload()
      status()
      assert.equals(30, wezterm._timers[1].delay)
    end)

    it("shares the cooldown across windows and config reloads", function()
      status()
      status()
      assert.equals(1, #wezterm._timers)
      local before = os.time()
      wezterm._fire()
      assert.is_true(state().next_check >= before + 86400)
      reload()
      wezterm._respond = respond
      status()
      status()
      assert.equals(1, #wezterm._timers) -- one check of the recorded update
      wezterm._fire()
      assert.is_nil(find_command(is_curl))
      status()
      assert.same({}, wezterm._timers)
    end)

    it("honours interval_hours", function()
      options.interval_hours = 2
      reload()
      wezterm._respond = respond
      local before = os.time()
      check()
      assert.is_true(state().next_check >= before + 7200)
      assert.is_true(state().next_check <= os.time() + 7200)
    end)

    it("reschedules after a reload cancels a pending timer", function()
      status()
      wezterm._timers = {}
      reload()
      wezterm._respond = respond
      status()
      assert.equals(1, #wezterm._timers)
      wezterm._fire()
      assert.equals(1, #notices)
    end)

    it("does not duplicate work from timers scheduled by different contexts", function()
      status()
      reload()
      wezterm._respond = respond
      status()
      assert.equals(2, #wezterm._timers)
      wezterm._fire()
      local curls = 0
      for _, args in ipairs(wezterm._commands) do
        curls = curls + (is_curl(args) and 1 or 0)
      end
      wezterm._fire()
      local after = 0
      for _, args in ipairs(wezterm._commands) do
        after = after + (is_curl(args) and 1 or 0)
      end
      assert.equals(curls, after)
      assert.equals(1, #notices)
    end)

    it("allows status events while the network request is suspended", function()
      yield_command = "curl"
      status()
      local worker = coroutine.create(table.remove(wezterm._timers, 1).callback)
      assert.is_true(coroutine.resume(worker))
      assert.equals("suspended", coroutine.status(worker))
      status()
      assert.same({}, wezterm._timers)
      assert.is_true(coroutine.resume(worker))
      assert.equals("dead", coroutine.status(worker))
      assert.equals(1, #notices)
    end)

    it("keeps separate cooldowns per repository and channel", function()
      check()
      options.channel = "unstable"
      reload()
      wezterm._respond = respond
      status()
      assert.equals(1, #wezterm._timers)
    end)
  end)

  -- ── Stable channel ────────────────────────────────────────────────────────

  describe("stable channel", function()
    it("is the default and notifies with the release page", function()
      check()
      assert.same({
        "curl",
        "--disable",
        "--silent",
        "--show-error",
        "--fail",
        "--location",
        "--connect-timeout",
        "5",
        "--max-time",
        "15",
        "--header",
        "Accept: application/vnd.github+json",
        "--user-agent",
        "beacon.wz",
        "https://api.github.com/repos/sravioli/wezterm/releases/latest",
      }, find_command(is_curl))
      assert.same({
        "WezTerm config release",
        "Version 6.4.0 is available (installed: 6.3.4).",
        release.html_url,
        8000,
      }, notices[1])
    end)

    for _, case in ipairs {
      { "6.3.4", "6.3.4", false },
      { "6.3.4", "6.3.3", false },
      { "6.3.4", "5.9.9", false },
      { "6.3.4", "6.3.10", true },
      { "6.3.4", "7.0.0", true },
      { "v6.3.4", "v6.4.0", true },
      { "v7.0.0-rc.1", "v7.0.0", true },
      { "7.0.0", "7.0.0-rc.1", false },
      { "7.0.0+build.1", "7.0.0", false },
    } do
      it(("installed %s, latest %s"):format(case[1], case[2]), function()
        installed_tag = case[1]
        release.tag_name = case[2]
        release.html_url = "https://github.com/sravioli/wezterm/releases/tag/" .. case[2]
        check()
        assert.equals(case[3] and 1 or 0, #notices)
        assert.same({}, wezterm._logs.warn)
      end)
    end

    it("reports the latest update through available()", function()
      assert.same({}, beacon.available())
      check()
      local list = beacon.available()
      assert.equals(1, #list)
      assert.equals("6.4.0", list[1].version)
      assert.equals(release.html_url, list[1].url)
      assert.equals("release:6.4.0", list[1].key)
      assert.equals("WezTerm config", list[1].name)
    end)

    it("logs the plugin that can be updated", function()
      check()
      assert.matches("WezTerm config can update to 6.4.0", wezterm._logs.info[1], 1, true)
    end)

    it("clears available() once up to date", function()
      check()
      release.tag_name, installed_tag = "6.4.0", "6.4.0"
      wezterm.GLOBAL[state_key()].next_check = 0
      check()
      assert.same({}, beacon.available())
    end)

    it("drops a recorded update after the checkout is updated", function()
      check()
      assert.equals(1, #beacon.available())
      installed_tag, release.tag_name = "6.4.0", "6.4.0"
      reload()
      check() -- verifies against the checkout, then checks again
      assert.same({}, beacon.available())
    end)

    it("drops a recorded update after an update without a reload", function()
      check()
      assert.equals(1, #beacon.available())
      installed_tag, release.tag_name = "6.4.0", "6.4.0"
      local now = os.time
      os.time = function()
        return now() + 120
      end ---@diagnostic disable-line: duplicate-set-field
      local ok = pcall(check)
      os.time = now
      assert.is_true(ok)
      assert.same({}, beacon.available())
    end)

    it("keeps a recorded update across reloads while still installed", function()
      check()
      reload()
      check()
      assert.equals(1, #beacon.available())
      assert.equals(1, #wezterm._logs.info) -- logged again after the reload
      -- only the local describe ran: no network request during the cooldown
      assert.is_nil(find_command(is_curl))
    end)

    it("does not repeat a notification for the same release", function()
      check()
      wezterm.GLOBAL[state_key()] = { notified = state().notified }
      check()
      assert.equals(1, #notices)
      release.tag_name = "6.5.0"
      release.html_url = "https://github.com/sravioli/wezterm/releases/tag/6.5.0"
      wezterm.GLOBAL[state_key()] = { notified = state().notified }
      check()
      assert.equals(2, #notices)
    end)

    it("uses the configured repository, directory and default name", function()
      options = { repository = "someone/fork", dir = "/checkout" }
      release.html_url = "https://github.com/someone/fork/releases/tag/6.4.0"
      reload()
      wezterm._respond = respond
      check()
      local curl = find_command(is_curl)
      assert.equals("https://api.github.com/repos/someone/fork/releases/latest", curl[#curl])
      assert.equals("/checkout", wezterm._commands[1][3])
      assert.equals("someone/fork release", notices[1][1])
    end)

    it("accepts the canonical casing and a renamed repository's release page", function()
      options.repository = "SRavioli/WezTerm"
      reload()
      wezterm._respond = respond
      check()
      assert.equals(1, #notices)
      release.html_url = "https://github.com/sravioli/wezterm-config/releases/tag/6.5.0"
      release.tag_name = "6.5.0"
      wezterm.GLOBAL[state_key()].next_check = 0
      check()
      assert.equals(2, #notices)
      assert.same({}, wezterm._logs.warn)
    end)

    it("reads the installed tag once and records it with the update", function()
      check()
      local describes = 0
      for _, args in ipairs(wezterm._commands) do
        describes = describes + (args[4] == "describe" and 1 or 0)
      end
      assert.equals(1, describes)
      assert.equals("6.3.4", beacon.available()[1].installed)
    end)

    it("rejects release links outside GitHub", function()
      release.html_url = "https://example.com/releases/tag/6.4.0"
      check()
      assert.matches("Unexpected GitHub release response", wezterm._logs.warn[1], 1, true)
      assert.same({}, notices)
    end)

    it("logs a missing or non-version local tag without contacting GitHub", function()
      installed_tag = "experiment"
      check()
      assert.matches("is not a version", wezterm._logs.warn[1], 1, true)
      assert.is_nil(find_command(is_curl))
    end)

    for _, command in ipairs { "git", "curl" } do
      it("logs " .. command .. " failures and throttles retries", function()
        fail_command = command
        check()
        assert.matches("test failure", wezterm._logs.warn[1], 1, true)
        assert.same({}, notices)
        status()
        assert.same({}, wezterm._timers)
      end)
    end

    it("logs invalid JSON", function()
      wezterm.json_parse = function()
        error "invalid JSON"
      end
      check()
      assert.matches("invalid JSON", wezterm._logs.warn[1], 1, true)
      assert.same({}, notices)
    end)
  end)

  -- ── Unstable channel ──────────────────────────────────────────────────────

  describe("multiple watches", function()
    local function watch(repository, name)
      assert.is_true(beacon.watch { repository = repository, name = name })
    end

    -- Answer each repository with a release page inside that repository.
    before_each(function()
      wezterm._respond = function(args)
        if args[1] == "curl" then
          local repository = args[#args]:match "repos/(.-)/releases/latest"
          release.html_url = ("https://github.com/%s/releases/tag/%s"):format(
            repository,
            release.tag_name
          )
        end
        return respond(args)
      end
    end)

    ---One status event, then every watch's timer.
    local function check_all()
      status()
      while #wezterm._timers > 0 do
        wezterm._fire()
      end
    end

    it("checks every watched repository and lists each update", function()
      watch("sravioli/chord.wz", "chord")
      watch("sravioli/memo.wz", "memo")
      check_all()
      local curls = 0
      for _, args in ipairs(wezterm._commands) do
        if is_curl(args) then
          curls = curls + 1
        end
      end
      assert.equals(3, curls)
      local names = {}
      for _, notice in ipairs(beacon.available()) do
        names[#names + 1] = notice.name
      end
      assert.same({ "WezTerm config", "chord", "memo" }, names)
      assert.equals(3, #notices)
    end)

    it("keeps one watch per repository and channel", function()
      watch("sravioli/chord.wz", "first")
      watch("sravioli/chord.wz", "second")
      check_all()
      assert.equals(2, #beacon.available())
      assert.equals("second", beacon.available()[2].name)
    end)

    it("setup replaces every watch", function()
      watch("sravioli/chord.wz", "chord")
      assert.is_true(beacon.setup(options))
      check_all()
      assert.equals(1, #beacon.available())
    end)

    it("keeps a failing watch from blocking the others", function()
      watch("sravioli/chord.wz", "chord")
      fail_command = "curl"
      check_all()
      assert.same({}, beacon.available())
      fail_command = nil
      for _, key in ipairs { state_key(), "__beacon:sravioli/chord.wz:stable" } do
        wezterm.GLOBAL[key].next_check = 0
      end
      check_all()
      assert.equals(2, #beacon.available())
    end)

    it("records updates without toasting when notify = false", function()
      assert.is_true(beacon.watch { repository = "sravioli/chord.wz", notify = false })
      check_all()
      assert.equals(2, #beacon.available())
      assert.equals(1, #notices)
    end)

    it("check_now checks every watch and returns the first update", function()
      watch("sravioli/chord.wz", "chord")
      local notice = beacon.check_now(window)
      assert.equals("release:6.4.0", notice.key)
      assert.equals(2, #notices)
    end)
  end)

  describe("unstable channel", function()
    before_each(function()
      options.channel = "unstable"
      reload()
      wezterm._respond = respond
    end)

    it("checks the current branch tip without the GitHub API", function()
      check()
      assert.same({
        "git",
        "-c",
        "http.lowSpeedLimit=1",
        "-c",
        "http.lowSpeedTime=15",
        "ls-remote",
        "--exit-code",
        "https://github.com/sravioli/wezterm.git",
        "refs/heads/feat/v7.0.0",
      }, wezterm._commands[2])
      assert.same(
        { "git", "-C", "config dir", "merge-base", "--is-ancestor", remote_tip, "HEAD" },
        wezterm._commands[3]
      )
      assert.is_nil(find_command(is_curl))
      assert.equals("WezTerm config update", notices[1][1])
      assert.matches("feat/v7.0.0", notices[1][2], 1, true)
      assert.equals("https://github.com/sravioli/wezterm/commits/feat/v7.0.0", notices[1][3])
    end)

    it("stays silent when HEAD already contains the tip", function()
      merged = true
      check()
      assert.same({}, notices)
      assert.same({}, wezterm._logs.warn)
    end)

    it("checks the configured branch, even from a detached HEAD", function()
      options.branch = "main"
      branch = ""
      reload()
      wezterm._respond = respond
      check()
      assert.equals("refs/heads/main", wezterm._commands[1][#wezterm._commands[1]])
      assert.equals("https://github.com/sravioli/wezterm/commits/main", notices[1][3])
    end)

    it("skips a detached HEAD without a configured branch", function()
      branch = ""
      check()
      assert.equals(1, #wezterm._commands)
      assert.same({}, notices)
    end)

    it("records the HEAD commit the update was found against", function()
      check()
      assert.equals(string.rep("a", 40), beacon.available()[1].installed)
    end)

    it("notifies once per remote tip", function()
      check()
      wezterm.GLOBAL[state_key()] = { notified = state().notified }
      check()
      assert.equals(1, #notices)
      remote_tip = string.rep("c", 40)
      wezterm.GLOBAL[state_key()] = { notified = state().notified }
      check()
      assert.equals(2, #notices)
    end)

    it("logs a missing remote branch", function()
      fail_command = "git"
      check()
      assert.matches("test failure", wezterm._logs.warn[1], 1, true)
      assert.same({}, notices)
    end)
  end)

  -- ── check_now ─────────────────────────────────────────────────────────────

  describe("check_now", function()
    it("ignores the cooldown and repeats the notice", function()
      check()
      local notice = beacon.check_now(window)
      assert.equals("release:6.4.0", notice.key)
      assert.equals(2, #notices)
    end)

    it("reports when already up to date", function()
      release.tag_name = "6.3.4"
      release.html_url = "https://github.com/sravioli/wezterm/releases/tag/6.3.4"
      assert.is_nil(beacon.check_now(window))
      assert.same({ "WezTerm config", "Already up to date.", nil, 8000 }, notices[1])
    end)

    it("logs failures instead of raising", function()
      fail_command = "git"
      assert.is_nil(beacon.check_now(window))
      assert.matches("test failure", wezterm._logs.warn[1], 1, true)
      -- A failed check is not "up to date".
      assert.equals("Update check failed (see the debug log).", notices[1][2])
    end)

    it("warns when called before setup", function()
      wezterm._reset()
      beacon = require "beacon.api"
      assert.is_nil(beacon.check_now(window))
      assert.matches("before setup", wezterm._logs.warn[1], 1, true)
    end)
  end)
end)
