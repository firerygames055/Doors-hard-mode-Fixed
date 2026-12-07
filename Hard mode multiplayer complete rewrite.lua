--- hard mode updates (MULTIPLAYER SYNCED)
-- All clients must execute before Door 1. Uses shared GameData seed so every
-- client derives identical entity spawn timings.

--- ============================================================
--- MULTIPLAYER SAFETY + SYNC CORE
--- ============================================================
local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local TextChatService   = game:GetService("TextChatService")

local player = Players.LocalPlayer

-- Must load at door 0 (same rule the Battle Mode queue script enforces)
do
    local gd = ReplicatedStorage:WaitForChild("GameData")
    if gd.LatestRoom.Value > 0 then
        pcall(function()
            TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral")
                :DisplaySystemMessage("<b><font color='rgb(255,0,0)'>Load script before door 1 or script won't sync</font></b>")
        end)
        return
    end
end

-- Shared seed every client can read.
-- Priority: GameData.Seed (numeric) -> hash of GameData.GameStarted -> 0
local function getSharedSeed()
    local gd = ReplicatedStorage:FindFirstChild("GameData")
    if gd then
        local seedObj = gd:FindFirstChild("Seed")
        if seedObj then
            local n = tonumber(seedObj.Value)
            if n then return n end
            local s = tostring(seedObj.Value)
            local h = 0
            for i = 1, #s do h = (h + string.byte(s, i)) % 2147483647 end
            return h
        end
        local started = gd:FindFirstChild("GameStarted")
        if started then
            local s = tostring(started.Value)
            local h = 0
            for i = 1, #s do h = (h + string.byte(s, i)) % 2147483647 end
            return h
        end
    end
    return 0
end

local SHARED_SEED = getSharedSeed()

-- Deterministic wait: identical result on every client for same modifier.
local function syncedWait(min, max, modifier)
    local rng = Random.new(SHARED_SEED + (modifier or 0))
    local t = rng:NextInteger(min, max)
    -- small guard so we don't accidentally return 0
    if t < 1 then t = 1 end
    return t
end
-- ============================================================


--- ============================================================
--- 1) HARD MODE INFO (loads entity configs / hooks)
--- ============================================================
task.spawn(function()
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Hard%20mode%20info"))()
    end)
end)


--- ============================================================
--- 2) CHAT ANNOUNCE
--- ============================================================
task.spawn(function()
    local CHAT_ANNOUNCE = true
    local CHAT_MESSAGES = {
        "<b><font color='rgb(192, 54, 66)'>Doors hard mode ON!</font></b>",
        "<b><font color='rgb(192, 54, 66)'>By MuhammadGames (MuhammadGames#0017) and Volta (volta#2161)</font></b>",
        "<b><font color='rgb(192, 54, 66)'>Fixed by noob_playzz</font></b>",
        "<b><font color='rgb(192, 54, 66)'>Credits to Jun, StovenChaos and GmdRipper</font></b>",
        "<b><font color='rgb(0, 255, 0)'>All clients synced according to the script</font></b>",
    }
    if CHAT_ANNOUNCE then
        local ok, channels = pcall(function()
            return TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral")
        end)
        if ok and channels then
            for _, message in ipairs(CHAT_MESSAGES) do
                pcall(function() channels:DisplaySystemMessage(message) end)
            end
        end
    end
end)


