-- From the repository root, run lua5.1 tests/alpha/run.lua [--regressions|--audit].
-- All game APIs, chat destinations and character data stay in memory.
assert(_VERSION == "Lua 5.1", "Run this suite with Lua 5.1")
local mode, extra = ...
assert((not mode or mode == "--regressions" or mode == "--audit") and not extra,
    "Usage: lua5.1 tests/alpha/run.lua [--regressions|--audit]")

local tests = "tests/alpha/"
local runtime = "Pingfist/"
local modules, version = {}
for line in io.lines(runtime .. "Pingfist.toc") do
    version = version or line:match("^## Version:%s*(%S+)")
    local file = line:match("^([%w_]+%.lua)%s*$")
    if file then modules[#modules+1] = file end
end
assert(version and #modules > 0, "Missing version or Lua modules in the add-on manifest")

-- A fresh set of globals keeps timers, API overrides, saved variables and
-- closures private to each test. The real modules share their test's globals.
local function environment()
    local env = setmetatable({}, {__index = _G})
    env._G = env
    return env
end

local function chunk(env, path)
    return setfenv(assert(loadfile(path)), env)
end

local function unit(test, module)
    local env = environment()
    chunk(env, tests .. test)(chunk(env, runtime .. module))
end

local function client()
    local env = environment()
    local ui = chunk(env, tests .. "wow.lua")()
    for _, file in ipairs(modules) do
        chunk(env, runtime .. file)("Pingfist", env.P)
    end
    return env, ui
end

if not mode then
    unit("calls.lua", "Calls.lua")
    unit("signals.lua", "Signals.lua")
    local env, ui = client()
    chunk(env, tests .. "hud.lua")(ui, version)
    print(("PASS Pingfist %s, %d Lua modules, offline fixtures"):format(version, #modules))
    return
end

-- Regressions assert intended behavior. Report every failure before returning a
-- failing status so a single known issue cannot mask an unrelated one.
local cases = {}
for _, suite in ipairs({"regressions", "field", "surfaces"}) do
    for _, case in ipairs(dofile(tests .. suite .. ".lua")) do
        cases[#cases+1] = case
    end
end
-- Audit mode reports only explicitly identified failures as known. Any
-- other error, missing case or failed precondition still fails the job.
local known, failures = 0, 0
local expected = {12, 15, 16, 13, 14, 19, 17, 18}
assert(#cases == #expected, "Update the field inventory")
for index, case in ipairs(cases) do
    local ok, err = pcall(function()
        local env, ui = client()
        setfenv(case.run, env)(ui)
    end)
    if ok then
        print("PASS " .. case.name)
    elseif mode == "--audit" and tostring(err):find("[#" .. expected[index] .. "] ", 1, true) then
        known = known + 1
        print("OPEN #" .. expected[index] .. " " .. case.name .. " - " .. tostring(err))
    else
        failures = failures + 1
        print("FAIL " .. case.name .. " - " .. tostring(err))
    end
end
if mode == "--audit" then print(("%d unresolved observations, %d unexpected failures"):format(known, failures)) end
assert(failures == 0, ("%d of %d regression checks failed"):format(failures, #cases))
