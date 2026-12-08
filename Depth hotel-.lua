---====== load spawner ======---

local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/OldSpawner/refs/heads/main/OldSpawner.lua"))()

---====== Create entity ======---

local entity = Spawner.createEntity({
    CustomName = "Depth", -- Name shown on death screen
    Model = "https://github.com/firerygames055/Doors-hard-mode-Fixed/raw/refs/heads/main/Depth%20hard%20mode.rbxm", -- GitHub .rbxm link or rbxassetid
    Speed = 350, -- 100 = normal Rush speed
    DelayTime = 5, -- Seconds before it starts moving
    HeightOffset = 1, -- Raise or lower the model vertically
    CanKill = true, -- Set to false for harmless/hallucination entities
    KillRange = 50, -- Studs away it can kill you
    BreakLights = true, -- Shatters lights in rooms it passes through
    BackwardsMovement = false, -- true = spawns in front and rushes backward
    FlickerLights = {
        true, -- Enabled
        2 -- Flicker duration (seconds)
    },
    Cycles = {
        Min = 2, -- Minimum rebounds (1 = single pass like Rush)
        Max = 2, -- Maximum rebounds (set higher like 2-6 for Ambush-style)
        WaitTime = 2 -- Pause time between rebounds (seconds)
    },
    CamShake = {
        true, -- Enabled
        {5, 15, 0.1, 1}, -- {Magnitude, Roughness, FadeIn, FadeOut} (don't change if you don't know)
        100 -- Max distance in studs to feel camera shake
    },
    Jumpscare = {
        true, -- Enabled (set to true if you want a custom jumpscare)
        {
            Image1 = "rbxassetid://11278229112", -- Tease face image
            Image2 = "rbxassetid://11278229112", -- Jumpscare face image
            Shake = true, -- Shake face during jumpscare
            Sound1 = {
                10483790459, -- Tease sound ID
                { Volume = 0.5 }
            },
            Sound2 = {
                5263560566, -- Jumpscare scream sound ID
                { Volume = 0.5 }
            },
            Flashing = {
                true, -- Flash background color
                Color3.fromRGB(50, 115, 108) -- Flash color
            },
            Tease = {
                false, -- Grow image before jumpscare
                Min = 1,
                Max = 3
            }
        }
    },
    CustomDialog = {
        "I couldn't figure out who you died to",
        "This entity is faster than rush and Ambush",
        "It will rebound two times",
        "Use what you have learnt from ambush!"
    }
})

---====== Debug Events (Optional) ======---

entity.Debug.OnEntitySpawned = function()
    print("Entity spawned!")
end

entity.Debug.OnEntityDespawned = function()
--- one time achievement lock
    if workspace:GetAttribute("DepthAchievementExecuted") then
    return
end

workspace:SetAttribute("DepthAchievementExecuted", true)
task.spawn(function()
-- Achievement
local DepthAchievement = {
	Title = "Finnaly free",
	Desc = "Encounter depth",
	Reason = 'Survive depth',
	Image = "https://github.com/MuhXd/DoorSuff/blob/main/DoorsModes/Png.png?raw=true",
}
--- load achievement giver
local Achievements = loadstring(game:HttpGet("https://raw.githubusercontent.com/MuhXd/Models/main/RegularVynixu's%20Achievement%20Modifyer"))()

-- debug achievement 
local function AchievementsGet(Achievement)
	Achievements.Get(Achievement)
end
local function GiveDepthAchievement()
	if workspace:FindFirstChild("DepthAchievement") then
		return
	end
	local success, err = pcall(function()
		AchievementsGet(DepthAchievement)
	end)
	if not success then
		warn("The Depth achievement error: " .. tostring(err))
		return
	end
	local obtainedBadge = Instance.new("BoolValue")
	obtainedBadge.Name = "DepthAchievement"
	obtainedBadge.Value = true
	obtainedBadge.Parent = workspace
end
task.spawn(GiveDepthAchievement)
end)
end

entity.Debug.OnEntityStartMoving = function()
    print("Entity started moving!")
end

entity.Debug.OnEntityFinishedRebound = function()
    print("Entity finished a rebound!")
end

entity.Debug.OnEntityEnteredRoom = function(room)
    print("Entity entered room:", room.Name)
end

entity.Debug.OnLookAtEntity = function()
    print("Player looked at entity!")
end

entity.Debug.OnDeath = function()
task.spawn(function()
-- Achievement
local DepthAchievement = {
	Title = "It's cold in here",
	Desc = "The room is still freezing...",
	Reason = 'Die to depth',
	Image = "https://github.com/MuhXd/DoorSuff/blob/main/DoorsModes/Png.png?raw=true",
}
--- load achievement giver
local Achievements = loadstring(game:HttpGet("https://raw.githubusercontent.com/MuhXd/Models/main/RegularVynixu's%20Achievement%20Modifyer"))()

-- debug achievement 
local function AchievementsGet(Achievement)
	Achievements.Get(Achievement)
end
local function GiveDepthAchievement()
	if workspace:FindFirstChild("DepthAchievement") then
		return
	end
	local success, err = pcall(function()
		AchievementsGet(DepthAchievement)
	end)
	if not success then
		warn("The Depth achievement error: " .. tostring(err))
		return
	end
	local obtainedBadge = Instance.new("BoolValue")
	obtainedBadge.Name = "DepthAchievement"
	obtainedBadge.Value = true
	obtainedBadge.Parent = workspace
end
task.spawn(GiveDepthAchievement)
end)
end

---====== Run entity ======---

Spawner.runEntity(entity)