--- ============================================================
--- 3) OLD SEEK VISUAL (local-only, safe)
--- ============================================================
task.spawn(function()
    local function findseek(seek)
        if seek.Name == "SeekMoving" or seek.Name == "SeekMovingNewClone" then
            task.wait(0.5)
            local SeekRig = seek:FindFirstChild("SeekRig")
            local Figure  = seek:FindFirstChild("Figure")
            if not SeekRig or not Figure then return end
            if SeekRig:FindFirstChild("Head") and SeekRig.Head:FindFirstChild("Eye") then
                local decal = SeekRig.Head.Eye:FindFirstChildOfClass("Decal")
                if decal then decal.Texture = "rbxassetid://0" end
            end
            for _, v in pairs(SeekRig:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.Transparency = 1
                elseif v.Name == "StringCheese" then
                    v:Destroy()
                end
            end
            Figure.Transparency = 0
            local att = Figure:FindFirstChild("Attachment")
            if att and att:FindFirstChildOfClass("ParticleEmitter") then
                att.ParticleEmitter.Enabled = true
            end
        end
    end
    for _, seek in pairs(workspace:GetChildren()) do findseek(seek) end
    workspace.ChildAdded:Connect(findseek)
end)


--- ============================================================
--- 4) SPRINT + FLOOR 2 THEME (client-only utilities)
--- ============================================================
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/MuhXd/DoorSuff/main/OtherSuff/Sprint"))()
end)

pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/GmdRipper/hardcoreTest/refs/heads/main/Floor2ThemeForHardMode.lua"))()
end)


--- ============================================================
--- 5) "HARD MODE ACTIVATED" TOAST
--- ============================================================
task.spawn(function()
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
    local tween = TweenService:Create(
        text,
        TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { TextTransparency = 1, TextStrokeTransparency = 1 }
    )
    tween:Play()
    tween.Completed:Wait()
    gui:Destroy()
end)


--- ============================================================
--- 6) WAIT UNTIL FIRST ROOM CHANGE (all clients cross this gate
---    at roughly the same moment since LatestRoom is replicated)
--- ============================================================
ReplicatedStorage.GameData.LatestRoom.Changed:Wait()

--- Sync barrier: after the room changes, give clients a short
--- deterministic buffer so none of them start the entity loops
--- a frame early. All clients wait the same length of time.
local START_OFFSET = 2
local elapsed = 0
while elapsed < START_OFFSET do
    elapsed = elapsed + RunService.Heartbeat:Wait()
end


--- ============================================================
--- 7) ENTITY LOADER (synced)
--- ============================================================
local function s_Load(targetUrl)
    local ok, output = pcall(function() return game:HttpGet(targetUrl) end)
    if ok and output and not output:match("404") then
        local run = loadstring(output)
        if run then pcall(run) end
    end
end

-- Each loop uses a UNIQUE modifier so entity timings are independent of
-- one another, but IDENTICAL on every player's client.

-- Depth
task.spawn(function()
    while true do
        task.wait(syncedWait(50, 150, 101))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Depth%20hotel-.lua")
    end
end)

-- Trauma Phase 2
task.spawn(function()
    while true do
        task.wait(syncedWait(200, 290, 202))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Trauma%20hotel-%20PHASE%202")
    end
end)

-- VHS!Sans
task.spawn(function()
    while true do
        task.wait(syncedWait(350, 500, 303))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/vhs!sans%20hotel-")
    end
end)

-- A-200
task.spawn(function()
    while true do
        task.wait(syncedWait(350, 500, 404))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/A-200%20hotel-")
    end
end)


--- ============================================================
--- 8) TRAUMA PHASE 1 (one-shot)
--- ============================================================
task.spawn(function()
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Trauma%20hotel-%20phase%201"))()
    end)
end)


--- ============================================================
--- 9) CAPTION SEQUENCE
--- ============================================================
task.spawn(function()
    local ok, Main_Game = pcall(function()
        return require(player.PlayerGui.MainUI.Initiator.Main_Game)
    end)
    if not ok or not Main_Game then return end

    Main_Game.caption("Doors hard mode active", true) wait(4)
    Main_Game.caption("OG mode made by Muhhamad games and Volta", true) wait(4)
    Main_Game.caption("Completely rewritten by noob_playzz but just like the original", true) wait(4)
    Main_Game.caption("Are oranges called oranges because they are orange, or is orange called orange because oranges are orange?", true)
end)
