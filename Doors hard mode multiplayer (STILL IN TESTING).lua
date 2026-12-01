--[[
    DOORS hard mode legacy
    Made originally by muhhamad Games and Volta
    fixed by noob_playzz (firerygames055)
    This is not official it's just a fixed version

    Sync model:
      - Attacks are keyed to the *room number* (LatestRoom.Value).
      - Room numbers are server-driven and identical for every
        player in the run, even though Hotel- randomizes layout
        per run. Every client running this script computes the
        same attack list for the same room and fires it at the
        same room transition — on any map seed, any run.
      - No seed exchange required between players.

    Tuning:
      Depth      : common, first possible room 3
      Trauma P2  : first possible room 15
      A-200      : first possible room 20
      vhs!sans   : first possible room 25
]]

-- ============================================================
-- 0. Single-load guard
-- ============================================================
if _G.__hardmodeLoaded then return end
_G.__hardmodeLoaded = true

-- ============================================================
-- 1. Config
-- ============================================================
local BASE = "https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/"
local ROOM_SETTLE = 1.0   -- seconds to settle after room change (legacy pacing)

-- ============================================================
-- 2. Hardened loader
-- ============================================================
local function s_Load(targetUrl)
    local ok, output = pcall(function() return game:HttpGet(targetUrl) end)
    if not ok or not output or #output == 0 then
        warn("[hardmode] fetch failed:", targetUrl); return
    end
    if output:find("^<!DOCTYPE") or output:find("404: Not Found") then
        warn("[hardmode] bad response:", targetUrl); return
    end
    local run, err = loadstring(output)
    if not run then warn("[hardmode] syntax error:", targetUrl, err); return end
    local ok2, err2 = pcall(run)
    if not ok2 then warn("[hardmode] runtime error:", targetUrl, err2) end
end

-- ============================================================
-- 3. Deterministic per-room PRNG
--    Pure function of the room number -> identical on every
--    client, every map seed, every run.
-- ============================================================
local function hashRoom(room)
    local h = (room * 2654435761) % 2147483648
    h = (h + 0x9E3779B9) % 2147483648
    return h
end

local function roomRng(room, salt)
    local state = (hashRoom(room) + (salt or 0) * 40503) % 2147483648
    return function(a, b)
        state = (state * 1103515245 + 12345) % 2147483648
        local r = state / 2147483648
        return a + math.floor(r * (b - a + 1))
    end
end

-- ============================================================
-- 4. Which entities fire on room N (pure function of N)
--    Tuned spawn rates — still fully deterministic.
-- ============================================================
local function attacksForRoom(room)
    local out = {}

    -- Depth: common and early (first possible room 3)
    do
        local rng = roomRng(room, 1)
        local period = rng(2, 4)              -- ~1 in 3 rooms on average
        local phase  = rng(0, period - 1)
        if room >= 3 and (room % period) == phase then
            table.insert(out, "Depth%20hotel-")
        end
    end

    -- Trauma PHASE 2: first possible room 15
    do
        local rng = roomRng(room, 2)
        local period = rng(6, 9)              -- ~1 in 7.5 rooms on average
        local phase  = rng(0, period - 1)
        if room >= 15 and (room % period) == phase then
            table.insert(out, "Trauma%20hotel-%20PHASE%202")
        end
    end

    -- A-200: first possible room 20
    do
        local rng = roomRng(room, 4)
        local period = rng(9, 13)             -- ~1 in 11 rooms on average
        local phase  = rng(0, period - 1)
        if room >= 20 and (room % period) == phase then
            table.insert(out, "A-200%20hotel-")
        end
    end

    -- vhs!sans: rare, first possible room 25
    do
        local rng = roomRng(room, 3)
        local period = rng(14, 20)            -- ~1 in 17 rooms on average
        local phase  = rng(0, period - 1)
        if room >= 25 and (room % period) == phase then
            table.insert(out, "vhs!sans%20hotel-")
        end
    end

    return out
end

-- ============================================================
-- 5. Static module loads
-- ============================================================
task.spawn(function() s_Load("https://raw.githubusercontent.com/MuhXd/DoorSuff/main/OtherSuff/Sprint") end)
task.spawn(function() s_Load(BASE .. "Old%20seek%20credits%20to%20StovenChaos") end)
task.spawn(function() s_Load(BASE .. "Hard%20mode%20info") end)
task.spawn(function() s_Load(BASE .. "Sign%20text%20in%20chat%20multiplayer") end)
task.spawn(function() s_Load("https://raw.githubusercontent.com/trungdepth-dot/Floor-2/refs/heads/main/Floor-2-mapp") end)
task.spawn(function() s_Load("https://raw.githubusercontent.com/Junbbinopro/Guiding-light-candle/refs/heads/main/Candle") end)
task.spawn(function() s_Load(BASE .. "Trauma%20Phase%201") end)

