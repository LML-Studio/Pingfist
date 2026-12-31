-- From the repository root, run lua5.1 tests/alpha/run.lua [--regressions|--audit].
-- All game APIs, chat destinations and character data stay in memory.
assert(_VERSION == "Lua 5.1", "Run this suite with Lua 5.1")
local mode, extra = ...
assert((not mode or mode == "--regressions" or mode == "--audit") and not extra,
    "Usage: lua5.1 tests/alpha/run.lua [--regressions|--audit]")

local tests = "tests/alpha/"
local runtime = "iPeel/"
local modules, version = {}
for line in io.lines(runtime .. "iPeel.toc") do
    version = version or line:match("^## Version:%s*(%S+)")
    local file = line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file then modules[#modules+1] = file end
end
assert(version and #modules==69 and modules[#modules]=="Main.lua", "Incomplete iPeel manifest")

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
    chunk(env, tests .. test)(function(...)
        chunk(env, runtime .. "Language.lua")(...)
        if module == "Signals.lua" then chunk(env, runtime .. "Ledger.lua")(...) end
        chunk(env, runtime .. module)(...)
    end)
end

local function client()
    local env = environment()
    local ui = chunk(env, tests .. "wow.lua")()
    env.PingfistDB={phone={compact=true}}
    for _, file in ipairs(modules) do
        chunk(env, runtime .. file)("iPeel", env.P)
    end
    return env, ui
end

if not mode then
    unit("calls.lua", "Calls.lua")
    unit("signals.lua", "Signals.lua")
    local env, ui = client()
    chunk(env, tests .. "hud.lua")(ui, version)
    for _, suite in ipairs({"ledger", "dashboard", "rank", "character", "edge", "messages", "readings7", "field7", "tactics7", "arcade7", "speech8", "heat8", "rally9", "hud10", "alerts10"}) do
        local fresh, view = client()
        chunk(fresh, tests .. suite .. ".lua")(view)
    end
    for _,code in ipairs({"enUS","frFR","esES","esMX","ruRU","deDE","zhCN","koKR","enGB","itIT","ptBR","zhTW"}) do
        local fresh,view=client()
        fresh.GetLocale=function() return code end
        chunk(fresh,tests.."locales.lua")(view,code)
    end
    print(("PASS iPeel %s, %d Lua modules, offline fixtures"):format(version, #modules))
    return
end

-- Regressions assert intended behavior. Report every failure before returning a
-- failing status so a single known issue cannot mask an unrelated one.
local cases = {}
for _, suite in ipairs({"regressions", "field", "surfaces", "recovery"}) do
    for _, case in ipairs(dofile(tests .. suite .. ".lua")) do
        cases[#cases+1] = case
    end
end
-- Both modes must fail on regressions. Audit adds the issue number for triage.
local issues = {12, 15, 16, 13, 14, 19, 17, 18, 23, 24, 25, 26, 27}
assert(#cases == #issues, "Update the field inventory")
local failures = 0
for index, case in ipairs(cases) do
    local ok, err = pcall(function()
        local env, ui = client()
        setfenv(case.run, env)(ui)
    end)
    local label = mode == "--audit" and ("#" .. issues[index] .. " ") or ""
    if ok then
        print("PASS " .. label .. case.name)
    else
        failures = failures + 1
        print("FAIL " .. label .. case.name .. " - " .. tostring(err))
    end
end
assert(failures == 0, ("%d of %d regression checks failed"):format(failures, #cases))
print(("%d regression checks passed"):format(#cases))
