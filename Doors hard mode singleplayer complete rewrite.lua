--- hard mode updates
task.spawn(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Hard%20mode%20info"))()
end)

--- sign text in chat
task.spawn(function()
    local TextChatService = game:GetService("TextChatService")

    -- chat messages
    local CHAT_ANNOUNCE = true
    local CHAT_MESSAGES = {
        "<b><font color='rgb(192, 54, 66)'>Doors hard mode ON!</font></b>",
        "<b><font color='rgb(192, 54, 66)'>By MuhammadGames (MuhammadGames#0017) and Volta (volta#2161)</font></b>",
        "<b><font color='rgb(192, 54, 66)'>Fixed by noob_playzz</font></b>",
        "<b><font color='rgb(192, 54, 66)'>Credits to Jun, StovenChaos and GmdRipper</font></b>",
    }

    -- This part puts the messages into the chat
    if CHAT_ANNOUNCE then
        local textChannels = TextChatService:WaitForChild("TextChannels")
        local generalChannel = textChannels:WaitForChild("RBXGeneral")

        for _, message in ipairs(CHAT_MESSAGES) do
            generalChannel:DisplaySystemMessage(message)
        end
    end
end)

--- old seek
task.spawn(function()
    local function findseek(seek)
        if seek.Name ~= "SeekMoving" and seek.Name ~= "SeekMovingNewClone" then
            return
        end

        task.wait(0.5)
        if not seek.Parent then return end

        pcall(function()
            local SeekRig = seek.SeekRig
            local Figure = seek.Figure

            if SeekRig then
                pcall(function()
                    SeekRig.Head.Eye.Decal.Texture = "rbxassetid://0"
                end)
                for _, v in ipairs(SeekRig:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.Transparency = 1
                    end
                    if v.Name == "StringCheese" then
                        v:Destroy()
                    end
                end
            end

            if Figure then
                Figure.Transparency = 0
                if Figure.Attachment and Figure.Attachment.ParticleEmitter then
                    Figure.Attachment.ParticleEmitter.Enabled = true
                end
            end
        end)
    end

    for _, seek in ipairs(workspace:GetChildren()) do
        findseek(seek)
    end
    workspace.ChildAdded:Connect(findseek)
end)

--- sprint
loadstring(game:HttpGet("https://raw.githubusercontent.com/MuhXd/DoorSuff/main/OtherSuff/Sprint"))()

--- update log
task.spawn(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Hard%20mode%20info"))()
end)

--- floor 2 theme
loadstring(game:HttpGet("https://raw.githubusercontent.com/GmdRipper/hardcoreTest/refs/heads/main/Floor2ThemeForHardMode.lua"))()

-- Doors hard mode activated text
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

    -- wait before fade out
    task.wait(3)

    -- Fade out
    local tween = TweenService:Create(
        text,
        TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { TextTransparency = 1, TextStrokeTransparency = 1 }
    )
    tween:Play()
    tween.Completed:Wait()

    gui:Destroy()
end)

--- wait until room is changed to load the entities
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()

--- define s_load before loading entities
local function s_Load(targetUrl)
    local ok, output = pcall(game.HttpGet, game, targetUrl)
    if not ok or type(output) ~= "string" or #output == 0 then
        return
    end
    local run = loadstring(output)
    if run then
        pcall(run)
    end
end

--- load the entities
task.spawn(function()
    while true do
        task.wait(math.random(50, 150))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Depth%20hotel-.lua")
    end
end)

task.spawn(function()
    while true do
        task.wait(math.random(200, 290))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Trauma%20hotel-%20PHASE%202")
    end
end)

task.spawn(function()
    while true do
        task.wait(math.random(350, 500))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/vhs!sans%20hotel-")
    end
end)

task.spawn(function()
    while true do
        task.wait(math.random(350, 500))
        s_Load("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/A-200%20hotel-")
    end
end)

--- load trauma's 1st face
task.spawn(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Doors-hard-mode-Fixed/refs/heads/main/Trauma%20hotel-%20phase%201"))()
end)

--[[
        hard mode activated text
        it's at the bottom to check whether the entity loops are loaded only after the door is opened
--]]

local function caption(text)
    require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption(text, true)
end

caption("Doors hard mode active")
task.wait(4)
caption("OG mode made by Muhhamad games and Volta")
task.wait(4)
caption("Completely rewritten by noob_playzz but just like the original")
task.wait(4)

local RANDOM_CAPTIONS = {
    "Are oranges called oranges because they are orange, or is orange called orange because oranges are orange?",
    "five nights at Freddy's. How would it be?",
    "Good luck.",
    "Holy####lois!",
}

caption(RANDOM_CAPTIONS[math.random(#RANDOM_CAPTIONS)])