-- ============================================================
-- 6. Background sound (no duplicates)
-- ============================================================
task.spawn(function()
    local existing = workspace:FindFirstChild("Spawn")
    if existing and existing:IsA("Sound") then existing:Destroy() end
    local cue = Instance.new("Sound")
    cue.Name = "Spawn"
    cue.SoundId = "rbxassetid://9113731836"
    cue.Volume = 1
    cue.PlaybackSpeed = 1
    cue.Looped = true
    cue.Parent = workspace
    cue:Play()
end)

-- ============================================================
-- 7. Door color classification
-- ============================================================
task.spawn(function()
    local Color_MainDoor = Color3.fromRGB(60, 60, 60)
    local Color_SideDoor = Color3.fromRGB(60, 60, 60)
    local DoorMaterial = Enum.Material.Slate

    local function DoorHasNumber(door)
        for _, obj in pairs(door:GetDescendants()) do
            if obj:IsA("Decal") or obj:IsA("SurfaceGui") or obj:IsA("BillboardGui")
            or obj.Name:lower():find("number", 1, true)
            or obj.Name:lower():find("sign", 1, true) then
                return true
            end
        end
        return false
    end

    local function ConvertRoom(Room)
        task.wait(1.5)
        if not Room or not Room:IsA("Model") then return end
        for _, door in pairs(Room:GetDescendants()) do
            if door:IsA("BasePart") and door.Name == "Door" then
                local targetColor = DoorHasNumber(door) and Color_MainDoor or Color_SideDoor
                door.Color = targetColor
                door.Material = DoorMaterial
                for _, child in pairs(door:GetDescendants()) do
                    if child:IsA("BasePart") then
                        child.Color = targetColor
                        child.Material = DoorMaterial
                    end
                end
            end
        end
    end

    workspace.CurrentRooms.ChildAdded:Connect(ConvertRoom)
    for _, room in pairs(workspace.CurrentRooms:GetChildren()) do
        ConvertRoom(room)
    end
end)

-- ============================================================
-- 8. Activation banner
-- ============================================================
task.spawn(function()
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "Floor2ActivatedText"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local text = Instance.new("TextLabel")
    text.Parent = gui
    text.Size = UDim2.new(0, 500, 0, 40)
    text.Position = UDim2.new(0.5, -250, 1, -60)
    text.BackgroundTransparency = 1
    text.Text = "Doors hard mode legacy succesfully executed! (THIS IS NOT OFFICIAL)"
    text.Font = Enum.Font.Oswald
    text.TextSize = 24
    text.TextColor3 = Color3.fromRGB(0, 170, 255)
    text.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    text.TextStrokeTransparency = 0
    text.TextTransparency = 0
    text.TextXAlignment = Enum.TextXAlignment.Center
    text.TextYAlignment = Enum.TextYAlignment.Center

    task.wait(3)
    local tween = TweenService:Create(text,
        TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { TextTransparency = 1, TextStrokeTransparency = 1 })
    tween:Play()
    tween.Completed:Wait()
    if gui then gui:Destroy() end
end)

-- ============================================================
-- 9. Intro captions
-- ============================================================
task.spawn(function()
    local ok, GameData = pcall(function() return game.ReplicatedStorage.GameData end)
    if not ok or not GameData then return end
    pcall(function() GameData.LatestRoom.Changed:Wait() end)

    local function caption(msg)
        pcall(function()
            require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption(msg, true)
        end)
    end

    caption("Doors hard mode legacy is now active!")
    task.wait(4); caption("Fixed by noob_playzz")
    task.wait(4); caption("I now yall missed this mode")
    task.wait(4); caption("Are oranges called oranges because they are orange, or is orange called orange because oranges are orange?")
end)

-- ============================================================
-- 10. Synchronized attack dispatch (Hotel-, any map seed)
-- ============================================================
task.spawn(function()
    local GameData = game.ReplicatedStorage:WaitForChild("GameData", 10)
    if not GameData then warn("[hardmode] GameData not found"); return end
    local LatestRoom = GameData:WaitForChild("LatestRoom", 10)
    if not LatestRoom then warn("[hardmode] LatestRoom not found"); return end

    local lastRoom = LatestRoom.Value
    local pendingToken = 0

    local function fireForRoom(room)
        local list = attacksForRoom(room)
        for _, file in ipairs(list) do
            task.spawn(function() s_Load(BASE .. file) end)
        end
    end

    LatestRoom.Changed:Connect(function(newRoom)
        if newRoom == lastRoom then return end
        lastRoom = newRoom
        pendingToken = pendingToken + 1
        local myToken = pendingToken
        task.spawn(function()
            task.wait(ROOM_SETTLE)
            if myToken ~= pendingToken then return end
            if LatestRoom.Value ~= newRoom then return end
            fireForRoom(newRoom)
        end)
    end)
end)
