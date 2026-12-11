-- korax_readable.lua
-- Readability pass over korax_deobf.lua: ~1,850 generic names (v1_373, arg1_6, Ja, Kf ...) renamed
-- by scope-aware analysis (initializer, field assignment and usage). Code structure is unchanged
-- (verified by re-parsing and comparing every identifier's declaration). Names are inferred, not original.
--
-- What this script does (from reading the code):
--   * Game: Rivals (waits for LoadingScreen/MainGui/FighterController etc.), exposes getgenv().Korax setters
--     (SetAimbot, SetSilentAim, SetTriggerbot, SetRagebot, SetNoBulletSpread, SetRapidFire, SetUnlockEmotes, ...)
--   * Features: aimbot / silent aim / triggerbot / ragebot, ESP (Drawing API), movement (fly, noclip, long jump,
--     walkspeed/jump power), weapon modifiers, name/level spoofing, skin changer (downloads/loads a script).
--   * Anti-detection: hooks Player.Kick and swallows messages containing "forced/detected/suspicious/unauthorized",
--     hooks FireServer / __index / __newindex via hookmetamethod, adds a decoy "ClientAlert" RemoteEvent.
--   * Telemetry: POSTs your UserId, GameId and executor name to https://korax.shrekxjack.workers.dev/execute.
--   * Remote code: loadstring(game:HttpGet(.../imshrak/rivals/.../unsupported)) on Xeno/Solara, and a loadstring'd
--     skin-changer chunk embedded in the file.
--
-- Luraph v15: bytecode decoded, 153 functions rebuilt from it (never run); upvalues and locals are named by what they hold
-- __setlist(t, i, ...) stands for storing the listed values into t starting at index i
-- goto only appears where a loop is left from inside another loop (Luau has no goto; read it as break/continue of the outer loop)

while true do
    task.wait()
    local Players = game:GetService("Players")
    if Players.LocalPlayer ~= nil then
        break
    end
end
local players = cloneref(game:GetService("Players"))
local localPlayer = players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local color = Color3.fromRGB(120, 0, 255)
local genv = getgenv()
local korax = genv.Korax or {}
local genv2 = getgenv()
genv2.Korax = korax
local aimbotEnabled = false
local silentAimEnabled = false
local triggerbotEnabled = false
local onlyScopedEnabled = false
local startRagebot = nil
local stopRagebot = nil
korax.SetAimbot = function(enabled)
    aimbotEnabled = enabled == true
end
korax.SetSilentAim = function(enabled)
    silentAimEnabled = enabled == true
end
korax.SetTriggerbot = function(enabled)
    triggerbotEnabled = enabled == true
end
korax.SetOnlyScoped = function(enabled)
    onlyScopedEnabled = enabled == true
end
korax.SetRagebot = function(enabled)
    if enabled == true then
        startRagebot()
    else
        stopRagebot()
    end
end
;(function()
    local startTime = tick()
    while true do
        task.wait()
        local playerGui = localPlayer.PlayerGui
        if playerGui then
            if not playerGui:FindFirstChild("LoadingScreen") then
                local character = localPlayer.Character
                if character and character:FindFirstChild("HumanoidRootPart") then
                    if workspace.CurrentCamera then
                        local mainGui = playerGui:FindFirstChild("MainGui")
                        if mainGui then
                            local mainFrame = mainGui:FindFirstChild("MainFrame")
                            if mainFrame then
                                if mainFrame:FindFirstChild("Lobby") then
                                    local ReplicatedStorage = game:GetService("ReplicatedStorage")
                                    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                                    if remotes then
                                        if remotes:FindFirstChild("Data") then
                                            local replication = remotes:FindFirstChild("Replication")
                                            if replication then
                                                if replication:FindFirstChild("Fighter") then
                                                    local localPlayer2 = localPlayer
                                                    local playerScripts = localPlayer2:FindFirstChild("PlayerScripts")
                                                    local controllers = playerScripts and playerScripts:FindFirstChild("Controllers")
                                                    if controllers then
                                                        if controllers:FindFirstChild("FighterController") then
                                                            if controllers:FindFirstChild("PlayerDataController") then
                                                                if controllers:FindFirstChild("LobbyController") then
                                                                    break
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        if tick() - startTime > 30 then
            return false
        end
    end
    task.wait(2)
    return true
end)()
local function fireRemote()
    pcall(function()
        local flag = false
        local list = {"Kick", "kick"}
        local map = {Enabled = true, Disabled = false}
        local map2 = {[69] = 2, [138] = 3, [207] = 4, [276] = 5, [345] = 6, [414] = 7}
        local list2 = {1, 2, 3, 4, 5}
        local players2 = cloneref(game:GetService("Players"))
        local replicatedFirst = cloneref(game:GetService("ReplicatedFirst"))
        local replicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
        local scriptContext = cloneref(game:GetService("ScriptContext"))
        local localPlayer2 = players2.LocalPlayer
        local localScript3 = replicatedFirst:WaitForChild("LocalScript3", 10)
        local remotes = replicatedStorage:WaitForChild("Remotes", 10)
        if not localScript3 or not remotes then
            return
        end
        local remoteEvent = remotes:WaitForChild("RemoteEvent", 10)
        if not remoteEvent then
            return
        end
        local value = nil
        local flag2 = false
        local flag3 = false
        local str
        local num = 0.6
        local num2 = 0
        local tbl = {}
        setstackhidden = setstackhidden or function(arg1, arg2)
            local ok, result = pcall(function()
                if typeof(arg1) == "number" then
                    return debug.info(arg1 + 2, "f")
                end
                return arg1
            end)
            if not ok or not result then
                return
            end
            tbl[result] = not arg2
        end
        local obj = setmetatable({}, {__mode = "k"})
        local function func(arg1)
            if type(arg1) == "function" then
                obj[arg1] = true
            end
            return arg1
        end
        local function func2(arg1)
            return obj[arg1] == true
        end
        local cond = function(callback, ...)
            local list3 = {...}
            local entry, entry2, entry3, entry4
            if callback == hookmetamethod then
                entry2 = list3[1]
                entry3 = list3[2]
                entry4 = list3[3]
            else
                entry = list3[1]
                entry4 = list3[2]
            end
            local result
            if callback == hookfunction and iscclosure(entry) then
                entry4 = newcclosure(entry4)
            end
            if not iscclosure(entry4) then
                entry4 = newcclosure(entry4)
            end
            pcall(function()
                setstackhidden(entry4, true)
            end)
            pcall(function()
                func(entry4)
                if callback == hookmetamethod then
                    result = callback(entry2, entry3, entry4)
                else
                    result = callback(entry, entry4)
                end
            end)
            return result
        end
        local callback = function(callback2, ...)
            if checkcaller() then
                return callback2(...)
            end
            local value2 = getthreadidentity()
            if value2 ~= 2 then
                setthreadidentity(2)
            end
            local list3 = {callback2(...)}
            if value2 ~= 2 then
                setthreadidentity(value2)
            end
            return table.unpack(list3)
        end
        local connection = scriptContext.Error:Connect(func(function(str2, str3, arg3)
            str2 = tostring(str2)
            str3 = tostring(str3)
            if str3:find("PlayerScripts.Controllers.MiscellaneousController") and str2:find("attempt to index number with number") then
                localPlayer2:Kick("[AethSec]: Bypass failed! n2")
            end
        end))
        local cond2
        cond2 = cond(hookmetamethod, localScript3, "__index", function(arg1, arg2)
            local value2 = not flag and checkcaller()
            if arg1 == localScript3 and not value2 and map[arg2] ~= nil then
                return map[arg2]
            end
            if checkcaller() then
                return cond2(arg1, arg2)
            end
            return callback(cond2, arg1, arg2)
        end)
        local cond3
        cond3 = cond(hookmetamethod, localScript3, "__newindex", function(arg1, arg2, arg3)
            local value2 = not flag and checkcaller()
            if arg1 == localScript3 and not value2 and map[arg2] ~= nil then
                map[arg2] = arg3
                if arg2 == "Enabled" then
                    map.Disabled = not arg3
                end
                if arg2 == "Disabled" then
                    map.Enabled = not arg3
                end
                return
            end
            if checkcaller() then
                return cond3(arg1, arg2, arg3)
            end
            return callback(cond3, arg1, arg2, arg3)
        end)
        str = ""
        value = tick()
        local cond4
        cond4 = cond(hookfunction, remoteEvent.FireServer, function(self, ...)
            local startTime = tick()
            local list3 = {...}
            if not flag2 then
                flag2 = true
                local entry = list3[1]
                if type(entry) == "table" and #entry >= 1 and (type(entry[1]) == "string" or type(entry[1]) == "number") then
                    str = tostring(entry[1])
                else
                    str = str or ""
                end
                value = tick()
                num2 = 1
                flag3 = true
                return callback(cond4, self, ...)
            end
            local diff = startTime - (value or startTime)
            if diff > 0 then
                if num2 == 0 then
                    num = diff
                else
                    num = 0.5 * diff + 0.5 * num
                end
                num2 = num2 + 1
                if num < 0.25 then
                    num = 0.25
                end
            end
            local result = callback(cond4, self, ...)
            value = tick()
            return result
        end)
        local Me = function()
            local randomValue = math.random(1, 5)
            local tbl2 = {}
            local list3 = {7}
            tbl2[7] = true
            while #list3 < randomValue do
                local randomValue2 = math.random(1, 6)
                if not tbl2[randomValue2] then
                    tbl2[randomValue2] = true
                    table.insert(list3, randomValue2)
                end
            end
            table.sort(list3)
            local tbl3 = {}
            for i = 1, 7 do
                if tbl2[i] then
                    tbl3[i] = {}
                else
                    tbl3[i] = list2
                end
            end
            return tbl3, list3
        end
        local cond5 = function(arg1, list3, list4)
            local entry = arg1[1]
            local count = #entry
            local me = list4[math.random(1, #list4)]
            local entry2
            local entry3 = entry[count]
            if type(entry3) == "table" and type(me) == "number" then
                entry2 = entry3[me]
            else
                for i = count, 1, -1 do
                    if type(entry[i]) ~= "table" then
                        continue
                    end
                    local entry4 = entry[i]
                    if type(me) == "number" and entry4[me] ~= nil then
                        entry2 = entry4[me]
                        break
                    else
                        entry2 = entry4
                        break
                    end
                end
                if entry2 == nil then
                    entry2 = {}
                end
            end
            local tbl2 = {}
            local map22 = map2
            for _, value2 in ipairs(list3) do
                local entry4 = map22[value2]
                if entry4 and not tbl2[entry4] then
                    arg1[entry4] = entry2
                    tbl2[entry4] = true
                end
            end
            return arg1
        end
        local callback2 = function(arg1, arg2)
            local value2, ret2 = Me()
            local randomValue = math.random(1, 8)
            local list3 = {str, buffer.tostring(arg1)}
            local randomValue2 = math.random(0, 2)
            for _ = 1, randomValue2 do
                list3[#list3 + 1] = ""
            end
            while #list3 < randomValue - 1 do
                list3[#list3 + 1] = math.random(5, 100000)
            end
            list3[#list3 + 1] = value2
            local list4 = {list3, {}, nil, nil, nil, nil, nil}
            return cond5(list4, arg2, ret2)
        end
        task.spawn(function()
            pcall(function()
                getfenv().script = localScript3
                while not flag3 do
                    task.wait()
                end
                localScript3.Enabled = false
                remoteEvent.OnClientEvent:Connect(function(...)
                    value = tick()
                    local remoteEvent2 = Instance.new("RemoteEvent", nil)
                    remoteEvent2:FireServer()
                    local list3 = {...}
                    local entry = list3[1]
                    local entry2 = list3[2]
                    local entry3 = list3[3]
                    if typeof(entry) ~= "buffer" or type(entry2) ~= "number" or type(entry3) ~= "table" then
                        return
                    end
                    local result = callback2(entry, entry3)
                    task.defer(function()
                        local diff = tick() - (value or 0)
                        local diff2 = num - diff
                        if diff2 > 0 then
                            task.wait(diff2)
                        end
                        remoteEvent:FireServer(table.unpack(result, 1, 5))
                        value = tick()
                        remoteEvent2:Destroy()
                    end)
                end)
                flag = true
                connection:Disconnect()
            end)
        end)
        for _, item in ipairs(list) do
            local entry = localPlayer2[item]
            if type(entry) ~= "function" then
                continue
            end
            local cond6
            cond6 = cond(hookfunction, entry, function(self, ...)
                if self == localPlayer2 and not checkcaller() then
                    return nil
                end
                return cond6(self, ...)
            end)
        end
        pcall(function()
            for _, value2 in ipairs(getconnections(scriptContext.Error)) do
                if not value2.Function then
                    continue
                end
                if func2(value2.Function) then
                    continue
                end
                cond(hookfunction, value2.Function, function(...)
                    return nil
                end)
            end
        end)
        pcall(function()
            cond(hookfunction, scriptContext.Error.Connect, function(...)
                return nil
            end)
        end)
        while not flag do
            task.wait(0.5)
        end
        task.wait(1)
    end)
end
task.spawn(function()
    pcall(function()
        if not request then
        else
            local gameId = tostring(game.GameId)
            pcall(function()
                local tbl = {}
                tbl.Url = "https://korax.shrekxjack.workers.dev/execute"
                tbl.Method = "POST"
                local headers = {}
                headers["Content-Type"] = "application/json"
                headers["roblox-game-id"] = gameId
                local HttpService = game:GetService("HttpService")
                local tbl2 = {}
                tbl2.GameId = gameId
                local json = HttpService:JSONEncode(tbl2)
                headers["roblox-session-id"] = json
                local str = tostring(localPlayer.UserId)
                headers["roblox-user-id"] = str
                local executorName = identifyexecutor and identifyexecutor() or "Unknown"
                headers["user-agent"] = executorName
                tbl.Headers = headers
                local HttpService2 = game:GetService("HttpService")
                local tbl3 = {}
                tbl3.level = "info"
                tbl3.message = "POST https://korax.shrekxjack.workers.dev/execute"
                local json2 = HttpService2:JSONEncode(tbl3)
                tbl.Body = json2
                request(tbl)
            end)
        end
    end)
end)
local function isUnsupportedExecutor()
    if not identifyexecutor then
        return false
    end
    local ok, result = pcall(identifyexecutor)
    local cond = not ok
    if not cond then
        local typeName = type(result)
        cond = typeName ~= "string"
    end
    if cond then
        return false
    else
        local value = result:lower()
        local cond2 = value == "xeno" or value == "solara"
        return cond2
    end
end
local kick = localPlayer.Kick
local typeName = type(kick)
if typeName == "function" then
    local ok = pcall(hookfunction, kick, newcclosure(function(arg1, ...)
        local cond = arg1 == localPlayer
        if cond then
            local value = checkcaller()
            cond = not value
        end
        if cond then
            local tbl = {}
            __setlist(tbl, 1, {...})
            local entry = tbl[1.0] or ""
            local str = tostring(entry)
            if #str > 3 and #str < 200 then
                local byteValue = str:byte(1)
                local floored = math.floor(byteValue / 7)
                if floored == 15 or floored == 14 or floored == 16 then
                    local str2 = str:lower()
                    if str2:find("forced") or str2:find("detected") or str2:find("suspicious") or str2:find("unauthorized") then
                        return
                    end
                end
            end
        end
        return kick(arg1, ...)
    end))
end
task.spawn(fireRemote)
pcall(function()
    local remoteEvent = Instance.new("RemoteEvent")
    remoteEvent.Name = "ClientAlert"
    remoteEvent.Parent = localPlayer
end)
if isUnsupportedExecutor() then
    local chunk = loadstring(game:HttpGet("https://raw.githubusercontent.com/imshrak/rivals/refs/heads/main/unsupported"))
    chunk()
else
    task.spawn(function()
        local tbl = {}
        tbl.Enabled = false
        tbl.SpoofAs = "Desktop"
        tbl.RetryInterval = 1
        tbl.Notify = true
        local value = tbl
        local Players2 = game:GetService("Players")
        local StarterGui = game:GetService("StarterGui")
        local localPlayer2 = Players2.LocalPlayer
        local tbl2 = {}
        tbl2.Desktop = "MouseKeyboard"
        tbl2.Mobile = "Touch"
        tbl2.Console = "Gamepad"
        tbl2.VR = "VR"
        local tbl22 = tbl2
        local function notifyDeviceSpoof(message)
            local message2 = message
            if not value.Notify then
            else
                pcall(function()
                    local starterGui = StarterGui
                    local tbl3 = {}
                    tbl3.Title = "Device Spoof"
                    tbl3.Text = message2
                    tbl3.Duration = 4
                    starterGui:SetCore("SendNotification", tbl3)
                end)
            end
        end
        local list = {}
        local list2 = {}
        list2[1] = "getupvalues"
        list2[2] = "getupvalue"
        list2[3] = "setupvalue"
        local callback, iterState, iterKey = ipairs(list2)
        local result, ret2 = callback(iterState, iterKey)
        local result2 = result
        if result2 ~= nil then
            while true do
                local typeName2 = type(debug[ret2])
                if typeName2 ~= "function" then
                    table.insert(list, "debug." .. ret2)
                end
                local value2
                value2, ret2 = callback(iterState, result2)
                result2 = value2
                if result2 == nil then
                    break
                end
            end
        end
        if #list > 0 then
            local joined = table.concat(list, ", ")
            notifyDeviceSpoof("your executor is missing: " .. joined)
        else
            local genv3 = getgenv and getgenv() or _G
            if genv3.__DeviceSpoofCleanup then
                pcall(genv3.__DeviceSpoofCleanup)
            end
            local deviceSpoofToken = {}
            genv3.__DeviceSpoofToken = deviceSpoofToken
            local function findController(controllerName)
                local localPlayer22 = localPlayer2
                local playerScripts = localPlayer22:FindFirstChild("PlayerScripts")
                local controllers = playerScripts and playerScripts:FindFirstChild("Controllers")
                local controllers2 = controllers
                if controllers2 then
                    local controllers3 = controllers
                    controllers2 = controllers3:FindFirstChild(controllerName)
                end
                if not controllers2 then
                    return nil
                else
                    local ok, result3 = pcall(require, controllers2)
                    local value2 = ok
                    if value2 then
                        local typeName2 = type(result3)
                        value2 = typeName2 == "table"
                    end
                    if value2 then
                        value2 = result3
                    end
                    if not value2 then
                        value2 = nil
                    end
                    return value2
                end
            end
            local function hookFighterControls()
                local result3 = findController("FighterController")
                local typeName2 = type(result3)
                if typeName2 ~= "table" then
                    return nil, nil
                end
                local meta = getmetatable(result3)
                local typeName3 = type(meta)
                local value2 = typeName3 == "table" and rawget(meta, "__index") or nil
                local typeName4 = type(value2)
                local value3 = typeName4 == "table" and rawget(value2, "_ReplicateControls") or nil
                local typeName5 = type(value3)
                if typeName5 ~= "function" then
                    return nil, result3
                else
                    return value3, result3
                end
            end
            local function func()
                local value2, ret22 = hookFighterControls()
                if value2 and ret22 then
                    pcall(value2, ret22)
                end
            end
            local value2 = nil
            local function hookControlsSpoof()
                if value2 then
                    return true
                end
                local result3 = findController("ControlsController")
                local typeName2 = type(result3)
                if typeName2 ~= "table" then
                    return false
                end
                local fn = hookFighterControls()
                local typeName3 = type(fn)
                if typeName3 ~= "function" then
                    return false
                end
                local index = nil
                local callback2, iterState2, iterKey2 = pairs(debug.getupvalues(fn))
                local result4, ret22 = callback2(iterState2, iterKey2)
                local result42 = result4
                if result42 ~= nil then
                    while ret22 ~= result3 do
                        result4, ret22 = callback2(iterState2, result42)
                        result42 = result4
                        if result42 == nil then
                            if index == nil then
                                return false
                            else
                                local original
                                original = debug.getupvalue(fn, index)
                                local setupvalue
                                setupvalue = debug.setupvalue
                                local tbl3
                                tbl3 = {}
                                tbl3.__index = function(arg1, arg2)
                                    if arg2 ~= "CurrentControls" then
                                        local localPlayer22
                                        localPlayer22 = localPlayer2
                                        localPlayer22:Kick("Unexpected behavior (client misc 2)")
                                        return nil
                                    else
                                        local entry
                                        entry = tbl22[value.SpoofAs]
                                        if entry == nil then
                                            local localPlayer22
                                            localPlayer22 = localPlayer2
                                            localPlayer22:Kick("Unexpected behavior (client misc 1)")
                                        end
                                        return entry
                                    end
                                end
                                setupvalue(fn, index, setmetatable({}, tbl3))
                                local tbl4
                                tbl4 = {}
                                tbl4.fn = fn
                                tbl4.index = index
                                tbl4.original = original
                                value2 = tbl4
                                return true
                            end
                        end
                    end
                    index = result4
                end
                if index == nil then
                    return false
                else
                    local original
                    original = debug.getupvalue(fn, index)
                    local setupvalue
                    setupvalue = debug.setupvalue
                    local tbl3
                    tbl3 = {}
                    tbl3.__index = function(arg1, arg2)
                        if arg2 ~= "CurrentControls" then
                            local localPlayer22
                            localPlayer22 = localPlayer2
                            localPlayer22:Kick("Unexpected behavior (client misc 2)")
                            return nil
                        else
                            local entry
                            entry = tbl22[value.SpoofAs]
                            if entry == nil then
                                local localPlayer22
                                localPlayer22 = localPlayer2
                                localPlayer22:Kick("Unexpected behavior (client misc 1)")
                            end
                            return entry
                        end
                    end
                    setupvalue(fn, index, setmetatable({}, tbl3))
                    local tbl4
                    tbl4 = {}
                    tbl4.fn = fn
                    tbl4.index = index
                    tbl4.original = original
                    value2 = tbl4
                    return true
                end
            end
            local function func2()
                if not value2 then
                else
                    local value22 = value2
                    value2 = nil
                    pcall(debug.setupvalue, value22.fn, value22.index, value22.original)
                end
            end
            task.spawn(function()
                while genv3.__DeviceSpoofToken == deviceSpoofToken do
                    if value.Enabled and not value2 then
                        local ok, result3 = pcall(hookControlsSpoof)
                        if ok and result3 then
                            func()
                            local str = tostring(value.SpoofAs)
                            notifyDeviceSpoof("reporting as " .. str)
                        end
                    elseif not value.Enabled and value2 then
                        func2()
                        func()
                    end
                    task.wait(value.RetryInterval)
                end
            end)
            genv3.__DeviceSpoofCleanup = function()
                genv3.__DeviceSpoofToken = nil
                if value2 then
                    func2()
                    pcall(func)
                end
                genv3.__DeviceSpoofCleanup = nil
            end
            local spoofAs = value.SpoofAs
            task.spawn(function()
                while genv3.__DeviceSpoofToken == deviceSpoofToken do
                    local genv4 = getgenv()
                    if genv4.Config then
                        local genv5 = getgenv()
                        value.Enabled = genv5.Config.DeviceSpoof
                        local genv6 = getgenv()
                        local spoofAs2 = genv6.Config.SpoofAs
                        if spoofAs2 ~= spoofAs then
                            local value3 = value
                            value3.SpoofAs = spoofAs2
                            spoofAs = spoofAs2
                            if value3.Enabled and value2 then
                                func()
                                local str = tostring(value.SpoofAs)
                                notifyDeviceSpoof("reporting as " .. str)
                            end
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    end)
    local genv3 = getgenv()
    if not genv3.Config then
        local genv4 = getgenv()
        local config = {}
        config.HitPart = "Random"
        config.FOVRadius = 150
        config.ShowFOV = false
        config.HighlightEnabled = false
        config.HitChance = 67
        config.AimbotSmoothness = 60
        config.DistanceEnabled = false
        config.UnlockSkins = false
        config.UnlockWraps = false
        config.UnlockCharms = false
        config.WallCheck = true
        config.TeamCheck = true
        config.OnlyScoped = false
        config.MaxDistance = 500
        config.NoBulletSpread = false
        config.RapidFire = false
        config.UnlockEmotes = false
        config.NameSpoof = false
        config.SpoofedName = "Andy"
        config.LevelSpoof = false
        config.SpoofedLevel = 996
        config.WinstreakSpoof = false
        config.SpoofedWinstreak = 56
        config.NoScopeOverlay = false
        config.NoScopeReticle = false
        config.NoGunTracers = false
        config.NoMuzzleFlash = false
        config.NoHitmarker = false
        config.NoFlashbang = false
        config.NoBurnEffect = false
        config.NoVignette = false
        config.DeviceSpoof = false
        config.SpoofAs = "Desktop"
        config.NoShootAnim = false
        config.NoSprintAnim = false
        config.NoEquipAnim = false
        config.NoReloadAnim = false
        config.NoMotion = false
        config.NoCameraShake = false
        config.CustomFOV = false
        config.CameraFOVValue = 80
        config.ThirdPerson = false
        config.StretchedRes = false
        config.StretchedX = 1
        config.StretchedY = 1
        config.WalkSpeed = false
        config.WalkSpeedMultiplier = 2
        config.SlidingSpeed = false
        config.SlidingMultiplier = 10
        config.JumpPower = false
        config.JumpPowerMultiplier = 2
        config.Flight = false
        config.FlightSpeed = 100
        config.Noclip = false
        config.AutoStrafe = false
        config.AutoStrafeSpeed = 50
        config.InfDoubleJumps = false
        config.LongJump = false
        config.LongJumpForce = 60
        config.LongJumpUpVelocity = 20
        config.LongJumpOffset = 8
        config.ESPEnabled = false
        config.ESPBox = false
        config.ESPNames = false
        config.ESPHealthBar = false
        config.ESPHealthText = false
        config.ESPDistance = false
        config.ESPLookDirection = false
        config.ESPShowTeammates = false
        config.ESPSkeleton = false
        config.ESPMaxDistance = 500
        local eSPVisibleColor = {}
        eSPVisibleColor[1] = 0
        eSPVisibleColor[2] = 255
        eSPVisibleColor[3] = 38
        config.ESPVisibleColor = eSPVisibleColor
        local eSPHiddenColor = {}
        eSPHiddenColor[1] = 255
        eSPHiddenColor[2] = 0
        eSPHiddenColor[3] = 0
        config.ESPHiddenColor = eSPHiddenColor
        local eSPTeammateColor = {}
        eSPTeammateColor[1] = 0
        eSPTeammateColor[2] = 132
        eSPTeammateColor[3] = 255
        config.ESPTeammateColor = eSPTeammateColor
        local eSPTextColor = {}
        eSPTextColor[1] = 0
        eSPTextColor[2] = 0
        eSPTextColor[3] = 0
        config.ESPTextColor = eSPTextColor
        local eSPOutlineColor = {}
        eSPOutlineColor[1] = 0
        eSPOutlineColor[2] = 0
        eSPOutlineColor[3] = 0
        config.ESPOutlineColor = eSPOutlineColor
        config.ESPTextSize = 13
        config.ThrowablesESPEnabled = false
        config.ThrowablesMaxDistance = 500
        config.ThrowablesTextSize = 12
        genv4.Config = config
    end
    local movement = {}
    movement.Character = nil
    movement.Humanoid = nil
    movement.RootPart = nil
    movement.MechanicsController = nil
    movement.PlayerModule = nil
    movement.WalkSpeedHookLoaded = false
    movement.WalkSpeedHookGetter = nil
    movement.WalkSpeedHookUpvalueIndex = nil
    movement.WalkSpeedHookOldUpvalue = nil
    movement.WalkMultiplierEnabled = false
    movement.WalkMultiplier = 1
    movement.SlidingMultiplierEnabled = false
    movement.SlidingMultiplier = 1
    movement.JumpPowerHookLoaded = false
    movement.JumpPowerHookDestroyed = false
    movement.JumpPowerEnabled = false
    movement.JumpPowerMultiplier = 1
    movement.Flight = nil
    movement.NoclipEnabled = false
    movement.NoclipConnections = nil
    movement.NoclipCharacter = nil
    movement.CollidableParts = {}
    movement.LongJumpPressed = false
    movement.OriginalItemInfo = {}
    movement.InfoModifierFighter = nil
    movement.InfoModifierItemAdded = nil
    movement.InfoModifierItemRemoved = nil
    movement._cachedFighterController = nil
    local movementModule = movement
    movementModule.ClearNoclipCharacter = function()
        if movementModule.NoclipConnections then
            for index, noclipConnection in ipairs(movementModule.NoclipConnections) do
                noclipConnection:Disconnect()
            end
        end
        local movementModule2 = movementModule
        movementModule2.NoclipConnections = nil
        movementModule2.NoclipCharacter = nil
        table.clear(movementModule.CollidableParts)
    end
    movementModule.DestroyFlight = function()
        local movementModule2 = movementModule
        local flight = movementModule2.Flight
        movementModule2.Flight = nil
        if flight then
            pcall(function()
                local flight2, velocity
                flight2 = flight
                velocity = flight2.Velocity
                flight2, velocity = velocity, velocity.Destroy
                velocity(flight2)
            end)
            pcall(function()
                local attachment, flight2
                flight2 = flight
                attachment = flight2.Attachment
                attachment, flight2 = attachment.Destroy, attachment
                attachment(flight2)
            end)
        end
    end
    movementModule.ResolveCharacter = function()
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        if character ~= movementModule.Character or humanoid ~= movementModule.Humanoid or humanoidRootPart ~= movementModule.RootPart then
            local movementModule2 = movementModule
            movementModule2.ClearNoclipCharacter()
            movementModule2.DestroyFlight()
            movementModule2.Character = character
            movementModule2.Humanoid = humanoid
            movementModule2.RootPart = humanoidRootPart
            movementModule2.LongJumpPressed = false
        end
        return character, humanoid, humanoidRootPart
    end
    movementModule.ResolveMechanicsController = function()
        if movementModule.MechanicsController then
            return movementModule.MechanicsController
        else
            local localPlayer2 = localPlayer
            local playerScripts = localPlayer2:FindFirstChild("PlayerScripts")
            local controllers = playerScripts and playerScripts:FindFirstChild("Controllers")
            local mechanicsController = controllers and controllers:FindFirstChild("MechanicsController") or playerScripts and playerScripts:FindFirstChild("MechanicsController")
            if mechanicsController then
                local ok, result = pcall(require, mechanicsController)
                local movementModule2 = movementModule
                local mechanicsController2 = ok and type(result) == "table" and result or nil
                movementModule2.MechanicsController = mechanicsController2
            end
            return movementModule.MechanicsController
        end
    end
    movementModule.ResolveControlsMoveVector = function()
        if movementModule.PlayerModule == nil then
            local localPlayer2 = localPlayer
            local playerScripts = localPlayer2:FindFirstChild("PlayerScripts")
            local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
            if playerModule then
                local ok, result = pcall(require, playerModule)
                if ok and type(result) == "table" and type(result.GetControls) == "function" then
                    movementModule.PlayerModule = result
                end
            end
        end
        local playerModule = movementModule.PlayerModule
        if playerModule then
            local ok, result = pcall(function()
                local playerModule2, value
                playerModule2 = playerModule
                playerModule2, value = playerModule2.GetControls, playerModule2
                playerModule2 = playerModule2(value)
                value, playerModule2 = playerModule2, playerModule2.GetMoveVector
                playerModule2 = {playerModule2(value)}
                return unpack(playerModule2)
            end)
            if ok and typeof(result) == "Vector3" then
                return result
            end
        end
        return Vector3.zero
    end
    movementModule.FlattenDirection = function(vec)
        local vec3 = Vector3.new(vec.X, 0, vec.Z)
        local unit = vec3.Magnitude > 0 and vec3.Unit or Vector3.zero
        return unit
    end
    movementModule.FlightMoveDirection = function()
        local userInputService = UserInputService
        if userInputService:GetFocusedTextBox() then
            return Vector3.zero
        else
            local zero = Vector3.zero
            local cFrame = workspace.CurrentCamera.CFrame
            if UserInputService.KeyboardEnabled then
                local lookVector = cFrame.LookVector
                local vec3 = Vector3.new(lookVector.X, 0, lookVector.Z)
                if vec3.Magnitude > 0 then
                    vec3 = vec3.Unit
                end
                local userInputService2 = UserInputService
                if userInputService2:IsKeyDown(Enum.KeyCode.W) then
                    zero = zero + vec3
                end
                local userInputService3 = UserInputService
                if userInputService3:IsKeyDown(Enum.KeyCode.A) then
                    zero = zero - cFrame.RightVector
                end
                local userInputService4 = UserInputService
                if userInputService4:IsKeyDown(Enum.KeyCode.S) then
                    zero = zero - vec3
                end
                local userInputService5 = UserInputService
                if userInputService5:IsKeyDown(Enum.KeyCode.D) then
                    zero = zero + cFrame.RightVector
                end
                local userInputService6 = UserInputService
                if userInputService6:IsKeyDown(Enum.KeyCode.Space) then
                    zero = zero + Vector3.new(0, 1, 0)
                end
                local userInputService7 = UserInputService
                local isKeyDown = userInputService7:IsKeyDown(Enum.KeyCode.LeftControl)
                if not isKeyDown then
                    local userInputService8 = UserInputService
                    isKeyDown = userInputService8:IsKeyDown(Enum.KeyCode.LeftShift)
                end
                if isKeyDown then
                    zero = zero - Vector3.new(0, 1, 0)
                end
            else
                local vec = movementModule.ResolveControlsMoveVector()
                if vec.Magnitude > 0 then
                    zero = zero + cFrame.LookVector * -vec.Z + cFrame.RightVector * vec.X
                end
            end
            return zero
        end
    end
    movementModule.StrafeMoveDirection = function()
        local userInputService = UserInputService
        if userInputService:GetFocusedTextBox() then
            return Vector3.zero
        else
            local zero = Vector3.zero
            local cFrame = workspace.CurrentCamera.CFrame
            local flattenDirection = movementModule.FlattenDirection(cFrame.LookVector)
            local flattenDirection2 = movementModule.FlattenDirection(cFrame.RightVector)
            if UserInputService.KeyboardEnabled then
                local userInputService2 = UserInputService
                if userInputService2:IsKeyDown(Enum.KeyCode.W) then
                    zero = zero + flattenDirection
                end
                local userInputService3 = UserInputService
                if userInputService3:IsKeyDown(Enum.KeyCode.S) then
                    zero = zero - flattenDirection
                end
                local userInputService4 = UserInputService
                if userInputService4:IsKeyDown(Enum.KeyCode.D) then
                    zero = zero + flattenDirection2
                end
                local userInputService5 = UserInputService
                if userInputService5:IsKeyDown(Enum.KeyCode.A) then
                    zero = zero - flattenDirection2
                end
            else
                local vec = movementModule.ResolveControlsMoveVector()
                if vec.Magnitude > 0 then
                    zero = zero + flattenDirection * -vec.Z + flattenDirection2 * vec.X
                end
            end
            if zero.Magnitude > 0 then
                zero = zero.Unit
            end
            return zero
        end
    end
    movementModule.ReplaceJumpPowerConstants = function(arg1)
        local value = arg1
        local movementModule2 = movementModule
        local callback, iterState, iterKey = pairs(debug.getupvalues(value))
        local result, ret2 = callback(iterState, iterKey)
        local result2 = result
        if result2 ~= nil then
            while true do
                local typeName2 = type(ret2)
                if typeName2 == "table" then
                    local meta = getmetatable(ret2)
                    local typeName3 = type(meta)
                    local value2 = typeName3 == "table" and rawget(meta, "__index") or nil
                    local ret22
                    ret22 = nil
                    local typeName4 = type(value2)
                    if typeName4 == "function" then
                        local ok, result3 = pcall(function()
                            return ret2["meow\000d67"]
                        end)
                        ret22 = ok and result3 or nil
                    else
                        local value3 = rawget(ret2, "BASE_JUMPPOWER")
                        if value3 ~= nil then
                            ret22 = ret2
                        end
                    end
                    if ret22 ~= nil then
                        break
                    end
                end
                result, ret2 = callback(iterState, result2)
                result2 = result
                if result2 == nil then
                    return
                end
            end
            local result3 = result
            local setupvalue = debug.setupvalue
            local tbl = {}
            tbl.__index = function(arg12, arg2)
                if arg2 == "meow\000d67" then
                    return v1_196
                end
                if movementModule2.JumpPowerHookDestroyed then
                    local value2 = v1_196
                    debug.setupvalue(value, result3, value2)
                    return rawget(value2, arg2)
                end
                if arg2 ~= "BASE_JUMPPOWER" then
                    return rawget(v1_196, arg2)
                else
                    local value2 = rawget(v1_196, "BASE_JUMPPOWER")
                    local jumpPowerMultiplier = movementModule2.JumpPowerEnabled and movementModule2.JumpPowerMultiplier or 1
                    return value2 * jumpPowerMultiplier
                end
            end
            setupvalue(value, result3, setmetatable({}, tbl))
        end
    end
    movementModule.AttemptLoadJumpPowerHook = function()
        if movementModule.JumpPowerHookLoaded then
            return true
        end
        local typeName2 = type(debug.getupvalues)
        local cond = typeName2 ~= "function"
        if not cond then
            local typeName3 = type(debug.setupvalue)
            cond = typeName3 ~= "function"
        end
        if not cond then
            local typeName3 = type(debug.getconstants)
            cond = typeName3 ~= "function"
        end
        if not cond then
            local typeName3 = type(debug.getprotos)
            cond = typeName3 ~= "function"
        end
        if not cond then
            local typeName3 = type(debug.getproto)
            cond = typeName3 ~= "function"
        end
        if cond then
            return false
        end
        local value = movementModule.ResolveMechanicsController()
        local typeName3 = type(value)
        if typeName3 ~= "table" then
            return false
        end
        local meta = getmetatable(value)
        local typeName4 = type(meta)
        local value2 = typeName4 == "table" and rawget(meta, "__index") or nil
        local typeName5 = type(value2)
        local value3 = typeName5 == "table" and rawget(value2, "_HookFighter") or nil
        local typeName6 = type(value3)
        if typeName6 ~= "function" then
            return false
        end
        local value4 = rawget(value, "LocalFighter")
        if value4 == nil then
            return false
        else
            movementModule.ReplaceJumpPowerConstants(value3)
            local value5 = rawget(value4, "EntityAdded")
            local typeName7 = type(value5)
            local value6 = typeName7 == "table" and rawget(value5, "_handlerListHead") or nil
            local value7 = nil
            while true do
                local typeName8 = type(value6)
                if typeName8 == "table" and value7 == nil then
                    local value8 = rawget(value6, "_fn")
                    local typeName9 = type(value8)
                    if typeName9 == "function" then
                        local callback, iterState, iterKey = pairs(debug.getconstants(value8))
                        local result, ret2 = callback(iterState, iterKey)
                        local result2 = result
                        if result2 ~= nil then
                            while ret2 ~= "CustomGravity" do
                                local value9
                                value9, ret2 = callback(iterState, result2)
                                result2 = value9
                                if result2 == nil then
                                    local value10
                                    value10 = rawget(value6, "_next")
                                    value6 = value10
                                    goto continue_p104
                                end
                            end
                            value7 = value8
                        end
                    end
                    local value9
                    value9 = rawget(value6, "_next")
                    value6 = value9
                    continue
                else
                    break
                end
                ::continue_p104::
            end
            if value7 ~= nil then
                movementModule.ReplaceJumpPowerConstants(value7)
                local callback, iterState, iterKey = pairs(debug.getprotos(value7))
                local result = callback(iterState, iterKey)
                local result2 = result
                if result2 ~= nil then
                    while true do
                        local result3 = debug.getproto(value7, result, true)
                        local typeName8 = type(result3)
                        local entry = typeName8 == "table" and result3[1.0] or nil
                        if entry ~= nil then
                            movementModule.ReplaceJumpPowerConstants(entry)
                        end
                        result = callback(iterState, result2)
                        result2 = result
                        if result2 == nil then
                            break
                        end
                    end
                end
            end
            local movementModule2 = movementModule
            movementModule2.JumpPowerHookDestroyed = false
            movementModule2.JumpPowerHookLoaded = true
            return true
        end
    end
    movementModule.AttemptLoadWalkSpeedHook = function()
        if movementModule.WalkSpeedHookLoaded then
            return true
        end
        local typeName2 = type(debug.getupvalues)
        local cond = typeName2 ~= "function"
        if not cond then
            local typeName3 = type(debug.setupvalue)
            cond = typeName3 ~= "function"
        end
        if cond then
            return false
        end
        local value = movementModule.ResolveMechanicsController()
        local typeName3 = type(value)
        if typeName3 ~= "table" then
            return false
        end
        local meta = getmetatable(value)
        local typeName4 = type(meta)
        local value2 = typeName4 == "table" and rawget(meta, "__index") or nil
        local typeName5 = type(value2)
        local walkSpeedHookGetter = typeName5 == "table" and rawget(value2, "_GetWalkSpeed") or nil
        local typeName6 = type(walkSpeedHookGetter)
        if typeName6 ~= "function" then
            return false
        end
        local walkSpeedHookUpvalueIndex = nil
        local walkSpeedHookOldUpvalue = nil
        local callback, iterState, iterKey = pairs(debug.getupvalues(walkSpeedHookGetter))
        local result, ret2 = callback(iterState, iterKey)
        local result2 = result
        if result2 ~= nil then
            while true do
                local typeName7 = type(ret2)
                local cond2 = typeName7 == "table"
                if cond2 then
                    local value3 = rawget(ret2, "BASE_WALKSPEED")
                    cond2 = value3 ~= nil
                end
                if cond2 then
                    break
                end
                result, ret2 = callback(iterState, result2)
                result2 = result
                if result2 == nil then
                    if walkSpeedHookUpvalueIndex == nil then
                        return false
                    else
                        local movementModule2
                        movementModule2 = movementModule
                        movementModule2.WalkSpeedHookGetter = walkSpeedHookGetter
                        movementModule2.WalkSpeedHookUpvalueIndex = walkSpeedHookUpvalueIndex
                        movementModule2.WalkSpeedHookOldUpvalue = walkSpeedHookOldUpvalue
                        local setupvalue
                        setupvalue = debug.setupvalue
                        local tbl
                        tbl = {}
                        tbl.__index = function(arg1, arg2)
                            if arg2 ~= "BASE_WALKSPEED" then
                                local localPlayer2
                                localPlayer2 = localPlayer
                                localPlayer2:Kick("Unexpected behavior (client physics 1)")
                                return nil
                            end
                            local value3
                            value3 = rawget(walkSpeedHookOldUpvalue, "BASE_WALKSPEED")
                            local slidingMultiplierEnabled
                            slidingMultiplierEnabled = movementModule.SlidingMultiplierEnabled
                            if slidingMultiplierEnabled then
                                local result3
                                result3 = debug.info(3, "n")
                                slidingMultiplierEnabled = result3 == "Slide"
                            end
                            if slidingMultiplierEnabled then
                                return value3 * movementModule.SlidingMultiplier
                            end
                            if movementModule.WalkMultiplierEnabled then
                                return value3 * movementModule.WalkMultiplier
                            else
                                return value3
                            end
                        end
                        setupvalue(walkSpeedHookGetter, walkSpeedHookUpvalueIndex, setmetatable({}, tbl))
                        movementModule.WalkSpeedHookLoaded = true
                        return true
                    end
                end
            end
            walkSpeedHookUpvalueIndex = result
            walkSpeedHookOldUpvalue = ret2
        end
        if walkSpeedHookUpvalueIndex == nil then
            return false
        else
            local movementModule2
            movementModule2 = movementModule
            movementModule2.WalkSpeedHookGetter = walkSpeedHookGetter
            movementModule2.WalkSpeedHookUpvalueIndex = walkSpeedHookUpvalueIndex
            movementModule2.WalkSpeedHookOldUpvalue = walkSpeedHookOldUpvalue
            local setupvalue
            setupvalue = debug.setupvalue
            local tbl
            tbl = {}
            tbl.__index = function(arg1, arg2)
                if arg2 ~= "BASE_WALKSPEED" then
                    local localPlayer2
                    localPlayer2 = localPlayer
                    localPlayer2:Kick("Unexpected behavior (client physics 1)")
                    return nil
                end
                local value3
                value3 = rawget(walkSpeedHookOldUpvalue, "BASE_WALKSPEED")
                local slidingMultiplierEnabled
                slidingMultiplierEnabled = movementModule.SlidingMultiplierEnabled
                if slidingMultiplierEnabled then
                    local result3
                    result3 = debug.info(3, "n")
                    slidingMultiplierEnabled = result3 == "Slide"
                end
                if slidingMultiplierEnabled then
                    return value3 * movementModule.SlidingMultiplier
                end
                if movementModule.WalkMultiplierEnabled then
                    return value3 * movementModule.WalkMultiplier
                else
                    return value3
                end
            end
            setupvalue(walkSpeedHookGetter, walkSpeedHookUpvalueIndex, setmetatable({}, tbl))
            movementModule.WalkSpeedHookLoaded = true
            return true
        end
    end
    movementModule.UpdateFlight = function(deltaTime)
        local rootPart = movementModule.RootPart
        if not deltaTime or not rootPart or rootPart.Parent == nil or not movementModule.Humanoid or movementModule.Humanoid.Health <= 0 then
            movementModule.DestroyFlight()
            return
        end
        local vec = movementModule.FlightMoveDirection()
        if vec.Magnitude > 0 then
            vec = vec.Unit
        end
        local value = getgenv().Config.FlightSpeed or 100
        local vectorVelocity = vec * value
        local flight = movementModule.Flight
        if flight and flight.RootPart ~= rootPart then
            movementModule.DestroyFlight()
            flight = nil
        end
        if flight then
            flight.Velocity.VectorVelocity = vectorVelocity
        else
            local attachment = Instance.new("Attachment")
            attachment.Parent = rootPart
            local linearVelocity = Instance.new("LinearVelocity")
            linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
            linearVelocity.MaxForce = math.huge
            linearVelocity.VectorVelocity = vectorVelocity
            linearVelocity.Attachment0 = attachment
            linearVelocity.Parent = rootPart
            local movementModule2 = movementModule
            local flight2 = {}
            flight2.RootPart = rootPart
            flight2.Attachment = attachment
            flight2.Velocity = linearVelocity
            movementModule2.Flight = flight2
        end
    end
    movementModule.BlankFlightVelocity = function()
        if movementModule.Flight and movementModule.RootPart and movementModule.RootPart.Parent then
            movementModule.RootPart.AssemblyLinearVelocity = Vector3.zero
        end
    end
    movementModule.BindNoclipCharacter = function(list)
        local movementModule2 = movementModule
        movementModule2.ClearNoclipCharacter()
        movementModule2.NoclipCharacter = list
        for index, descendant in ipairs(list:GetDescendants()) do
            if descendant:IsA("BasePart") and descendant.CanCollide then
                movementModule.CollidableParts[descendant] = true
            end
        end
        local descendantAdded = list.DescendantAdded
        local noclipConnections = {}
        local movementModule3 = movementModule
        local connection = descendantAdded:Connect(function(part)
            if part:IsA("BasePart") and part.CanCollide then
                movementModule.CollidableParts[part] = true
            end
        end)
        local descendantRemoving = list.DescendantRemoving
        local map = {
            descendantRemoving:Connect(function(instance)
                if instance:IsA("BasePart") then
                    movementModule.CollidableParts[instance] = nil
                end
            end),
        }
        noclipConnections[1] = connection
        __setlist(noclipConnections, 2, unpack(map))
        movementModule3.NoclipConnections = noclipConnections
    end
    movementModule.SetNoclipEnabled = function(enabled)
        if movementModule.NoclipEnabled and not enabled then
            for key in pairs(movementModule.CollidableParts) do
                key.CanCollide = true
            end
        end
        movementModule.NoclipEnabled = enabled == true
    end
    movementModule.UpdateNoclip = function(deltaTime)
        local character = movementModule.Character
        local cond = character ~= nil and movementModule.Humanoid ~= nil and movementModule.Humanoid.Health > 0
        if not cond then
            movementModule.ClearNoclipCharacter()
        elseif movementModule.NoclipCharacter ~= character then
            movementModule.BindNoclipCharacter(character)
        end
        local setNoclipEnabled = movementModule.SetNoclipEnabled
        local value = deltaTime == true and cond
        setNoclipEnabled(value)
        if not movementModule.NoclipEnabled then
        else
            for key in pairs(movementModule.CollidableParts) do
                key.CanCollide = false
            end
        end
    end
    movementModule.UpdateAutoStrafe = function(deltaTime, arg2)
        local rootPart = movementModule.RootPart
        local cond = not arg2 or not rootPart or not movementModule.Humanoid or movementModule.Humanoid.Health <= 0
        if not cond then
            local userInputService = UserInputService
            cond = not userInputService:IsKeyDown(Enum.KeyCode.Space)
        end
        if cond then
        else
            local value = getgenv().Config.AutoStrafeSpeed or 50
            rootPart.CFrame = rootPart.CFrame + movementModule.StrafeMoveDirection() * (value / 100) * deltaTime * 60
            rootPart.AssemblyLinearVelocity = rootPart.AssemblyLinearVelocity * Vector3.new(0, 1, 0)
        end
    end
    movementModule.UpdateWalkSpeed = function(deltaTime)
        local movementModule2 = movementModule
        local walkMultiplier = getgenv().Config.WalkSpeedMultiplier or 2
        movementModule2.WalkMultiplier = walkMultiplier
        local movementModule3 = movementModule
        movementModule3.WalkMultiplierEnabled = deltaTime == true
        movementModule3.AttemptLoadWalkSpeedHook()
    end
    movementModule.UpdateSliding = function(deltaTime)
        local movementModule2 = movementModule
        local slidingMultiplier = getgenv().Config.SlidingMultiplier or 10
        movementModule2.SlidingMultiplier = slidingMultiplier
        local movementModule3 = movementModule
        movementModule3.SlidingMultiplierEnabled = deltaTime == true
        movementModule3.AttemptLoadWalkSpeedHook()
    end
    movementModule.UpdateJumpPower = function(deltaTime)
        local movementModule2 = movementModule
        local jumpPowerMultiplier = getgenv().Config.JumpPowerMultiplier or 2
        movementModule2.JumpPowerMultiplier = jumpPowerMultiplier
        local movementModule3 = movementModule
        movementModule3.JumpPowerEnabled = deltaTime == true
        movementModule3.AttemptLoadJumpPowerHook()
    end
    movementModule.LaunchLongJump = function()
        local fighterController = VisualModules.FighterController
        if fighterController then
            local fighterController2 = VisualModules.FighterController
            fighterController = fighterController2:GetFighter(localPlayer)
        end
        local typeName2 = type(fighterController)
        local value = typeName2 == "table" and rawget(fighterController, "Entity") or nil
        local value2 = not value and fighterController
        if value2 then
            local typeName3 = type(fighterController.GetEntity)
            value2 = typeName3 == "function"
        end
        if value2 then
            local ok, result = pcall(fighterController.GetEntity, fighterController)
            value = ok and result or nil
        end
        local rootPart = movementModule.RootPart
        local currentCamera = workspace.CurrentCamera
        local typeName3 = type(value)
        if typeName3 ~= "table" or not rootPart or not currentCamera or not movementModule.Humanoid or movementModule.Humanoid.Health <= 0 then
            return false
        end
        local lookVector = currentCamera.CFrame.LookVector
        local vec3 = Vector3.new(lookVector.X, 0, lookVector.Z)
        if vec3.Magnitude < 0.001 then
            local lookVector2 = rootPart.CFrame.LookVector
            vec3 = Vector3.new(lookVector2.X, 0, lookVector2.Z)
        end
        local unit = vec3.Unit
        local genv4 = getgenv()
        local longJumpMode = genv4.Config.LongJumpMode or "Under Feet"
        if longJumpMode == "Under Feet" then
            local genv5 = getgenv()
            local longJumpOffset = genv5.Config.LongJumpOffset or 8
            local vec32 = Vector3.new(0, 4, 0)
            unit = (unit * longJumpOffset + vec32).Unit
        end
        local genv5 = getgenv()
        local longJumpForce = genv5.Config.LongJumpForce or 60
        local genv6 = getgenv()
        local longJumpUpVelocity = genv6.Config.LongJumpUpVelocity or 20
        local vec32 = Vector3.new(0, longJumpUpVelocity, 0)
        local sum = unit * longJumpForce + vec32
        local typeName4 = type(value.AirborneCancel)
        local cond = typeName4 ~= "function"
        if not cond then
            local typeName5 = type(value.AirborneTrigger)
            cond = typeName5 ~= "function"
        end
        if cond then
            return false
        else
            pcall(value.AirborneCancel, value)
            local ok = pcall(value.AirborneTrigger, value, sum, 4)
            return ok
        end
    end
    movementModule.UpdateLongJump = function(deltaTime)
        if deltaTime and not movementModule.LongJumpPressed then
            movementModule.LaunchLongJump()
        end
        movementModule.LongJumpPressed = deltaTime
    end
    movementModule.StoreOriginalItemInfo = function(arg1)
        if type(arg1) ~= "table" or movementModule.OriginalItemInfo[arg1] ~= nil then
            return
        end
        local info = arg1.Info
        if type(info) ~= "table" then
        else
            local originalItemInfo = movementModule.OriginalItemInfo
            local tbl = {}
            tbl.Info = info
            tbl.HasMaxDoubleJumps = rawget(info, "MaxDoubleJumps") ~= nil
            tbl.MaxDoubleJumps = rawget(info, "MaxDoubleJumps")
            originalItemInfo[arg1] = tbl
        end
    end
    movementModule.ApplyItemModifiers = function(arg1)
        movementModule.StoreOriginalItemInfo(arg1)
        local entry = movementModule.OriginalItemInfo[arg1]
        local info = entry and entry.Info or nil
        if type(info) ~= "table" then
        elseif getgenv().Config.InfDoubleJumps then
            rawset(info, "MaxDoubleJumps", 676767)
        elseif entry.HasMaxDoubleJumps then
            rawset(info, "MaxDoubleJumps", entry.MaxDoubleJumps)
        else
            rawset(info, "MaxDoubleJumps", nil)
        end
    end
    movementModule.RestoreItemModifiers = function(arg1)
        local entry = movementModule.OriginalItemInfo[arg1]
        local info = entry and entry.Info or nil
        if type(info) ~= "table" then
        else
            if entry.HasMaxDoubleJumps then
                rawset(info, "MaxDoubleJumps", entry.MaxDoubleJumps)
            else
                rawset(info, "MaxDoubleJumps", nil)
            end
            movementModule.OriginalItemInfo[arg1] = nil
        end
    end
    movementModule.RestoreAllItemModifiers = function()
        for key in pairs(movementModule.OriginalItemInfo) do
            movementModule.RestoreItemModifiers(key)
        end
        movementModule.OriginalItemInfo = {}
    end
    movementModule.DisconnectItemSignals = function()
        if movementModule.InfoModifierItemAdded then
            local infoModifierItemAdded = movementModule.InfoModifierItemAdded
            infoModifierItemAdded:Disconnect()
            movementModule.InfoModifierItemAdded = nil
        end
        if movementModule.InfoModifierItemRemoved then
            local infoModifierItemRemoved = movementModule.InfoModifierItemRemoved
            infoModifierItemRemoved:Disconnect()
            movementModule.InfoModifierItemRemoved = nil
        end
        movementModule.InfoModifierFighter = nil
    end
    movementModule.ResolveLocalFighter = function()
        if movementModule._cachedFighterController == nil then
            movementModule._cachedFighterController = false
            pcall(function()
                local localPlayer2 = localPlayer
                local playerScripts = localPlayer2:WaitForChild("PlayerScripts")
                local controllers = playerScripts:WaitForChild("Controllers")
                local fighterController = controllers:FindFirstChild("FighterController")
                if fighterController then
                    local ok, result = pcall(require, fighterController)
                    if ok and type(result) == "table" then
                        movementModule._cachedFighterController = result
                    end
                end
            end)
        end
        local _cachedFighterController = movementModule._cachedFighterController
        if not _cachedFighterController then
            return nil
        end
        if _cachedFighterController.LocalFighter then
            return _cachedFighterController.LocalFighter
        end
        if type(_cachedFighterController.GetFighter) ~= "function" then
            return nil
        end
        local ok, result = pcall(_cachedFighterController.GetFighter, _cachedFighterController, localPlayer)
        if ok and result then
            return result
        else
            if localPlayer.Character then
                local ok2, result2 = pcall(_cachedFighterController.GetFighter, _cachedFighterController, localPlayer.Character)
                if ok2 and result2 then
                    return result2
                end
            end
            return nil
        end
    end
    movementModule.RefreshInfDoubleJumps = function()
        local movementModule2 = movementModule
        local infoModifierFighter = movementModule2.ResolveLocalFighter()
        if infoModifierFighter ~= movementModule2.InfoModifierFighter then
            local movementModule3 = movementModule
            movementModule3.RestoreAllItemModifiers()
            movementModule3.DisconnectItemSignals()
            movementModule3.InfoModifierFighter = infoModifierFighter
            if infoModifierFighter then
                if infoModifierFighter.ItemAdded and type(infoModifierFighter.ItemAdded.Connect) == "function" then
                    local itemAdded = infoModifierFighter.ItemAdded
                    movementModule.InfoModifierItemAdded = itemAdded:Connect(function(arg1)
                        local movementModule4, callback
                        movementModule4 = movementModule
                        callback, movementModule4 = movementModule4.ApplyItemModifiers, arg1
                        callback(movementModule4)
                    end)
                end
                if infoModifierFighter.ItemRemoved and type(infoModifierFighter.ItemRemoved.Connect) == "function" then
                    local itemRemoved = infoModifierFighter.ItemRemoved
                    movementModule.InfoModifierItemRemoved = itemRemoved:Connect(function(arg1)
                        local movementModule4, callback
                        movementModule4 = movementModule
                        movementModule4, callback = arg1, movementModule4.RestoreItemModifiers
                        callback(movementModule4)
                    end)
                end
            end
        end
        if not infoModifierFighter or type(infoModifierFighter.Items) ~= "table" then
        else
            for key, item in pairs(infoModifierFighter.Items) do
                movementModule.ApplyItemModifiers(item)
            end
        end
    end
    movementModule.UpdateInfDoubleJumps = function()
        if getgenv().Config.InfDoubleJumps then
            movementModule.RefreshInfDoubleJumps()
        else
            local movementModule2 = movementModule
            movementModule2.RestoreAllItemModifiers()
            movementModule2.DisconnectItemSignals()
        end
    end
    movementModule.Update = function(deltaTime)
        local humanoid = getgenv().Config or {}
        if not (humanoid.WalkSpeed or humanoid.SlidingSpeed or humanoid.JumpPower or humanoid.AutoStrafe or humanoid.Flight or humanoid.Noclip or humanoid.LongJump or humanoid.InfDoubleJumps) then
            if not movementModule.WasActive then
                return
            end
            movementModule.WasActive = false
        else
            movementModule.WasActive = true
        end
        local movementModule2 = movementModule
        movementModule2.ResolveCharacter()
        movementModule2.UpdateWalkSpeed(humanoid.WalkSpeed)
        movementModule.UpdateSliding(humanoid.SlidingSpeed)
        movementModule.UpdateJumpPower(humanoid.JumpPower)
        movementModule.UpdateAutoStrafe(deltaTime, humanoid.AutoStrafe)
        movementModule.UpdateFlight(humanoid.Flight)
        movementModule.UpdateNoclip(humanoid.Noclip)
        movementModule.UpdateLongJump(humanoid.LongJump)
        movementModule.UpdateInfDoubleJumps()
    end
    local esp = {}
    esp.Entries = {}
    local tbl = {}
    tbl.__mode = "k"
    local visibilityCache = setmetatable({}, tbl)
    esp.VisibilityCache = visibilityCache
    local tbl2 = {}
    tbl2.__mode = "k"
    local cornerCache = setmetatable({}, tbl2)
    esp.CornerCache = cornerCache
    local raycastParams = RaycastParams.new()
    esp.RayParams = raycastParams
    esp.Token = {}
    esp._FrameOutlineColor = nil
    esp._FrameTextColor = nil
    esp._OutlineScale1 = 1
    esp._OutlineScale15 = 1
    esp._TextScale = 13
    local genv4 = getgenv()
    esp._cfg = genv4.Config
    local skParts = table.create(12)
    esp._skParts = skParts
    esp._skCount = 0
    local cd = table.create(8)
    esp._cd = cd
    esp._cb = nil
    esp._cbc = nil
    esp._ch = nil
    esp._chc = nil
    local espModule = esp
    espModule.RayParams.FilterType = Enum.RaycastFilterType.Exclude
    espModule.RayParams.IgnoreWater = true
    local function notifyEsp(arg1)
        local text = arg1
        pcall(function()
            local StarterGui2 = game:GetService("StarterGui")
            local tbl3 = {}
            tbl3.Title = "ESP"
            tbl3.Text = text
            tbl3.Duration = 4
            StarterGui2:SetCore("SendNotification", tbl3)
        end)
    end
    local typeName2 = type(Drawing)
    local cond = typeName2 ~= "table"
    if cond then
        local typeName3 = type(Drawing)
        cond = typeName3 ~= "userdata"
    end
    if cond then
        notifyEsp("your executor has no Drawing API - ESP disabled")
        local genv5 = getgenv()
        genv5.Config.ESPEnabled = false
    end
    local function createLine()
        local typeName3 = type(Drawing)
        local cond2 = typeName3 ~= "table"
        if not cond2 then
            local typeName4 = type(Drawing.new)
            cond2 = typeName4 ~= "function"
        end
        if cond2 then
            return nil
        else
            local drawingLine = Drawing.new("Line")
            drawingLine.Visible = false
            drawingLine.Thickness = 1
            drawingLine.Transparency = 1
            return drawingLine
        end
    end
    local function createText()
        local typeName3 = type(Drawing)
        local cond2 = typeName3 ~= "table"
        if not cond2 then
            local typeName4 = type(Drawing.new)
            cond2 = typeName4 ~= "function"
        end
        if cond2 then
            return nil
        else
            local drawingText = Drawing.new("Text")
            drawingText.Visible = false
            drawingText.Center = true
            drawingText.Outline = true
            drawingText.Size = 13
            drawingText.Font = 2
            local color2 = Color3.new(1, 1, 1)
            drawingText.Color = color2
            return drawingText
        end
    end
    local function createSquare()
        local typeName3 = type(Drawing)
        local cond2 = typeName3 ~= "table"
        if not cond2 then
            local typeName4 = type(Drawing.new)
            cond2 = typeName4 ~= "function"
        end
        if cond2 then
            return nil
        else
            local drawingSquare = Drawing.new("Square")
            drawingSquare.Visible = false
            drawingSquare.Filled = true
            drawingSquare.Thickness = 1
            drawingSquare.Transparency = 1
            return drawingSquare
        end
    end
    local function removeDrawing(arg1)
        local value = arg1
        if value then
            pcall(function()
                value:Remove()
            end)
        end
    end
    local function createEspDrawings()
        local tbl3 = {}
        local corners = table.create(8)
        tbl3.corners = corners
        local name = createText()
        tbl3.name = name
        local info = createText()
        tbl3.info = info
        local healthBack = createSquare()
        tbl3.healthBack = healthBack
        local healthFill = createSquare()
        tbl3.healthFill = healthFill
        local look = createLine()
        tbl3.look = look
        local lookOutline = createLine()
        tbl3.lookOutline = lookOutline
        tbl3.skeleton = {}
        local num = 1
        local value = num
        local value2 = num
        if value > 0 then
            if value2 <= 8 then
                while true do
                    local corners2
                    corners2 = tbl3.corners
                    local tbl4
                    tbl4 = {}
                    local outline
                    outline = createLine()
                    tbl4.outline = outline
                    local color2
                    color2 = createLine()
                    tbl4.color = color2
                    corners2[num] = tbl4
                    local sum
                    sum = num + value
                    num = sum
                    if value > 0 then
                        if not (sum <= 8) then
                            break
                        end
                    elseif not (8 <= sum) then
                        break
                    end
                end
            end
        elseif 8 <= value2 then
            while true do
                local corners2
                corners2 = tbl3.corners
                local tbl4
                tbl4 = {}
                local outline
                outline = createLine()
                tbl4.outline = outline
                local color2
                color2 = createLine()
                tbl4.color = color2
                corners2[num] = tbl4
                local sum
                sum = num + value
                num = sum
                if value > 0 then
                    if not (sum <= 8) then
                        break
                    end
                elseif not (8 <= sum) then
                    break
                end
            end
        end
        local num2 = 1
        local num22 = num2
        local num23 = num2
        if num22 > 0 then
            if num23 <= 6 then
                while true do
                    local skeleton
                    skeleton = tbl3.skeleton
                    local tbl4
                    tbl4 = {}
                    local outline
                    outline = createLine()
                    tbl4.outline = outline
                    local color2
                    color2 = createLine()
                    tbl4.color = color2
                    skeleton[num2] = tbl4
                    local sum
                    sum = num2 + num22
                    num2 = sum
                    if num22 > 0 then
                        if not (sum <= 6) then
                            break
                        end
                    elseif not (6 <= sum) then
                        break
                    end
                end
            end
        elseif 6 <= num23 then
            while true do
                local skeleton
                skeleton = tbl3.skeleton
                local tbl4
                tbl4 = {}
                local outline
                outline = createLine()
                tbl4.outline = outline
                local color2
                color2 = createLine()
                tbl4.color = color2
                skeleton[num2] = tbl4
                local sum
                sum = num2 + num22
                num2 = sum
                if num22 > 0 then
                    if not (sum <= 6) then
                        break
                    end
                elseif not (6 <= sum) then
                    break
                end
            end
        end
        return tbl3
    end
    local function hideEspDrawings(arg1)
        local corners = arg1.corners
        for i = 1, 8 do
            local entry = corners[i]
            entry.outline.Visible = false
            entry.color.Visible = false
        end
        local skeleton = arg1.skeleton
        for i = 1, 6 do
            local entry = skeleton[i]
            entry.outline.Visible = false
            entry.color.Visible = false
        end
        arg1.name.Visible = false
        arg1.info.Visible = false
        arg1.healthBack.Visible = false
        arg1.healthFill.Visible = false
        arg1.look.Visible = false
        arg1.lookOutline.Visible = false
    end
    local function updateCornerBox(arg1)
        local corners = arg1.corners
        local num = 1
        local value = num
        local value2 = num
        if value > 0 then
            if value2 <= 8 then
                while true do
                    local entry
                    entry = corners[num]
                    local removeDrawing2
                    removeDrawing2 = removeDrawing
                    removeDrawing2(entry.outline)
                    removeDrawing2(entry.color)
                    local sum
                    sum = num + value
                    num = sum
                    if value > 0 then
                        if not (sum <= 8) then
                            break
                        end
                    elseif not (8 <= sum) then
                        break
                    end
                end
            end
        elseif 8 <= value2 then
            while true do
                local entry
                entry = corners[num]
                local removeDrawing2
                removeDrawing2 = removeDrawing
                removeDrawing2(entry.outline)
                removeDrawing2(entry.color)
                local sum
                sum = num + value
                num = sum
                if value > 0 then
                    if not (sum <= 8) then
                        break
                    end
                elseif not (8 <= sum) then
                    break
                end
            end
        end
        local skeleton = arg1.skeleton
        local num2 = 1
        local num22 = num2
        local num23 = num2
        if num22 > 0 then
            if num23 <= 6 then
                while true do
                    local entry
                    entry = skeleton[num2]
                    local removeDrawing2
                    removeDrawing2 = removeDrawing
                    removeDrawing2(entry.outline)
                    removeDrawing2(entry.color)
                    local sum
                    sum = num2 + num22
                    num2 = sum
                    if num22 > 0 then
                        if not (sum <= 6) then
                            break
                        end
                    elseif not (6 <= sum) then
                        break
                    end
                end
            end
        elseif 6 <= num23 then
            while true do
                local entry
                entry = skeleton[num2]
                local removeDrawing2
                removeDrawing2 = removeDrawing
                removeDrawing2(entry.outline)
                removeDrawing2(entry.color)
                local sum
                sum = num2 + num22
                num2 = sum
                if num22 > 0 then
                    if not (sum <= 6) then
                        break
                    end
                elseif not (6 <= sum) then
                    break
                end
            end
        end
        local removeDrawing2 = removeDrawing
        removeDrawing2(arg1.name)
        removeDrawing2(arg1.info)
        removeDrawing2(arg1.healthBack)
        removeDrawing2(arg1.healthFill)
        removeDrawing2(arg1.look)
        removeDrawing2(arg1.lookOutline)
    end
    local function findBodyPart(instance)
        if espModule._cbc == instance then
            return espModule._cb
        end
        local hitboxBody = instance:FindFirstChild("HitboxBody") or instance:FindFirstChild("HumanoidRootPart") or instance:FindFirstChild("Root") or instance:FindFirstChild("Torso") or instance:FindFirstChild("UpperTorso") or instance:FindFirstChild("LowerTorso") or instance:FindFirstChildWhichIsA("BasePart")
        espModule._cbc = instance
        espModule._cb = hitboxBody
        return hitboxBody
    end
    local function findHeadPart(instance)
        if espModule._chc == instance then
            return espModule._ch
        end
        local hitboxHead = instance:FindFirstChild("HitboxHead") or instance:FindFirstChild("Head") or instance:FindFirstChild("MeshPart")
        espModule._chc = instance
        espModule._ch = hitboxHead
        return hitboxHead
    end
    local function getSkeletonParts(instance)
        local _skParts = espModule._skParts
        local head = instance:FindFirstChild("Head")
        local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("UpperTorso")
        local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
        local leftArm = instance:FindFirstChild("Left Arm") or instance:FindFirstChild("LeftHand") or instance:FindFirstChild("LeftUpperArm")
        local rightArm = instance:FindFirstChild("Right Arm") or instance:FindFirstChild("RightHand") or instance:FindFirstChild("RightUpperArm")
        local leftLeg = instance:FindFirstChild("Left Leg") or instance:FindFirstChild("LeftFoot") or instance:FindFirstChild("LeftLowerLeg")
        local rightLeg = instance:FindFirstChild("Right Leg") or instance:FindFirstChild("RightFoot") or instance:FindFirstChild("RightLowerLeg")
        local skCount = 0
        if head and torso then
            skCount += 1
            _skParts[skCount] = head
            _skParts[skCount + 6] = torso
        end
        if torso and humanoidRootPart then
            skCount += 1
            _skParts[skCount] = torso
            _skParts[skCount + 6] = humanoidRootPart
        end
        if torso and leftArm then
            skCount += 1
            _skParts[skCount] = torso
            _skParts[skCount + 6] = leftArm
        end
        if torso and rightArm then
            skCount += 1
            _skParts[skCount] = torso
            _skParts[skCount + 6] = rightArm
        end
        if humanoidRootPart and leftLeg then
            skCount += 1
            _skParts[skCount] = humanoidRootPart
            _skParts[skCount + 6] = leftLeg
        end
        if humanoidRootPart and rightLeg then
            skCount += 1
            _skParts[skCount] = humanoidRootPart
            _skParts[skCount + 6] = rightLeg
        end
        espModule._skCount = skCount
        return _skParts, skCount
    end
    local function castVisibilityRay(vec, arg2, arg3, arg4)
        local x, y, z = vec.X, vec.Y, vec.Z
        local diff, diff2, diff3 = x - arg2, y - arg3, z - arg4
        local sum = diff * diff + diff2 * diff2 + diff3 * diff3
        if sum < 0.01 then
            return true
        end
        local root = math.sqrt(sum)
        local quotient, quotient2, quotient3 = diff / root, diff2 / root, diff3 / root
        local value, value2, value3 = arg2, arg3, arg4
        local root2 = root
        while root2 > 0.25 do
            local rayResult = workspace:Raycast(Vector3.new(value, value2, value3), Vector3.new(quotient * root2, quotient2 * root2, quotient3 * root2), espModule.RayParams)
            if rayResult == nil then
                return true
            end
            local instance = rayResult.Instance
            local flag = true
            if instance and instance:IsA("BasePart") and instance.Transparency >= 0.5 then
                flag = false
            end
            if flag then
                return false
            end
            local position = rayResult.Position
            value = position.X + quotient * 0.5
            value2 = position.Y + quotient2 * 0.5
            value3 = position.Z + quotient3 * 0.5
            root2 = root2 - (rayResult.Distance + 0.5)
        end
        return false
    end
    local function isVisible(instance, part)
        if not instance or not part then
            return false
        end
        local entry = espModule.VisibilityCache[instance]
        if entry and os.clock() < entry.expiresAt then
            return entry.value
        end
        local position = part.CFrame.Position
        local x, y, z = position.X, position.Y, position.Z
        espModule.RayParams.FilterDescendantsInstances = {localPlayer.Character, instance}
        local list = {}
        local part2 = findHeadPart(instance)
        local part3 = findBodyPart(instance)
        local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
        if part2 and part2:IsA("BasePart") then
            local size = part2.Size
            list[#list + 1] = part2.Position + Vector3.new(0, size.Y * 0.5, 0)
            list[#list + 1] = part2.Position
        end
        if part3 and part3:IsA("BasePart") then
            local size = part3.Size
            local maxValue = math.max(size.X, size.Z) * 0.35
            local rightVector = part3.CFrame.RightVector
            list[#list + 1] = part3.Position
            list[#list + 1] = part3.Position + rightVector * maxValue
            list[#list + 1] = part3.Position - rightVector * maxValue
            list[#list + 1] = part3.Position - Vector3.new(0, size.Y * 0.3, 0)
        end
        if humanoidRootPart and humanoidRootPart:IsA("BasePart") and humanoidRootPart ~= part3 then
            list[#list + 1] = humanoidRootPart.Position
        end
        local flag = false
        for i = 1, #list do
            if castVisibilityRay(list[i], x, y, z) then
                flag = true
                break
            end
        end
        espModule.VisibilityCache[instance] = {value = flag, expiresAt = os.clock() + 0.15}
        return flag
    end
    local function getBoxCorners(part)
        local entry = espModule.CornerCache[part]
        if entry and entry.size == part.Size then
            return entry.corners
        end
        local _5 = part.Size * 0.5
        local x, y, z = _5.X, _5.Y, _5.Z
        local _cd = espModule._cd
        local num = 0
        for i = -1, 1, 2 do
            for i2 = -1, 1, 2 do
                for i3 = -1, 1, 2 do
                    num += 1
                    _cd[num] = Vector3.new(x * i, y * i2, z * i3)
                end
            end
        end
        local tbl3 = table.create(8)
        for i = 1, 8 do
            tbl3[i] = _cd[i]
        end
        espModule.CornerCache[part] = {size = part.Size, corners = tbl3}
        return tbl3
    end
    local function computeScreenBox(arg1, arg2)
        if not arg1 or not arg2 then
            return nil
        end
        local num, num2, value, value2 = 1000000000000000000, 1000000000000000000, -1000000000000000000, -1000000000000000000
        local num3 = 0
        local part = findHeadPart(arg1)
        local part2 = findBodyPart(arg1)
        local isBasePart = part and part:IsA("BasePart")
        local isBasePart2 = part2 and part2:IsA("BasePart")
        if isBasePart then
            local value3, ret2, ret3, ret4, ret5, ret6, ret7, ret8, ret9, ret10, ret11, ret12 = part.CFrame:GetComponents()
            local result = getBoxCorners(part)
            for i = 1, 8 do
                local entry = result[i]
                local x, y, z = entry.X, entry.Y, entry.Z
                local screenPos = arg2:WorldToViewportPoint(Vector3.new(ret4 * x + ret5 * y + ret6 * z + value3, ret7 * x + ret8 * y + ret9 * z + ret2, ret10 * x + ret11 * y + ret12 * z + ret3))
                if screenPos.Z > 0 then
                    num3 += 1
                    local x2, y2 = screenPos.X, screenPos.Y
                    if x2 < num then
                        num = x2
                    end
                    if x2 > value then
                        value = x2
                    end
                    if y2 < num2 then
                        num2 = y2
                    end
                    if y2 > value2 then
                        value2 = y2
                    end
                end
            end
        end
        if isBasePart2 and part2 ~= part then
            local value3, ret2, ret3, ret4, ret5, ret6, ret7, ret8, ret9, ret10, ret11, ret12 = part2.CFrame:GetComponents()
            local result = getBoxCorners(part2)
            for i = 1, 8 do
                local entry = result[i]
                local x, y, z = entry.X, entry.Y, entry.Z
                local screenPos = arg2:WorldToViewportPoint(Vector3.new(ret4 * x + ret5 * y + ret6 * z + value3, ret7 * x + ret8 * y + ret9 * z + ret2, ret10 * x + ret11 * y + ret12 * z + ret3))
                if screenPos.Z > 0 then
                    num3 += 1
                    local x2, y2 = screenPos.X, screenPos.Y
                    if x2 < num then
                        num = x2
                    end
                    if x2 > value then
                        value = x2
                    end
                    if y2 < num2 then
                        num2 = y2
                    end
                    if y2 > value2 then
                        value2 = y2
                    end
                end
            end
        end
        if num3 < 2 or num == 1000000000000000000 then
            return nil
        end
        return num, num2, value, value2
    end
    local function drawOutlinedLine(drawing, from, to, color2, thickness)
        if not drawing or not drawing.outline or not drawing.color or not color2 then
            return
        end
        drawing.outline.From = from
        drawing.outline.To = to
        drawing.outline.Color = espModule._FrameOutlineColor
        drawing.outline.Thickness = thickness
        drawing.outline.Visible = true
        drawing.color.From = from
        drawing.color.To = to
        drawing.color.Color = color2
        drawing.color.Thickness = espModule._OutlineScale1
        drawing.color.Visible = true
    end
    local function helper15(arg1, arg2, arg3, arg4, arg5, arg6, arg7)
        local diff = arg4 - arg2
        if diff < 1 then
            diff = 1
        end
        local diff2 = arg5 - arg3
        if diff2 < 1 then
            diff2 = 1
        end
        local value = diff < diff2 and diff or diff2
        local _24 = value * 0.24
        if _24 < 5 * arg7 then
            _24 = 5 * arg7
        end
        if _24 > diff * 0.5 then
            _24 = diff * 0.5
        end
        if _24 > diff2 * 0.5 then
            _24 = diff2 * 0.5
        end
        local corners = arg1.corners
        drawOutlinedLine(corners[1], Vector2.new(arg2, arg3), Vector2.new(arg2 + _24, arg3), arg6, arg7)
        drawOutlinedLine(corners[2], Vector2.new(arg4 - _24, arg3), Vector2.new(arg4, arg3), arg6, arg7)
        drawOutlinedLine(corners[3], Vector2.new(arg2, arg5), Vector2.new(arg2 + _24, arg5), arg6, arg7)
        drawOutlinedLine(corners[4], Vector2.new(arg4 - _24, arg5), Vector2.new(arg4, arg5), arg6, arg7)
        drawOutlinedLine(corners[5], Vector2.new(arg2, arg3), Vector2.new(arg2, arg3 + _24), arg6, arg7)
        drawOutlinedLine(corners[6], Vector2.new(arg4, arg3), Vector2.new(arg4, arg3 + _24), arg6, arg7)
        drawOutlinedLine(corners[7], Vector2.new(arg2, arg5 - _24), Vector2.new(arg2, arg5), arg6, arg7)
        drawOutlinedLine(corners[8], Vector2.new(arg4, arg5 - _24), Vector2.new(arg4, arg5), arg6, arg7)
    end
    local function drawSkeleton(arg1, arg2, arg3, arg4, arg5)
        local result, ret2 = getSkeletonParts(arg2)
        local skeleton = arg1.skeleton
        for i = 1, ret2 do
            local entry = result[i]
            local entry2 = result[i + 6]
            if entry and entry2 and entry:IsA("BasePart") and entry2:IsA("BasePart") then
                local screenPos = arg3:WorldToViewportPoint(entry.Position)
                local screenPos2 = arg3:WorldToViewportPoint(entry2.Position)
                if screenPos.Z > 0 and screenPos2.Z > 0 then
                    drawOutlinedLine(skeleton[i], Vector2.new(screenPos.X, screenPos.Y), Vector2.new(screenPos2.X, screenPos2.Y), arg4, arg5)
                else
                    skeleton[i].outline.Visible = false
                    skeleton[i].color.Visible = false
                end
            else
                skeleton[i].outline.Visible = false
                skeleton[i].color.Visible = false
            end
        end
        for i = ret2 + 1, 6 do
            skeleton[i].outline.Visible = false
            skeleton[i].color.Visible = false
        end
    end
    local function drawHealthBar(arg1, arg2, arg3, arg4, humanoid)
        if not arg1.healthBack or not arg1.healthFill or not humanoid then
            return
        end
        local diff = arg4 - arg3
        if diff < 1 then
            diff = 1
        end
        local maxHealth = humanoid.MaxHealth
        if maxHealth < 1 then
            maxHealth = 1
        end
        local quotient = humanoid.Health / maxHealth
        if quotient > 1 then
            quotient = 1
        elseif quotient < 0 then
            quotient = 0
        end
        local diff2 = arg2 - 6
        arg1.healthBack.Position = Vector2.new(diff2, arg3)
        arg1.healthBack.Size = Vector2.new(3, diff)
        arg1.healthBack.Color = espModule._FrameOutlineColor
        arg1.healthBack.Visible = true
        local product = diff * quotient
        arg1.healthFill.Position = Vector2.new(diff2 + 1, arg3 + diff - product)
        arg1.healthFill.Size = Vector2.new(1, product)
        arg1.healthFill.Color = Color3.new(1 - quotient, quotient, 0.235)
        arg1.healthFill.Visible = true
    end
    local function getEnemyRegistry()
        if _G.EnemyRegistry then
            return _G.EnemyRegistry
        end
        if _G.Fighters then
            return _G.Fighters
        end
        if _G.fighters then
            return _G.fighters
        else
            return nil
        end
    end
    local function getTeamId(player)
        local attribute = player:GetAttribute("TeamID")
        if attribute then
            return attribute
        end
        if player.Team then
            return player.Team.Name
        else
            return nil
        end
    end
    local function isEnemyPlayer(player)
        local tbl3 = getEnemyRegistry()
        if tbl3 then
            if tbl3.byPlayer then
                local entry = tbl3.byPlayer[player]
                if entry and entry.isEnemy then
                    return true
                end
                if entry and entry.isEnemy == false then
                    return false
                end
            end
            if tbl3.enemies then
                for key, enemy in pairs(tbl3.enemies) do
                    if enemy and enemy.player == player then
                        return true
                    end
                end
            end
            if tbl3.allies then
                for key, ally in pairs(tbl3.allies) do
                    if ally and ally.player == player then
                        return false
                    end
                end
            end
        end
        local result = getTeamId(localPlayer)
        local result2 = getTeamId(player)
        if result and result2 then
            return result ~= result2
        else
            local character = player.Character
            if character then
                if character:FindFirstChild("Enemy") or character:GetAttribute("IsEnemy") then
                    return true
                end
                if character:FindFirstChild("Ally") or character:GetAttribute("IsAlly") then
                    return false
                end
            end
            return true
        end
    end
    local function shouldDrawPlayer(instance)
        if not instance or instance == localPlayer then
            return false
        end
        if instance.Parent ~= game:GetService("Players") then
            return false
        end
        if not espModule._cfg.ESPShowTeammates then
            if not isEnemyPlayer(instance) then
                return false
            end
        end
        return true
    end
    local function worldToScreen()
        local _cfg = espModule._cfg
        if not _cfg.ESPEnabled then
            return
        end
        local currentCamera = workspace.CurrentCamera
        if not currentCamera then
            return
        end
        local position = currentCamera.CFrame.Position
        local viewportSize = currentCamera.ViewportSize
        local y = viewportSize.Y
        local quotient = y / 1080
        if quotient < 0.75 then
            quotient = 0.75
        elseif quotient > 1.5 then
            quotient = 1.5
        end
        local outlineScale15 = 0.75 * quotient
        if outlineScale15 < 0.5 then
            outlineScale15 = 0.5
        end
        local outlineScale1 = 1 * quotient
        if outlineScale1 < 1 then
            outlineScale1 = 1
        end
        espModule._FrameOutlineColor = Color3.fromRGB(_cfg.ESPOutlineColor[1], _cfg.ESPOutlineColor[2], _cfg.ESPOutlineColor[3])
        espModule._FrameTextColor = Color3.fromRGB(_cfg.ESPTextColor[1], _cfg.ESPTextColor[2], _cfg.ESPTextColor[3])
        espModule._FrameOutlineColor = espModule._FrameOutlineColor
        espModule._OutlineScale15 = outlineScale15
        espModule._OutlineScale1 = outlineScale1
        espModule._TextScale = _cfg.ESPTextSize
        local character = localPlayer.Character
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        local eSPEnabled = _cfg.ESPEnabled
        local eSPShowTeammates = _cfg.ESPShowTeammates
        local eSPMaxDistance = _cfg.ESPMaxDistance
        local eSPBox = _cfg.ESPBox
        local eSPNames = _cfg.ESPNames
        local eSPDistance = _cfg.ESPDistance
        local eSPHealthText = _cfg.ESPHealthText
        local eSPHealthBar = _cfg.ESPHealthBar
        local eSPLookDirection = _cfg.ESPLookDirection
        local eSPSkeleton = _cfg.ESPSkeleton
        local size = _cfg.ESPTextSize * quotient
        local _FrameTextColor = espModule._FrameTextColor
        local _FrameOutlineColor = espModule._FrameOutlineColor
        local function getConfigColor(configKey, defaultR, defaultG, defaultB)
            local entry = _cfg[configKey]
            if type(entry) == "table" and type(entry[1]) == "number" and type(entry[2]) == "number" and type(entry[3]) == "number" then
                local ok, result = pcall(Color3.fromRGB, entry[1], entry[2], entry[3])
                if ok and result then
                    return result
                end
            end
            return Color3.fromRGB(defaultR, defaultG, defaultB)
        end
        local result = getConfigColor("ESPVisibleColor", 0, 255, 38)
        local result2 = getConfigColor("ESPHiddenColor", 255, 0, 0)
        local result3 = getConfigColor("ESPTeammateColor", 0, 132, 255)
        local product = eSPMaxDistance * eSPMaxDistance
        for key, entry in next, espModule.Entries do
            local flag = false
            local humanoid, result4 = pcall(function()
                if eSPEnabled and shouldDrawPlayer(key) then
                    local me = key.Character
                    local humanoid2 = me and me:FindFirstChildOfClass("Humanoid")
                    local part = me and findBodyPart(me)
                    if humanoid2 and humanoid2.Health > 0 and part and part:IsA("BasePart") then
                        local position2 = part.Position
                        local x = position2.X - position.X
                        local y2 = position2.Y - position.Y
                        local z = position2.Z - position.Z
                        local sum = x * x + y2 * y2 + z * z
                        if sum <= product then
                            local root = math.sqrt(sum)
                            local result5 = isVisible(me, currentCamera)
                            local color2
                            local result6 = isEnemyPlayer(key)
                            if result6 then
                                color2 = result5 and result or result2 or result
                            else
                                color2 = result3 or result
                            end
                            local result7, ret2, ret3, ret4 = computeScreenBox(me, currentCamera)
                            if result7 then
                                flag = true
                                if eSPBox then
                                    helper15(entry, result7, ret2, ret3, ret4, color2, outlineScale15)
                                else
                                    local corners = entry.corners
                                    for i = 1, 8 do
                                        corners[i].outline.Visible = false
                                        corners[i].color.Visible = false
                                    end
                                end
                                if eSPNames then
                                    entry.name.Text = key.DisplayName
                                    entry.name.Size = size
                                    entry.name.Color = _FrameTextColor
                                    entry.name.Position = Vector2.new((result7 + ret3) * 0.5, ret2 - 16 * quotient)
                                    entry.name.Visible = true
                                else
                                    entry.name.Visible = false
                                end
                                local value = eSPDistance or eSPHealthText
                                if value then
                                    local floored
                                    if eSPDistance and eSPHealthText then
                                        floored = math.floor(root) .. "m  " .. math.floor(humanoid2.Health) .. " hp"
                                    elseif eSPDistance then
                                        floored = math.floor(root) .. "m"
                                    else
                                        floored = math.floor(humanoid2.Health) .. " hp"
                                    end
                                    entry.info.Text = floored
                                    entry.info.Size = size
                                    entry.info.Color = _FrameTextColor
                                    entry.info.Position = Vector2.new((result7 + ret3) * 0.5, ret4 + 2 * quotient)
                                    entry.info.Visible = true
                                else
                                    entry.info.Visible = false
                                end
                                if eSPHealthBar then
                                    drawHealthBar(entry, result7, ret2, ret4, humanoid2)
                                else
                                    entry.healthBack.Visible = false
                                    entry.healthFill.Visible = false
                                end
                                if eSPLookDirection then
                                    local result8 = findHeadPart(me)
                                    local part2 = result8 or part
                                    local position3 = part2.Position
                                    local lookVector = part2.CFrame.LookVector
                                    local sum2 = position3 + lookVector * 6
                                    local screenPos = currentCamera:WorldToViewportPoint(position3)
                                    local screenPos2 = currentCamera:WorldToViewportPoint(sum2)
                                    if screenPos.Z > 0 and screenPos2.Z > 0 then
                                        local vec2 = Vector2.new(screenPos.X, screenPos.Y)
                                        local vec22 = Vector2.new(screenPos2.X, screenPos2.Y)
                                        entry.lookOutline.From = vec2
                                        entry.lookOutline.To = vec22
                                        entry.lookOutline.Color = color2
                                        entry.lookOutline.Thickness = outlineScale15
                                        entry.lookOutline.Visible = true
                                        entry.look.From = vec2
                                        entry.look.To = vec22
                                        entry.look.Color = color2
                                        entry.look.Thickness = outlineScale1
                                        entry.look.Visible = true
                                    else
                                        entry.look.Visible = false
                                        entry.lookOutline.Visible = false
                                    end
                                else
                                    entry.look.Visible = false
                                    entry.lookOutline.Visible = false
                                end
                                if eSPSkeleton then
                                    drawSkeleton(entry, me, currentCamera, color2, outlineScale15)
                                else
                                    local skeleton = entry.skeleton
                                    for i = 1, 6 do
                                        skeleton[i].outline.Visible = false
                                        skeleton[i].color.Visible = false
                                    end
                                end
                            end
                        end
                    end
                end
            end)
            if not humanoid then
                warn("[ESP] Error rendering player " .. tostring(key.Name) .. ": " .. tostring(result4))
            end
            if not flag then
                hideEspDrawings(entry)
            end
        end
    end
    local connection = nil
    local connection2 = nil
    local connection3 = nil
    local function eSPStart()
        if connection then
        else
            local Players3 = game:GetService("Players")
            local callback, iterState, iterKey = ipairs(Players3:GetPlayers())
            local result, ret2 = callback(iterState, iterKey)
            local result2 = result
            if result2 ~= nil then
                while true do
                    if ret2 ~= localPlayer then
                        local entries = espModule.Entries
                        local value = createEspDrawings()
                        entries[ret2] = value
                    end
                    local value
                    value, ret2 = callback(iterState, result2)
                    result2 = value
                    if result2 == nil then
                        break
                    end
                end
            end
            local playerAdded = Players3.PlayerAdded
            connection2 = playerAdded:Connect(function(arg1)
                local entries = espModule.Entries
                local value = createEspDrawings()
                entries[arg1] = value
            end)
            local playerRemoving = Players3.PlayerRemoving
            connection3 = playerRemoving:Connect(function(arg1)
                local entry = espModule.Entries[arg1]
                if entry then
                    updateCornerBox(entry)
                    espModule.Entries[arg1] = nil
                end
            end)
            local renderStepped = RunService.RenderStepped
            connection = renderStepped:Connect(function()
                if not v1_477 then
                    local playerScripts = worldToScreen.PlayerScripts
                    local cameraController
                    cameraController = require(playerScripts:FindFirstChild("CameraController", true))
                end
                local value = v1_477
                local part = value:GetCameraCFrame()
                if not part then
                    return nil
                else
                    return part.Position + Vector3.new(0, 0.6, 0), part.LookVector
                end
            end)
        end
    end
    local function eSPStop()
        if not connection then
        else
            pcall(function()
                connection:Disconnect()
            end)
            pcall(function()
                connection2:Disconnect()
            end)
            pcall(function()
                connection3:Disconnect()
            end)
            local callback, iterState, iterKey = pairs(espModule.Entries)
            local result, ret2 = callback(iterState, iterKey)
            local result2 = result
            if result2 ~= nil then
                while true do
                    updateCornerBox(ret2)
                    espModule.Entries[result] = nil
                    result, ret2 = callback(iterState, result2)
                    result2 = result
                    if result2 == nil then
                        break
                    end
                end
            end
            connection = nil
            connection2 = nil
            connection3 = nil
        end
    end
    local tbl3 = {}
    tbl3.Labels = {}
    tbl3.Token = {}
    local tracked = {}
    local part = {}
    part.Label = "GRENADE"
    local color2 = Color3.fromRGB(255, 80, 80)
    part.Color = color2
    tracked["Throwable - Grenade"] = part
    local part2 = {}
    part2.Label = "FLASH"
    local color3 = Color3.fromRGB(255, 255, 100)
    part2.Color = color3
    tracked["Throwable - Flashbang"] = part2
    local part3 = {}
    part3.Label = "MOLOTOV"
    local color4 = Color3.fromRGB(255, 120, 0)
    part3.Color = color4
    tracked["Throwable - Molotov"] = part3
    local part4 = {}
    part4.Label = "SMOKE"
    local color5 = Color3.fromRGB(200, 200, 200)
    part4.Color = color5
    tracked["Throwable - Smoke"] = part4
    local part5 = {}
    part5.Label = "SMOKE"
    local color6 = Color3.fromRGB(200, 200, 200)
    part5.Color = color6
    tracked["Smoke Grenade"] = part5
    local satchel = {}
    satchel.Label = "SATCHEL"
    local color7 = Color3.fromRGB(255, 50, 50)
    satchel.Color = color7
    tracked.Satchel = satchel
    local subspaceTripmineHitbox = {}
    subspaceTripmineHitbox.Label = "TRIPMINE"
    local color8 = Color3.fromRGB(255, 50, 50)
    subspaceTripmineHitbox.Color = color8
    tracked.SubspaceTripmineHitbox = subspaceTripmineHitbox
    local part6 = {}
    part6.Label = "FLARE GUN"
    local color9 = Color3.fromRGB(255, 50, 50)
    part6.Color = color9
    tracked["Flare Gun"] = part6
    tbl3.TRACKED = tracked
    local tbl32 = tbl3
    local function notifyThrowablesEsp(arg1)
        local text = arg1
        pcall(function()
            local StarterGui3 = game:GetService("StarterGui")
            local tbl4 = {}
            tbl4.Title = "Throwables ESP"
            tbl4.Text = text
            tbl4.Duration = 4
            StarterGui3:SetCore("SendNotification", tbl4)
        end)
    end
    local typeName3 = type(Drawing)
    local cond2 = typeName3 ~= "table"
    if cond2 then
        local typeName4 = type(Drawing)
        cond2 = typeName4 ~= "userdata"
    end
    if cond2 then
        notifyThrowablesEsp("your executor has no Drawing API - Throwables ESP disabled")
        local genv5 = getgenv()
        genv5.Config.ThrowablesESPEnabled = false
    end
    local function isTrackedThrowable(instance)
        local cond3 = instance ~= nil and (instance:IsA("BasePart") or instance:IsA("Model")) and tbl32.TRACKED[instance.Name] ~= nil
        return cond3
    end
    local function createThrowableLabel(arg1)
        if tbl32.Labels[arg1] then
            return
        end
        local typeName4 = type(Drawing)
        local cond3 = typeName4 ~= "table"
        if not cond3 then
            local typeName5 = type(Drawing.new)
            cond3 = typeName5 ~= "function"
        end
        if cond3 then
        else
            local drawingText = Drawing.new("Text")
            drawingText.Center = true
            drawingText.Outline = true
            drawingText.Font = 2
            drawingText.Size = espModule._cfg.ThrowablesTextSize
            drawingText.Transparency = 1
            drawingText.Visible = false
            local labels = tbl32.Labels
            local tbl4 = {}
            tbl4.label = drawingText
            tbl4.visible = false
            tbl4.lastText = nil
            tbl4.lastSize = nil
            tbl4.lastColor = nil
            tbl4.lastX = nil
            tbl4.lastY = nil
            tbl4.lastDistance = nil
            labels[arg1] = tbl4
        end
    end
    local function removeThrowableLabel(arg1)
        local label = tbl32.Labels[arg1]
        if not label then
        else
            pcall(function()
                label.label:Remove()
            end)
            tbl32.Labels[arg1] = nil
        end
    end
    local function hideThrowableLabel(arg1)
        if arg1.visible then
            arg1.label.Visible = false
            arg1.visible = false
        end
    end
    local function worldToScreen2()
        local _cfg = espModule._cfg
        if not _cfg.ThrowablesESPEnabled then
            for _, label in pairs(tbl32.Labels) do
                hideThrowableLabel(label)
            end
            return
        end
        local currentCamera = workspace.CurrentCamera
        if not currentCamera then
            return
        end
        local character = localPlayer.Character
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        local value, value2, value3
        if humanoidRootPart then
            local position = humanoidRootPart.Position
            value, value2, value3 = position.X, position.Y, position.Z
        end
        local throwablesMaxDistance = _cfg.ThrowablesMaxDistance * _cfg.ThrowablesMaxDistance
        local throwablesTextSize = _cfg.ThrowablesTextSize
        for key in pairs(tbl32.Labels) do
            if not key.Parent or not key:IsDescendantOf(workspace) or not isTrackedThrowable(key) then
                removeThrowableLabel(key)
            end
        end
        for key, label in pairs(tbl32.Labels) do
            local entry = tbl32.TRACKED[key.Name]
            if not entry then
                continue
            end
            local position = key:IsA("BasePart") and key.Position or key:GetPivot().Position
            local screenPos, onScreen = currentCamera:WorldToViewportPoint(position)
            if not onScreen or screenPos.Z <= 0 then
                hideThrowableLabel(label)
                continue
            end
            local num = 0
            if value then
                local diff = position.X - value
                local diff2 = position.Y - value2
                local diff3 = position.Z - value3
                local sum = diff * diff + diff2 * diff2 + diff3 * diff3
                if sum > throwablesMaxDistance then
                    hideThrowableLabel(label)
                    continue
                end
                num = math.sqrt(sum)
            end
            if not label.visible then
                label.label.Visible = true
                label.visible = true
            end
            if label.lastSize ~= throwablesTextSize then
                label.lastSize = throwablesTextSize
                label.label.Size = throwablesTextSize
            end
            local floored = math.floor(num)
            if label.lastDistance ~= floored or label.lastText ~= entry.Label then
                label.lastDistance = floored
                label.lastText = entry.Label
                label.label.Text = entry.Label .. " | " .. floored .. "m"
            end
            local _5, _52 = screenPos.X + 0.5, screenPos.Y + 0.5
            local lastY, diff = _5 - _5 % 1, _52 - _52 % 1
            if label.lastX ~= lastY or label.lastY ~= diff then
                label.lastX, label.lastY = lastY, diff
                label.label.Position = Vector2.new(lastY, diff)
            end
            if label.lastColor ~= entry.Color then
                label.lastColor = entry.Color
                label.label.Color = entry.Color
            end
        end
    end
    local connection4 = nil
    local connection5 = nil
    local connection6 = nil
    local function throwablesESPStart()
        if connection6 then
        else
            local callback, iterState, iterKey = ipairs(workspace:GetChildren())
            local result, ret2 = callback(iterState, iterKey)
            local result2 = result
            if result2 ~= nil then
                while true do
                    if isTrackedThrowable(ret2) then
                        createThrowableLabel(ret2)
                    end
                    local value
                    value, ret2 = callback(iterState, result2)
                    result2 = value
                    if result2 == nil then
                        break
                    end
                end
            end
            local childAdded = workspace.ChildAdded
            connection4 = childAdded:Connect(function(arg1)
                if isTrackedThrowable(arg1) then
                    createThrowableLabel(arg1)
                end
            end)
            local childRemoved = workspace.ChildRemoved
            connection5 = childRemoved:Connect(function(arg1)
                removeThrowableLabel(arg1)
            end)
            local renderStepped = RunService.RenderStepped
            connection6 = renderStepped:Connect(function()
                if not v1_536 then
                    local playerScripts = worldToScreen2.PlayerScripts
                    local cameraController
                    cameraController = require(playerScripts:FindFirstChild("CameraController", true))
                end
                local value = v1_536
                local part7 = value:GetCameraCFrame()
                if not part7 then
                    return nil
                else
                    return part7.Position + Vector3.new(0, 0.6, 0), part7.LookVector
                end
            end)
        end
    end
    local function throwablesESPStop()
        if not connection6 then
        else
            pcall(function()
                connection6:Disconnect()
            end)
            pcall(function()
                connection4:Disconnect()
            end)
            pcall(function()
                connection5:Disconnect()
            end)
            local callback, iterState, iterKey = pairs(tbl32.Labels)
            local result = callback(iterState, iterKey)
            local result2 = result
            if result2 ~= nil then
                while true do
                    removeThrowableLabel(result)
                    result = callback(iterState, result2)
                    result2 = result
                    if result2 == nil then
                        break
                    end
                end
            end
            table.clear(tbl32.Labels)
            connection6 = nil
            connection4 = nil
            connection5 = nil
        end
    end
    task.spawn(function()
        pcall(function()
            local chunk = loadstring("local _CONFIG_FILE = \"Korax/skin_changer.json\"\nlocal _unlockTypes = getgenv().UnlockTypes\nif type(_unlockTypes) ~= \"table\" then\n    _unlockTypes = {}\n    getgenv().UnlockTypes = _unlockTypes\nend\n_unlockTypes.Skin  = true\n_unlockTypes.Charm = true\n_unlockTypes.Wrap  = true\n_unlockTypes.Emote = true\nlocal _installDone = false\nlocal function isBlockedCosmeticName(nm)\n    if type(nm) ~= \"string\" then return false end\n    return nm:find(\"MISSING_\", 1, true) ~= nil\n        or nm == \"Bubble Gun\"\n        or nm == \"Bubblegum\"\nend\nlocal function isCosUnlocked(cosObj)\n    if not cosObj then return false end\n    local t = cosObj.Type\n    if t ~= \"Skin\" and t ~= \"Charm\" and t ~= \"Wrap\" and t ~= \"Emote\" then return false end\n    if not _unlockTypes[t] then return false end\n    if cosObj.Hidden then return false end\n    return true\nend\nlocal function installUnlockAll()\n    local Players          = game:GetService(\"Players\")\n    local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")\n    local HttpService      = game:GetService(\"HttpService\")\n    local LocalPlayer      = Players.LocalPlayer\n    local PlayerScripts = LocalPlayer:WaitForChild(\"PlayerScripts\", 10)\n    if not PlayerScripts then return false end\n    local Controllers = PlayerScripts:WaitForChild(\"Controllers\", 10)\n    local ModulesRS   = ReplicatedStorage:WaitForChild(\"Modules\", 10)\n    if not Controllers or not ModulesRS then return false end\n    local enumLib = nil\n    pcall(function()\n        local e = ModulesRS:FindFirstChild(\"EnumLibrary\")\n        if e then\n            enumLib = require(e)\n            if enumLib.WaitForEnumBuilder then\n                pcall(function() enumLib:WaitForEnumBuilder() end)\n            end\n        end\n    end)\n    local cosLib, datCtrl = nil, nil\n    pcall(function()\n        local c = ModulesRS:FindFirstChild(\"CosmeticLibrary\")\n        local d = Controllers:FindFirstChild(\"PlayerDataController\")\n        if c then cosLib = require(c) end\n        if d then datCtrl = require(d) end\n    end)\n    if not cosLib or not datCtrl then return false end\n    local _eq, _favs = {}, {}\n    local _buildingWep = nil\n    local _origCos = {}\n    local _builtVMs = {}\n    local _saveLock = false\n    local function mkCosmetic(nm, ctype, opts)\n        local base = cosLib.Cosmetics and cosLib.Cosmetics[nm]\n        if not base then return nil end\n        local d = {}\n        for k, v in pairs(base) do d[k] = v end\n        d.Name = nm\n        d.Type = d.Type or ctype\n        d.Seed = d.Seed or math.random(1, 1000000)\n        if enumLib and enumLib.ToEnum then\n            local ok, eid = pcall(enumLib.ToEnum, enumLib, nm)\n            if ok and eid then\n                d.Enum = eid\n                d.ObjectID = d.ObjectID or eid\n            end\n        end\n        if opts then\n            if opts.inverted ~= nil then d.Inverted = opts.inverted end\n            if opts.favoritesOnly ~= nil then d.OnlyUseFavorites = opts.favoritesOnly end\n        end\n        return d\n    end\n    pcall(function()\n        if not isfolder(\"Korax\") then makefolder(\"Korax\") end\n    end)\n    local function stripForSave()\n        local out = {}\n        for wn, cos in pairs(_eq) do\n            out[wn] = {}\n            for ct, cd in pairs(cos) do\n                if cd and cd.Name then\n                    out[wn][ct] = {\n                        Name = cd.Name,\n                        Inverted = cd.Inverted,\n                        OnlyUseFavorites = cd.OnlyUseFavorites,\n                    }\n                end\n            end\n        end\n        return { equipped = out, favorites = _favs }\n    end\n    local function loadCfg()\n        if not isfile or not readfile then return end\n        local ok1, exists = pcall(isfile, _CONFIG_FILE)\n        if not ok1 or not exists then return end\n        local ok2, raw = pcall(readfile, _CONFIG_FILE)\n        if not ok2 or not raw or raw == \"\" then return end\n        local ok3, dec = pcall(HttpService.JSONDecode, HttpService, raw)\n        if not ok3 or type(dec) ~= \"table\" then return end\n        if type(dec.favorites) == \"table\" then\n            _favs = dec.favorites\n        end\n        if type(dec.equipped) == \"table\" then\n            _eq = {}\n            for wn, cos in pairs(dec.equipped) do\n                _eq[wn] = {}\n                for ct, sd in pairs(cos) do\n                    if sd and sd.Name and cosLib.Cosmetics[sd.Name] then\n                        local cloned = mkCosmetic(sd.Name, ct, {\n                            inverted = sd.Inverted,\n                            favoritesOnly = sd.OnlyUseFavorites,\n                        })\n                        if cloned then\n                            _eq[wn][ct] = cloned\n                        end\n                    end\n                end\n                if not next(_eq[wn]) then _eq[wn] = nil end\n            end\n        end\n    end\n    local function saveCfg()\n        if not writefile or _saveLock then return end\n        _saveLock = true\n        task.spawn(function()\n            task.wait(1)\n            local payload = stripForSave()\n            local ok, enc = pcall(HttpService.JSONEncode, HttpService, payload)\n            if ok then\n                pcall(writefile, _CONFIG_FILE, enc)\n            end\n            _saveLock = false\n        end)\n    end\n    loadCfg()\n    local origOwns = cosLib.OwnsCosmetic\n    cosLib.OwnsCosmetic = function(self, inv, nm, wep)\n        if isBlockedCosmeticName(nm) then\n            return origOwns(self, inv, nm, wep)\n        end\n        local c = cosLib.Cosmetics and cosLib.Cosmetics[nm]\n        if c and isCosUnlocked(c) then return true end\n        return origOwns(self, inv, nm, wep)\n    end\n    local origDatGet = datCtrl.Get\n    datCtrl.Get = function(self, key)\n        local val = origDatGet(self, key)\n        if key == \"CosmeticInventory\" then\n            local prx = {}\n            if val then\n                for k, v in pairs(val) do\n                    if not isBlockedCosmeticName(k) then\n                        local c = cosLib.Cosmetics[k]\n                        if not (c and c.Hidden) then\n                            prx[k] = v\n                        end\n                    end\n                end\n            end\n            return setmetatable(prx, {\n                __index = function(t, k)\n                    if isBlockedCosmeticName(k) then return nil end\n                    local c = cosLib.Cosmetics[k]\n                    if c and isCosUnlocked(c) then return true end\n                    if val then\n                        return val[k]\n                    end\n                    return nil\n                end,\n            })\n        end\n        if key == \"FavoritedCosmetics\" then\n            local res = val and table.clone(val) or {}\n            for wep, fv in pairs(_favs) do\n                res[wep] = res[wep] or {}\n                for nm, isFav in pairs(fv) do\n                    if not isBlockedCosmeticName(nm) then\n                        local c = cosLib.Cosmetics[nm]\n                        if c and isCosUnlocked(c) then\n                            res[wep][nm] = isFav\n                        end\n                    end\n                end\n            end\n            return res\n        end\n        return val\n    end\n    local origGetWep = datCtrl.GetWeaponData\n    if origGetWep then\n        datCtrl.GetWeaponData = function(self, wn)\n            local d = origGetWep(self, wn)\n            if not d then return nil end\n            local m = {}\n            for k, v in pairs(d) do m[k] = v end\n            m.Name = wn\n            if _eq[wn] then\n                for ct, cd in pairs(_eq[wn]) do\n                    if _unlockTypes[ct] then\n                        m[ct] = cd\n                    end\n                end\n            end\n            return m\n        end\n    end\n    local equipHookReady = false\n    local function installEquipHook()\n        if equipHookReady then return true end\n        if not hookmetamethod then return false end\n        local remotes  = ReplicatedStorage:FindFirstChild(\"Remotes\")\n        local dataRem  = remotes and remotes:FindFirstChild(\"Data\")\n        local equipRem = dataRem and dataRem:FindFirstChild(\"EquipCosmetic\")\n        local favRem   = dataRem and dataRem:FindFirstChild(\"FavoriteCosmetic\")\n        local emoteRem = dataRem and dataRem:FindFirstChild(\"EquipEmote\")\n        if not equipRem then return false end\n        local ok = pcall(function()\n            local onc\n            onc = hookmetamethod(game, \"__namecall\", function(self, ...)\n                if checkcaller() then return onc(self, ...) end\n                if getnamecallmethod() ~= \"FireServer\" then\n                    return onc(self, ...)\n                end\n                if self == equipRem then\n                    local a = {...}\n                    local done = false\n                    local forward = false\n                    local good, err = pcall(function()\n                        local wn   = a[1]\n                        local ct   = a[2]\n                        local cn   = a[3]\n                        local opts = a[4] or {}\n                        if cn and cn ~= \"None\" and cn ~= \"\" and cn ~= \"RANDOM_COSMETIC\" then\n                            local inv = datCtrl:Get(\"CosmeticInventory\")\n                            if inv and rawget(inv, cn) then\n                                return\n                            end\n                        end\n                        _eq[wn] = _eq[wn] or {}\n                        if not cn or cn == \"None\" or cn == \"\" or cn == \"RANDOM_COSMETIC\" then\n                            _eq[wn][ct] = nil\n                            if not next(_eq[wn]) then _eq[wn] = nil end\n                            forward = true\n                        else\n                            local cloned = mkCosmetic(cn, ct, {\n                                inverted = opts.IsInverted,\n                                favoritesOnly = opts.OnlyUseFavorites,\n                            })\n                            if cloned then _eq[wn][ct] = cloned end\n                        end\n                        task.defer(function()\n                            pcall(function() datCtrl.CurrentData:Replicate(\"WeaponInventory\") end)\n                        end)\n                        saveCfg()\n                        done = true\n                    end)\n                    if forward then\n                        return onc(self, ...)\n                    end\n                    if done then\n                        return\n                    end\n                    return onc(self, ...)\n                end\n                if self == emoteRem then\n                    local a = {...}\n                    local canFire = false\n                    pcall(function()\n                        for i = 1, 2 do\n                            local cand = a[i]\n                            if type(cand) == \"table\" then\n                                cand = cand.Name\n                            end\n                            if type(cand) == \"string\" and not isBlockedCosmeticName(cand) then\n                                local inv = datCtrl:Get(\"CosmeticInventory\")\n                                local raw = inv and rawget(inv, cand)\n                                if raw == true or type(raw) == \"table\" then\n                                    canFire = true\n                                end\n                            end\n                        end\n                    end)\n                    if canFire then\n                        return onc(self, ...)\n                    end\n                    return\n                end\n                if self == favRem then\n                    local a = {...}\n                    local canFire = false\n                    pcall(function()\n                        local nm = a[2]\n                        if type(nm) == \"string\" and not isBlockedCosmeticName(nm) then\n                            local inv = datCtrl:Get(\"CosmeticInventory\")\n                            local raw = inv and rawget(inv, nm)\n                            if raw == true or type(raw) == \"table\" then\n                                canFire = true\n                            else\n                                _favs[a[1]] = _favs[a[1]] or {}\n                                _favs[a[1]][nm] = a[3] or nil\n                                task.spawn(function()\n                                    pcall(function() datCtrl.CurrentData:Replicate(\"FavoritedCosmetics\") end)\n                                end)\n                                saveCfg()\n                            end\n                        end\n                    end)\n                    if canFire then\n                        return onc(self, ...)\n                    end\n                    return\n                end\n                return onc(self, ...)\n            end)\n        end)\n        if ok then\n            equipHookReady = true\n        end\n        return equipHookReady\n    end\n    if not installEquipHook() then\n        task.spawn(function()\n            for _ = 1, 120 do\n                task.wait(1)\n                if installEquipHook() then break end\n            end\n        end)\n    end\n    local ClientItemPath = PlayerScripts:FindFirstChild(\"Modules\")\n            and PlayerScripts.Modules:FindFirstChild(\"ClientReplicatedClasses\")\n            and PlayerScripts.Modules.ClientReplicatedClasses:FindFirstChild(\"ClientFighter\")\n            and PlayerScripts.Modules.ClientReplicatedClasses.ClientFighter:FindFirstChild(\"ClientItem\")\n    local cliItem = nil\n    if ClientItemPath then\n        pcall(function() cliItem = require(ClientItemPath) end)\n    end\n    if cliItem and cliItem._CreateViewModel then\n        local origCVM = cliItem._CreateViewModel\n        local function vmDataOf(vmRef, self)\n            local dk = self:ToEnum(\"Data\")\n            if vmRef and vmRef[dk] then\n                return vmRef[dk], true\n            end\n            if vmRef and vmRef.Data then\n                return vmRef.Data, false\n            end\n            return nil, false\n        end\n        cliItem._CreateViewModel = function(self, vmRef)\n            local wn = self.Name\n            local wp = self.ClientFighter and self.ClientFighter.Player\n            _buildingWep = (wp == LocalPlayer) and wn or nil\n            if wp == LocalPlayer and type(vmRef) == \"table\" then\n                pcall(function()\n                    local d, enumKeyed = vmDataOf(vmRef, self)\n                    if type(d) ~= \"table\" then return end\n                    if not _origCos[self] then\n                        if enumKeyed then\n                            _origCos[self] = {\n                                Skin  = d[self:ToEnum(\"Skin\")],\n                                Name  = d[self:ToEnum(\"Name\")],\n                                Charm = d[self:ToEnum(\"Charm\")],\n                                Wrap  = d[self:ToEnum(\"Wrap\")],\n                            }\n                        else\n                            _origCos[self] = {\n                                Skin  = d.Skin,\n                                Name  = d.Name,\n                                Charm = d.Charm,\n                                Wrap  = d.Wrap,\n                            }\n                        end\n                    end\n                end)\n            end\n            if wp == LocalPlayer and _eq[wn] then\n                local dk = self:ToEnum(\"Data\")\n                if vmRef[dk] then\n                    if _unlockTypes.Skin and _eq[wn].Skin then\n                        vmRef[dk][self:ToEnum(\"Skin\")] = _eq[wn].Skin\n                        vmRef[dk][self:ToEnum(\"Name\")] = _eq[wn].Skin.Name\n                    end\n                    if _unlockTypes.Charm and _eq[wn].Charm then vmRef[dk][self:ToEnum(\"Charm\")] = _eq[wn].Charm end\n                    if _unlockTypes.Wrap  and _eq[wn].Wrap  then vmRef[dk][self:ToEnum(\"Wrap\")]  = _eq[wn].Wrap  end\n                elseif vmRef.Data then\n                    if _unlockTypes.Skin  and _eq[wn].Skin  then vmRef.Data.Skin = _eq[wn].Skin; vmRef.Data.Name = _eq[wn].Skin.Name end\n                    if _unlockTypes.Charm and _eq[wn].Charm then vmRef.Data.Charm = _eq[wn].Charm end\n                    if _unlockTypes.Wrap  and _eq[wn].Wrap  then vmRef.Data.Wrap  = _eq[wn].Wrap  end\n                end\n            end\n            local r = origCVM(self, vmRef)\n            if wp == LocalPlayer and not _builtVMs[self] then\n                _builtVMs[self] = { repData = vmRef, vm = r }\n            end\n            _buildingWep = nil\n            return r\n        end\n    end\n    local origNew = nil\n    if ClientItemPath then\n        local vmMod = ClientItemPath:FindFirstChild(\"ClientViewModel\")\n        if vmMod then\n            local CVM = require(vmMod)\n            origNew = CVM.new\n            CVM.new = function(repData, cliItm)\n                local wp = cliItm.ClientFighter and cliItm.ClientFighter.Player\n                local wn = _buildingWep or cliItm.Name\n                if wp == LocalPlayer and not _origCos[cliItm] then\n                    pcall(function()\n                        local RCm = ModulesRS:FindFirstChild(\"ReplicatedClass\")\n                        if not RCm then return end\n                        local RC = require(RCm)\n                        local dk = RC:ToEnum(\"Data\")\n                        local d  = repData[dk]\n                        if type(d) == \"table\" then\n                            _origCos[cliItm] = {\n                                Skin  = d[RC:ToEnum(\"Skin\")],\n                                Name  = d[RC:ToEnum(\"Name\")],\n                                Charm = d[RC:ToEnum(\"Charm\")],\n                                Wrap  = d[RC:ToEnum(\"Wrap\")],\n                            }\n                        end\n                    end)\n                end\n                if wp == LocalPlayer and _eq[wn] then\n                    pcall(function()\n                        local RCm = ModulesRS:FindFirstChild(\"ReplicatedClass\")\n                        if not RCm then return end\n                        local RC = require(RCm)\n                        local dk = RC:ToEnum(\"Data\")\n                        repData[dk] = repData[dk] or {}\n                        local cos = _eq[wn]\n                        if _unlockTypes.Skin and cos.Skin then\n                            repData[dk][RC:ToEnum(\"Skin\")] = cos.Skin\n                            repData[dk][RC:ToEnum(\"Name\")] = cos.Skin.Name\n                        end\n                        if _unlockTypes.Charm and cos.Charm then repData[dk][RC:ToEnum(\"Charm\")] = cos.Charm end\n                        if _unlockTypes.Wrap  and cos.Wrap  then repData[dk][RC:ToEnum(\"Wrap\")]  = cos.Wrap  end\n                    end)\n                end\n                local vm = origNew(repData, cliItm)\n                if wp == LocalPlayer then\n                    _builtVMs[cliItm] = { repData = repData, vm = vm }\n                end\n                return vm\n            end\n        end\n    end\n    local function applyToRepData(cliItm, repData, useModded)\n        pcall(function()\n            local RCm = ModulesRS:FindFirstChild(\"ReplicatedClass\")\n            if not RCm then return end\n            local RC = require(RCm)\n            local dk = RC:ToEnum(\"Data\")\n            local d  = repData[dk]\n            if type(d) ~= \"table\" then return end\n            local sk = RC:ToEnum(\"Skin\")\n            local nm = RC:ToEnum(\"Name\")\n            local ch = RC:ToEnum(\"Charm\")\n            local wr = RC:ToEnum(\"Wrap\")\n            if useModded then\n                local wn  = cliItm.Name\n                local cos = _eq[wn]\n                if cos then\n                    if _unlockTypes.Skin  and cos.Skin  then d[sk] = cos.Skin;  d[nm] = cos.Skin.Name  end\n                    if _unlockTypes.Charm and cos.Charm then d[ch] = cos.Charm end\n                    if _unlockTypes.Wrap  and cos.Wrap  then d[wr] = cos.Wrap  end\n                end\n            else\n                local o = _origCos[cliItm]\n                if o then\n                    if o.Skin ~= nil then d[sk] = o.Skin else d[sk] = nil end\n                    if o.Name ~= nil then d[nm] = o.Name else d[nm] = nil end\n                    if o.Charm ~= nil then d[ch] = o.Charm else d[ch] = nil end\n                    if o.Wrap ~= nil then d[wr] = o.Wrap else d[wr] = nil end\n                end\n            end\n        end)\n    end\n    local function refreshVMs(useModded)\n        pcall(function()\n            for cli, b in pairs(_builtVMs) do\n                pcall(function()\n                    local wp = cli.ClientFighter and cli.ClientFighter.Player\n                    if wp ~= LocalPlayer then return end\n                    local rd = b.repData\n                    if not rd or type(rd) ~= \"table\" then return end\n                    applyToRepData(cli, rd, useModded)\n                    if b.vm then\n                        for _, m in ipairs({ \"_UpdateWrap\", \"_UpdateSkin\", \"_UpdateCosmetic\", \"_UpdateCosmetics\", \"UpdateWrap\", \"UpdateSkin\" }) do\n                            local fn = b.vm[m]\n                            if type(fn) == \"function\" then\n                                pcall(function() b.vm[m](b.vm) end)\n                            end\n                        end\n                    end\n                    if origNew then\n                        if b.vm and b.vm.Model then\n                            pcall(function() b.vm.Model:Destroy() end)\n                        end\n                        local nvm = origNew(rd, cli)\n                        _builtVMs[cli] = { repData = rd, vm = nvm }\n                        pcall(function() cli._ViewModel = nvm end)\n                        pcall(function() cli.ViewModel = nvm end)\n                    end\n                end)\n            end\n        end)\n        pcall(function() datCtrl.CurrentData:Replicate(\"WeaponInventory\") end)\n    end\n    local _changerOn = true\n    local _changerTypes = { \"Skin\", \"Charm\", \"Wrap\", \"Emote\" }\n    local function setSkinChanger(enabled)\n        enabled = (enabled == true)\n        _changerOn = enabled\n        for _, ct in ipairs(_changerTypes) do\n            _unlockTypes[ct] = enabled\n        end\n        task.spawn(function() refreshVMs(enabled) end)\n    end\n    getgenv().RivalsUnlockerAPI = {\n        SetUnlock = function(ctype, enabled)\n            if _unlockTypes[ctype] ~= nil then\n                _unlockTypes[ctype] = enabled and true or false\n            end\n            saveCfg()\n            task.spawn(function() refreshVMs(enabled == true) end)\n        end,\n        RestoreAll = function()\n            refreshVMs(false)\n        end,\n        SetEnabled = setSkinChanger,\n    }\n    return true\nend\nlocal function installEmotePlayback(cosLib, genuineOwns)\n    local Players     = game:GetService(\"Players\")\n    local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")\n    local LocalPlayer = Players.LocalPlayer\n    local PlayerScripts = LocalPlayer:WaitForChild(\"PlayerScripts\", 10)\n    local Controllers   = PlayerScripts and PlayerScripts:FindFirstChild(\"Controllers\")\n    local ModulesRS     = ReplicatedStorage:FindFirstChild(\"Modules\")\n    if not Controllers or not ModulesRS then return false end\n    local EmoteController, FighterController, PlayerDataController\n    pcall(function()\n        local e = Controllers:FindFirstChild(\"EmoteController\")\n        local f = Controllers:FindFirstChild(\"FighterController\")\n        local d = Controllers:FindFirstChild(\"PlayerDataController\")\n        if e then EmoteController = require(e) end\n        if f then FighterController = require(f) end\n        if d then PlayerDataController = require(d) end\n    end)\n    if not EmoteController then return false end\n    local isLocalEmoting = false\n    local localEmoteObject = nil\n    local currentLocalEmote = nil\n    local runningConnection = nil\n    local previousCameraMode = nil\n    local previousMinZoom = nil\n    local function safeFire(signal)\n        if not signal then return end\n        if type(signal) == \"table\" then\n            if type(signal.Fire) == \"function\" then\n                pcall(function() signal:Fire() end)\n            elseif type(signal.fire) == \"function\" then\n                pcall(function() signal:fire() end)\n            end\n        elseif typeof(signal) == \"Instance\" and signal:IsA(\"BindableEvent\") then\n            pcall(function() signal:Fire() end)\n        end\n    end\n    local unhookEntity\n    local hookedEntity = nil\n    local oldIsEmoting = nil\n    local oldGetCurrentEmote = nil\n    local function stopCurrentLocalEmote()\n        if not isLocalEmoting then return end\n        isLocalEmoting = false\n        localEmoteObject = nil\n        pcall(function()\n            if previousCameraMode ~= nil then\n                LocalPlayer.CameraMode = previousCameraMode\n                previousCameraMode = nil\n            end\n            if previousMinZoom ~= nil then\n                LocalPlayer.CameraMinZoomDistance = previousMinZoom\n                previousMinZoom = nil\n            end\n        end)\n        local fighter = FighterController and FighterController:GetFighter(LocalPlayer)\n        local entity = fighter and fighter.Entity\n        if entity and entity.EmoteStatusChanged then\n            safeFire(entity.EmoteStatusChanged)\n        end\n        if currentLocalEmote then\n            pcall(function() currentLocalEmote:Destroy() end)\n            currentLocalEmote = nil\n        end\n    end\n    local function setupHumanoidMonitoring(character)\n        if not character then return end\n        local humanoid = character:WaitForChild(\"Humanoid\", 10)\n        if not humanoid then return end\n        if runningConnection then\n            runningConnection:Disconnect()\n            runningConnection = nil\n        end\n        runningConnection = humanoid.Running:Connect(function(speed)\n            if speed > 0.1 and isLocalEmoting then\n                stopCurrentLocalEmote()\n            end\n        end)\n    end\n    setupHumanoidMonitoring(LocalPlayer.Character)\n    LocalPlayer.CharacterAdded:Connect(function(character)\n        stopCurrentLocalEmote()\n        setupHumanoidMonitoring(character)\n    end)\n    local oldCanEmote = EmoteController.CanEmote\n    EmoteController.CanEmote = function(self, p2)\n        local ok, res = pcall(oldCanEmote, self, p2)\n        if ok and res then\n            return true\n        end\n        local fighter = FighterController and FighterController:GetFighter(LocalPlayer)\n        if fighter and fighter.IsLocalPlayer and fighter:IsAlive() then\n            local entity = fighter.Entity\n            if entity and not entity:Get(\"IsFrozen\") then\n                return true\n            end\n        end\n        return false\n    end\n    local function getLocalFighterEntity()\n        local fighter = FighterController and FighterController:GetFighter(LocalPlayer)\n        if fighter and fighter.IsLocalPlayer then\n            return fighter.Entity\n        end\n        return nil\n    end\n    unhookEntity = function()\n        if hookedEntity and oldIsEmoting then\n            pcall(function() hookedEntity.IsEmoting = oldIsEmoting end)\n        end\n        if hookedEntity and oldGetCurrentEmote then\n            pcall(function() hookedEntity.GetCurrentEmote = oldGetCurrentEmote end)\n        end\n        hookedEntity = nil\n        oldIsEmoting = nil\n        oldGetCurrentEmote = nil\n    end\n    local function hookEntity(entity)\n        if not entity then return end\n        if hookedEntity == entity then return end\n        if hookedEntity and hookedEntity ~= entity then\n            unhookEntity()\n        end\n        hookedEntity = entity\n        oldIsEmoting = entity.IsEmoting\n        oldGetCurrentEmote = entity.GetCurrentEmote\n        entity.IsEmoting = function(self, ...)\n            if isLocalEmoting then return true end\n            return oldIsEmoting(self, ...)\n        end\n        entity.GetCurrentEmote = function(self, ...)\n            if isLocalEmoting and localEmoteObject then\n                return localEmoteObject\n            end\n            return oldGetCurrentEmote(self, ...)\n        end\n    end\n    local oldUseEmoteByName = EmoteController.UseEmoteByName\n    EmoteController.UseEmoteByName = function(self, emoteName)\n        stopCurrentLocalEmote()\n        local inv = PlayerDataController:Get(\"CosmeticInventory\")\n        local raw = inv and rawget(inv, emoteName)\n        local ownsEmote = raw == true or type(raw) == \"table\"\n        if not ownsEmote and not _unlockTypes.Emote then\n            if self then\n                pcall(function() self._equipping_items_cooldown = tick() + 0.5 end)\n            end\n            return\n        end\n        if ownsEmote and oldUseEmoteByName then\n            pcall(function() oldUseEmoteByName(self, emoteName) end)\n        elseif not ownsEmote and self then\n            pcall(function() self._equipping_items_cooldown = tick() + 0.5 end)\n        end\n        if not ownsEmote then\n            task.spawn(function()\n                local EmotesFolder = ModulesRS:FindFirstChild(\"Emotes\")\n                local emoteModule = EmotesFolder and EmotesFolder:FindFirstChild(emoteName)\n                local character = LocalPlayer.Character\n                local humanoid = character and character:FindFirstChildOfClass(\"Humanoid\")\n                if emoteModule and humanoid then\n                    task.wait(0.1)\n                    pcall(function()\n                        currentLocalEmote = require(emoteModule).new(humanoid)\n                        previousCameraMode = LocalPlayer.CameraMode\n                        previousMinZoom = LocalPlayer.CameraMinZoomDistance\n                        LocalPlayer.CameraMode = Enum.CameraMode.Classic\n                        LocalPlayer.CameraMinZoomDistance = 8\n                        isLocalEmoting = true\n                        localEmoteObject = currentLocalEmote\n                        local entity = getLocalFighterEntity()\n                        if entity then\n                            hookEntity(entity)\n                            if entity.EmoteStatusChanged then\n                                safeFire(entity.EmoteStatusChanged)\n                            end\n                        end\n                        task.defer(currentLocalEmote.Simulate, currentLocalEmote)\n                        currentLocalEmote.Destroying:Wait()\n                        if isLocalEmoting then\n                            stopCurrentLocalEmote()\n                        end\n                        unhookEntity()\n                    end)\n                end\n            end)\n        end\n    end\n    return true\nend\nlocal function tryInstall()\n    if _installDone then return true end\n    local Players = game:GetService(\"Players\")\n    local LocalPlayer = Players.LocalPlayer\n    if not LocalPlayer then return false end\n    local rs = game:GetService(\"ReplicatedStorage\")\n    if not rs:FindFirstChild(\"Modules\") then return false end\n    local cosLib = nil\n    pcall(function()\n        local c = rs.Modules:FindFirstChild(\"CosmeticLibrary\")\n        if c then cosLib = require(c) end\n    end)\n    if not cosLib then return false end\n    local genuineOwns = cosLib.OwnsCosmetic\n    local ok, res = pcall(installUnlockAll)\n    if ok and res == true then\n        pcall(installEmotePlayback, cosLib, genuineOwns)\n        _installDone = true\n        return true\n    end\n    return false\nend\ntask.spawn(function()\n    for _ = 1, 40 do\n        if tryInstall() then break end\n        task.wait(0.5)\n    end\nend)")
            chunk()
        end)
    end)
    local Players4 = game:GetService("Players")
    local CollectionService = game:GetService("CollectionService")
    local localPlayer2 = Players4.LocalPlayer
    local currentCamera = workspace.CurrentCamera
    local tbl4 = {}
    local tbl5 = {}
    local tbl6 = {}
    local tbl7 = {}
    local drawingCircle = Drawing.new("Circle")
    drawingCircle.Visible = false
    local genv5 = getgenv()
    drawingCircle.Radius = genv5.Config.FOVRadius
    drawingCircle.Color = color
    drawingCircle.Thickness = 1
    drawingCircle.Filled = false
    local value = nil
    local value2 = nil
    if not pcall(function()
        local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
        value = require(ReplicatedStorage2.Modules.Utility)
        value2 = value.Raycast
    end) then
        warn("Failed to load Utility module, silent aim may not work")
    end
    local tbl8 = {}
    tbl8[1] = "Head"
    tbl8[2] = "HumanoidRootPart"
    tbl8[3] = "LeftUpperArm"
    tbl8[4] = "RightUpperArm"
    tbl8[5] = "LeftUpperLeg"
    tbl8[6] = "RightUpperLeg"
    local tbl82 = tbl8
    local function getEnemyRegistry2()
        if _G.EnemyRegistry then
            return _G.EnemyRegistry
        end
        if _G.Fighters then
            return _G.Fighters
        end
        if _G.fighters then
            return _G.fighters
        else
            return nil
        end
    end
    local function getTeamId2(player)
        local attribute = player:GetAttribute("TeamID")
        if attribute then
            return attribute
        end
        if player.Team then
            return player.Team.Name
        else
            return nil
        end
    end
    local function isEnemy(player)
        if player == localPlayer2 then
            return false
        end
        if not getgenv().Config.TeamCheck then
            return true
        end
        local tbl9 = getEnemyRegistry2()
        local result = getTeamId2(localPlayer2)
        if tbl9 and tbl9.byPlayer then
            local entry = tbl9.byPlayer[player]
            if entry then
                return entry.isEnemy == true
            end
        end
        if tbl9 and tbl9.enemies then
            for key in pairs(tbl9.enemies) do
                if key == player then
                    return true
                end
            end
        end
        local result2 = getTeamId2(player)
        if result2 and result then
            return result2 ~= result
        else
            local character = player.Character
            if character then
                if character:FindFirstChild("Enemy") or character:GetAttribute("IsEnemy") then
                    return true
                end
            end
            return true
        end
    end
    local function isAlive(instance)
        if not instance then
            return false
        end
        local humanoid = instance:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            return false
        end
        if humanoid.Health <= 0 then
            return false
        else
            return true
        end
    end
    local function getAimPart(instance)
        if not isAlive(instance) then
            return nil
        end
        local hitPart = getgenv().Config.HitPart
        if hitPart == "Random" then
            local entry = tbl82[math.random(1, #tbl82)]
            return instance:FindFirstChild(entry)
        elseif hitPart == "Body" then
            return instance:FindFirstChild("HumanoidRootPart")
        else
            return instance:FindFirstChild(hitPart)
        end
    end
    local raycastParams2 = RaycastParams.new()
    raycastParams2.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams2.IgnoreWater = true
    local value3 = nil
    local tbl9 = {}
    tbl9.__mode = "k"
    local obj = setmetatable({}, tbl9)
    local function hasLineOfSight(arg1, part7)
        if not part7 or not part7:IsA("BasePart") then
            return false
        end
        local startTime = tick()
        local entry = obj[part7]
        if entry and startTime - entry[1] < 0.1 then
            return entry[2]
        end
        if value3 ~= localPlayer2.Character then
            value3 = localPlayer2.Character
            raycastParams2.FilterDescendantsInstances = {localPlayer2.Character}
        end
        local position = part7.Position
        local diff = position - arg1
        local magnitude = diff.Magnitude
        diff = diff.Unit
        local rayResult = workspace:Raycast(arg1, diff * magnitude, raycastParams2)
        local isDescendant
        if not rayResult then
            isDescendant = true
        else
            local instance = rayResult.Instance
            local parent = part7:IsDescendantOf(workspace) and part7.Parent
            while parent and not parent:IsA("Model") do
                parent = parent.Parent
            end
            if parent and parent:IsA("Model") then
                isDescendant = instance:IsDescendantOf(parent)
            else
                isDescendant = false
            end
        end
        obj[part7] = {startTime, isDescendant}
        return isDescendant
    end
    local function helper31(arg1)
        local player = arg1
        if player == localPlayer2 then
        else
            local drawingText = Drawing.new("Text")
            drawingText.Color = color
            drawingText.Size = 14
            drawingText.Center = true
            drawingText.Outline = true
            local color10 = Color3.fromRGB(0, 0, 0)
            drawingText.OutlineColor = color10
            drawingText.Visible = false
            tbl5[player] = drawingText
            local highlight = Instance.new("Highlight")
            local color11 = color
            highlight.FillColor = color11
            highlight.OutlineColor = color11
            highlight.FillTransparency = 0.8
            highlight.OutlineTransparency = 0
            highlight.Enabled = false
            local CoreGui = game:GetService("CoreGui")
            highlight.Parent = CoreGui
            tbl4[player] = highlight
            if player.Character then
                pcall(function()
                    highlight.Adornee = player.Character
                end)
            end
            local renderStepped = RunService.RenderStepped
            local cameraController = renderStepped:Connect(function()
                if not Players4 then
                    local playerScripts = player.PlayerScripts
                    Players4 = require(playerScripts:FindFirstChild("CameraController", true))
                end
                local players4 = Players4
                local part7 = players4:GetCameraCFrame()
                if not part7 then
                    return nil
                else
                    return part7.Position + Vector3.new(0, 0.6, 0), part7.LookVector
                end
            end)
            tbl6[player] = cameraController
        end
    end
    local players4 = Players4
    local callback, iterState, iterKey = ipairs(players4:GetPlayers())
    local result, ret2 = callback(iterState, iterKey)
    local result2 = result
    if result2 ~= nil then
        while true do
            helper31(ret2)
            local value4
            value4, ret2 = callback(iterState, result2)
            result2 = value4
            if result2 == nil then
                break
            end
        end
    end
    local playerAdded = Players4.PlayerAdded
    playerAdded:Connect(function(arg1)
        helper31(arg1)
    end)
    local playerRemoving = Players4.PlayerRemoving
    playerRemoving:Connect(function(arg1)
        local entry = tbl6[arg1]
        if entry then
            entry:Disconnect()
            tbl6[arg1] = nil
        end
        local entry2 = tbl4[arg1]
        if entry2 then
            pcall(function()
                entry2:Destroy()
            end)
            tbl4[arg1] = nil
        end
        local entry3 = tbl5[arg1]
        if entry3 then
            entry3:Remove()
            tbl5[arg1] = nil
        end
        tbl7[arg1] = nil
    end)
    local renderStepped = RunService.RenderStepped
    renderStepped:Connect(function()
        local currentCamera2 = workspace.CurrentCamera
        if currentCamera2 then
            currentCamera = currentCamera2
        end
        local config = getgenv().Config
        if config.ShowFOV then
            local viewportSize = currentCamera2 and currentCamera2.ViewportSize or Vector2.new(0, 0)
            local drawingCircle2 = drawingCircle
            drawingCircle2.Position = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
            drawingCircle2.Radius = config.FOVRadius
            drawingCircle2.Visible = true
        else
            drawingCircle.Visible = false
        end
    end)
    local preSimulation = RunService.PreSimulation
    preSimulation:Connect(function(arg1)
        local movementModule2, callback2
        movementModule2 = movementModule
        callback2, movementModule2 = movementModule2.Update, arg1
        callback2(movementModule2)
    end)
    local renderStepped2 = RunService.RenderStepped
    renderStepped2:Connect(function()
        local movementModule2, blankFlightVelocity
        movementModule2 = movementModule
        blankFlightVelocity = movementModule2.BlankFlightVelocity
        blankFlightVelocity()
    end)
    local visualHooks = {}
    visualHooks.Modules = {}
    visualHooks.Vignette = nil
    visualHooks.Tracers = nil
    visualHooks.Muzzle = nil
    local scope = {}
    scope.OverlayHidden = false
    scope.ReticleHidden = false
    scope.OverlayDirty = false
    scope.ReticleDirty = false
    scope.Restore = nil
    visualHooks.Scope = scope
    local crosshair = {}
    crosshair.HitmarkerVisible = nil
    crosshair.Restore = nil
    visualHooks.Crosshair = crosshair
    visualHooks.Flashbang = nil
    visualHooks.Burn = nil
    visualHooks.ReplicatedRestore = nil
    local visualHooksModule = visualHooks
    visualHooksModule.TracerSentinel = "_Tracers\000NoGunTracers"
    local muzzleStub = {}
    muzzleStub.PlayParticles = function() end
    visualHooksModule.MuzzleStub = muzzleStub
    local modulePaths = {}
    local scope2 = {}
    scope2[1] = "Modules"
    scope2[2] = "ClientReplicatedClasses"
    scope2[3] = "ClientFighter"
    scope2[4] = "ClientItem"
    scope2[5] = "ItemInterface"
    scope2[6] = "Mouse"
    scope2[7] = "Scope"
    modulePaths.Scope = scope2
    local gun = {}
    gun[1] = "Modules"
    gun[2] = "ItemTypes"
    gun[3] = "Gun"
    modulePaths.Gun = gun
    local clientViewModel = {}
    clientViewModel[1] = "Modules"
    clientViewModel[2] = "ClientReplicatedClasses"
    clientViewModel[3] = "ClientFighter"
    clientViewModel[4] = "ClientItem"
    clientViewModel[5] = "ClientViewModel"
    modulePaths.ClientViewModel = clientViewModel
    local crosshair2 = {}
    crosshair2[1] = "Modules"
    crosshair2[2] = "Crosshair"
    modulePaths.Crosshair = crosshair2
    local other = {}
    other[1] = "Modules"
    other[2] = "ClientReplicatedClasses"
    other[3] = "ClientFighter"
    other[4] = "ClientItem"
    other[5] = "ItemInterface"
    other[6] = "Other"
    modulePaths.Other = other
    visualHooksModule.ModulePaths = modulePaths
    visualHooksModule.RequireModule = function(arg1)
        if visualHooksModule.Modules[arg1] then
            return visualHooksModule.Modules[arg1]
        end
        local modulePath = visualHooksModule.ModulePaths[arg1]
        if not modulePath then
            return nil
        end
        local localPlayer3 = localPlayer
        local playerScripts = localPlayer3:FindFirstChild("PlayerScripts")
        if not playerScripts then
            return nil
        end
        local callback2, iterState2, iterKey2 = ipairs(modulePath)
        local result3, ret22 = callback2(iterState2, iterKey2)
        local result32 = result3
        if result32 ~= nil then
            while true do
                local playerScripts2 = playerScripts
                playerScripts = playerScripts2:FindFirstChild(ret22)
                if not playerScripts then
                    break
                end
                local value4
                value4, ret22 = callback2(iterState2, result32)
                result32 = value4
                if result32 == nil then
                    local value5, value6
                    value5, value6 = pcall(require, playerScripts)
                    local value52
                    value52 = value5
                    if value52 then
                        local typeName4
                        typeName4 = type(value6)
                        value52 = typeName4 == "table"
                        if value52 then
                            visualHooksModule.Modules[arg1] = value6
                            return value6
                        else
                            return nil
                        end
                    elseif value52 then
                        visualHooksModule.Modules[arg1] = value6
                        return value6
                    else
                        return nil
                    end
                end
            end
            return nil
        end
        local value4, value5
        value4, value5 = pcall(require, playerScripts)
        local value42
        value42 = value4
        if value42 then
            local typeName4
            typeName4 = type(value5)
            value42 = typeName4 == "table"
        end
        if value42 then
            visualHooksModule.Modules[arg1] = value5
            return value5
        else
            return nil
        end
    end
    visualHooksModule.ReadConstant = function(arg1, arg2)
        local ok, result3 = pcall(debug.getconstants, arg1)
        if not ok then
            return nil
        else
            return result3[arg2]
        end
    end
    visualHooksModule.EnsureScopeHook = function()
        local scope3 = visualHooksModule.Scope
        local cond3 = scope3.Restore ~= nil
        if not cond3 then
            local overlayHidden = scope3.OverlayHidden or scope3.ReticleHidden
            cond3 = not overlayHidden
        end
        if cond3 then
            return
        end
        local module = visualHooksModule.RequireModule("Scope")
        local original = module and rawget(module, "SetActive") or nil
        local typeName4 = type(original)
        if typeName4 ~= "function" then
        else
            rawset(module, "SetActive", function(arg1, arg2)
                local callback2 = coroutine.wrap(original)
                callback2(arg1, arg2)
                if not rawget(arg1, "_is_scope_active") then
                else
                    if scope3.OverlayDirty then
                        local overlayHidden = not scope3.OverlayHidden
                        local drawing = rawget(arg1, "CircleFrame")
                        local drawing2 = rawget(arg1, "BlurFrame")
                        if drawing then
                            drawing.Visible = overlayHidden
                        end
                        if drawing2 then
                            drawing2.Visible = overlayHidden
                        end
                    end
                    if scope3.ReticleDirty then
                        local drawing = rawget(arg1, "ReticleContainer")
                        if drawing then
                            drawing.Visible = not scope3.ReticleHidden
                        end
                    end
                end
            end)
            local restore = {}
            restore.class = module
            restore.original = original
            scope3.Restore = restore
        end
    end
    visualHooksModule.RevertScopeHook = function()
        local scope3 = visualHooksModule.Scope
        local restore = scope3.Restore
        if not restore then
        else
            scope3.Restore = nil
            rawset(restore.class, "SetActive", restore.original)
        end
    end
    visualHooksModule.SetScopeOverlayHidden = function(enabled)
        local scope3 = visualHooksModule.Scope
        scope3.OverlayHidden = enabled
        scope3.OverlayDirty = true
        visualHooksModule.EnsureScopeHook()
    end
    visualHooksModule.SetScopeReticleHidden = function(enabled)
        local scope3 = visualHooksModule.Scope
        scope3.ReticleHidden = enabled
        scope3.ReticleDirty = true
        visualHooksModule.EnsureScopeHook()
    end
    visualHooksModule.SetGunTracersHidden = function(enabled)
        if enabled then
            if visualHooksModule.Tracers then
                return
            end
            local module = visualHooksModule.RequireModule("Gun")
            local original = module and rawget(module, "_Tracers") or nil
            local typeName4 = type(original)
            if typeName4 ~= "function" then
                return
            end
            rawset(module, "_Tracers", function() end)
            local tracers = {}
            tracers.class = module
            tracers.original = original
            visualHooksModule.Tracers = tracers
        else
            local tracers = visualHooksModule.Tracers
            if not tracers then
                return
            end
            visualHooksModule.Tracers = nil
            rawset(tracers.class, "_Tracers", tracers.original)
        end
    end
    visualHooksModule.SetMuzzleFlashHidden = function(enabled)
        if enabled then
            if visualHooksModule.Muzzle then
                return
            end
            local module = visualHooksModule.RequireModule("ClientViewModel")
            local method = module and rawget(module, "MuzzleFlash") or nil
            local typeName4 = type(method)
            if typeName4 ~= "function" then
                return
            end
            local ok, result3 = pcall(debug.getupvalue, method, 2)
            local cond3 = not ok
            if not cond3 then
                local typeName5 = type(result3)
                cond3 = typeName5 ~= "table"
            end
            if cond3 then
                return
            end
            pcall(debug.setupvalue, method, 2, visualHooksModule.MuzzleStub)
            local muzzle = {}
            muzzle.method = method
            muzzle.value = result3
            visualHooksModule.Muzzle = muzzle
        else
            local muzzle = visualHooksModule.Muzzle
            if not muzzle then
                return
            end
            visualHooksModule.Muzzle = nil
            pcall(debug.setupvalue, muzzle.method, 2, muzzle.value)
        end
    end
    visualHooksModule.SetVignetteHidden = function(enabled)
        if enabled then
            if visualHooksModule.Vignette then
                return
            end
            local module = visualHooksModule.RequireModule("Other")
            local method = module and rawget(module, "Update") or nil
            local typeName4 = type(method)
            if typeName4 ~= "function" then
                return
            end
            local readConstant = visualHooksModule.ReadConstant(method, 2)
            local typeName5 = type(readConstant)
            if typeName5 ~= "number" then
                return
            end
            pcall(debug.setconstant, method, 2, 999)
            local vignette = {}
            vignette.method = method
            vignette.index = 2
            vignette.value = readConstant
            visualHooksModule.Vignette = vignette
        else
            local vignette = visualHooksModule.Vignette
            if not vignette then
                return
            end
            visualHooksModule.Vignette = nil
            pcall(debug.setconstant, vignette.method, vignette.index, vignette.value)
        end
    end
    visualHooksModule.EnsureCrosshairHook = function(...)
        local crosshair3 = visualHooksModule.Crosshair
        if crosshair3.Restore ~= nil then
            return
        end
        if crosshair3.HitmarkerVisible == nil and crosshair3.CrosshairVisible == nil then
            return
        end
        local module = visualHooksModule.RequireModule("Crosshair")
        local original = module and rawget(module, "_Update") or nil
        local typeName4 = type(original)
        if typeName4 ~= "function" then
        else
            rawset(module, "_Update", function(arg1, ...)
                local callback2 = coroutine.wrap(original)
                callback2(arg1, ...)
                if rawget(arg1, "_destroyed") then
                    return
                end
                local instance = rawget(arg1, "Frame")
                local typeName5 = typeof(instance)
                if typeName5 ~= "Instance" then
                else
                    if crosshair3.CrosshairVisible ~= nil then
                        local foreground = instance:FindFirstChild("Foreground")
                        local background = instance:FindFirstChild("Background")
                        if foreground then
                            foreground.Visible = crosshair3.CrosshairVisible
                        end
                        if background then
                            background.Visible = crosshair3.CrosshairVisible
                        end
                    end
                    if crosshair3.HitmarkerVisible ~= nil then
                        local hitmarker = instance:FindFirstChild("Hitmarker")
                        if hitmarker then
                            hitmarker.Visible = crosshair3.HitmarkerVisible
                        end
                    end
                end
            end)
            local restore = {}
            restore.class = module
            restore.original = original
            crosshair3.Restore = restore
        end
    end
    visualHooksModule.RevertCrosshairHook = function()
        local crosshair3 = visualHooksModule.Crosshair
        local restore = crosshair3.Restore
        if not restore then
        else
            crosshair3.Restore = nil
            rawset(restore.class, "_Update", restore.original)
        end
    end
    visualHooksModule.EachItemCrosshair = function(callback2)
        local fighterController = VisualModules.FighterController
        if not fighterController then
            return
        end
        local fighter = fighterController:GetFighter(localPlayer)
        local typeName4 = type(fighter)
        if typeName4 ~= "table" then
        else
            local tbl10 = rawget(fighter, "Items") or {}
            local callback3, iterState2, iterKey2 = pairs(tbl10)
            local result3, ret22 = callback3(iterState2, iterKey2)
            local result32 = result3
            if result32 ~= nil then
                while true do
                    local typeName5 = type(ret22)
                    local value4 = typeName5 == "table" and rawget(ret22, "ItemInterface") or nil
                    local typeName6 = type(value4)
                    local value5 = typeName6 == "table" and rawget(value4, "Mouse") or nil
                    local typeName7 = type(value5)
                    local value6 = typeName7 == "table" and rawget(value5, "MouseCrosshair") or nil
                    local typeName8 = type(value6)
                    local value7 = typeName8 == "table" and rawget(value6, "Crosshair") or nil
                    local typeName9 = type(value7)
                    local cond3 = typeName9 == "table"
                    if cond3 then
                        local value8 = rawget(value7, "_destroyed")
                        cond3 = not value8
                    end
                    if cond3 then
                        callback2(value7)
                    end
                    local value8
                    value8, ret22 = callback3(iterState2, result32)
                    result32 = value8
                    if result32 == nil then
                        break
                    end
                end
            end
        end
    end
    visualHooksModule.SetHitmarkerHidden = function(enabled)
        local crosshair3 = visualHooksModule.Crosshair
        local hitmarkerVisible = enabled and false or nil
        if crosshair3.HitmarkerVisible == hitmarkerVisible then
        else
            crosshair3.HitmarkerVisible = hitmarkerVisible
            visualHooksModule.EachItemCrosshair(function(arg1)
                local instance = rawget(arg1, "Frame")
                local typeName4 = typeof(instance)
                if typeName4 ~= "Instance" then
                else
                    local hitmarker = instance:FindFirstChild("Hitmarker")
                    if hitmarker then
                        hitmarker.Visible = hitmarkerVisible ~= false
                    end
                end
            end)
            if hitmarkerVisible == nil then
                visualHooksModule.RevertCrosshairHook()
            else
                visualHooksModule.EnsureCrosshairHook()
            end
        end
    end
    visualHooksModule.SetupReplicationHook = function(...)
        if visualHooksModule.ReplicatedRestore then
            return
        end
        local modules, result3 = pcall(function()
            local playerScripts = localPlayer.PlayerScripts
            local modules2 = playerScripts:WaitForChild("Modules")
            return require(modules2:WaitForChild("ReplicatedController"))
        end)
        local cond3 = not modules
        if not cond3 then
            local typeName4 = type(result3)
            cond3 = typeName4 ~= "table"
        end
        if cond3 then
            return
        end
        local original = rawget(result3, "_ObjectChanged")
        local typeName4 = type(original)
        if typeName4 ~= "function" then
        else
            local replicatedRestore = {}
            replicatedRestore.controller = result3
            replicatedRestore.original = original
            visualHooksModule.ReplicatedRestore = replicatedRestore
            result3._ObjectChanged = function(arg1, arg2, arg3, ...)
                local value4 = arg3
                local tbl10 = {}
                __setlist(tbl10, 1, {...})
                local tbl102 = tbl10
                local genv6 = getgenv()
                if genv6.Config.NoFlashbang then
                    local modules2, result4 = pcall(function()
                        local playerScripts = localPlayer.PlayerScripts
                        local modules3 = playerScripts:WaitForChild("Modules")
                        local enumLibrary = require(modules3:WaitForChild("EnumLibrary"))
                        return enumLibrary:ToEnum(value4)
                    end)
                    if modules2 and result4 == "ItemChanged" and tbl102[1.0] then
                        local modules3, result5 = pcall(function()
                            local playerScripts = localPlayer.PlayerScripts
                            local modules4 = playerScripts:WaitForChild("Modules")
                            local enumLibrary = require(modules4:WaitForChild("EnumLibrary"))
                            return enumLibrary:ToEnum(tbl102[1.0])
                        end)
                        if modules3 and result5 == "BlindEffect" then
                            return
                        end
                    end
                end
                local genv7 = getgenv()
                if genv7.Config.NoBurnEffect then
                    local modules2, result4 = pcall(function()
                        local playerScripts = localPlayer.PlayerScripts
                        local modules3 = playerScripts:WaitForChild("Modules")
                        local enumLibrary = require(modules3:WaitForChild("EnumLibrary"))
                        return enumLibrary:ToEnum(value4)
                    end)
                    if modules2 and result4 == "EntityChanged" and tbl102[1.0] then
                        local modules3, result5 = pcall(function()
                            local playerScripts = localPlayer.PlayerScripts
                            local modules4 = playerScripts:WaitForChild("Modules")
                            local enumLibrary = require(modules4:WaitForChild("EnumLibrary"))
                            return enumLibrary:ToEnum(tbl102[1.0])
                        end)
                        if modules3 and result5 == "BurnEffect" then
                            local playerScripts = localPlayer.PlayerScripts
                            local controllers = playerScripts:WaitForChild("Controllers")
                            local fighterController = require(controllers:WaitForChild("FighterController"))
                            local localFighter = fighterController.LocalFighter
                            if localFighter and localFighter.Entity then
                                local value5 = rawget(localFighter.Entity, "ObjectID")
                                if value5 and value5 == arg2 then
                                    return
                                end
                            end
                        end
                    end
                end
                return original(arg1, arg2, value4, table.unpack(tbl102))
            end
        end
    end
    visualHooksModule.RefreshAll = function()
        local setVignetteHidden = visualHooksModule.SetVignetteHidden
        local genv6 = getgenv()
        setVignetteHidden(genv6.Config.NoVignette)
        local setScopeOverlayHidden = visualHooksModule.SetScopeOverlayHidden
        local genv7 = getgenv()
        setScopeOverlayHidden(genv7.Config.NoScopeOverlay)
        local setScopeReticleHidden = visualHooksModule.SetScopeReticleHidden
        local genv8 = getgenv()
        setScopeReticleHidden(genv8.Config.NoScopeReticle)
        local setGunTracersHidden = visualHooksModule.SetGunTracersHidden
        local genv9 = getgenv()
        setGunTracersHidden(genv9.Config.NoGunTracers)
        local setMuzzleFlashHidden = visualHooksModule.SetMuzzleFlashHidden
        local genv10 = getgenv()
        setMuzzleFlashHidden(genv10.Config.NoMuzzleFlash)
        local setHitmarkerHidden = visualHooksModule.SetHitmarkerHidden
        local genv11 = getgenv()
        setHitmarkerHidden(genv11.Config.NoHitmarker)
        visualHooksModule.SetupReplicationHook()
    end
    task.spawn(function()
        task.wait(3)
        visualHooksModule.RefreshAll()
    end)
    task.spawn(function()
        while true do
            if not task.wait(1) then
                break
            end
            visualHooksModule.RefreshAll()
        end
    end)
    local tbl10 = {}
    tbl10.CameraController = nil
    tbl10.FighterController = nil
    tbl10.ViewModelAnimator = nil
    tbl10.EnumLibrary = nil
    tbl10.ItemLibrary = nil
    local tbl102 = tbl10
    local function helper32(list)
        local callback2, iterState2, iterKey2 = ipairs(list)
        local result3, ret22 = callback2(iterState2, iterKey2)
        local result32 = result3
        if result32 ~= nil then
            while true do
                local ok, result4 = pcall(function()
                    local playerScripts = localPlayer.PlayerScripts
                    local callback3, iterState3, iterKey3 = ipairs(ret22)
                    local result5, ret23 = callback3(iterState3, iterKey3)
                    local result52 = result5
                    if result52 ~= nil then
                        while true do
                            local playerScripts2 = playerScripts
                            playerScripts = playerScripts2:FindFirstChild(ret23)
                            if not playerScripts then
                                break
                            end
                            local value4
                            value4, ret23 = callback3(iterState3, result52)
                            result52 = value4
                            if result52 == nil then
                                return playerScripts
                            end
                        end
                        return nil
                    end
                    return playerScripts
                end)
                if ok and result4 then
                    local value4, value5
                    value4, value5 = pcall(require, result4)
                    local value42 = value4
                    if value42 then
                        local typeName4 = type(value5)
                        value42 = typeName4 == "table"
                    end
                    if value42 then
                        break
                    end
                end
                local value4
                value4, ret22 = callback2(iterState2, result32)
                result32 = value4
                if result32 == nil then
                    return nil
                end
            end
            return v1_778
        end
        return nil
    end
    task.spawn(function()
        while true do
            if not task.wait(1) then
                break
            end
            pcall(function()
                if not tbl102.CameraController then
                    local tbl11 = {}
                    local tbl12 = {}
                    tbl12[1] = "Controllers"
                    tbl12[2] = "CameraController"
                    tbl11[1] = tbl12
                    local cameraController = helper32(tbl11)
                    tbl102.CameraController = cameraController
                end
            end)
            pcall(function()
                if not tbl102.FighterController then
                    local tbl11 = {}
                    local tbl12 = {}
                    tbl12[1] = "Controllers"
                    tbl12[2] = "FighterController"
                    local tbl13 = {}
                    tbl13[1] = "FighterController"
                    tbl11[1] = tbl12
                    tbl11[2] = tbl13
                    local fighterController = helper32(tbl11)
                    tbl102.FighterController = fighterController
                end
            end)
            pcall(function()
                if not tbl102.ViewModelAnimator then
                    local tbl11 = {}
                    local tbl12 = {}
                    tbl12[1] = "Modules"
                    tbl12[2] = "ClientReplicatedClasses"
                    tbl12[3] = "ClientFighter"
                    tbl12[4] = "ClientItem"
                    tbl12[5] = "ClientViewModel"
                    tbl12[6] = "ViewModelAnimator"
                    tbl11[1] = tbl12
                    local viewModelAnimator = helper32(tbl11)
                    tbl102.ViewModelAnimator = viewModelAnimator
                end
            end)
            pcall(function()
                if not tbl102.EnumLibrary then
                    local tbl1022 = tbl102
                    local tbl11 = {}
                    local tbl12 = {}
                    tbl12[1] = "Modules"
                    tbl12[2] = "EnumLibrary"
                    tbl11[1] = tbl12
                    local enumLibrary = helper32(tbl11)
                    tbl1022.EnumLibrary = enumLibrary
                    if not tbl1022.EnumLibrary then
                        local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
                        local modules, result3 = pcall(function()
                            local replicatedStorage3 = ReplicatedStorage3
                            local modules2 = replicatedStorage3:FindFirstChild("Modules")
                            return require(modules2:FindFirstChild("EnumLibrary"))
                        end)
                        local modules2 = modules
                        if modules2 then
                            local typeName4 = type(result3)
                            modules2 = typeName4 == "table"
                        end
                        if modules2 then
                            tbl102.EnumLibrary = result3
                        end
                    end
                end
            end)
            pcall(function()
                if not tbl102.ItemLibrary then
                    local tbl1022 = tbl102
                    local tbl11 = {}
                    local tbl12 = {}
                    tbl12[1] = "Modules"
                    tbl12[2] = "ItemLibrary"
                    tbl11[1] = tbl12
                    local itemLibrary = helper32(tbl11)
                    tbl1022.ItemLibrary = itemLibrary
                    if not tbl1022.ItemLibrary then
                        local ReplicatedStorage4 = game:GetService("ReplicatedStorage")
                        local modules, result3 = pcall(function()
                            local replicatedStorage4 = ReplicatedStorage4
                            local modules2 = replicatedStorage4:FindFirstChild("Modules")
                            return require(modules2:FindFirstChild("ItemLibrary"))
                        end)
                        local modules2 = modules
                        if modules2 then
                            local typeName4 = type(result3)
                            modules2 = typeName4 == "table"
                        end
                        if modules2 then
                            tbl102.ItemLibrary = result3
                        end
                    end
                end
            end)
        end
    end)
    local shake_enabled = nil
    task.spawn(function()
        while true do
            if not task.wait(0.5) then
                break
            end
            pcall(function()
                local cameraController = tbl102.CameraController
                if not cameraController then
                else
                    local genv6 = getgenv()
                    if genv6.Config.NoCameraShake then
                        local cond3 = shake_enabled == nil
                        if cond3 then
                            local typeName4 = type(cameraController._shake_enabled)
                            cond3 = typeName4 == "boolean"
                        end
                        if cond3 then
                            shake_enabled = cameraController._shake_enabled
                        end
                        cameraController._shake_enabled = false
                    elseif shake_enabled ~= nil then
                        cameraController._shake_enabled = shake_enabled
                        shake_enabled = nil
                    end
                end
            end)
        end
    end)
    task.spawn(function()
        while true do
            if not task.wait(0.1) then
                break
            end
            pcall(function()
                local cameraController = tbl102.CameraController
                if not cameraController then
                    return
                end
                local typeName4 = type(cameraController.SetExternalFOVOffset)
                if typeName4 ~= "function" then
                else
                    local genv6 = getgenv()
                    if genv6.Config.CustomFOV then
                        local typeName5 = type(cameraController._base_fov)
                        local _base_fov = typeName5 == "number" and cameraController._base_fov or 80
                        local genv7 = getgenv()
                        local cameraFOVValue = genv7.Config.CameraFOVValue or 80
                        cameraController:SetExternalFOVOffset("Korax", cameraFOVValue - _base_fov)
                    else
                        cameraController:SetExternalFOVOffset("Korax", 0)
                    end
                end
            end)
        end
    end)
    local value4 = nil
    task.spawn(function()
        while true do
            if not task.wait(0.3) then
                break
            end
            pcall(function()
                local cameraController = tbl102.CameraController
                if not cameraController then
                    return
                end
                local typeName4 = type(cameraController.SetThirdPersonOverride)
                if typeName4 ~= "function" then
                else
                    local genv6 = getgenv()
                    if genv6.Config.ThirdPerson then
                        local cond3 = value4 == nil
                        if cond3 then
                            local typeName5 = type(cameraController._third_person_override)
                            cond3 = typeName5 ~= "nil"
                        end
                        if cond3 then
                            value4 = cameraController._third_person_override
                        end
                        cameraController:SetThirdPersonOverride(true)
                    elseif value4 ~= nil then
                        cameraController:SetThirdPersonOverride(value4)
                        value4 = nil
                    end
                end
            end)
        end
    end)
    local enabled5 = false
    local part7 = nil
    local cFrame = nil
    local value5 = nil
    local function applyStretchedResolution()
        local currentCamera2 = workspace.CurrentCamera
        if not currentCamera2 then
        else
            local clamped = math.clamp
            local num = tonumber(getgenv().Config.StretchedX) or 1
            local result3 = clamped(num, 0.01, 1)
            local clamped2 = math.clamp
            local num2 = tonumber(getgenv().Config.StretchedY) or 1
            local result4 = clamped2(num2, 0.01, 1)
            local cFrame2 = currentCamera2.CFrame
            local cFrame3 = cFrame2 * CFrame.new(0, 0, 0, result3, 0, 0, 0, result4, 0, 0, 0, 1)
            cFrame = cFrame2
            part7 = currentCamera2
            currentCamera2.CFrame = cFrame3
            value5 = cFrame3
        end
    end
    local function resetStretchedResolution()
        if enabled5 then
            pcall(function()
                RunService:UnbindFromRenderStep("KoraxStretchedResolution")
            end)
            enabled5 = false
        end
        if part7 and part7.Parent and cFrame and value5 and part7.CFrame == value5 then
            part7.CFrame = cFrame
        end
        part7 = nil
        cFrame = nil
        value5 = nil
    end
    task.spawn(function()
        while true do
            task.wait(0.2)
            pcall(function()
                local genv6 = getgenv()
                if genv6.Config.StretchedRes then
                    if not enabled5 then
                        enabled5 = true
                        local runService = RunService
                        runService:BindToRenderStep("KoraxStretchedResolution", Enum.RenderPriority.Camera.Value + 1, applyStretchedResolution)
                    end
                else
                    resetStretchedResolution()
                end
            end)
        end
    end)
    local enabled6 = false
    local function shouldBlockAnimation(str)
        if not str or type(str) ~= "string" then
            return false
        end
        local str2 = str:lower()
        if getgenv().Config.NoShootAnim and (str2:find("shoot") or str2:find("fire") or str2:find("quickshot") or str2:find("attack")) then
            return true
        end
        if getgenv().Config.NoSprintAnim and (str2:find("sprint") or str2:find("run")) then
            return true
        end
        if getgenv().Config.NoEquipAnim and (str2:find("equip") or str2:find("draw") or str2:find("pullout")) then
            return true
        end
        if getgenv().Config.NoReloadAnim and str2:find("reload") then
            return true
        else
            return false
        end
    end
    task.spawn(function(...)
        while true do
            if not task.wait(1) then
                break
            end
            if not enabled6 then
                pcall(function(...)
                    local viewModelAnimator = tbl102.ViewModelAnimator
                    if not viewModelAnimator then
                        return
                    end
                    local callback2 = rawget(viewModelAnimator, "PlayAnimation")
                    if not callback2 then
                    else
                        rawset(viewModelAnimator, "PlayAnimation", function(arg1, arg2, ...)
                            local genv6 = getgenv()
                            if genv6.Config.NoMotion then
                                return nil
                            end
                            if shouldBlockAnimation(tostring(arg2)) then
                                return nil
                            else
                                return callback2(arg1, arg2, ...)
                            end
                        end)
                        enabled6 = true
                    end
                end)
            end
        end
    end)
    task.spawn(function()
        while true do
            if not task.wait(0.1) then
                break
            end
            local genv6 = getgenv()
            if genv6.Config.NoMotion then
                pcall(function()
                    local fighterController = tbl102.FighterController
                    if not fighterController then
                        return
                    end
                    local localFighter = rawget(fighterController, "LocalFighter") or fighterController.LocalFighter
                    local typeName4 = type(localFighter)
                    local value6 = typeName4 == "table" and rawget(localFighter, "EquippedItem") or nil
                    local typeName5 = type(value6)
                    local value7 = typeName5 == "table" and rawget(value6, "ViewModel") or nil
                    if not value7 then
                    else
                        local function zeroValue(arg1)
                            local typeName6 = type(arg1)
                            if typeName6 ~= "table" then
                            else
                                local typeName7 = type(arg1.SetValue)
                                if typeName7 == "function" then
                                    arg1:SetValue(0)
                                elseif arg1.Value ~= nil then
                                    arg1.Value = 0
                                end
                            end
                        end
                        local function zeroValue2(arg1)
                            local typeName6 = type(arg1)
                            if typeName6 ~= "table" then
                            else
                                local typeName7 = type(arg1.SetValue)
                                if typeName7 == "function" then
                                    arg1.SetValue()
                                elseif arg1.Value ~= nil then
                                    local vec2 = Vector2.new(0, 0)
                                    arg1.Value = vec2
                                end
                            end
                        end
                        local function zeroValue3(arg1)
                            local typeName6 = type(arg1)
                            if typeName6 ~= "table" then
                            else
                                local typeName7 = type(arg1.SetValue)
                                if typeName7 == "function" then
                                    arg1.SetValue()
                                elseif arg1.Value ~= nil then
                                    local vec3 = Vector3.new(0, 0, 0)
                                    arg1.Value = vec3
                                end
                            end
                        end
                        zeroValue(value7._sliding_spring)
                        zeroValue(value7._sprinting_spring)
                        zeroValue(value7._bobbing_speed_spring)
                        zeroValue2(value7._bobbing_value_spring)
                        zeroValue(value7._landing_spring)
                        zeroValue(value7._jump_spring)
                        zeroValue2(value7._tilt_spring)
                        zeroValue3(value7._impulse_position_spring)
                        zeroValue3(value7._recoil_spring)
                        zeroValue3(value7._unrecoil_spring)
                    end
                end)
            end
        end
    end)
    local tbl11 = {}
    local num = 0
    local function func()
        local startTime = tick()
        if startTime - num > 0.5 then
            local collectionService = CollectionService
            local tagged = collectionService:GetTagged("Entity")
            num = startTime
            tbl11 = tagged
        end
        return tbl11
    end
    local part8 = nil
    local value6 = nil
    pcall(function()
        local playerScripts = localPlayer2.PlayerScripts
        value6 = require(playerScripts:FindFirstChild("CameraController", true))
    end)
    local function isFirstPerson()
        if not value6 or not value6.CameraState then
            return false
        else
            local cameraState = value6.CameraState
            return cameraState:GetPublicState() == value6.CameraState.States.FirstPerson
        end
    end
    local value7 = nil
    local num2 = 0
    local enabled7 = false
    local function passesScopeCheck()
        if not onlyScopedEnabled then
            return true
        end
        local startTime = tick()
        if startTime - num2 < 0.1 then
            return enabled7
        end
        local value72 = value7
        num2 = startTime
        if not value72 then
            local ok, result3 = pcall(function()
                local callback2, callback3, value8, value9, _
                callback2, value9 = require, localPlayer2
                _, callback3, value8 = true, value9.PlayerScripts, "FighterController"
                value9, callback3 = callback3, callback3.FindFirstChild
                callback3 = {callback3(value9, value8, _)}
                callback2 = {callback2(unpack(callback3))}
                return unpack(callback2)
            end)
            if not ok then
                enabled7 = false
                return false
            end
            value7 = result3
        end
        local value73 = value7
        local ok, result3 = pcall(value73.GetFighter, value73, localPlayer2)
        if not ok or not result3 or not result3.Items then
            enabled7 = false
            return false
        else
            local enabled8 = false
            for key, item in pairs(result3.Items) do
                local item2 = item
                if item2 then
                    local ok2, result4 = pcall(function()
                        local item22 = item2
                        if item22:Get("IsAiming") then
                            return true
                        else
                            local data = item2.Data
                            local cond3 = data ~= nil and data.IsAiming == true
                            return cond3
                        end
                    end)
                    if ok2 and result4 then
                        enabled8 = true
                        break
                    end
                end
            end
            enabled7 = enabled8
            return enabled8
        end
    end
    local value8 = nil
    local num3 = 0
    local function worldToScreen3()
        local config = getgenv().Config
        local list = func()
        local fOVRadius = config.FOVRadius
        local value9 = nil
        local currentCamera2 = currentCamera
        local vec2 = Vector2.new(currentCamera2.ViewportSize.X / 2, currentCamera2.ViewportSize.Y / 2)
        local character = localPlayer2.Character
        if character then
            local character2 = localPlayer2.Character
            character = character2:FindFirstChild("HumanoidRootPart")
        end
        if not character then
            return nil
        else
            local hitPart = config.HitPart
            local wallCheck = config.WallCheck
            local position = character.Position
            local cond3 = hitPart == "Random"
            local cond4 = hitPart == "Body"
            local value10 = cond3 or cond4 and "HumanoidRootPart" or hitPart
            local count = #list
            local num4 = 1
            local num42 = num4
            if not (count ~= count or num42 > 0 and num4 > count or (num42 <= 0 or num42 ~= num42) and num4 < count) then
                while true do
                    local entry = list[num4]
                    if entry ~= localPlayer2.Character then
                        local players42 = Players4
                        local player = players42:GetPlayerFromCharacter(entry)
                        if player then
                            if isEnemy(player) then
                                if isAlive(entry) then
                                    if cond3 then
                                        local tbl822
                                        tbl822 = tbl82
                                        local randomValue
                                        randomValue = math.random(1, #tbl822)
                                        local child
                                        child = entry:FindFirstChild(tbl822[randomValue])
                                    elseif cond4 then
                                        local humanoidRootPart
                                        humanoidRootPart = entry:FindFirstChild("HumanoidRootPart")
                                    else
                                        local child
                                        child = entry:FindFirstChild(value10)
                                    end
                                    local cond5
                                    cond5 = not v1_918 or not v1_918:IsA("BasePart")
                                    if not cond5 then
                                        local position2
                                        position2 = v1_918.Position
                                        if not ((position2 - position).Magnitude > 500) then
                                            local currentCamera3
                                            currentCamera3 = currentCamera
                                            local vec, value11
                                            vec, value11 = currentCamera3:WorldToViewportPoint(position2)
                                            if value11 then
                                                local sum
                                                sum = (vec2.X - vec.X) ^ 2 + (vec2.Y - vec.Y) ^ 2
                                                if sum < fOVRadius ^ 2 then
                                                    if wallCheck then
                                                        if hasLineOfSight(position, v1_918) then
                                                            value9 = v1_918
                                                            fOVRadius = math.sqrt(sum)
                                                        end
                                                    else
                                                        value9 = v1_918
                                                        fOVRadius = math.sqrt(sum)
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        elseif isAlive(entry) then
                            if cond3 then
                                local tbl822
                                tbl822 = tbl82
                                local randomValue
                                randomValue = math.random(1, #tbl822)
                                local child
                                child = entry:FindFirstChild(tbl822[randomValue])
                            elseif cond4 then
                                local humanoidRootPart
                                humanoidRootPart = entry:FindFirstChild("HumanoidRootPart")
                            else
                                local child
                                child = entry:FindFirstChild(value10)
                            end
                            local cond5
                            cond5 = not v1_918 or not v1_918:IsA("BasePart")
                            if not cond5 then
                                local position2
                                position2 = v1_918.Position
                                if not ((position2 - position).Magnitude > 500) then
                                    local currentCamera3
                                    currentCamera3 = currentCamera
                                    local vec, value11
                                    vec, value11 = currentCamera3:WorldToViewportPoint(position2)
                                    if value11 then
                                        local sum
                                        sum = (vec2.X - vec.X) ^ 2 + (vec2.Y - vec.Y) ^ 2
                                        if sum < fOVRadius ^ 2 then
                                            if wallCheck then
                                                if hasLineOfSight(position, v1_918) then
                                                    value9 = v1_918
                                                    fOVRadius = math.sqrt(sum)
                                                end
                                            else
                                                value9 = v1_918
                                                fOVRadius = math.sqrt(sum)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                    num4 = num4 + num42
                    if num42 > 0 and num4 > count or num42 <= 0 and num4 < count or num42 ~= num42 then
                        break
                    end
                end
            end
            return value9
        end
    end
    local value9 = nil
    local function getCameraRay()
        if not value9 then
            local playerScripts = localPlayer2.PlayerScripts
            value9 = require(playerScripts:FindFirstChild("CameraController", true))
        end
        local value92 = value9
        local part9 = value92:GetCameraCFrame()
        if not part9 then
            return nil
        else
            return part9.Position + Vector3.new(0, 0.6, 0), part9.LookVector
        end
    end
    local function buildRayParams(arg1, arg2, arg3)
        if not arg1 or not arg2 then
            return nil
        end
        local raycastParams3 = RaycastParams.new()
        raycastParams3.FilterType = Enum.RaycastFilterType.Blacklist
        local filterDescendantsInstances = {}
        filterDescendantsInstances[1] = localPlayer2.Character
        raycastParams3.FilterDescendantsInstances = filterDescendantsInstances
        local rayResult = workspace:Raycast(arg1, arg2 * arg3, raycastParams3)
        if not rayResult then
            return nil
        else
            return rayResult.Instance, rayResult.Position
        end
    end
    local function helper38(arg1)
        local value10, ret22 = getCameraRay()
        if not value10 or not ret22 then
            return nil
        end
        local instance, ret23 = buildRayParams(value10, ret22, arg1)
        if not instance then
            return nil
        else
            local players42 = Players4
            local list = players42:GetPlayers()
            local count = #list
            local num4 = 1
            local num42 = num4
            if not (count ~= count or num42 > 0 and num4 > count or (num42 <= 0 or num42 ~= num42) and num4 < count) then
                while true do
                    local entry = list[num4]
                    if entry ~= localPlayer2 then
                        if isEnemy(entry) then
                            local character = entry.Character
                            if character then
                                if isAlive(character) then
                                    local head
                                    head = character:FindFirstChild("Head")
                                    if instance == head then
                                        break
                                    end
                                    if instance:IsDescendantOf(character) then
                                        return head
                                    end
                                end
                            end
                        end
                    end
                    num4 = num4 + num42
                    if num42 > 0 and num4 > count or num42 <= 0 and num4 < count or num42 ~= num42 then
                        return nil
                    end
                end
                return v1_945
            end
            return nil
        end
    end
    local value10 = nil
    local function startShooting()
        if not value10 then
            local playerScripts = localPlayer2.PlayerScripts
            value10 = require(playerScripts:FindFirstChild("FighterController", true))
        end
        local value102 = value10
        local fighter = value102:GetFighter(localPlayer2)
        if not fighter then
        else
            local num4 = getthreadidentity and getthreadidentity() or 0
            if setthreadidentity then
                setthreadidentity(2)
            end
            fighter:Input("StartShooting")
            if setthreadidentity then
                setthreadidentity(num4)
            end
        end
    end
    local postSimulation = RunService.PostSimulation
    postSimulation:Connect(function()
        if not triggerbotEnabled then
            value8 = nil
            return
        end
        if tick() - num3 < 0.05 then
        else
            local startTime = tick()
            local silentAimEnabled2 = silentAimEnabled
            num3 = startTime
            if silentAimEnabled2 then
                if not passesScopeCheck() then
                    value8 = nil
                    return
                end
                local value11 = worldToScreen3()
                if value11 then
                    local startShooting2 = startShooting
                    value8 = value11
                    startShooting2()
                else
                    value8 = nil
                end
            else
                local helper382 = helper38
                value8 = nil
                if helper382(100) then
                    startShooting()
                end
            end
        end
    end)
    local function worldToScreen4()
        local config = getgenv().Config
        local list = func()
        local value11 = nil
        local value12 = nil
        local vec2 = Vector2.new(currentCamera.ViewportSize.X / 2, currentCamera.ViewportSize.Y / 2)
        local position = currentCamera.CFrame.Position
        local fOVRadius = config.FOVRadius
        local wallCheck = config.WallCheck
        local humanoidRootPart = localPlayer2.Character and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then
            return nil
        end
        for i = 1, #list do
            local entry = list[i]
            if entry == localPlayer2.Character then
                continue
            end
            local player = Players4:GetPlayerFromCharacter(entry)
            if player and not isEnemy(player) then
                continue
            end
            if not isAlive(entry) then
                continue
            end
            local part9 = getAimPart(entry)
            if not part9 or not part9:IsA("BasePart") then
                continue
            end
            local magnitude = (part9.Position - humanoidRootPart.Position).Magnitude
            if magnitude > 500 then
                continue
            end
            local screenPos, onScreen = currentCamera:WorldToViewportPoint(part9.Position)
            if not onScreen or screenPos.Z <= 0 then
                continue
            end
            local magnitude2 = (Vector2.new(screenPos.X, screenPos.Y) - vec2).Magnitude
            if magnitude2 > fOVRadius then
                continue
            end
            if wallCheck and not hasLineOfSight(position, part9) then
                continue
            end
            local _02 = magnitude2 + magnitude * 0.02
            if not value12 or _02 < value12 then
                value12 = _02
                value11 = part9
            end
        end
        return value11
    end
    local function worldToScreen5()
        if part8 and part8.Parent then
            local parent = part8.Parent
            local player = Players4:GetPlayerFromCharacter(parent)
            local flag = true
            if player and not isEnemy(player) or not isAlive(parent) then
                flag = false
            elseif not part8:IsA("BasePart") then
                flag = false
            else
                local humanoidRootPart = localPlayer2.Character and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
                if not humanoidRootPart or (part8.Position - humanoidRootPart.Position).Magnitude > 500 then
                    flag = false
                else
                    local screenPos, onScreen = currentCamera:WorldToViewportPoint(part8.Position)
                    if not onScreen or screenPos.Z <= 0 then
                        flag = false
                    else
                        local vec2 = Vector2.new(currentCamera.ViewportSize.X / 2, currentCamera.ViewportSize.Y / 2)
                        local magnitude = (Vector2.new(screenPos.X, screenPos.Y) - vec2).Magnitude
                        if magnitude > getgenv().Config.FOVRadius * 1.4 then
                            flag = false
                        elseif getgenv().Config.WallCheck and not hasLineOfSight(currentCamera.CFrame.Position, part8) then
                            flag = false
                        end
                    end
                end
            end
            if flag then
                return part8
            end
            part8 = nil
        end
        part8 = worldToScreen4()
        return part8
    end
    local function helper39(arg1)
        local diff, pi, _, value11, value12, value13
        value11 = math
        diff, value11 = value11.pi, 2
        value13, value12 = math, diff * value11
        pi = value13.pi
        _ = arg1 + pi
        pi, value11 = value13, _ % value12
        _ = pi.pi
        diff = value11 - _
        return diff
    end
    local function smoothAimTo(arg1)
        if not aimbotEnabled then
            return
        end
        if not value6 then
            return
        end
        if not isFirstPerson() then
            return
        end
        if not passesScopeCheck() then
            part8 = nil
            return
        end
        local part9 = worldToScreen5()
        if not part9 then
            return
        end
        currentCamera = workspace.CurrentCamera
        if not currentCamera then
            return
        end
        local part10 = value6:GetCameraCFrame()
        if not part10 then
            return
        end
        local unit = (part9.Position - part10.Position).Unit
        local angle = math.atan2(-unit.X, -unit.Z)
        local angle2 = math.asin(math.clamp(unit.Y, -1, 1))
        local rotation = value6.Rotation or Vector2.zero
        local diff = helper39(angle - rotation.Y)
        local x = angle2 - rotation.X
        local clamped = math.clamp(getgenv().Config.AimbotSmoothness, 1, 100)
        local _6 = 0.02 + (1 - clamped / 100) * 0.6
        local diff2 = 1 - math.pow(1 - _6, arg1 * 60)
        if diff2 > 1 then
            diff2 = 1
        end
        value6:SetRotation(Vector2.new(rotation.X + x * diff2, rotation.Y + diff * diff2))
    end
    ;(function()
        pcall(function()
            RunService:UnbindFromRenderStep("ShrakAimbot")
        end)
        local num4 = Enum.RenderPriority.Camera and Enum.RenderPriority.Camera.Value or 200
        pcall(function()
            local runService = RunService
            local maxValue = math.max(num4 - 1, 1)
            runService:BindToRenderStep("ShrakAimbot", maxValue, smoothAimTo)
        end)
    end)()
    if value and value2 then
        local zero = Vector2.zero
        local num4 = 0
        local value11 = nil
        local function worldToScreen6()
            local startTime = tick()
            if startTime - num4 < 0.05 then
                return value11
            end
            num4 = startTime
            local config = getgenv().Config
            if math.random(1, 100) > config.HitChance then
                value11 = nil
                return nil
            end
            local list = func()
            local value12 = nil
            local fOVRadius = config.FOVRadius
            local currentCamera2 = currentCamera
            local vec2 = Vector2.new(currentCamera2.ViewportSize.X / 2, currentCamera2.ViewportSize.Y / 2)
            local localPlayer22 = localPlayer2
            zero = vec2
            local character = localPlayer22.Character
            if character then
                local character2 = localPlayer2.Character
                character = character2:FindFirstChild("HumanoidRootPart")
            end
            if not character then
                value11 = nil
                return nil
            else
                local hitPart = config.HitPart
                local wallCheck = config.WallCheck
                local position = character.Position
                local cond3 = hitPart == "Random"
                local cond4 = hitPart == "Body"
                local value13 = cond3 or cond4 and "HumanoidRootPart" or hitPart
                local count = #list
                local num5 = 1
                local num52 = num5
                if not (count ~= count or num52 > 0 and num5 > count or (num52 <= 0 or num52 ~= num52) and num5 < count) then
                    while true do
                        local entry = list[num5]
                        if entry ~= localPlayer2.Character then
                            local players42 = Players4
                            local player = players42:GetPlayerFromCharacter(entry)
                            if not (player and not isEnemy(player)) then
                                if isAlive(entry) then
                                    if cond3 then
                                        local tbl822 = tbl82
                                        local randomValue = math.random(1, #tbl822)
                                        local child
                                        child = entry:FindFirstChild(tbl822[randomValue])
                                    elseif cond4 then
                                        local humanoidRootPart
                                        humanoidRootPart = entry:FindFirstChild("HumanoidRootPart")
                                    else
                                        local child
                                        child = entry:FindFirstChild(value13)
                                    end
                                    if not (not v1_990 or not v1_990:IsA("BasePart")) then
                                        local position2 = v1_990.Position
                                        if not ((position2 - position).Magnitude > 500) then
                                            local currentCamera3 = currentCamera
                                            local screenPos, onScreen = currentCamera3:WorldToViewportPoint(position2)
                                            if onScreen then
                                                local sum = (zero.X - screenPos.X) ^ 2 + (zero.Y - screenPos.Y) ^ 2
                                                if sum < fOVRadius ^ 2 then
                                                    if wallCheck then
                                                        if hasLineOfSight(position, v1_990) then
                                                            fOVRadius = math.sqrt(sum)
                                                            value12 = v1_990
                                                        end
                                                    else
                                                        fOVRadius = math.sqrt(sum)
                                                        value12 = v1_990
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        num5 = num5 + num52
                        if num52 > 0 and num5 > count or num52 <= 0 and num5 < count or num52 ~= num52 then
                            break
                        end
                    end
                end
                value11 = value12
                return value12
            end
        end
        local value12 = nil
        local value13 = nil
        local function func2()
            if value12 and value13 then
                if rawget(value12, "Input") == value13 then
                    return true
                end
            end
            if not value6 then
                pcall(function()
                    local value14, callback2, value15, callback3, _
                    callback3, value14 = require, localPlayer2
                    value15, callback2, _ = "CameraController", value14.PlayerScripts, true
                    callback2, value14 = callback2.FindFirstChild, callback2
                    callback2 = {callback2(value14, value15, _)}
                    callback3 = callback3(unpack(callback2))
                    value6 = callback3
                end)
            end
            if not value7 then
                local ok, result3 = pcall(function()
                    local _, value14, value15, callback2, callback3
                    callback2, value14 = require, localPlayer2
                    callback3, _, value15 = value14.PlayerScripts, true, "FighterController"
                    callback3, value14 = callback3.FindFirstChild, callback3
                    callback3 = {callback3(value14, value15, _)}
                    callback2 = {callback2(unpack(callback3))}
                    return unpack(callback2)
                end)
                if not ok then
                    return false
                end
                value7 = result3
            end
            local value72 = value7
            local ok, result3 = pcall(value72.GetFighter, value72, localPlayer2)
            if not ok or type(result3) ~= "table" then
                return false
            end
            local input = result3.Input
            if type(input) ~= "function" then
                return false
            else
                local function redirectShot(arg1, arg2, ...)
                    if silentAimEnabled and arg2 == "StartShooting" then
                        local value82 = value8
                        if value82 then
                            if not value82:IsA("BasePart") or not value82.Parent then
                                value82 = nil
                                value8 = nil
                            end
                        end
                        if passesScopeCheck() then
                            if value82 or isFirstPerson() then
                                local part9 = nil
                                if value82 then
                                    local randomValue = math.random(1, 100)
                                    local value14 = getgenv().Config.HitChance or 67
                                    if randomValue <= value14 then
                                        part9 = value82
                                    end
                                else
                                    part9 = worldToScreen6()
                                end
                                if part9 then
                                    local currentCamera2 = workspace.CurrentCamera
                                    local cFrame2 = currentCamera2 and currentCamera2.CFrame
                                    local rotation = value6 and value6.Rotation
                                    local position = cFrame2 and cFrame2.Position or nil
                                    if position and typeof(part9.Position) == "Vector3" then
                                        local cframe = CFrame.lookAt(position, part9.Position)
                                        local value14, yaw = cframe:ToOrientation()
                                        if value6 then
                                            value6.Rotation = Vector2.new(value14, yaw)
                                        end
                                        if currentCamera2 then
                                            currentCamera2.CFrame = cframe
                                        end
                                        local num5 = getthreadidentity and getthreadidentity() or 0
                                        if setthreadidentity then
                                            setthreadidentity(2)
                                        end
                                        local tbl12 = {}
                                        __setlist(tbl12, 1, pcall(input, arg1, arg2, ...))
                                        if setthreadidentity then
                                            setthreadidentity(num5)
                                        end
                                        if value6 and rotation ~= nil then
                                            value6.Rotation = rotation
                                        end
                                        if currentCamera2 and cFrame2 then
                                            currentCamera2.CFrame = cFrame2
                                        end
                                        return table.unpack(tbl12)
                                    end
                                end
                            end
                        end
                    end
                    return input(arg1, arg2, ...)
                end
                rawset(result3, "Input", redirectShot)
                value12 = result3
                value13 = redirectShot
                return true
            end
        end
        task.spawn(function()
            local num5 = 1
            local num52 = num5
            local num53 = num5
            if num52 > 0 then
                if num53 <= 240 then
                    while true do
                        pcall(func2)
                        task.wait(0.5)
                        local sum
                        sum = num5 + num52
                        num5 = sum
                        if num52 > 0 then
                            if not (sum <= 240) then
                                break
                            end
                        elseif not (240 <= sum) then
                            break
                        end
                    end
                end
            elseif 240 <= num53 then
                while true do
                    pcall(func2)
                    task.wait(0.5)
                    local sum
                    sum = num5 + num52
                    num5 = sum
                    if num52 > 0 then
                        if not (sum <= 240) then
                            break
                        end
                    elseif not (240 <= sum) then
                        break
                    end
                end
            end
        end)
        local heartbeat = RunService.Heartbeat
        heartbeat:Connect(function()
            if value12 and value13 then
                if type(rawget(value12, "Input")) ~= "function" or rawget(value12, "Input") ~= value13 then
                    value12 = nil
                    value13 = nil
                end
            end
            if not value12 and silentAimEnabled then
                pcall(func2)
            end
        end)
    end
    local ReplicatedStorage5 = game:GetService("ReplicatedStorage")
    local value11 = nil
    local runService = RunService
    runService:BindToRenderStep("__ragebotDesyncRestore", Enum.RenderPriority.First.Value, function()
        local value112 = value11
        if value112 then
            local root = value112.root
            value11 = nil
            if root then
                root.CFrame = value112.cf
                root.Velocity = value112.vel
                root.RotVelocity = value112.rotvel
            end
        end
    end)
    local tbl12 = {}
    local function helper42(arg1, arg2, arg3)
        if not tbl12[arg1] then
            tbl12[arg1] = {}
        end
        if tbl12[arg1][arg2] == nil then
            tbl12[arg1][arg2] = arg2[arg3]
        end
    end
    local function func2()
        for key, tbl13 in pairs(tbl12) do
            for key2, value12 in pairs(tbl13) do
                local key22 = key2
                local value122 = value12
                pcall(function()
                    local text, value13
                    value13, text = key22, value122
                    value13.Text = text
                end)
            end
        end
        tbl12 = {}
    end
    local function applyNametagSpoof(instance)
        if not instance then
            return
        end
        local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then
            return
        end
        local nametagGui = humanoidRootPart:FindFirstChild("NametagGui")
        if not nametagGui then
            return
        end
        local elements = nametagGui:FindFirstChild("Elements")
        if not elements then
        else
            if getgenv().Config.NameSpoof then
                local nameDisplay = elements:FindFirstChild("NameDisplay")
                if nameDisplay then
                    local displayName = nameDisplay:FindFirstChild("DisplayName")
                    if displayName and displayName:IsA("TextLabel") then
                        helper42("nametag_" .. tostring(instance), displayName, "Text")
                        pcall(function()
                            local spoofedName, value12, callback2, config
                            value12, callback2 = displayName, getgenv
                            callback2 = callback2()
                            config = callback2.Config
                            spoofedName = config.SpoofedName
                            value12.Text = spoofedName
                        end)
                    end
                end
            end
            local data = elements:FindFirstChild("Data")
            if data then
                if getgenv().Config.LevelSpoof then
                    local level = data:FindFirstChild("Level")
                    if level then
                        local title = level:FindFirstChild("Title")
                        if title and title:IsA("TextLabel") then
                            helper42("level_" .. tostring(instance), title, "Text")
                            pcall(function()
                                local config, value12, callback2, text
                                text, value12, callback2 = tostring, title, getgenv
                                callback2 = callback2()
                                config = callback2.Config
                                config = config.SpoofedLevel
                                text = text(config)
                                value12.Text = text
                            end)
                        end
                    end
                end
                if getgenv().Config.WinstreakSpoof then
                    local streak = data:FindFirstChild("Streak")
                    if streak then
                        local instance2 = streak:FindFirstChild("Value")
                        if instance2 and instance2:IsA("TextLabel") then
                            helper42("streak_" .. tostring(instance), instance2, "Text")
                            pcall(function()
                                local text, callback2, value12, config
                                value12, text, callback2 = instance2, tostring, getgenv
                                callback2 = callback2()
                                config = callback2.Config
                                config = config.SpoofedWinstreak
                                text = text(config)
                                value12.Text = text
                            end)
                        end
                    end
                end
            end
        end
    end
    local function applyLeaderboardSpoof()
        local localPlayer3 = localPlayer
        local leaderboardGui = localPlayer3:FindFirstChild("LeaderboardGui")
        if not leaderboardGui then
            return
        end
        local list = leaderboardGui:FindFirstChild("List")
        local container = list and list:FindFirstChild("Container")
        if not container then
        else
            for key, child in container:GetChildren() do
                if child:IsA("Frame") and child.Name == "LeaderboardPlayerSlot" then
                    local left = child:FindFirstChild("Left")
                    if left then
                        local username = left:FindFirstChild("Username")
                        if username and username:IsA("TextLabel") then
                            local joined = "lb_un_" .. tostring(child)
                            if not tbl12[joined] then
                                helper42(joined, username, "Text")
                            end
                            if getgenv().Config.NameSpoof and username.Text == "@" .. localPlayer.Name then
                                username.Text = "@" .. getgenv().Config.SpoofedName
                            elseif not getgenv().Config.NameSpoof and tbl12[joined] then
                                username.Text = tbl12[joined][username]
                            end
                        end
                        local displayName = left:FindFirstChild("DisplayName")
                        if displayName and displayName:IsA("TextLabel") then
                            local joined = "lb_dn_" .. tostring(child)
                            if not tbl12[joined] then
                                helper42(joined, displayName, "Text")
                            end
                            if getgenv().Config.NameSpoof and (displayName.Text == localPlayer.DisplayName or displayName.Text == localPlayer.Name) then
                                displayName.Text = getgenv().Config.SpoofedName
                            elseif not getgenv().Config.NameSpoof and tbl12[joined] then
                                displayName.Text = tbl12[joined][displayName]
                            end
                        end
                    end
                end
            end
        end
    end
    local function applyPlayerListSpoof()
        local localPlayer3 = localPlayer
        local playerGui = localPlayer3:FindFirstChild("PlayerGui")
        if playerGui then
            local playerGui2 = localPlayer.PlayerGui
            playerGui = playerGui2:FindFirstChild("MainGui")
        end
        if not playerGui then
            return
        end
        local playerList = playerGui:FindFirstChild("PlayerList")
        if not playerList then
            return
        end
        local container = playerList:FindFirstChild("Container")
        local elements = container and container:FindFirstChild("Elements")
        local container2 = elements and elements:FindFirstChild("Container")
        local middle = container2 and container2:FindFirstChild("Middle")
        local list = middle and middle:FindFirstChild("List")
        local container3 = list and list:FindFirstChild("Container")
        if not container3 then
        else
            for key, child in container3:GetChildren() do
                if child:IsA("Frame") and child.Name == "PlayerListSlot" then
                    local player = child:FindFirstChild("Player")
                    if player then
                        local container4 = player:FindFirstChild("Container")
                        if container4 then
                            local title = container4:FindFirstChild("Title")
                            if title and (title:IsA("TextLabel") or title:IsA("TextButton")) then
                                local joined = "pl_title_" .. tostring(child)
                                if not tbl12[joined] then
                                    helper42(joined, title, "Text")
                                end
                                if getgenv().Config.NameSpoof and (title.Text == localPlayer.Name or title.Text == localPlayer.DisplayName) then
                                    title.Text = getgenv().Config.SpoofedName
                                elseif not getgenv().Config.NameSpoof and tbl12[joined] then
                                    title.Text = tbl12[joined][title]
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    local function applyDisplayNameSpoof(arg1)
        local value12 = arg1
        if not value12 then
        else
            if getgenv().Config.NameSpoof then
                pcall(function()
                    local value122 = value12
                    local displayName = value122:FindFirstChild("DisplayName")
                    if displayName and displayName:IsA("TextLabel") then
                        helper42("vp_dn", displayName, "Text")
                        displayName.Text = getgenv().Config.SpoofedName
                    end
                    local value123 = value12
                    local username = value123:FindFirstChild("Username")
                    if username and username:IsA("TextLabel") then
                        helper42("vp_un", username, "Text")
                        username.Text = "@" .. getgenv().Config.SpoofedName
                    end
                end)
            end
            if getgenv().Config.LevelSpoof then
                pcall(function()
                    local value122 = value12
                    local bragging = value122:FindFirstChild("Bragging")
                    if bragging then
                        local level = bragging:FindFirstChild("Level")
                        if level then
                            local value13 = level:FindFirstChild("Value")
                            if value13 then
                                helper42("vp_level", value13, "Text")
                                value13.Text = tostring(getgenv().Config.SpoofedLevel)
                            end
                        end
                    end
                end)
            end
            if getgenv().Config.WinstreakSpoof then
                pcall(function()
                    local value122 = value12
                    local bragging = value122:FindFirstChild("Bragging")
                    if bragging then
                        local streak = bragging:FindFirstChild("Streak")
                        if streak then
                            local value13 = streak:FindFirstChild("Value")
                            if value13 then
                                helper42("vp_streak", value13, "Text")
                                value13.Text = tostring(getgenv().Config.SpoofedWinstreak)
                            end
                        end
                    end
                end)
            end
        end
    end
    local value12 = nil
    local function disconnectAll()
        local localPlayer3 = localPlayer
        local playerGui = localPlayer3:FindFirstChild("PlayerGui")
        if playerGui then
            local playerGui2 = localPlayer.PlayerGui
            playerGui = playerGui2:FindFirstChild("MainGui")
        end
        if not playerGui then
        else
            if value12 then
                local value122 = value12
                value122:Disconnect()
                value12 = nil
            end
            local renderStepped3 = RunService.RenderStepped
            value12 = renderStepped3:Connect(function()
                if not playerGui then
                    local playerScripts = applyDisplayNameSpoof.PlayerScripts
                    playerGui = require(playerScripts:FindFirstChild("CameraController", true))
                end
                local playerGui2 = playerGui
                local part9 = playerGui2:GetCameraCFrame()
                if not part9 then
                    return nil
                else
                    return part9.Position + Vector3.new(0, 0.6, 0), part9.LookVector
                end
            end)
        end
    end
    local function func3()
        local character = localPlayer.Character
        if character then
            applyNametagSpoof(character)
        end
    end
    local function func4()
        local applyPlayerListSpoof2, func32
        func32 = func3
        func32()
        applyPlayerListSpoof2, func32 = applyLeaderboardSpoof, pcall
        func32(applyPlayerListSpoof2)
        applyPlayerListSpoof2 = applyPlayerListSpoof
        func32(applyPlayerListSpoof2)
    end
    local function helper45(arg1)
        local value13 = arg1
        if value13 ~= localPlayer then
        else
            if getgenv().Config.LevelSpoof then
                pcall(function()
                    local value132 = value13
                    local genv6 = getgenv()
                    value132:SetAttribute("Level", genv6.Config.SpoofedLevel)
                    local value133 = value13
                    local customLeaderstats = value133:FindFirstChild("CustomLeaderstats")
                    if customLeaderstats then
                        local level = customLeaderstats:FindFirstChild("Level")
                        if level and level:IsA("IntValue") then
                            level.Value = getgenv().Config.SpoofedLevel
                        end
                    end
                end)
            end
            if getgenv().Config.WinstreakSpoof then
                pcall(function()
                    local value132 = value13
                    local genv6 = getgenv()
                    value132:SetAttribute("StatisticDuelsWinStreak", genv6.Config.SpoofedWinstreak)
                    local value133 = value13
                    local customLeaderstats = value133:FindFirstChild("CustomLeaderstats")
                    if customLeaderstats then
                        local winStreak = customLeaderstats:FindFirstChild("Win Streak")
                        if winStreak and winStreak:IsA("Folder") then
                            local intValue = winStreak:FindFirstChildWhichIsA("IntValue")
                            if intValue then
                                intValue.Value = getgenv().Config.SpoofedWinstreak
                            end
                        elseif winStreak and winStreak:IsA("IntValue") then
                            winStreak.Value = getgenv().Config.SpoofedWinstreak
                        end
                    end
                end)
            end
        end
    end
    local characterAdded = localPlayer.CharacterAdded
    characterAdded:Connect(function(arg1)
        task.wait(0.5)
        applyNametagSpoof(arg1)
    end)
    if localPlayer.Character then
        applyNametagSpoof(localPlayer.Character)
    end
    disconnectAll()
    task.spawn(function()
        while task.wait(0.5) do
            func4()
            if getgenv().Config.LevelSpoof or getgenv().Config.WinstreakSpoof then
                helper45(localPlayer)
            end
            if not getgenv().Config.NameSpoof and not getgenv().Config.LevelSpoof and not getgenv().Config.WinstreakSpoof then
                func2()
            end
        end
    end)
    korax.SetNoBulletSpread = function(enabled)
        local genv6 = getgenv()
        genv6.Config.NoBulletSpread = enabled
        if enabled then
            local Players5 = game:GetService("Players")
            local ok, result3 = pcall(function()
                return require(Players5.LocalPlayer.PlayerScripts.Modules.ItemTypes.Gun)
            end)
            if ok and result3 and result3.IsFullyAiming then
                if not result3._OrigIsFullyAiming then
                    result3._OrigIsFullyAiming = result3.IsFullyAiming
                end
                result3.IsFullyAiming = function(arg1)
                    return true
                end
            end
        else
            local Players6 = game:GetService("Players")
            local ok, result3 = pcall(function()
                return require(Players6.LocalPlayer.PlayerScripts.Modules.ItemTypes.Gun)
            end)
            if ok and result3 and result3._OrigIsFullyAiming then
                result3.IsFullyAiming = result3._OrigIsFullyAiming
                result3._OrigIsFullyAiming = nil
            end
        end
    end
    korax.SetRapidFire = function(enabled)
        local genv6 = getgenv()
        genv6.Config.RapidFire = enabled
        local ReplicatedStorage6 = game:GetService("ReplicatedStorage")
        if enabled then
            local ok, result3 = pcall(function()
                return require(ReplicatedStorage6.Modules.ItemLibrary)
            end)
            if not ok or not result3 then
                return
            end
            local callback2 = {}
            local callback22 = callback2
            ;(function(tbl13, arg2)
                local value13 = arg2 or 0
                if value13 > 10 then
                    return
                end
                local typeName4 = typeof(tbl13)
                if typeName4 ~= "table" then
                else
                    local callback3, iterState2, iterKey2 = pairs(tbl13)
                    local result4, ret22 = callback3(iterState2, iterKey2)
                    local result42 = result4
                    if result42 ~= nil then
                        while true do
                            local typeName5 = typeof(ret22)
                            if typeName5 == "table" then
                                callback2(ret22, value13 + 1)
                            else
                                local typeName6 = typeof(ret22)
                                if typeName6 == "number" then
                                    local str = tostring(result4)
                                    local str2 = str:lower()
                                    if str2:find("cooldown") then
                                        if not callback22[tbl13] then
                                            callback22[tbl13] = {}
                                        end
                                        callback22[tbl13][result4] = ret22
                                        rawset(tbl13, result4, 0.001)
                                    end
                                end
                            end
                            result4, ret22 = callback3(iterState2, result42)
                            result42 = result4
                            if result42 == nil then
                                break
                            end
                        end
                    end
                end
            end)(result3)
            local genv7 = getgenv()
            genv7._RapidFireSaved = callback22
            local tbl13 = {}
            local callback3 = nil
            local function helper46(tbl14, arg2)
                local value13 = arg2 or 0
                if value13 > 10 then
                    return
                end
                local typeName4 = typeof(tbl14)
                if typeName4 ~= "table" then
                else
                    local callback4, iterState2, iterKey2 = pairs(tbl14)
                    local result4, ret22 = callback4(iterState2, iterKey2)
                    local result42 = result4
                    if result42 ~= nil then
                        while true do
                            local typeName5 = typeof(ret22)
                            if typeName5 == "table" then
                                callback3(ret22, value13 + 1)
                            else
                                local typeName6 = typeof(ret22)
                                if typeName6 == "number" then
                                    local str = tostring(result4)
                                    local str2 = str:lower()
                                    if str2:find("cooldown") then
                                        local tbl132 = tbl13
                                        tbl132[#tbl132 + 1] = tbl14
                                        tbl132[#tbl132 + 1] = result4
                                    end
                                end
                            end
                            result4, ret22 = callback4(iterState2, result42)
                            result42 = result4
                            if result42 == nil then
                                break
                            end
                        end
                    end
                end
            end
            helper46(result3)
            local genv8 = getgenv()
            local heartbeat = RunService.Heartbeat
            local cameraController = heartbeat:Connect(function()
                if not result3 then
                    local playerScripts = helper46.PlayerScripts
                    result3 = require(playerScripts:FindFirstChild("CameraController", true))
                end
                local result32 = result3
                local part9 = result32:GetCameraCFrame()
                if not part9 then
                    return nil
                else
                    return part9.Position + Vector3.new(0, 0.6, 0), part9.LookVector
                end
            end)
            genv8._RapidFireConn = cameraController
        else
            local genv7 = getgenv()
            if genv7._RapidFireConn then
                local genv8 = getgenv()
                local _RapidFireConn = genv8._RapidFireConn
                _RapidFireConn:Disconnect()
                local genv9 = getgenv()
                genv9._RapidFireConn = nil
            end
            local genv8 = getgenv()
            local _RapidFireSaved = genv8._RapidFireSaved
            if _RapidFireSaved then
                local callback2, iterState2, iterKey2 = pairs(_RapidFireSaved)
                local result3, ret22 = callback2(iterState2, iterKey2)
                local result32 = result3
                if result32 ~= nil then
                    while true do
                        local typeName4 = typeof(result3)
                        if typeName4 == "table" then
                            local callback3, iterState3, iterKey3 = pairs(ret22)
                            local result4, ret23 = callback3(iterState3, iterKey3)
                            local result42 = result4
                            if result42 ~= nil then
                                while true do
                                    rawset(result3, result4, ret23)
                                    result4, ret23 = callback3(iterState3, result42)
                                    result42 = result4
                                    if result42 == nil then
                                        break
                                    end
                                end
                            end
                        end
                        result3, ret22 = callback2(iterState2, result32)
                        result32 = result3
                        if result32 == nil then
                            break
                        end
                    end
                end
            end
            local genv9 = getgenv()
            genv9._RapidFireSaved = nil
        end
    end
    korax.SetUnlockEmotes = function(enabled)
        local genv6 = getgenv()
        genv6.Config.UnlockEmotes = enabled == true
        local genv7 = getgenv()
        local unlockTypes = genv7.UnlockTypes
        local typeName4 = type(unlockTypes)
        if typeName4 == "table" then
            unlockTypes.Emote = enabled == true
        end
        local genv8 = getgenv()
        local rivalsUnlockerAPI = genv8.RivalsUnlockerAPI
        local typeName5 = type(rivalsUnlockerAPI)
        local cond3 = typeName5 == "table"
        if cond3 then
            local typeName6 = type(rivalsUnlockerAPI.SetUnlock)
            cond3 = typeName6 == "function"
        end
        if cond3 then
            pcall(rivalsUnlockerAPI.SetUnlock, rivalsUnlockerAPI, "Emote", enabled == true)
        end
    end
    korax.PURPLE = color
    korax.Movement = movementModule
    korax.NativeRemovals = visualHooksModule
    korax.ESPStart = eSPStart
    korax.ESPStop = eSPStop
    korax.ThrowablesESPStart = throwablesESPStart
    korax.ThrowablesESPStop = throwablesESPStop
    return korax
end
