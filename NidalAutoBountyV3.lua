-- NIDAL AUTO BOUNTY V3 - consolidated build
-- Original RJR script snapshot. UI library, window theme and tab icons are routed to your repositories.
print("[Nidal Hub V3] Consolidated build starting")

while true do
	task.wait()
	if not (game:IsLoaded() and game.Players.LocalPlayer:FindFirstChild("DataLoaded")) then
		continue
	end
	break
end
if _G.RJR_HUB_autobounty_Loaded then
	return
end

_G.RJR_HUB_autobounty_Loaded = true
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local CommF = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local CommE = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommE")

local LocalPlayer = Players.LocalPlayer
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")

if getgenv and getgenv().AutoBountyMainLoaded and getgenv().AutoBountyMainReady then
    return
end
if getgenv then
    getgenv().AutoBountyMainLoaded = true
end

local LastCaughtError = nil

local function SafeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        LastCaughtError = tostring(err)
    end
    return ok, err
end

local SaveConfig
local ConfigLoading = true

local InjectedConfig = (function()
    local env = getgenv and getgenv()
    local cfg = env and env.Config
    if type(cfg) ~= "table" then return nil end
    return cfg
end)()
-- Use the same UI dependency as the supplied production backend.
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/ldindkeksox-hash/UI/main/ui.lua"))()
if type(WindUI) ~= "table" or type(WindUI.CreateWindow) ~= "function" then
    if getgenv then
        getgenv().AutoBountyMainLoaded = nil
        getgenv().AutoBountyMainReady = nil
    end
    warn("[Auto Bounty] Backend WindUI returned no CreateWindow API: https://raw.githubusercontent.com/ldindkeksox-hash/UI/main/ui.lua")
    return
end

WindUI:AddTheme({
    Name = "Nidal",
    Dark = true,
    Glass = Color3.fromRGB(10, 13, 28),
    Accent = Color3.fromRGB(151, 105, 255),
    Accent2 = Color3.fromRGB(30, 211, 235),
    Outline = Color3.fromRGB(103, 119, 164),
    Text = Color3.fromRGB(241, 245, 255),
    Placeholder = Color3.fromRGB(139, 151, 181),
})
WindUI:SetTheme("Nidal")

local Window = WindUI:CreateWindow({
    Title = "Nidal Hub",
    Author = "NIDAL",
    Folder = "AutoBountyMain",
    Size = UDim2.fromOffset(760, 560),
    MinSize = Vector2.new(620, 460),
    MaxSize = Vector2.new(1100, 820),
    SideBarWidth = 184,
    Radius = 22,
    Theme = "Nidal",
    Font = "BuilderSans",
    HideSearchBar = false,
    ShowTabTitle = true,
    Resizable = true,
    Transparent = true,
    Topbar = {
        ButtonsType = "Mac",
    },
    Icon = "star",
    IconThemed = true,
    -- The built-in button hides while the window is open.
    -- A separate persistent button is created immediately below instead.
    OpenButton = {
        Enabled = false,
    },
    ToggleKey = Enum.KeyCode.G,
})

WindUI:SetTransparency(0.76)

-- Persistent top-center toggle, kept visible whether the menu is open or closed.
do
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local previousGui = playerGui:FindFirstChild("NidalHubPersistentToggle")
    if previousGui then
        previousGui:Destroy()
    end

    local TweenService = game:GetService("TweenService")
    local toggleGui = Instance.new("ScreenGui")
    toggleGui.Name = "NidalHubPersistentToggle"
    toggleGui.ResetOnSpawn = false
    toggleGui.IgnoreGuiInset = true
    toggleGui.DisplayOrder = 10006
    toggleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    toggleGui.Parent = playerGui

    local toggleButton = Instance.new("TextButton")
    toggleButton.Name = "NidalHubToggleButton"
    toggleButton.AnchorPoint = Vector2.new(0.5, 0)
    toggleButton.Position = UDim2.new(0.5, 0, 0, 9)
    toggleButton.Size = UDim2.fromOffset(154, 40)
    toggleButton.BackgroundColor3 = WindUI.Theme.Glass
    toggleButton.BackgroundTransparency = 0.22
    toggleButton.BorderSizePixel = 0
    toggleButton.AutoButtonColor = false
    toggleButton.Text = "☆  Nidal Hub"
    toggleButton.TextColor3 = WindUI.Theme.Text
    toggleButton.Font = Enum.Font.GothamBold
    toggleButton.TextSize = 14
    toggleButton.ZIndex = 20
    toggleButton.Parent = toggleGui

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 13)
    buttonCorner.Parent = toggleButton

    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Thickness = 1.8
    buttonStroke.Transparency = 0.08
    buttonStroke.Color = WindUI.Theme.Accent
    buttonStroke.Parent = toggleButton

    local strokeGradient = Instance.new("UIGradient")
    strokeGradient.Color = ColorSequence.new(WindUI.Theme.Accent, WindUI.Theme.Accent2)
    strokeGradient.Parent = buttonStroke

    local backgroundGradient = Instance.new("UIGradient")
    backgroundGradient.Color = ColorSequence.new(
        WindUI.Theme.Glass:Lerp(WindUI.Theme.Accent, 0.26),
        WindUI.Theme.Glass:Lerp(WindUI.Theme.Accent2, 0.22)
    )
    backgroundGradient.Rotation = 0
    backgroundGradient.Parent = toggleButton

    local buttonScale = Instance.new("UIScale")
    buttonScale.Scale = 1
    buttonScale.Parent = toggleButton

    local function ApplyToggleTheme()
        local theme = WindUI.Theme
        if not theme then return end

        local glass = theme.Glass or Color3.fromRGB(10, 13, 28)
        local accent = theme.Accent or Color3.fromRGB(151, 105, 255)
        local accent2 = theme.Accent2 or accent

        toggleButton.BackgroundColor3 = glass
        toggleButton.TextColor3 = theme.Text or Color3.fromRGB(241, 245, 255)
        buttonStroke.Color = accent
        strokeGradient.Color = ColorSequence.new(accent, accent2)
        backgroundGradient.Color = ColorSequence.new(
            glass:Lerp(accent, 0.26),
            glass:Lerp(accent2, 0.22)
        )
    end

    WindUI:OnThemeChange(ApplyToggleTheme)
    ApplyToggleTheme()

    local function animateScale(scale)
        TweenService:Create(
            buttonScale,
            TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Scale = scale }
        ):Play()
    end

    toggleButton.MouseEnter:Connect(function()
        animateScale(1.045)
        TweenService:Create(buttonStroke, TweenInfo.new(0.16), { Transparency = 0 }):Play()
        TweenService:Create(toggleButton, TweenInfo.new(0.16), { BackgroundTransparency = 0.14 }):Play()
    end)

    toggleButton.MouseLeave:Connect(function()
        animateScale(1)
        TweenService:Create(buttonStroke, TweenInfo.new(0.16), { Transparency = 0.08 }):Play()
        TweenService:Create(toggleButton, TweenInfo.new(0.16), { BackgroundTransparency = 0.22 }):Play()
    end)

    toggleButton.Activated:Connect(function()
        animateScale(0.96)
        task.delay(0.08, function()
            if buttonScale and buttonScale.Parent then
                animateScale(1)
            end
        end)
        Window:Toggle()
    end)

    Window:OnDestroy(function()
        if toggleGui and toggleGui.Parent then
            toggleGui:Destroy()
        end
    end)
end

local UI = {}

local Tabs = {
    Bounty = Window:Tab({ Title = "Auto Bounty", Icon = "target" }),
    Skills = Window:Tab({ Title = "Skill Config", Icon = "sliders-horizontal" }),
    Attacks = Window:Tab({ Title = "Combat Settings", Icon = "swords" }),
    ESP = Window:Tab({ Title = "ESP", Icon = "eye" }),
    Server = Window:Tab({ Title = "Server", Icon = "server" }),
    Settings = Window:Tab({ Title = "Settings", Icon = "settings" })
}

local AutoSaveStatus = { Tabs = 0, Wrapped = 0, Buttons = 0, Failed = {} }

local WIDGET_METHODS = { "Toggle", "Slider", "Dropdown", "Button" }

local function WrapTabForAutoSave(tab)
    local wrapped = 0
    for _, name in ipairs(WIDGET_METHODS) do
        local original = tab[name]
        if type(original) == "function" then
            tab[name] = function(self, config, ...)
                if type(config) == "table" and type(config.Callback) == "function"
                    and config.AutoSave ~= false then
                    local userCallback = config.Callback
                    config.Callback = function(...)
                        local results = table.pack(pcall(userCallback, ...))
                        local ok, err = results[1], results[2]
                        if not ok then
                            LastCaughtError = "Widget callback error: " .. tostring(err)
                        end
                        if not ConfigLoading and SaveConfig then
                            SaveConfig(true)
                        end
                        if not ok then error(err, 0) end
                        return table.unpack(results, 2, results.n)
                    end
                    if name == "Button" then
                        AutoSaveStatus.Buttons += 1
                    else
                        AutoSaveStatus.Wrapped += 1
                    end
                end
                return original(self, config, ...)
            end
            wrapped += 1
        end
    end
    return wrapped
end

for _, tab in pairs(Tabs) do
    local ok, err = pcall(WrapTabForAutoSave, tab)
    if ok then
        AutoSaveStatus.Tabs += 1
    else
        table.insert(AutoSaveStatus.Failed, tostring(err))
    end
end

ConfigLoading = true

local function AddSeparator(tab, title)
    return tab:Section({ Title = title or "──────" })
end

do
    local required = { "Section", "Toggle", "Slider", "Dropdown", "Button" }
    local missing = {}
    for _, name in ipairs(required) do
        if type(Tabs.Settings[name]) ~= "function" then
            table.insert(missing, name)
        end
    end
    AutoSaveStatus.Missing = #missing > 0 and table.concat(missing, ", ") or nil
end

local Settings = {
    AutoBounty = false,
    MeleeSkills = { "Z", "X", "C" },
    SwordSkills = { "Z", "X" },
    FruitSkills = { "X" },
    GunSkills = { "Z", "X" },
    V4Only = { Melee = false, Sword = false, ["Blox Fruit"] = false, Gun = false },
    FPSBoost = false,
    WaterWalk = true,
    Hold = {
        Melee = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 },
        Sword = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 },
        ["Blox Fruit"] = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 },
        Gun = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 }
    },
    FastAttack = false,
    FruitM1 = false,
    Dragonstorm = false,
    VoidFruitM1 = false,
    AutoHaki = true,
    AutoKen = true,
    AutoV3 = true,
    AutoSoru = false,
    GravityTP = true,
    AutoEnablePVP = true,
    AutoFlee = false,
    AutoFleeHP = 30,
    ESP = false,
    ESP_ShowName = true,
    ESP_ShowLevel = true,
    ESP_ShowHealth = true,
    ESP_ShowDistance = true,
    ESP_ShowPVP = true,
    ESP_FontSize = 14,
    LockTime = 90,
    HoldWeapon = "Melee",
    ServerRegion = "Singapore",
    HopPlayerRange = "1-12",
    HopBountyRange = "> 3M",
    AutoLoadConfig = true,
    AutoSaveConfig = true,
    SelectTeam = "Pirates",
    MaxStaySeconds = 360,
    MainMenuTheme = "Nidal",
    MiniDashboardTheme = "Match Main Theme",
    MiniDashboardTransparency = 48,
    AutoLoadNamedProfile = false,
    LastNamedProfile = "",
    DashboardToggleKey = "F6",
    ConfigVersion = 2
}

local INTERNAL_CONFIG_KEYS = {
    BountyBase = true,
    AutoBountyBountyBase = true,
    AutoBountyEarned = true,
    AutoBountyRunTime = true
}

local OBSOLETE_CONFIG_KEYS = {
    LockCounts = true,
    Blacklist = true,
    FastAttackMode = true,
    FastAttackMobs = true,
    FastAttackPlayers = true
}

local function IsSkippedConfigKey(key)
    return INTERNAL_CONFIG_KEYS[key] or OBSOLETE_CONFIG_KEYS[key]
end

local function ApplyConfigTable(data)
    if type(data) ~= "table" then return false end
    for key, value in pairs(data) do
        if key ~= "Hold" and key ~= "V4Only" and not IsSkippedConfigKey(key) then
            Settings[key] = value
        end
    end
    if type(data.V4Only) == "table" then
        for tip in pairs(Settings.V4Only) do
            if type(data.V4Only[tip]) == "boolean" then Settings.V4Only[tip] = data.V4Only[tip] end
        end
    end
    if type(data.Hold) == "table" then
        for weaponTip, holds in pairs(data.Hold) do
            if type(holds) == "table" and Settings.Hold[weaponTip] then
                for key, value in pairs(holds) do
                    if Settings.Hold[weaponTip][key] ~= nil and tonumber(value) then
                        Settings.Hold[weaponTip][key] = math.clamp(math.floor(tonumber(value) * 10 + 0.5) / 10, 0.1, 1)
                    end
                end
            end
        end
    end
    return true
end

ApplyConfigTable(InjectedConfig)

local TeamConfigReady = false

local function ApplyTeam(team)
    if not TeamConfigReady or not team or team == "" then return end
    local cur = LocalPlayer.Team
    if cur and cur.Name == team then return end
    pcall(function() CommF:InvokeServer("SetTeam", team) end)
    pcall(function() CommF:InvokeServer("SetTeam2", team) end)
end

do
    task.spawn(function()
        local configWait = tick() + 30
        while not TeamConfigReady and tick() < configWait do
            task.wait(0.05)
        end
        TeamConfigReady = true

        local deadline = tick() + 20
        local nextTry = 0
        while tick() < deadline do
            local team = LocalPlayer.Team
            if team and team.Name == Settings.SelectTeam then break end
            if tick() >= nextTry then
                SafeCall(ApplyTeam, Settings.SelectTeam)
                nextTry = tick() + 1.5
            end
            task.wait(0.2)
        end
    end)
end

local CurrentTarget = nil
local CurrentTargetRoot = nil
local ChaseActive = false
local ChaseConnection = nil
local ActiveTween = nil
local ChaseSample = nil
local Random = Random.new()

local TargetLockStart = 0
local TargetInvalidSince = nil
local TempSkipUntil = {}
local OffsetAngle = Random:NextNumber(0, math.pi * 2)
local NextOffsetRefresh = 0
local FleeActive = false
local SoruLastTime = 0

local NextTargetSwitch = 0
local TargetLostTime = 0
local LastScanTime = 0

local Stay = {
    Combat = {},
    Enter = tick(),
    Armed = false,
    Limit = function(self)
        local v = tonumber(Settings.MaxStaySeconds) or 360
        if v < 60 then v = 60 end
        return v
    end,
    Elapsed = function(self)
        return tick() - self.Enter
    end,
    Reached = function(self)
        if not Settings.AutoBounty then return false end
        return self:Elapsed() >= self:Limit()
    end
}

-- Visual changes are queued and reversible; no collision, hitboxes or remotes are removed.
do
    local Boost = {
        Enabled = false, Saved = setmetatable({}, { __mode = "k" }),
        Queue = {}, Head = 1, Tail = 0, Seen = setmetatable({}, { __mode = "k" }),
        Lighting = game:GetService("Lighting"), FlagName = "RemoteEventSingleInvocationSizeLimit"
    }
    Stay.Performance = Boost
    function Boost:Write(obj, property, value)
        pcall(function()
            local old = obj[property]
            if old == value then return end
            local saved = self.Saved[obj]
            if not saved then saved = {}; self.Saved[obj] = saved end
            if not saved[property] then saved[property] = { Original = old } end
            saved[property].Applied = value
            obj[property] = value
        end)
    end
    function Boost:Protected(obj)
        local characters = Workspace:FindFirstChild("Characters")
        local cursor = obj
        while cursor and cursor ~= Workspace and cursor ~= self.Lighting do
            if cursor == Workspace.CurrentCamera or cursor == characters
                or cursor:IsA("Tool") or cursor:IsA("GuiBase2d")
                or (cursor:IsA("Model") and cursor:FindFirstChildOfClass("Humanoid")) then return true end
            cursor = cursor.Parent
        end
        return false
    end
    function Boost:Apply(obj)
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
            or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            if not obj.Parent or obj.Parent.Name ~= "ElectricFire" then self:Write(obj, "Enabled", false) end
        elseif obj:IsA("PostEffect") then
            self:Write(obj, "Enabled", false)
        elseif obj:IsA("BasePart") then
            self:Write(obj, "CastShadow", false)
            local map = Workspace:FindFirstChild("Map")
            if map and obj:IsDescendantOf(map) then
                self:Write(obj, "Material", Enum.Material.SmoothPlastic)
                self:Write(obj, "Reflectance", 0)
            end
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            local map = Workspace:FindFirstChild("Map")
            if map and obj:IsDescendantOf(map) then self:Write(obj, "Transparency", 1) end
        end
    end
    function Boost:Push(obj, walk)
        self.Tail = self.Tail + 1
        self.Queue[self.Tail] = { Object = obj, Walk = walk }
    end
    function Boost:Drain()
        local began, count = os.clock(), 0
        while self.Head <= self.Tail and count < 100 and os.clock() - began < 0.003 do
            local item = self.Queue[self.Head]
            self.Queue[self.Head] = nil
            self.Head = self.Head + 1
            count = count + 1
            local obj = item.Object
            if self.Enabled then
                if obj.Parent and not self.Seen[obj] and not self:Protected(obj) then
                    self.Seen[obj] = true
                    pcall(self.Apply, self, obj)
                    if item.Walk then
                        for _, child in ipairs(obj:GetChildren()) do self:Push(child, true) end
                    end
                end
            else
                local saved = self.Saved[obj]
                if saved then
                    for property, record in pairs(saved) do
                        pcall(function()
                            if obj[property] == record.Applied then obj[property] = record.Original end
                        end)
                    end
                    self.Saved[obj] = nil
                end
            end
        end
        if self.Head > self.Tail then
            self.Queue, self.Head, self.Tail = {}, 1, 0
            if not self.Enabled and self.Worker then self.Worker:Disconnect(); self.Worker = nil end
        end
    end
    function Boost:SetEnabled(value)
        value = value == true
        if self.Enabled == value then return end
        self.Enabled = value
        if self.WorldAdded then self.WorldAdded:Disconnect(); self.WorldAdded = nil end
        if self.LightAdded then self.LightAdded:Disconnect(); self.LightAdded = nil end
        self.Queue, self.Head, self.Tail = {}, 1, 0
        self.Seen = setmetatable({}, { __mode = "k" })
        if value then
            if not self.FlagApplied and type(setfflag) == "function" then
                if type(getfflag) == "function" then
                    local ok, old = pcall(getfflag, self.FlagName)
                    if ok and old ~= nil then self.FlagOriginal = tostring(old) end
                end
                self.FlagApplied = pcall(setfflag, self.FlagName, "1500")
            end
            self:Write(self.Lighting, "GlobalShadows", false)
            local terrain = Workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                self:Write(terrain, "WaterWaveSize", 0)
                self:Write(terrain, "WaterWaveSpeed", 0)
                self:Write(terrain, "WaterReflectance", 0)
            end
            pcall(function() self:Write(settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01) end)
            self:Push(Workspace, true)
            self:Push(self.Lighting, true)
            self.WorldAdded = Workspace.DescendantAdded:Connect(function(obj) self:Push(obj, false) end)
            self.LightAdded = self.Lighting.DescendantAdded:Connect(function(obj) self:Push(obj, false) end)
        else
            for obj in pairs(self.Saved) do self:Push(obj, false) end
            if self.FlagApplied then
                if self.FlagOriginal and type(setfflag) == "function" then
                    if pcall(setfflag, self.FlagName, self.FlagOriginal) then self.FlagApplied = false end
                else
                    warn("[FPS Boost] " .. "Restoring visuals; the original flag is unavailable, rejoin to reset it")
                end
            end
        end
        if not self.Worker then
            self.Worker = RunService.Heartbeat:Connect(function() SafeCall(self.Drain, self) end)
        end
    end
end

local WeaponLockUntil = 0
local SkillLoopThread = nil

local Aim = {
    Pos = nil,
    Part = nil,
    Position = nil,
    MouseHookInstalled = false,
    GameHookReady = false,
    MouseMod = nil,
    MouseStore = nil,
    MouseMT = nil,
    MouseGame = nil
}

pcall(function()
    for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
        conn:Disable()
    end
end)
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

local function GetHRP(plr)
    plr = plr or LocalPlayer
    local char = plr and plr.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid(plr)
    plr = plr or LocalPlayer
    local char = plr and plr.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

-- Keep only the current engagement when crossing a safe-zone boundary.
function Stay:UpdateEngagement(plr)
    local char = plr and plr.Character
    local ownChar = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local ownHum = ownChar and ownChar:FindFirstChildOfClass("Humanoid")
    local root, ownRoot = GetHRP(plr), GetHRP(LocalPlayer)
    local fight = self.Combat
    if fight.Player ~= plr or fight.Character ~= char or fight.OwnCharacter ~= ownChar then
        fight = { Player = plr, Character = char, OwnCharacter = ownChar }
        self.Combat = fight
    end
    if not hum or not ownHum or hum.Health <= 0 or ownHum.Health <= 0 then
        fight.Engaged = false
        return
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local hud = main and main:FindFirstChild("BottomHUDList")
    local combatUI = hud and hud:FindFirstChild("InCombat")
    local inCombat = ownChar:GetAttribute("InCombat") == true or (combatUI and combatUI.Visible == true)
    if not inCombat then
        fight.Engaged = false
    elseif root and ownRoot and (root.Position - ownRoot.Position).Magnitude <= 150 then
        -- HUD alone may describe fighting somebody else: require target combat or observed damage.
        if char:GetAttribute("InCombat") == true
            or (fight.Health and hum.Health < fight.Health)
            or (fight.OwnHealth and ownHum.Health < fight.OwnHealth) then
            fight.Engaged = true
        end
    end
    fight.Health, fight.OwnHealth = hum.Health, ownHum.Health
end

local function EquipTool(tool)
    local hum = GetHumanoid(LocalPlayer)
    if not hum or hum.Sit or not tool then return false end
    if tool.Parent ~= LocalPlayer.Character then
        pcall(function() hum:EquipTool(tool) end)
        task.wait(0.05)
    end
    local equipped = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    return equipped == tool
end

local function FindWeaponTool(weaponTip)
    local function scan(container)
        if not container then return nil end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and item.ToolTip == weaponTip then
                return item
            end
        end
        return nil
    end
    return scan(LocalPlayer.Character) or scan(LocalPlayer:FindFirstChild("Backpack"))
end

local function LockWeapon(owner, duration)
    local now = tick()
    WeaponLockUntil = math.max(WeaponLockUntil, now + duration)
end

local function IsWeaponLocked()
    return tick() < WeaponLockUntil
end

local SafeZonePositions = {
    World1 = {
        { pos = Vector3.new(-3000, 250, 2057), radius = 700 },
        { pos = Vector3.new(1101, 16, 1446), radius = 400 }
    },
    World2 = {
        { pos = Vector3.new(-12, 29, 2840), radius = 200 },
        { pos = Vector3.new(-376, 149, 307), radius = 150 },
        { pos = Vector3.new(-6437, 306, -4730), radius = 150 }
    },
    World3 = {
        { pos = Vector3.new(-338, 21, 5539), radius = 200 },
        { pos = Vector3.new(-12550, 337, -7506), radius = 400 },
        { pos = Vector3.new(-5046, 315, -2993), radius = 300 },
        { pos = Vector3.new(-16228, 9, 443), radius = 300 },
        { pos = Vector3.new(28695, 14959, -81), radius = 10000 },
        { pos = Vector3.new(9637, -1989, 9618), radius = 10000 }
    }
}

local function GetSafeZones()
    if game.PlaceId == 2753915549 or game.PlaceId == 85211729168715 then
        return SafeZonePositions.World1
    elseif game.PlaceId == 4442272183 or game.PlaceId == 79091703265657 then
        return SafeZonePositions.World2
    elseif game.PlaceId == 7449423635 or game.PlaceId == 100117331123089 then
        return SafeZonePositions.World3
    end
    return nil
end

local function IsInSafeZone(plr)
    if not plr or not plr.Character then return false end
    local char = plr.Character
    if char:FindFirstChild("TempSafeZone") then return true end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local origin = Workspace:FindFirstChild("_WorldOrigin")
    local liveZones = origin and origin:FindFirstChild("SafeZones")
    if liveZones then
        local pos = hrp.Position
        for _, zone in ipairs(liveZones:GetChildren()) do
            if zone:IsA("BasePart") then
                local mesh = zone:FindFirstChildOfClass("SpecialMesh")
                local radius = mesh and (mesh.Scale.X * 0.5) or (zone.Size.X * 0.5)
                if (zone.Position - pos).Magnitude <= radius then
                    return true
                end
            end
        end
    end
    local zones = GetSafeZones()
    if not zones then return false end
    local pos = hrp.Position
    for _, zone in ipairs(zones) do
        if (pos - zone.pos).Magnitude <= zone.radius then
            return true
        end
    end
    return false
end

local function IsPVPDisabled(plr)
    if not plr then return true end
    if plr:GetAttribute("PvpDisabled") == true then return true end
    return false
end

local function IsInFriendlyPvp(plr)
    if not plr then return false end
    local session = plr:FindFirstChild("PvpSessionComponent", true)
        or (plr.Character and plr.Character:FindFirstChild("PvpSessionComponent", true))
    if not session then return false end
    local pointer = session:FindFirstChild("pvpArenaPointer")
    -- Any bound arena session is excluded, regardless of team/player count or match phase.
    return pointer ~= nil and pointer.Value ~= nil
end

local function IsPVPEnabled(plr)
    if not plr then return false end
    return plr:GetAttribute("PvpDisabled") ~= true
end

local function GetLevel(plr)
    if not plr then return nil end
    local obj = (plr:FindFirstChild("Data") and plr.Data:FindFirstChild("Level"))
        or (plr:FindFirstChild("leaderstats") and plr.leaderstats:FindFirstChild("Level"))
    return obj and tonumber(obj.Value) or nil
end

local function EvaluateTarget(plr)
    if not plr or plr == LocalPlayer then return false, "self" end
    local char = plr.Character
    if not char then return false, "no_character" end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false, "missing_parts" end
    if hum.Health <= 0 then return false, "dead" end
    if hrp.Position.Y < -100 then return false, "too_low" end
    if IsInFriendlyPvp(plr) then return false, "friendly_pvp" end
    if IsInSafeZone(plr) and not (plr == CurrentTarget and Stay.Combat.Engaged
        and Stay.Combat.Player == plr and Stay.Combat.Character == char
        and Stay.Combat.OwnCharacter == LocalPlayer.Character) then return false, "safe_zone" end
    if IsPVPDisabled(plr) then return false, "pvp_disabled" end
    local myTeam = LocalPlayer.Team
    local tgTeam = plr.Team
    if myTeam and tgTeam and myTeam.Name == "Marines" and tgTeam.Name == "Marines" then
        return false, "same_team"
    end
    local myLv = GetLevel(LocalPlayer)
    local tgLv = GetLevel(plr)
    if myLv and tgLv and math.abs(myLv - tgLv) > 700 then return false, "level_gap" end
    local myHRP = GetHRP(LocalPlayer)
    if not myHRP then return false, "no_local_hrp" end
    if (hrp.Position - myHRP.Position).Magnitude > 30000 then return false, "too_far" end
    return true, nil
end

local TARGET_SKIP_TIME = 30

local LockGuard = {
    Counts = {},
    Blacklist = {}
}

do
    local MAX_LOCKS_PER_PLAYER = 3

    local function PlayerKey(plr)
        local id = plr and plr.UserId
        if id and id ~= 0 then return tostring(id) end
        return plr and plr.Name or "?"
    end

    function LockGuard.GetCount(plr)
        return tonumber(LockGuard.Counts[PlayerKey(plr)]) or 0
    end

    function LockGuard.IsBlacklisted(plr)
        return LockGuard.Blacklist[PlayerKey(plr)] ~= nil
    end

    function LockGuard.RegisterLock(plr)
        if not plr then return end
        local key = PlayerKey(plr)
        local n = LockGuard.GetCount(plr) + 1
        LockGuard.Counts[key] = n
        if n >= MAX_LOCKS_PER_PLAYER then
            LockGuard.Blacklist[key] = plr.Name
        end
    end

    function LockGuard.IsLockedOut(plr)
        if LockGuard.IsBlacklisted(plr) then return true end
        return LockGuard.GetCount(plr) >= MAX_LOCKS_PER_PLAYER
    end
end

local function GetNearestTarget()
    local myHRP = GetHRP(LocalPlayer)
    if not myHRP then return nil, math.huge end
    local best, bestDist = nil, math.huge
    local now = tick()
    for _, plr in ipairs(Players:GetPlayers()) do
        if TempSkipUntil[plr] and now >= TempSkipUntil[plr] then
            TempSkipUntil[plr] = nil
        end
        if not TempSkipUntil[plr] and not LockGuard.IsLockedOut(plr) then
            local ok = select(1, EvaluateTarget(plr))
            if ok then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local dist = (hrp.Position - myHRP.Position).Magnitude
                if dist < bestDist then
                    best = plr
                    bestDist = dist
                end
            end
        end
    end
    return best, bestDist
end

local function UpdateAimTarget()
    local root = CurrentTargetRoot
    if root and root.Parent then
        Aim.Part = root
        Aim.Pos = root.CFrame
        Aim.Position = root.Position
    else
        Aim.Part = nil
        Aim.Pos = nil
        Aim.Position = nil
    end
end

local function InstallMouseModuleHook()
    if Aim.MouseHookInstalled then return true end
    if type(getrawmetatable) ~= "function" or type(setreadonly) ~= "function" then return false end
    local mod = ReplicatedStorage:FindFirstChild("Mouse")
    if not mod then return false end
    local okRequire, mouseMod = pcall(require, mod)
    if not okRequire or type(mouseMod) ~= "table" then return false end
    local ok = pcall(function()
        local store = { Hit = rawget(mouseMod, "Hit"), Target = rawget(mouseMod, "Target") }
        local mt = getrawmetatable(mouseMod) or {}
        setreadonly(mt, false)
        rawset(mouseMod, "Hit", nil)
        rawset(mouseMod, "Target", nil)
        mt.__index = function(self, key)
            if Aim.Position then
                if key == "Hit" then return Aim.Pos or CFrame.new(Aim.Position) end
                if key == "Target" and Aim.Part then return Aim.Part end
            end
            local value = rawget(self, key)
            if value ~= nil then return value end
            return store[key]
        end
        mt.__newindex = function(self, key, value)
            if key == "Hit" or key == "Target" then
                store[key] = value
            else
                rawset(self, key, value)
            end
        end
        setreadonly(mt, true)
        Aim.MouseMod = mouseMod
        Aim.MouseStore = store
        Aim.MouseMT = mt
        Aim.MouseHookInstalled = true
    end)
    return ok
end

local function InstallGameMouseHook()
    if Aim.GameHookReady then return true end
    if type(getrawmetatable) ~= "function" or type(newcclosure) ~= "function" then return false end
    local mouse = LocalPlayer:GetMouse()
    if not mouse then return false end
    local gmt = getrawmetatable(game)
    if not gmt then return false end
    local ok = pcall(function()
        setreadonly(gmt, false)
        local oldIndex = gmt.__index
        gmt.__index = newcclosure(function(self, key)
            local targetPos = Aim.Position
            if targetPos and self == mouse and not checkcaller() then
                local cam = Workspace.CurrentCamera
                local camPos = cam and cam.CFrame.Position or nil
                if key == "Hit" then return Aim.Pos or CFrame.new(targetPos) end
                if key == "Target" then return Aim.Part end
                if camPos then
                    local dir = targetPos - camPos
                    if key == "UnitRay" then return Ray.new(camPos, dir.Unit) end
                    if key == "Origin" then return CFrame.new(camPos) end
                    if key == "Direction" then return dir.Unit end
                end
            end
            if type(oldIndex) == "function" then return oldIndex(self, key) end
            if type(oldIndex) == "table" then return oldIndex[key] end
            return nil
        end)
        setreadonly(gmt, true)
        Aim.MouseGame = mouse
        Aim.GameHookReady = true
    end)
    return ok
end

local ThrottleSkillAim
do
local SKILL_SEND_INTERVAL = 1 / 30
local SkillAimScan = setmetatable({}, { __mode = "k" })
local SkillAimWrapped = setmetatable({}, { __mode = "k" })
function ThrottleSkillAim(tool)
    if type(getgc) ~= "function" then return false end
    local char = LocalPlayer.Character
    tool = tool or (char and char:FindFirstChildOfClass("Tool"))
    if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then return false end
    local scan = SkillAimScan[tool]
    if scan and (scan.Done or tick() - scan.Last < 3 or scan.Tries >= 5) then return true end
    scan = scan or { Tries = 0, Last = 0 }
    SkillAimScan[tool] = scan
    scan.Tries += 1
    scan.Last = tick()
    local found = 0
    for _, t in ipairs(getgc(true)) do
        if type(t) == "table" and rawget(t, "tool") == tool and type(rawget(t, "aim")) == "function" and type(rawget(t, "remotes")) == "table" then
            found += 1
            if not SkillAimWrapped[t] then
                local orig = rawget(t, "aim")
                local last = setmetatable({}, { __mode = "k" })
                local wrapped = function(self, ...)
                    if coroutine.isyieldable() then
                        local th = coroutine.running()
                        local prev = last[th]
                        local now = os.clock()
                        if prev and now - prev < SKILL_SEND_INTERVAL then
                            task.wait(SKILL_SEND_INTERVAL - (now - prev))
                        end
                        last[th] = os.clock()
                    end
                    return orig(self, ...)
                end
                SkillAimWrapped[t] = true
                SkillAimWrapped[wrapped] = true
                t.aim = wrapped
            end
        end
    end
    if found > 0 then scan.Done = true end
    return found > 0
end
end

local function InstallAimHooks(tool)
    SafeCall(ThrottleSkillAim, tool)
    SafeCall(InstallGameMouseHook)
    if SafeCall(InstallMouseModuleHook) then return end
    task.spawn(function()
        local deadline = tick() + 10
        while tick() < deadline do
            if InstallMouseModuleHook() then return end
            task.wait(0.5)
        end
    end)
end

RunService.RenderStepped:Connect(UpdateAimTarget)


local RJR = {
    SnapDist = 85,
    PredictLead = 0.162,
    SampleInterval = 0.08,
    MaxSampleJump = 300,
    TweenSpeed = 200,
    OffsetRadius = 10,
    OffsetRefresh = 0.7,
    TweenRefreshDist = 4,
    Tween = game:GetService("TweenService")
}

local function StopTween()
    if ActiveTween then
        ActiveTween:Cancel()
        ActiveTween = nil
    end
end

local Noclip = {
    Conn = nil,
    DescConn = nil,
    Char = nil,
    Parts = nil,
    Saved = nil
}

local function NoclipStrip(part, saved)
    if part:IsA("BasePart") and part.CanCollide then
        saved[part] = true
        part.CanCollide = false
    end
end

local function NoclipRestore(saved)
    if not saved then return end
    for part in pairs(saved) do
        pcall(function()
            if part.Parent then
                part.CanCollide = true
            end
        end)
    end
end

local function NoclipBind(char)
    NoclipRestore(Noclip.Saved)
    Noclip.Saved = {}
    Noclip.Char = char
    Noclip.Parts = {}
    if Noclip.DescConn then
        Noclip.DescConn:Disconnect()
        Noclip.DescConn = nil
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            Noclip.Parts[#Noclip.Parts + 1] = d
            NoclipStrip(d, Noclip.Saved)
        end
    end
    Noclip.DescConn = char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then
            Noclip.Parts[#Noclip.Parts + 1] = d
            NoclipStrip(d, Noclip.Saved)
        end
    end)
end

local function NoclipStart()
    if Noclip.Conn then return end
    Noclip.Saved = {}
    local char = LocalPlayer.Character
    if char then NoclipBind(char) end
    Noclip.Conn = RunService.Stepped:Connect(function()
        local current = LocalPlayer.Character
        if not current then return end
        if current ~= Noclip.Char then
            NoclipBind(current)
            return
        end
        local parts = Noclip.Parts
        if not parts then return end
        for i = #parts, 1, -1 do
            local part = parts[i]
            if not part.Parent then
                table.remove(parts, i)
            elseif part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
end

local function NoclipStop()
    if Noclip.Conn then
        Noclip.Conn:Disconnect()
        Noclip.Conn = nil
    end
    if Noclip.DescConn then
        Noclip.DescConn:Disconnect()
        Noclip.DescConn = nil
    end
    NoclipRestore(Noclip.Saved)
    Noclip.Char = nil
    Noclip.Parts = nil
    Noclip.Saved = nil
end

local function SetCollide()
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if part.Name == "HumanoidRootPart"
                or part.Name:find("LowerTorso")
                or part.Name:find("UpperTorso") then
                part.CanCollide = true
            end
        end
    end
end

local TweenTargetPos = nil

function RJR:IsV4()
    local char = LocalPlayer.Character
    local transformed = char and char:FindFirstChild("RaceTransformed")
    return transformed ~= nil and transformed.Value == true
end
-- Equipped accessory shows up as an Accessory child of the character with these names.
RJR.AccessorySpeeds = { PilotHelmet = 320, HunterCapeBlack = 300 }
function RJR:Speed()
    local speed = self:IsV4() and 250 or self.TweenSpeed
    local char = LocalPlayer.Character
    if char then
        for name, accSpeed in pairs(self.AccessorySpeeds) do
            local acc = char:FindFirstChild(name)
            if acc and acc:IsA("Accessory") and accSpeed > speed then speed = accSpeed end
        end
    end
    return speed
end
function RJR:SnapRange()
    return self:IsV4() and 100 or self.SnapDist
end
function RJR:ApplyWaterWalk(on)
    local map = Workspace:FindFirstChild("Map")
    local plane = map and map:FindFirstChild("WaterBase-Plane")
    if not plane or not plane:IsA("BasePart") then plane = nil end
    if self.WalkPlane and (self.WalkPlane ~= plane or not on) then
        pcall(function()
            if self.WalkPlane.Size == self.WalkApplied then self.WalkPlane.Size = self.WalkOriginal end
        end)
        self.WalkPlane, self.WalkOriginal, self.WalkApplied = nil, nil, nil
        self.WaterCheckedAt, self.WaterSample = nil, nil
    end
    if on and plane then
        if self.WalkPlane ~= plane then
            self.WalkPlane, self.WalkOriginal = plane, plane.Size
            self.WalkApplied = Vector3.new(plane.Size.X, plane.Size.Y + 32, plane.Size.Z)
            self.WaterCheckedAt, self.WaterSample = nil, nil
        end
        if plane.Size ~= self.WalkApplied then plane.Size = self.WalkApplied end
    end
end

task.spawn(function()
    while true do
        SafeCall(RJR.ApplyWaterWalk, RJR, Settings.WaterWalk)
        task.wait(0.2)
    end
end)

-- Use the map's actual water plane; keep underground/interior locations on their own level.
function RJR:WaterSurface()
    if self.WaterCheckedAt and tick() - self.WaterCheckedAt < 1 then return self.WaterY, self.WaterPlane end
    self.WaterCheckedAt = tick()
    local map = Workspace:FindFirstChild("Map")
    local plane = map and map:FindFirstChild("WaterBase-Plane")
    self.WaterPlane = plane and plane:IsA("BasePart") and plane or nil
    self.WaterY = self.WaterPlane and self.WaterPlane.Position.Y + self.WaterPlane.Size.Y * 0.5 or nil
    return self.WaterY, self.WaterPlane
end
function RJR:WaterFloor(pos)
    local surface, plane = self:WaterSurface()
    if surface and pos.Y < surface - 80 then return nil end
    if self.WaterSample and tick() - self.WaterSample.At < 0.15
        and (Vector3.new(pos.X, 0, pos.Z) - self.WaterSample.Pos).Magnitude < 12 then
        return self.WaterSample.Floor
    end
    if not self.WaterParams then
        self.WaterParams = RaycastParams.new()
        self.WaterParams.FilterType = Enum.RaycastFilterType.Exclude
        self.WaterParams.IgnoreWater = false
    end
    local excluded = {}
    for _, obj in pairs({ LocalPlayer.Character, Workspace:FindFirstChild("Characters"),
        Workspace.CurrentCamera, Workspace:FindFirstChild("_WorldOrigin") }) do
        excluded[#excluded + 1] = obj
    end
    self.WaterParams.FilterDescendantsInstances = excluded
    local top = math.max(pos.Y, surface or pos.Y) + 32
    local hit = Workspace:Raycast(Vector3.new(pos.X, top, pos.Z), Vector3.new(0, -160, 0), self.WaterParams)
    local floor
    if hit and (hit.Material == Enum.Material.Water or hit.Instance == plane) then floor = hit.Position.Y + 12 end
    self.WaterSample = { At = tick(), Pos = Vector3.new(pos.X, 0, pos.Z), Floor = floor }
    return floor
end
function RJR:SafeGoal(cf, cruise)
    if not Settings.WaterWalk then return cf end
    local surface = self:WaterSurface()
    local floor
    if cruise and surface and cf.Position.Y >= surface - 80 then floor = surface + 12
    elseif not surface or cf.Position.Y < surface + 12 then floor = self:WaterFloor(cf.Position) end
    if floor and cf.Position.Y < floor then return cf + Vector3.new(0, floor - cf.Position.Y, 0) end
    return cf
end

RJR.Mover = { MaxDt = 0.1, PullbackDist = 10 }
function RJR.Mover:GetPart()
    local part = self.Part
    if part and part.Parent == Workspace then return part end
    part = Instance.new("Part")
    part.Name = "RJRBountyTweenPart"
    part.Size = Vector3.new(1, 1, 1)
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Transparency = 1
    part.Parent = Workspace
    self.Part = part
    return part
end
function RJR.Mover:Step(deltaTime)
    local tween = self.Tween
    if not tween or tween.PlaybackState ~= Enum.PlaybackState.Playing then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or char ~= self.Char or not hum or hum.Health <= 0 then
        tween:Cancel()
        return
    end
    local part = self:GetPart()
    if self.LastSet and (hrp.Position - self.LastSet).Magnitude > self.PullbackDist then
        part.CFrame = hrp.CFrame
    end
    local goal = self.Goal
    local cur = part.Position
    local delta = goal.Position - cur
    local dist = delta.Magnitude
    local step = self.Speed * math.min(deltaTime or (1 / 60), self.MaxDt)
    local arrived = dist <= step
    if arrived then
        part.CFrame = goal
    else
        part.CFrame = CFrame.new(cur + delta.Unit * step) * goal.Rotation
    end
    hrp.CFrame = part.CFrame
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    self.LastSet = part.Position
    if arrived then
        tween.PlaybackState = Enum.PlaybackState.Completed
        tween:Cancel()
    end
end
function RJR.Mover:Start(hrp, cf, speed)
    local mover = self
    local tween = { PlaybackState = Enum.PlaybackState.Playing }
    function tween:Cancel()
        if self.PlaybackState == Enum.PlaybackState.Playing then
            self.PlaybackState = Enum.PlaybackState.Cancelled
        end
        if mover.Tween == self then
            mover.Tween = nil
            if mover.Conn then
                mover.Conn:Disconnect()
                mover.Conn = nil
            end
        end
    end
    self.Tween = tween
    self.Char = LocalPlayer.Character
    self.Goal = cf
    self.Speed = speed
    self.LastSet = nil
    self:GetPart().CFrame = hrp.CFrame
    if not self.Conn then
        self.Conn = RunService.Stepped:Connect(function(_, deltaTime)
            SafeCall(mover.Step, mover, deltaTime)
        end)
    end
    return tween
end

local function MoveTo(cf, speed)
    local hrp = GetHRP(LocalPlayer)
    local hum = GetHumanoid(LocalPlayer)
    if not hrp or not hum then return end
    speed = math.max(tonumber(speed) or RJR:Speed(), 1)
    cf = RJR:SafeGoal(cf, (cf.Position - hrp.Position).Magnitude > RJR:SnapRange())
    local mover = RJR.Mover
    if ActiveTween and ActiveTween == mover.Tween and ActiveTween.PlaybackState == Enum.PlaybackState.Playing then
        mover.Goal = cf
        mover.Speed = speed
        TweenTargetPos = cf.Position
        RJR.ActiveTweenSpeed = speed
        return
    end
    StopTween()
    ActiveTween = mover:Start(hrp, cf, speed)
    TweenTargetPos = cf.Position
    RJR.ActiveTweenSpeed = speed
    NoclipStart()
end

local function RandomOffset()
    local now = tick()
    if now >= NextOffsetRefresh then
        OffsetAngle = Random:NextNumber(0, math.pi * 2)
        NextOffsetRefresh = now + RJR.OffsetRefresh
    end
    return Vector3.new(math.cos(OffsetAngle) * RJR.OffsetRadius, 0, math.sin(OffsetAngle) * RJR.OffsetRadius)
end

local HopActive
local ClearFlightComponents

local function ChaseStep()
    local myHRP = GetHRP(LocalPlayer)
    local myHum = GetHumanoid(LocalPlayer)
    if not myHRP or not myHum or myHum.Health <= 0 then
        StopTween()
        NoclipStop()
        return
    end

    local targetRoot = CurrentTarget
        and CurrentTarget.Character
        and CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then
        targetRoot = CurrentTargetRoot
    end
    if not targetRoot or not targetRoot.Parent then
        StopTween()
        NoclipStop()
        ChaseSample = nil
        return
    end
    CurrentTargetRoot = targetRoot
    Aim.Part = targetRoot
    Aim.Pos = targetRoot.CFrame

    if FleeActive or RJR.VEscapeActive or RJR.GravityTPActive or HopActive() then
        StopTween()
        NoclipStop()
        return
    end

    local targetPos = targetRoot.Position
    local vel = Vector3.zero
    local now = tick()
    if ChaseSample then
        local dt = now - ChaseSample.t
        if dt > 0 and dt < 1 and (targetPos - ChaseSample.pos).Magnitude <= RJR.MaxSampleJump then
            vel = (targetPos - ChaseSample.pos) / dt
        end
    end
    if not ChaseSample or now - ChaseSample.t >= RJR.SampleInterval then
        ChaseSample = { pos = targetPos, t = now }
    end

    MoveTo(targetRoot.CFrame + vel * RJR.PredictLead + RandomOffset(), RJR:Speed())
end

local function StartChase()
    if ChaseActive then return end
    ChaseActive = true
    ChaseConnection = RunService.Stepped:Connect(function()
        if not Settings.AutoBounty or not ChaseActive then return end
        SafeCall(ChaseStep)
    end)
end

local function StopChase()
    ChaseActive = false
    if ChaseConnection then
        ChaseConnection:Disconnect()
        ChaseConnection = nil
    end
    StopTween()
    NoclipStop()
    SetCollide()
    ChaseSample = nil
end

local function ResetTarget()
    Stay.Combat = {}
    CurrentTarget = nil
    CurrentTargetRoot = nil
    UpdateAimTarget()
    ChaseSample = nil
    StopTween()
    TargetLostTime = tick()
end
local function SetTarget(plr)
    if not plr or LockGuard.IsBlacklisted(plr) then return false end
    LockGuard.RegisterLock(plr)
    CurrentTarget = plr
    Stay.Combat = {}
    Stay:UpdateEngagement(plr)
    CurrentTargetRoot = plr and plr.Character
        and plr.Character:FindFirstChild("HumanoidRootPart") or nil
    ChaseSample = nil
    TargetInvalidSince = nil
    TargetLockStart = tick()
    StopTween()
    return true
end

local Flight = {
    Speed = 350,
    Attachment = nil,
    Velocity = nil,
    Force = nil,
    DescentTime = 0,
    DescentLastY = nil,
    DescentLastClock = nil,
    DescentHRP = nil
}
local DESCENT_ACCEL_TIME = 1.2

local function SetCharNoclip(char, enabled)
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not enabled
        end
    end
end

function ClearFlightComponents()
    for _, key in ipairs({ "Velocity", "Force", "Attachment" }) do
        local obj = Flight[key]
        if obj then
            pcall(function() obj:Destroy() end)
            Flight[key] = nil
        end
    end
    Flight.DescentTime = 0
    Flight.DescentLastY = nil
    Flight.DescentLastClock = nil
    Flight.DescentHRP = nil
end

local function SetupFlightComponents(hrp)
    if Flight.Velocity and Flight.Velocity.Parent == hrp
        and Flight.Attachment and Flight.Attachment.Parent == hrp then
        return
    end

    ClearFlightComponents()

    local att = Instance.new("Attachment")
    att.Name = "AutoBounty_FlightAttachment"
    att.Parent = hrp
    Flight.Attachment = att

    local lv = Instance.new("LinearVelocity")
    lv.Name = "AutoBounty_FlightVelocity"
    lv.MaxForce = math.huge
    lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    lv.VectorVelocity = Vector3.zero
    lv.Attachment0 = att
    lv.Parent = hrp
    Flight.Velocity = lv

    local totalMass = 0
    local char = hrp.Parent
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and not part.Massless then
                totalMass = totalMass + part:GetMass()
            end
        end
    end

    local vf = Instance.new("VectorForce")
    vf.Name = "AutoBounty_AntiGravity"
    vf.ApplyAtCenterOfMass = true
    vf.Attachment0 = att
    vf.Force = Vector3.new(0, totalMass * Workspace.Gravity, 0)
    vf.Parent = hrp
    Flight.Force = vf
end

local function ResetDescentState()
    Flight.DescentTime = 0
    Flight.DescentLastY = nil
    Flight.DescentLastClock = nil
end

local function UpdateDescentState(hrp, descending)
    local now = os.clock()

    if not hrp then
        ResetDescentState()
        return 1
    end

    if Flight.DescentHRP ~= hrp then
        Flight.DescentHRP = hrp
        ResetDescentState()
        return 1
    end

    local lastY = Flight.DescentLastY
    local lastClock = Flight.DescentLastClock
    Flight.DescentLastY = hrp.Position.Y
    Flight.DescentLastClock = now

    if not lastY or not lastClock then return 1 end

    local dt = now - lastClock
    if dt <= 0 then return 1 end

    local dropRate = (lastY - hrp.Position.Y) / dt
    if descending and dropRate >= 5 then
        Flight.DescentTime = math.min(Flight.DescentTime + dt, DESCENT_ACCEL_TIME)
    else
        Flight.DescentTime = 0
    end

    local progress = Flight.DescentTime / DESCENT_ACCEL_TIME
    return 1 + (2.0 - 1) * (progress * progress)
end

local function FlyMoveTo(pos)
    if not pos then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    SetupFlightComponents(hrp)

    local dir = pos - hrp.Position
    if dir.Magnitude > 0.1 then
        local mult = UpdateDescentState(hrp, dir.Y < 0)
        if Flight.Velocity then
            Flight.Velocity.VectorVelocity = dir.Unit * Flight.Speed * mult
        end
    else
        if Flight.Velocity then
            Flight.Velocity.VectorVelocity = Vector3.zero
        end
        ResetDescentState()
    end
end

local function FlyStop()
    ResetDescentState()
    if Flight.Velocity then
        Flight.Velocity.VectorVelocity = Vector3.zero
    end
end

local function FleeUpLogic()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return end

        SetCharNoclip(char, true)
        FlyMoveTo(hrp.Position + Vector3.new(0, 100, 0))
    end)
end

local function IsMarineTeam()
    local ok, teamName = pcall(function()
        return LocalPlayer.Team and LocalPlayer.Team.Name
    end)
    if ok and teamName == "Marines" then return true end

    local okData, dataTeam = pcall(function()
        local data = LocalPlayer:FindFirstChild("Data")
        local teamVal = data and data:FindFirstChild("Team")
        return teamVal and teamVal.Value
    end)
    return okData and dataTeam == "Marines"
end

local function IsMarineBountyRiskUI()
    local mainUI = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
    local bottomHUD = mainUI and mainUI:FindFirstChild("BottomHUDList")
    if not bottomHUD then return false end

    local function IsActive(obj)
        if not obj then return false end
        return (not obj:IsA("GuiObject")) or obj.Visible
    end

    if IsActive(bottomHUD:FindFirstChild("CampBounty")) then return true end
    if IsActive(bottomHUD:FindFirstChild("initHonor")) then return true end

    local inCombatUI = bottomHUD:FindFirstChild("InCombat")
    local nestedHonor = inCombatUI and inCombatUI:FindFirstChild("initHonor")
    if IsActive(nestedHonor) then return true end

    return false
end

local GetCombatStatus
do
    -- The game's own signal: CommE fires ("InCombat", inCombat, noRisk) and PlayerScripts.Comm
    -- shows "⚔️In Combat⚔️" (noRisk) or "⚔️In Combat - Bounty/Honor at risk!⚔️".
    -- Plain combat must not block hopping; only bounty/honor at risk does.
    local CombatEvent = nil
    pcall(function()
        CommE.OnClientEvent:Connect(function(kind, inCombat, noRisk)
            if kind == "InCombat" then
                CombatEvent = { InCombat = inCombat == true, Risk = inCombat == true and not noRisk }
            end
        end)
    end)

    -- Fallback before the first event (script loaded mid-combat): read the label.
    -- The HUD label may be localized, so also inspect its original source text when available.
    local Localizer = nil
    task.spawn(function()
        pcall(function() Localizer = require(ReplicatedStorage.Localization.AutoLocalizer) end)
    end)
    local RISK_WORDS = { "at risk" }
    local function LabelHasRisk(label)
        local texts = { label.Text }
        if Localizer and Localizer.getSource then
            local ok, src = pcall(Localizer.getSource, label)
            if ok and type(src) == "string" then texts[2] = src end
        end
        -- Both must agree when available, so a stale source can't flag plain combat.
        local risky = true
        for _, text in ipairs(texts) do
            local lower, hit = string.lower(text), false
            for _, w in ipairs(RISK_WORDS) do
                if string.find(lower, w, 1, true) then hit = true break end
            end
            risky = risky and hit
        end
        return risky
    end

    function GetCombatStatus()
        local mainUI = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
        local bottomHUD = mainUI and mainUI:FindFirstChild("BottomHUDList")
        local inCombatUI = bottomHUD and bottomHUD:FindFirstChild("InCombat")
        local inCombat, risk
        if CombatEvent then
            inCombat, risk = CombatEvent.InCombat, CombatEvent.Risk
        else
            inCombat = inCombatUI ~= nil and inCombatUI.Visible
            local label = inCombat and (inCombatUI:IsA("TextLabel") and inCombatUI
                or inCombatUI:FindFirstChildWhichIsA("TextLabel", true))
            risk = label and LabelHasRisk(label) or false
        end
        if risk then return "BountyAtRisk" end
        if IsMarineTeam() and IsMarineBountyRiskUI() then return "BountyAtRisk" end
        return inCombat and "InCombatNoRisk" or "NotInCombat"
    end
end

local CombatCache, CombatCacheTime = "NotInCombat", 0
local function IsBountyAtRisk()
    local now = os.clock()
    if now - CombatCacheTime >= 0.5 then
        CombatCacheTime = now
        CombatCache = GetCombatStatus()
    end
    return CombatCache == "BountyAtRisk"
end

local HopMinPlayers, HopMaxPlayers = 1, 12
local function ApplyPlayerRange(label)
    local a, b = tostring(label):match("(%d+)%-(%d+)")
    HopMinPlayers = tonumber(a) or 1
    HopMaxPlayers = tonumber(b) or 12
end
ApplyPlayerRange(Settings.HopPlayerRange)

local HopMinBounty, HopMaxBounty = 0, 999999999
local function ApplyBountyRange(label)
    local numText = tostring(label):match("([%d%.]+%s*[Mm]?)")
    if numText then
        local num, unit = numText:match("([%d%.]+)%s*([Mm]?)")
        local value = tonumber(num) or 0
        if unit and unit:lower() == "m" then value = value * 1000000 end
        HopMinBounty = value + 1
        HopMaxBounty = 999999999
    else
        HopMinBounty = 0
        HopMaxBounty = 999999999
    end
end
ApplyBountyRange(Settings.HopBountyRange)

local function FormatNumber(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local left, num, right = s:match("^([^%d]*%d)(%d*)(.-)$")
    return left .. (num:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. right
end

local HUD = {}

do
local function SetupHUD()
local RE_EXECUTE_URL = "https://raw.githubusercontent.com/ldindkeksox-hash/best-procjet/main/NidalAutoBountyV3.lua"
local SCRIPT_START_TICK = tick()
local RunTimeCarry = tonumber(getgenv and getgenv().AutoBountyRunTime) or 0
local BountyBase = nil
local BountyPending = nil
local LastEarned = 0

local function GetMyBounty()
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    local value = stats and stats:FindFirstChild("Bounty/Honor")
    return value and tonumber(value.Value) or nil
end

local function GetRunTime()
    return RunTimeCarry + (tick() - SCRIPT_START_TICK)
end

local function GetBountyBase()
    local current = GetMyBounty()
    if BountyBase ~= nil then return BountyBase end
    if not current then return nil end
    if BountyPending == current then
        BountyBase = current
    else
        BountyPending = current
        return nil
    end
    return BountyBase
end

local function GetEarnedBounty()
    local current = GetMyBounty()
    if not current then return LastEarned end
    local base = GetBountyBase()
    if base == nil then return LastEarned end
    LastEarned = current - base
    return LastEarned
end

local function FormatRunTime(seconds)
    seconds = math.max(math.floor(tonumber(seconds) or 0), 0)
    local h = math.floor(seconds / 3600)
    local m = math.floor(seconds % 3600 / 60)
    local s = seconds % 60
    return string.format("%02d:%02d:%02d", h, m, s)
end

local function GetInfoPanelParent()
    local parent
    pcall(function()
        if type(gethui) == "function" then parent = gethui() end
    end)
    if parent then return parent end
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    if ok and core then return core end
    return LocalPlayer:FindFirstChild("PlayerGui")
end

local SetAutoBountyState
local AutoBountySyncing = false

local function CreateInfoPanel()
    local parent = GetInfoPanelParent()
    if not parent then return nil end

    local existing = parent:FindFirstChild("AutoBountyInfoPanel")
    if existing then existing:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AutoBountyInfoPanel"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 100
    gui.Parent = parent

    local theme = WindUI.Theme or {}
    if type(Settings.MiniDashboardTheme) == "string"
        and Settings.MiniDashboardTheme ~= "Match Main Theme"
        and WindUI.Themes and WindUI.Themes[Settings.MiniDashboardTheme] then
        theme = WindUI.Themes[Settings.MiniDashboardTheme]
    end
    local dashboardTransparency = math.clamp(
        (tonumber(Settings.MiniDashboardTransparency) or 48) / 100, 0.20, 0.80
    )
    local glass = theme.Glass or Color3.fromRGB(10, 13, 28)
    local accent = theme.Accent or Color3.fromRGB(151, 105, 255)
    local accent2 = theme.Accent2 or Color3.fromRGB(30, 211, 235)
    local textColor = theme.Text or Color3.fromRGB(241, 245, 255)
    local mutedColor = theme.Placeholder or Color3.fromRGB(139, 151, 181)

    local panel = Instance.new("Frame")
    panel.Name = "Dashboard"
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    -- Start in the red-marked area from the supplied screenshot (about 21% across, 21% down).
    panel.Position = UDim2.new(0.21, 0, 0, 114)
    panel.Size = UDim2.fromOffset(570, 326)
    panel.BackgroundColor3 = glass
    panel.BackgroundTransparency = dashboardTransparency
    panel.BorderSizePixel = 0
    panel.Parent = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

    -- Scale the full dashboard proportionally so every card, label and button
    -- keeps its layout while fitting the smaller area marked in the screenshot.
    local panelScale = Instance.new("UIScale")
    panelScale.Scale = 0.70
    panelScale.Parent = panel

    local panelStroke = Instance.new("UIStroke")
    panelStroke.Thickness = 1.5
    panelStroke.Transparency = 0.12
    panelStroke.Color = accent
    panelStroke.Parent = panel
    local panelGradient = Instance.new("UIGradient")
    panelGradient.Color = ColorSequence.new(accent, accent2)
    panelGradient.Parent = panelStroke

    local function NewLabel(parentObject, name, value, position, size, fontSize, color, bold)
        local label = Instance.new("TextLabel")
        label.Name = name
        label.BackgroundTransparency = 1
        label.Position = position
        label.Size = size
        label.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
        label.Text = value
        label.TextSize = fontSize
        label.TextColor3 = color or textColor
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Parent = parentObject
        return label
    end

    local dashboardCards = {}

    local function NewCard(name, position, size)
        local card = Instance.new("Frame")
        card.Name = name
        card.Position = position
        card.Size = size
        card.BackgroundColor3 = glass:Lerp(Color3.fromRGB(255, 255, 255), 0.07)
        card.BackgroundTransparency = math.clamp(dashboardTransparency - 0.10, 0.08, 0.75)
        card.BorderSizePixel = 0
        card.Parent = panel
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Transparency = 0.78
        stroke.Color = accent
        stroke.Parent = card
        table.insert(dashboardCards, card)
        return card
    end

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.BackgroundTransparency = 1
    header.Position = UDim2.fromOffset(14, 8)
    header.Size = UDim2.new(1, -28, 0, 38)
    header.Parent = panel

    local function MacDot(x, color)
        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(11, 11)
        dot.Position = UDim2.fromOffset(x, 13)
        dot.BackgroundColor3 = color
        dot.BorderSizePixel = 0
        dot.Parent = header
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    end
    MacDot(2, Color3.fromRGB(255, 95, 86))
    MacDot(20, Color3.fromRGB(255, 189, 46))
    MacDot(38, Color3.fromRGB(39, 201, 63))

    NewLabel(header, "Title", "Nidal Hub  /  Auto Bounty", UDim2.fromOffset(62, 0),
        UDim2.new(0, 230, 1, 0), 14, textColor, true)

    local statusPill = Instance.new("Frame")
    statusPill.Name = "StatusPill"
    statusPill.AnchorPoint = Vector2.new(1, 0.5)
    statusPill.Position = UDim2.new(1, -2, 0.5, 0)
    statusPill.Size = UDim2.fromOffset(112, 25)
    statusPill.BackgroundColor3 = accent
    statusPill.BackgroundTransparency = 0.78
    statusPill.BorderSizePixel = 0
    statusPill.Parent = header
    Instance.new("UICorner", statusPill).CornerRadius = UDim.new(1, 0)
    local statusDot = Instance.new("Frame")
    statusDot.Position = UDim2.fromOffset(10, 9)
    statusDot.Size = UDim2.fromOffset(7, 7)
    statusDot.BackgroundColor3 = accent2
    statusDot.BorderSizePixel = 0
    statusDot.Parent = statusPill
    Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)
    local statusText = NewLabel(statusPill, "Status", "IDLE", UDim2.fromOffset(24, 0),
        UDim2.new(1, -28, 1, 0), 10, textColor, true)

    local dashboardKeyButton = Instance.new("TextButton")
    dashboardKeyButton.Name = "DashboardKeybind"
    dashboardKeyButton.AnchorPoint = Vector2.new(1, 0.5)
    dashboardKeyButton.Position = UDim2.new(1, -116, 0.5, 0)
    dashboardKeyButton.Size = UDim2.fromOffset(76, 22)
    dashboardKeyButton.BackgroundColor3 = glass
    dashboardKeyButton.BackgroundTransparency = 0.18
    dashboardKeyButton.BorderSizePixel = 0
    dashboardKeyButton.AutoButtonColor = false
    dashboardKeyButton.Font = Enum.Font.GothamBold
    dashboardKeyButton.TextSize = 9
    dashboardKeyButton.TextColor3 = textColor
    dashboardKeyButton.Parent = header
    Instance.new("UICorner", dashboardKeyButton).CornerRadius = UDim.new(0, 7)
    local dashboardKeyStroke = Instance.new("UIStroke")
    dashboardKeyStroke.Thickness = 1
    dashboardKeyStroke.Transparency = 0.35
    dashboardKeyStroke.Color = accent
    dashboardKeyStroke.Parent = dashboardKeyButton

    local sessionCard = NewCard("SessionCard", UDim2.fromOffset(14, 54), UDim2.fromOffset(204, 206))
    NewLabel(sessionCard, "SessionTitle", "SESSION", UDim2.fromOffset(14, 10),
        UDim2.new(1, -28, 0, 16), 10, mutedColor, true)

    local earnedValue = NewLabel(sessionCard, "BountyEarned", "+0", UDim2.fromOffset(14, 32),
        UDim2.new(1, -28, 0, 34), 27, textColor, true)
    NewLabel(sessionCard, "EarnedCaption", "Bounty earned", UDim2.fromOffset(14, 65),
        UDim2.new(1, -28, 0, 16), 10, mutedColor, false)

    local sessionDivider = Instance.new("Frame")
    sessionDivider.Position = UDim2.fromOffset(14, 94)
    sessionDivider.Size = UDim2.new(1, -28, 0, 1)
    sessionDivider.BackgroundColor3 = accent
    sessionDivider.BackgroundTransparency = 0.78
    sessionDivider.BorderSizePixel = 0
    sessionDivider.Parent = sessionCard

    local runtimeValue = NewLabel(sessionCard, "Runtime", "00:00:00", UDim2.fromOffset(14, 108),
        UDim2.new(1, -28, 0, 20), 15, textColor, true)
    NewLabel(sessionCard, "RuntimeCaption", "TIME ELAPSED", UDim2.fromOffset(14, 130),
        UDim2.new(1, -28, 0, 14), 9, mutedColor, true)
    local totalBountyValue = NewLabel(sessionCard, "TotalBounty", "Total bounty: -", UDim2.fromOffset(14, 162),
        UDim2.new(1, -28, 0, 18), 11, textColor, false)

    local targetCard = NewCard("TargetCard", UDim2.fromOffset(230, 54), UDim2.fromOffset(326, 206))
    NewLabel(targetCard, "TargetTitle", "TARGET", UDim2.fromOffset(14, 10),
        UDim2.new(1, -28, 0, 16), 10, mutedColor, true)

    local avatar = Instance.new("ImageLabel")
    avatar.Name = "Avatar"
    avatar.Position = UDim2.fromOffset(14, 34)
    avatar.Size = UDim2.fromOffset(54, 54)
    avatar.BackgroundColor3 = glass
    avatar.BackgroundTransparency = 0.1
    avatar.Image = ""
    avatar.ScaleType = Enum.ScaleType.Crop
    avatar.Parent = targetCard
    Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
    local avatarStroke = Instance.new("UIStroke")
    avatarStroke.Thickness = 1.4
    avatarStroke.Color = accent
    avatarStroke.Parent = avatar

    local displayName = NewLabel(targetCard, "DisplayName", "No target selected",
        UDim2.fromOffset(80, 34), UDim2.new(1, -94, 0, 23), 16, textColor, true)
    local username = NewLabel(targetCard, "Username", "@waiting",
        UDim2.fromOffset(80, 57), UDim2.new(1, -94, 0, 17), 11, mutedColor, false)
    local userIdLabel = NewLabel(targetCard, "UserId", "User ID: -",
        UDim2.fromOffset(80, 75), UDim2.new(1, -94, 0, 15), 9, mutedColor, false)

    local function MakeStatRow(y, title)
        NewLabel(targetCard, title .. "Title", title, UDim2.fromOffset(14, y),
            UDim2.fromOffset(90, 17), 10, mutedColor, false)
        return NewLabel(targetCard, title .. "Value", "-", UDim2.new(1, -112, 0, y),
            UDim2.fromOffset(98, 17), 10, textColor, true)
    end
    local levelValue = MakeStatRow(103, "Level")
    local distanceValue = MakeStatRow(122, "Distance")
    local bountyValue = MakeStatRow(141, "Bounty")
    local healthValue = MakeStatRow(160, "Health")

    local healthBack = Instance.new("Frame")
    healthBack.Position = UDim2.fromOffset(14, 184)
    healthBack.Size = UDim2.new(1, -28, 0, 6)
    healthBack.BackgroundColor3 = Color3.fromRGB(70, 75, 90)
    healthBack.BackgroundTransparency = 0.35
    healthBack.BorderSizePixel = 0
    healthBack.Parent = targetCard
    Instance.new("UICorner", healthBack).CornerRadius = UDim.new(1, 0)
    local healthFill = Instance.new("Frame")
    healthFill.Size = UDim2.fromScale(0, 1)
    healthFill.BackgroundColor3 = Color3.fromRGB(55, 210, 135)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBack
    Instance.new("UICorner", healthFill).CornerRadius = UDim.new(1, 0)

    local footer = Instance.new("Frame")
    footer.BackgroundTransparency = 1
    footer.Position = UDim2.fromOffset(14, 270)
    footer.Size = UDim2.new(1, -28, 0, 42)
    footer.Parent = panel

    local function MakeButton(name, title, position, size, primary)
        local button = Instance.new("TextButton")
        button.Name = name
        button.Position = position
        button.Size = size
        button.BackgroundColor3 = primary and accent or glass:Lerp(Color3.fromRGB(255, 255, 255), 0.1)
        button.BackgroundTransparency = primary and 0.04 or 0.22
        button.BorderSizePixel = 0
        button.AutoButtonColor = true
        button.Font = Enum.Font.GothamBold
        button.Text = title
        button.TextSize = 12
        button.TextColor3 = textColor
        button.Parent = footer
        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 10)
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Transparency = primary and 0.25 or 0.75
        stroke.Color = primary and accent2 or accent
        stroke.Parent = button
        return button
    end

    local openHubButton = MakeButton("OpenHub", "Open Nidal Hub", UDim2.fromOffset(0, 0),
        UDim2.fromOffset(126, 36), false)
    local viewButton = MakeButton("ViewToggle", "VIEW OFF", UDim2.fromOffset(134, 0),
        UDim2.fromOffset(126, 36), false)
    local autoBountyButton = MakeButton("AutoBountyToggle", "START BOUNTY", UDim2.fromOffset(268, 0),
        UDim2.fromOffset(126, 36), true)
    local skipButton = MakeButton("SkipTarget", "Skip Target", UDim2.fromOffset(402, 0),
        UDim2.fromOffset(126, 36), true)
    viewButton.TextSize = 10
    autoBountyButton.TextSize = 10
    skipButton.TextSize = 10
    viewButton.Active = true
    autoBountyButton.Active = true

    -- Visual-only cinematic camera: the player's character is never moved.
    local VIEW_BIND_NAME = "NidalDashboardCinematicView"
    local VIEW_REACQUIRE_GRACE = 0.8
    local VIEW_TARGET_HEIGHT = 42
    local VIEW_TARGET_DISTANCE = 112
    pcall(function() RunService:UnbindFromRenderStep(VIEW_BIND_NAME) end)
    local viewEnabled, viewState = false, "off"
    local viewTransition, savedCameraState, viewTarget, viewTargetCharacter, targetMissingSince =
        nil, nil, nil, nil, nil

    local function SetViewButtonOn()
        viewButton.Text = "VIEW ON"
        viewButton.BackgroundColor3 = accent
        viewButton.BackgroundTransparency = 0.05
    end

    local function RestorePlayerCamera()
        pcall(function() RunService:UnbindFromRenderStep(VIEW_BIND_NAME) end)
        local camera, saved = Workspace.CurrentCamera, savedCameraState
        if camera and saved then
            pcall(function()
                local subject = saved.CameraSubject
                if subject and subject.Parent then
                    camera.CameraSubject = subject
                else
                    local humanoid = GetHumanoid(LocalPlayer)
                    if humanoid then camera.CameraSubject = humanoid end
                end
                camera.FieldOfView = saved.FieldOfView or 70
                if saved.CameraType == Enum.CameraType.Scriptable and saved.CFrame then
                    camera.CFrame = saved.CFrame
                end
                camera.CameraType = saved.CameraType or Enum.CameraType.Custom
            end)
        end
        savedCameraState = nil
        viewTransition, viewTarget, viewTargetCharacter, targetMissingSince = nil, nil, nil, nil
        viewEnabled, viewState = false, "off"
        viewButton.Text = "VIEW OFF"
        viewButton.BackgroundColor3 = glass:Lerp(Color3.fromRGB(255, 255, 255), 0.10)
        viewButton.BackgroundTransparency = 0.22
    end

    local function GetLiveViewTarget()
        local target = CurrentTarget
        if not target or target.Parent ~= Players then return nil, nil end
        local humanoid = GetHumanoid(target)
        local root = GetHRP(target)
        if not humanoid or humanoid.Health <= 0 or not root or not root.Parent then
            return nil, nil
        end
        return target, root
    end

    local function UsePlayerCamera()
        local camera = Workspace.CurrentCamera
        local humanoid = GetHumanoid(LocalPlayer)
        if not camera or not humanoid or humanoid.Health <= 0 then
            viewState = "self"
            viewTransition = nil
            return false
        end

        local normalCameraType = savedCameraState and savedCameraState.CameraType or Enum.CameraType.Custom
        if normalCameraType == Enum.CameraType.Scriptable then
            normalCameraType = Enum.CameraType.Custom
        end
        camera.CameraSubject = humanoid
        camera.CameraType = normalCameraType
        if savedCameraState and savedCameraState.FieldOfView then
            camera.FieldOfView = savedCameraState.FieldOfView
        end

        viewTransition = nil
        viewState = "self"
        viewTarget, viewTargetCharacter, targetMissingSince = nil, nil, nil
        SetViewButtonOn()
        return true
    end

    local function BeginCameraTransition(destinationPosition, destinationFocus, nextState, destinationTarget)
        local camera = Workspace.CurrentCamera
        if not camera then
            if nextState == "restore" then RestorePlayerCamera() end
            return
        end
        local startCFrame = camera.CFrame
        local startPosition = startCFrame.Position
        local delta = destinationPosition - startPosition
        local distance = delta.Magnitude
        local direction = distance > 0.01 and delta.Unit or Vector3.new(0, 0, -1)
        local flatDirection = Vector3.new(direction.X, 0, direction.Z)
        if flatDirection.Magnitude < 0.01 then
            flatDirection = Vector3.new(0, 0, -1)
        else
            flatDirection = flatDirection.Unit
        end
        local side = Vector3.new(-flatDirection.Z, 0, flatDirection.X)
        -- Long target handoffs rise above the island geometry for a broad, readable flyover.
        local arcHeight = math.clamp(distance * 0.20, 32, 1400)
        local sideArc = math.clamp(distance * 0.07, 12, 320)
        local p0 = startPosition
        local p1 = startPosition + delta * 0.28 + Vector3.new(0, arcHeight, 0) + side * sideArc
        local p2 = destinationPosition - delta * 0.25
            + Vector3.new(0, arcHeight * 0.74, 0) - side * (sideArc * 0.55)
        local startFocus = camera.Focus.Position
        if (startFocus - startPosition).Magnitude < 1 then
            startFocus = startPosition + startCFrame.LookVector * 40
        end
        viewTransition = {
            StartedAt = os.clock(),
            Duration = math.clamp(2.1 + distance / 4200, 2.3, 6.8),
            P0 = p0, P1 = p1, P2 = p2, P3 = destinationPosition,
            FocusP0 = startFocus,
            FocusP1 = startFocus + (destinationFocus - startFocus) * 0.30
                + Vector3.new(0, math.clamp(distance * 0.035, 10, 160), 0) + side * (sideArc * 0.22),
            FocusP2 = startFocus + (destinationFocus - startFocus) * 0.72
                + Vector3.new(0, math.clamp(distance * 0.018, 6, 90), 0) - side * (sideArc * 0.12),
            FocusP3 = destinationFocus,
            BaseFov = camera.FieldOfView, NextState = nextState,
            Target = destinationTarget,
            TargetCharacter = destinationTarget and destinationTarget.Character or nil,
        }
        viewState = "transition"
        camera.CameraType = Enum.CameraType.Scriptable
    end

    local function BeginTargetView(target, targetRoot)
        if not target or not targetRoot or not targetRoot.Parent then return false end
        viewTarget = target
        viewTargetCharacter = target.Character
        targetMissingSince = nil
        BeginCameraTransition(
            (targetRoot.CFrame * CFrame.new(0, VIEW_TARGET_HEIGHT, VIEW_TARGET_DISTANCE)).Position,
            targetRoot.Position + Vector3.new(0, 2, 0),
            "follow",
            target
        )
        return true
    end

    local function BeginSelfViewTransition()
        local ownRoot = GetHRP(LocalPlayer)
        local ownHumanoid = GetHumanoid(LocalPlayer)
        if not ownRoot or not ownHumanoid or ownHumanoid.Health <= 0 then
            return false
        end
        BeginCameraTransition(
            (ownRoot.CFrame * CFrame.new(0, 7, 16)).Position,
            ownRoot.Position + Vector3.new(0, 2, 0),
            "self"
        )
        return true
    end

    local function BezierPoint(p0, p1, p2, p3, t)
        local u = 1 - t
        return p0 * (u * u * u) + p1 * (3 * u * u * t)
            + p2 * (3 * u * t * t) + p3 * (t * t * t)
    end

    local function StartViewOn()
        local camera = Workspace.CurrentCamera
        if not camera then return end

        -- Preserve the original camera state across rapid OFF/ON toggles.
        if not savedCameraState then
            savedCameraState = {
                CameraType = camera.CameraType,
                CameraSubject = camera.CameraSubject,
                FieldOfView = camera.FieldOfView,
                CFrame = camera.CFrame,
            }
        end

        viewEnabled = true
        viewTarget, viewTargetCharacter, targetMissingSince = nil, nil, nil
        SetViewButtonOn()

        local target, targetRoot = GetLiveViewTarget()
        if target and targetRoot then
            BeginTargetView(target, targetRoot)
        else
            viewState = "self"
            UsePlayerCamera()
        end
    end

    local function StartViewOff()
        if not savedCameraState then
            RestorePlayerCamera()
            return
        end
        viewEnabled = false
        viewButton.Text = "VIEW OFF"
        viewButton.BackgroundTransparency = 0.22

        -- The camera is already back on the local character in this state.
        if viewState == "self" then
            RestorePlayerCamera()
            return
        end

        local ownRoot = GetHRP(LocalPlayer)
        if ownRoot then
            BeginCameraTransition(
                (ownRoot.CFrame * CFrame.new(0, 7, 16)).Position,
                ownRoot.Position + Vector3.new(0, 2, 0),
                "restore"
            )
        else
            RestorePlayerCamera()
        end
    end

    local function ToggleView()
        if viewEnabled then StartViewOff() else StartViewOn() end
    end

    RunService:BindToRenderStep(VIEW_BIND_NAME, Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
        local camera = Workspace.CurrentCamera
        if not camera or not savedCameraState then return end

        local liveTarget, liveRoot = nil, nil
        if viewEnabled then
            liveTarget, liveRoot = GetLiveViewTarget()

            if liveTarget and liveRoot then
                targetMissingSince = nil
                local transition = viewState == "transition" and viewTransition or nil
                if transition then
                    if transition.NextState ~= "follow"
                        or transition.Target ~= liveTarget
                        or transition.TargetCharacter ~= liveTarget.Character then
                        BeginTargetView(liveTarget, liveRoot)
                    end
                elseif viewState ~= "follow"
                    or viewTarget ~= liveTarget
                    or viewTargetCharacter ~= liveTarget.Character then
                    -- A new target gets a fresh curved transition from the camera's
                    -- current position, including a direct old-target -> new-target handoff.
                    BeginTargetView(liveTarget, liveRoot)
                end
            elseif viewState ~= "self" then
                targetMissingSince = targetMissingSince or os.clock()
                local missingFor = os.clock() - targetMissingSince
                local transition = viewState == "transition" and viewTransition or nil
                if missingFor >= VIEW_REACQUIRE_GRACE
                    and not (transition and transition.NextState == "self") then
                    -- Keep VIEW ON. Only return to the local player after the brief
                    -- reacquire window, so an immediately selected next target is
                    -- animated directly from the previous target instead.
                    BeginSelfViewTransition()
                end
            else
                targetMissingSince = nil
            end
        end

        if viewState == "transition" and viewTransition then
            if camera.CameraType ~= Enum.CameraType.Scriptable then
                camera.CameraType = Enum.CameraType.Scriptable
            end
            local transition = viewTransition
            local rawT = math.clamp((os.clock() - transition.StartedAt) / transition.Duration, 0, 1)
            local easedT = rawT * rawT * rawT * (rawT * (rawT * 6 - 15) + 10)
            local position = BezierPoint(transition.P0, transition.P1, transition.P2, transition.P3, easedT)
            local focus = BezierPoint(transition.FocusP0, transition.FocusP1,
                transition.FocusP2, transition.FocusP3, easedT)
            local roll = math.sin(easedT * math.pi) * math.rad(3.5)
            camera.CFrame = CFrame.lookAt(position, focus) * CFrame.Angles(0, 0, roll)
            camera.Focus = CFrame.new(focus)
            camera.FieldOfView = transition.BaseFov + 7 * math.sin(easedT * math.pi)

            if rawT >= 1 then
                camera.CFrame = CFrame.lookAt(transition.P3, transition.FocusTo)
                camera.Focus = CFrame.new(transition.FocusTo)
                if viewEnabled and transition.NextState == "follow" then
                    viewState = "follow"
                    viewTarget = transition.Target
                    viewTargetCharacter = transition.TargetCharacter
                    viewTransition = nil
                elseif viewEnabled and transition.NextState == "self" then
                    UsePlayerCamera()
                else
                    RestorePlayerCamera()
                end
            end
        elseif viewState == "follow" and viewEnabled then
            -- During the short reacquire window, keep the old view stable if its
            -- target has died; do not snap the camera or disable the feature.
            local target = viewTarget
            local targetHumanoid = target and GetHumanoid(target)
            local targetRoot = target and GetHRP(target)
            if target and target.Parent == Players and targetHumanoid
                and targetHumanoid.Health > 0 and targetRoot and targetRoot.Parent then
                local orbit = math.sin(os.clock() * 0.28) * 0.08
                local offset = CFrame.new(0, VIEW_TARGET_HEIGHT, VIEW_TARGET_DISTANCE) * CFrame.Angles(0, orbit, 0)
                local desiredPosition = (targetRoot.CFrame * offset).Position
                local focus = targetRoot.Position + Vector3.new(0, 2, 0)
                local desiredCFrame = CFrame.lookAt(desiredPosition, focus)
                local smooth = 1 - math.exp(-8 * math.max(deltaTime, 0))
                camera.CameraType = Enum.CameraType.Scriptable
                camera.CFrame = camera.CFrame:Lerp(desiredCFrame, smooth)
                camera.Focus = CFrame.new(focus)
                camera.FieldOfView = camera.FieldOfView
                    + (savedCameraState.FieldOfView - camera.FieldOfView) * smooth
            end
        elseif viewState == "self" and viewEnabled then
            -- In the waiting state, hand control back to Roblox's normal player
            -- camera while retaining VIEW ON for the next automatic target.
            UsePlayerCamera()
        end
    end)

    viewButton.Activated:Connect(ToggleView)

    gui.Destroying:Connect(function()
        if savedCameraState then RestorePlayerCamera()
        else pcall(function() RunService:UnbindFromRenderStep(VIEW_BIND_NAME) end) end
    end)

    -- Drag the dashboard by its title bar.
    local UserInputService = game:GetService("UserInputService")
    local dragging, dragInput, dragStart, startPosition = false, nil, nil, nil
    local dashboardKeyCapture = false
    local dashboardToggleKey = Enum.KeyCode[Settings.DashboardToggleKey] or Enum.KeyCode.F6
    local function RefreshDashboardKeyButton()
        dashboardKeyButton.Text = dashboardKeyCapture
            and "PRESS A KEY" or ("KEY: " .. dashboardToggleKey.Name)
    end
    RefreshDashboardKeyButton()
    dashboardKeyButton.Activated:Connect(function()
        dashboardKeyCapture = true
        RefreshDashboardKeyButton()
    end)

    local dashboardInputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if dashboardKeyCapture then
            if input.UserInputType == Enum.UserInputType.Keyboard
                and input.KeyCode ~= Enum.KeyCode.Unknown then
                dashboardToggleKey = input.KeyCode
                Settings.DashboardToggleKey = dashboardToggleKey.Name
                dashboardKeyCapture = false
                RefreshDashboardKeyButton()
                if SaveConfig and not ConfigLoading then pcall(SaveConfig, true) end
            end
            return
        end
        if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local configuredKey = Enum.KeyCode[Settings.DashboardToggleKey]
        if configuredKey and configuredKey ~= dashboardToggleKey then
            dashboardToggleKey = configuredKey
            RefreshDashboardKeyButton()
        end
        if input.KeyCode == dashboardToggleKey then
            panel.Visible = not panel.Visible
        end
    end)

    gui.Destroying:Connect(function()
        if dashboardInputConnection then dashboardInputConnection:Disconnect() end
    end)

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end)

    openHubButton.Activated:Connect(function()
        Window:Toggle()
    end)

    local function RefreshAutoBountyButton()
        autoBountyButton.Text = Settings.AutoBounty and "PAUSE BOUNTY" or "START BOUNTY"
    end
    RefreshAutoBountyButton()
    autoBountyButton.Activated:Connect(function()
        if SetAutoBountyState then
            SetAutoBountyState(not Settings.AutoBounty)
        end
        RefreshAutoBountyButton()
    end)

    skipButton.Activated:Connect(function()
        local target = CurrentTarget
        if not target then return end
        TempSkipUntil[target] = tick() + TARGET_SKIP_TIME
        ResetTarget()
        TargetInvalidSince = nil
        TargetLockStart = 0
        NextTargetSwitch = 0
    end)

    local function ApplyDashboardTheme()
        local current = WindUI.Theme or {}
        local selectedTheme = Settings.MiniDashboardTheme
        if type(selectedTheme) == "string" and selectedTheme ~= "Match Main Theme"
            and WindUI.Themes and WindUI.Themes[selectedTheme] then
            current = WindUI.Themes[selectedTheme]
        end

        local nextGlass = current.Glass or Color3.fromRGB(10, 13, 28)
        local nextAccent = current.Accent or Color3.fromRGB(151, 105, 255)
        local nextAccent2 = current.Accent2 or nextAccent
        local nextText = current.Text or Color3.fromRGB(241, 245, 255)
        local nextMuted = current.Placeholder or Color3.fromRGB(139, 151, 181)
        local alpha = math.clamp(
            (tonumber(Settings.MiniDashboardTransparency) or 48) / 100, 0.20, 0.80
        )

        panel.BackgroundColor3 = nextGlass
        panel.BackgroundTransparency = alpha
        panelStroke.Color = nextAccent
        panelStroke.Transparency = math.clamp(0.08 + alpha * 0.18, 0.08, 0.25)
        panelGradient.Color = ColorSequence.new(nextAccent, nextAccent2)

        for _, card in ipairs(dashboardCards) do
            card.BackgroundColor3 = nextGlass:Lerp(Color3.fromRGB(255, 255, 255), 0.07)
            card.BackgroundTransparency = math.clamp(alpha - 0.10, 0.08, 0.75)
            local cardStroke = card:FindFirstChildOfClass("UIStroke")
            if cardStroke then cardStroke.Color = nextAccent end
        end

        statusPill.BackgroundColor3 = nextAccent
        statusDot.BackgroundColor3 = nextAccent2
        dashboardKeyButton.BackgroundColor3 = nextGlass
        dashboardKeyButton.TextColor3 = nextText
        dashboardKeyStroke.Color = nextAccent
        sessionDivider.BackgroundColor3 = nextAccent
        avatar.BackgroundColor3 = nextGlass
        avatarStroke.Color = nextAccent
        healthBack.BackgroundColor3 = nextGlass:Lerp(Color3.fromRGB(110, 120, 145), 0.38)

        local mutedLabels = {
            SessionTitle = true,
            EarnedCaption = true,
            RuntimeCaption = true,
            TargetTitle = true,
            Username = true,
            UserId = true,
            LevelTitle = true,
            DistanceTitle = true,
            BountyTitle = true,
            HealthTitle = true,
        }
        for _, item in ipairs(panel:GetDescendants()) do
            if item:IsA("TextLabel") then
                item.TextColor3 = mutedLabels[item.Name] and nextMuted or nextText
            end
        end

        openHubButton.BackgroundColor3 = nextGlass:Lerp(Color3.fromRGB(255, 255, 255), 0.10)
        openHubButton.BackgroundTransparency = math.clamp(alpha + 0.06, 0.18, 0.82)
        skipButton.BackgroundColor3 = nextAccent
        skipButton.BackgroundTransparency = math.clamp(alpha * 0.18, 0.04, 0.22)
        autoBountyButton.BackgroundColor3 = Settings.AutoBounty
            and Color3.fromRGB(232, 155, 54) or nextAccent
        autoBountyButton.BackgroundTransparency = math.clamp(alpha * 0.18, 0.04, 0.22)
        viewButton.BackgroundColor3 = viewEnabled
            and nextAccent or nextGlass:Lerp(Color3.fromRGB(255, 255, 255), 0.10)
        viewButton.BackgroundTransparency = viewEnabled
            and 0.05 or math.clamp(alpha + 0.06, 0.18, 0.82)

        for _, button in ipairs({openHubButton, skipButton, viewButton, autoBountyButton}) do
            button.TextColor3 = nextText
            local buttonStroke = button:FindFirstChildOfClass("UIStroke")
            if buttonStroke then
                buttonStroke.Color = button == skipButton and nextAccent2 or nextAccent
                buttonStroke.Transparency = button == skipButton and 0.25 or 0.68
            end
        end
    end

    WindUI:OnThemeChange(ApplyDashboardTheme)
    ApplyDashboardTheme()

    return gui, {
        Earned = earnedValue,
        Runtime = runtimeValue,
        TotalBounty = totalBountyValue,
        Status = statusText,
        DisplayName = displayName,
        Username = username,
        UserId = userIdLabel,
        Avatar = avatar,
        Level = levelValue,
        Distance = distanceValue,
        Bounty = bountyValue,
        Health = healthValue,
        HealthFill = healthFill,
        SkipButton = skipButton,
        ViewButton = viewButton,
        AutoBountyButton = autoBountyButton,
        ApplyTheme = ApplyDashboardTheme,
    }
end

local InfoPanel, InfoLabels = CreateInfoPanel()
local LastAvatarUserId = nil

local function SetLabelText(label, value)
    if not label then return end
    local nextText = tostring(value)
    if label.Text == nextText then return end
    pcall(function() label.Text = nextText end)
end

local function GetTargetBounty(plr)
    local stats = plr and plr:FindFirstChild("leaderstats")
    local value = stats and (stats:FindFirstChild("Bounty/Honor") or stats:FindFirstChild("Bounty"))
    return value and tonumber(value.Value) or nil
end

task.spawn(function()
    while true do
        task.wait(0.4)
        local ok = pcall(function()
            if not InfoLabels then
                InfoPanel, InfoLabels = CreateInfoPanel()
                LastAvatarUserId = nil
                if not InfoLabels then return end
            end

            local currentBounty = GetMyBounty()
            SetLabelText(InfoLabels.Earned, "+" .. FormatNumber(GetEarnedBounty()))
            SetLabelText(InfoLabels.Runtime, FormatRunTime(GetRunTime()))
            SetLabelText(InfoLabels.TotalBounty, "Total bounty: " .. (currentBounty and FormatNumber(currentBounty) or "-"))

            local target = CurrentTarget
            local targetHumanoid = target and GetHumanoid(target)
            local targetRoot = target and GetHRP(target)
            local myRoot = GetHRP(LocalPlayer)

            if target and target.Parent == Players and targetHumanoid and targetRoot then
                SetLabelText(InfoLabels.Status, Settings.AutoBounty and "HUNTING" or "TARGET LOCKED")
                SetLabelText(InfoLabels.DisplayName, target.DisplayName or target.Name)
                SetLabelText(InfoLabels.Username, "@" .. target.Name)
                SetLabelText(InfoLabels.UserId, "User ID: " .. tostring(target.UserId))
                SetLabelText(InfoLabels.Level, "Level " .. tostring(GetLevel(target) or "-"))
                local distance = myRoot and (targetRoot.Position - myRoot.Position).Magnitude or nil
                SetLabelText(InfoLabels.Distance, distance and (tostring(math.floor(distance + 0.5)) .. " studs") or "-")
                local targetBounty = GetTargetBounty(target)
                SetLabelText(InfoLabels.Bounty, targetBounty and FormatNumber(targetBounty) or "Unknown")
                local healthPercent = targetHumanoid.MaxHealth > 0
                    and math.clamp(targetHumanoid.Health / targetHumanoid.MaxHealth * 100, 0, 100) or 0
                SetLabelText(InfoLabels.Health, string.format("%.0f%%", healthPercent))
                InfoLabels.HealthFill.Size = UDim2.fromScale(healthPercent / 100, 1)
                InfoLabels.HealthFill.BackgroundColor3 = healthPercent <= 30
                    and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(55, 210, 135)
                InfoLabels.SkipButton.Active = true
                InfoLabels.SkipButton.AutoButtonColor = true
                InfoLabels.ViewButton.Active = true
                InfoLabels.ViewButton.AutoButtonColor = true
                if not viewEnabled and InfoLabels.ViewButton.Text == "NO TARGET" then
                    InfoLabels.ViewButton.Text = "VIEW OFF"
                end

                if LastAvatarUserId ~= target.UserId then
                    LastAvatarUserId = target.UserId
                    InfoLabels.Avatar.Image = ""
                    task.spawn(function()
                        local thumbOk, imageUrl = pcall(function()
                            return Players:GetUserThumbnailAsync(
                                target.UserId,
                                Enum.ThumbnailType.HeadShot,
                                Enum.ThumbnailSize.Size100x100
                            )
                        end)
                        if thumbOk and InfoLabels and InfoLabels.Avatar
                            and InfoLabels.Avatar.Parent and CurrentTarget == target then
                            InfoLabels.Avatar.Image = imageUrl
                        end
                    end)
                end
            else
                SetLabelText(InfoLabels.Status, Settings.AutoBounty and "SEARCHING" or "IDLE")
                SetLabelText(InfoLabels.DisplayName, "No target selected")
                SetLabelText(InfoLabels.Username, "@waiting")
                SetLabelText(InfoLabels.UserId, "User ID: -")
                SetLabelText(InfoLabels.Level, "Level -")
                SetLabelText(InfoLabels.Distance, "-")
                SetLabelText(InfoLabels.Bounty, "-")
                SetLabelText(InfoLabels.Health, "-")
                InfoLabels.HealthFill.Size = UDim2.fromScale(0, 1)
                InfoLabels.Avatar.Image = ""
                InfoLabels.SkipButton.Active = false
                InfoLabels.SkipButton.AutoButtonColor = false
                InfoLabels.ViewButton.Active = viewEnabled
                InfoLabels.ViewButton.AutoButtonColor = viewEnabled
                if not viewEnabled then
                    InfoLabels.ViewButton.Text = "VIEW OFF"
                end
                LastAvatarUserId = nil
            end
        end)
        if not ok then
            LastCaughtError = "Dashboard update error"
        end
    end
end)

local function BuildReExecuteScript()
    GetEarnedBounty()
    local env = getgenv and getgenv()
    local lang = type(env) == "table" and (env.Language or env.language) or nil
    local parts = { "repeat wait() until game:IsLoaded() and game.Players.LocalPlayer", "task.wait(7)", "getgenv().AutoBountyMainLoaded = nil" }
    if type(lang) == "string" and lang ~= "" then
        parts[#parts + 1] = string.format("getgenv().Language = %q", lang)
    end
    parts[#parts + 1] = string.format("getgenv().AutoBountyRunTime = %.0f", GetRunTime())
    parts[#parts + 1] = string.format("getgenv().AutoBountyEarned = %.0f", LastEarned)
    parts[#parts + 1] = string.format('loadstring(game:HttpGet("%s"))()', RE_EXECUTE_URL)
    return table.concat(parts, "\n") .. "\n"
end

local QueuedReExecuteJob = nil

local function QueueAutoReExecute()
    if QueuedReExecuteJob == game.JobId then return true end
    local source = BuildReExecuteScript()
    local queued = false
    if type(queue_on_teleport) == "function" then
        queued = select(1, pcall(queue_on_teleport, source))
    elseif type(queueonteleport) == "function" then
        queued = select(1, pcall(queueonteleport, source))
    elseif type(syn) == "table" and type(syn.queue_on_teleport) == "function" then
        queued = select(1, pcall(syn.queue_on_teleport, source))
    end
    if queued then QueuedReExecuteJob = game.JobId end
    return queued
end

HUD.GetPanelParent = GetInfoPanelParent
HUD.GetRunTime = GetRunTime
HUD.GetEarnedBounty = GetEarnedBounty
HUD.QueueAutoReExecute = QueueAutoReExecute
end

SetupHUD()
end

local ServerHopCache = { List = nil, Fetching = false }

local function FetchServerList(timeout)
    local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not browser then return nil end
    local servers, pending = {}, 0
    for page = 1, 100 do
        pending = pending + 1
        task.delay(page * 0.02, function()
            local ok, result = pcall(function() return browser:InvokeServer(page) end)
            if not ok then
                local tries = 0
                repeat
                    task.wait(0.5)
                    tries = tries + 1
                    ok, result = pcall(function() return browser:InvokeServer(page) end)
                until ok or tries >= 2
            end
            if ok and type(result) == "table" then
                for job, info in pairs(result) do
                    if type(info) == "table" then
                        servers[job] = {
                            Region = tostring(info.Region or "Unknown"),
                            Count = tonumber(info.Count) or 0,
                            Bounty = tonumber(info.Bounty) or 0
                        }
                    end
                end
            end
            pending = pending - 1
        end)
    end
    local deadline = tick() + (timeout or 20)
    while pending > 0 and tick() < deadline do task.wait(0.1) end
    return servers
end

local function GetServerList()
    if ServerHopCache.List then return ServerHopCache.List end
    if ServerHopCache.Fetching then
        local deadline = tick() + 25
        while ServerHopCache.Fetching and tick() < deadline do task.wait(0.1) end
        return ServerHopCache.List
    end
    ServerHopCache.Fetching = true
    local ok, servers = pcall(FetchServerList, 20)
    ServerHopCache.Fetching = false
    if ok and type(servers) == "table" and next(servers) then
        ServerHopCache.List = servers
    end
    return ServerHopCache.List
end

local function MatchRegion(info)
    if not info then return false end
    local want = tostring(Settings.ServerRegion or "")
    if want == "" or want == "Random" or want == "Random" then return true end
    return tostring(info.Region or ""):lower():find(want:lower(), 1, true) ~= nil
end

local function MatchServer(info)
    if not info then return false end
    if not MatchRegion(info) then return false end
    local count = tonumber(info.Count) or 0
    if count < HopMinPlayers or count > HopMaxPlayers then return false end
    local bounty = tonumber(info.Bounty) or 0
    return bounty >= HopMinBounty and bounty <= HopMaxBounty
end

local function MatchServerRelaxed(info)
    return MatchRegion(info)
end

local function CollectMatches(servers, predicate)
    local matches = {}
    if type(servers) ~= "table" then return matches end
    for job, info in pairs(servers) do
        if job ~= game.JobId and predicate(info) then
            table.insert(matches, { Job = job, Region = info.Region, Count = info.Count, Bounty = info.Bounty })
        end
    end
    return matches
end

local function PickServer(servers)
    local matches = CollectMatches(servers, MatchServer)
    if #matches > 0 then
        return matches[math.random(1, #matches)], false
    end
    local relaxed = CollectMatches(servers, MatchServerRelaxed)
    if #relaxed > 0 then
        return relaxed[math.random(1, #relaxed)], true
    end
    return nil, false
end

local HopPhase = "idle"
local HopPrepStartY = nil

function HopActive()
    return HopPhase ~= "idle"
end

local HopAscendThread = nil
local function StartHopAscend()
    if HopAscendThread then return end
    if not HopPrepStartY then
        local hrp0 = GetHRP(LocalPlayer)
        HopPrepStartY = hrp0 and hrp0.Position.Y or 0
    end
    HopAscendThread = task.spawn(function()
        while HopActive() do
            local hrp = GetHRP(LocalPlayer)
            if hrp then
                if hrp.Position.Y - HopPrepStartY < 1500 then
                    SafeCall(FleeUpLogic)
                else
                    FlyStop()
                end
            end
            task.wait(0.1)
        end
        FlyStop()
        ClearFlightComponents()
        local char = LocalPlayer.Character
        if char then SetCharNoclip(char, false) end
        HopPrepStartY = nil
        HopAscendThread = nil
    end)
end

local HopInterruptedByDanger = false
local HOP_LANDING_GRACE = 5
local HOP_DELAY = 5
local HopCooldownUntil = 0
local HopWaitUntil = 0

local function BeginHopMatch()
    HopPhase = "matching"
    task.spawn(function()
        local servers = GetServerList()
        local target = PickServer(servers)
        if not target then
            ServerHopCache.List = nil
            servers = GetServerList()
            target = PickServer(servers)
        end

        if not HopActive() then return end

        if not target then
            task.wait(3)
            HopPhase = "idle"
            HopCooldownUntil = tick() + HOP_LANDING_GRACE
            return
        end

        if IsBountyAtRisk() then
            HopPhase = "preparing"
            HopInterruptedByDanger = true
            return
        end

        local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if browser then
            -- Final gate: never leave while bounty/honor is at risk (fresh read, not the 0.5s cache).
            if GetCombatStatus() == "BountyAtRisk" then
                HopPhase = "preparing"
                HopInterruptedByDanger = true
                return
            end
            if not HopActive() or (CurrentTarget and not Stay.Armed) then
                return
            end
            HUD.QueueAutoReExecute()
            pcall(function() browser:InvokeServer("teleport", target.Job) end)
        end
        task.wait(5)
        HopPhase = "idle"
    end)
end

local function DoServerHop()
    if HopActive() then return end

    HopPhase = "preparing"
    HopPrepStartY = nil
    ResetTarget()
    StartHopAscend()

    if IsBountyAtRisk() then
        HopInterruptedByDanger = true
        return
    end

    HopPhase = "waiting"
    HopWaitUntil = tick() + HOP_DELAY
end
task.spawn(function()
    while true do
        task.wait(0.2)
        if HopPhase == "waiting" then
            if IsBountyAtRisk() then
                HopPhase = "preparing"
                HopInterruptedByDanger = true
            elseif tick() >= HopWaitUntil then
                BeginHopMatch()
            end
        elseif HopPhase == "matching" and IsBountyAtRisk() then
            HopPhase = "preparing"
            HopInterruptedByDanger = true
        elseif HopPhase == "preparing" and not IsBountyAtRisk() then
            HopInterruptedByDanger = false
            if CurrentTarget and not Stay.Armed then
                HopPhase = "idle"
            elseif Settings.AutoBounty then
                HopPhase = "waiting"
                HopWaitUntil = tick() + HOP_DELAY
            else
                HopPhase = "idle"
            end
        end
    end
end)

do
    local function ArmForcedHop()
        Stay.Armed = true
        if CurrentTarget then ResetTarget() end
    end

    task.spawn(function()
        while true do
            task.wait(0.5)
            if Stay:Reached() then
                if not Stay.Armed then ArmForcedHop() end
                if not HopActive() and tick() >= HopCooldownUntil then
                    DoServerHop()
                end
            elseif Stay.Armed then
                Stay.Armed = false
            end
        end
    end)
end

do
    local DEATH_HOP_LIMIT = 2
    local DeathCount = 0
    local DeathBound = nil

    local function OnDeath()
        if HopActive() then return end
        DeathCount += 1
        if DeathCount < DEATH_HOP_LIMIT then return end
        DeathCount = 0
        SafeCall(DoServerHop)
    end

    local function BindDeathHop()
        local hum = GetHumanoid(LocalPlayer)
        if not hum or hum == DeathBound then return end
        DeathBound = hum
        hum.Died:Connect(OnDeath)
    end

    BindDeathHop()

    LocalPlayer.CharacterAdded:Connect(function()
        DeathBound = nil
        task.wait(0.2)
        BindDeathHop()
    end)

    task.spawn(function()
        while true do
            task.wait(0.5)
            if GetHumanoid(LocalPlayer) ~= DeathBound then BindDeathHop() end
        end
    end)
end

task.spawn(function()
    while true do
        task.wait(1)
        if Settings.AutoEnablePVP then
            pcall(function() CommF:InvokeServer("EnablePvp") end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if Settings.AutoHaki then
            local char = LocalPlayer.Character
            if char and not char:FindFirstChild("HasBuso") then
                pcall(function() CommF:InvokeServer("Buso") end)
            end
        end
    end
end)

local function StartAutoKenLoop()
local KEN_PRESS_GAP = 1.2
local KEN_VERIFY = 1.0
local KEN_FAIL_BACKOFF = 20
local KEN_MAX_FAILS = 3
local KEN_DISABLE_LOCK = 5.5

local function KenChar()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        return nil
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        return nil
    end
    return char
end

local function KenOn()
    local active = LocalPlayer:GetAttribute("KenActive")
    if active ~= nil then return active == true end
    local blur = game:GetService("Lighting"):FindFirstChild("Blur")
    return (blur and blur.Enabled) and true or false
end

local function KenPressKey()
    local code = Enum.KeyCode.E
    VirtualInputManager:SendKeyEvent(true, code, false, game)
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(false, code, false, game)
end

local KenNextAt, KenFailCount, KenPendingAt, KenLockUntil = 0, 0, 0, 0
local KenDisableBound = false
local KenStatus = nil

local function BindKenDisable()
    if KenDisableBound then return end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local disable = remotes and remotes:FindFirstChild("DisableKen")
    if not disable then return end
    KenDisableBound = true
    pcall(function()
        disable.OnClientEvent:Connect(function()
            KenLockUntil = os.clock() + KEN_DISABLE_LOCK
        end)
    end)
end

local function KenStep()
    if not Settings.AutoKen then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "off"
        return KenStatus
    end

    BindKenDisable()
    local char = KenChar()
    local now = os.clock()

    if not char then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "no_char"
    elseif KenOn() then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "on"
    elseif char:FindFirstChild("KenDisabled") then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "blocked"
    elseif now < KenLockUntil then
        KenStatus = "locked"
    elseif now >= KenNextAt then
        if KenPendingAt > 0 and now - KenPendingAt >= KEN_VERIFY then
            KenFailCount = KenFailCount + 1
        end
        KenPendingAt = 0
        if KenFailCount >= KEN_MAX_FAILS then
            KenStatus = "fail"
            KenFailCount = 0
            KenNextAt = now + KEN_FAIL_BACKOFF
        else
            KenStatus = "trying"
            KenPressKey()
            KenPendingAt = os.clock()
            KenNextAt = os.clock() + KEN_PRESS_GAP
        end
    else
        KenStatus = "wait"
    end
    return KenStatus
end

task.spawn(function()
    while true do
        task.wait(0.5)
        pcall(KenStep)
    end
end)
end

StartAutoKenLoop()

task.spawn(function()
    while true do
        task.wait(2)
        local team = LocalPlayer.Team
        if not team or team.Name ~= Settings.SelectTeam then
            ApplyTeam(Settings.SelectTeam)
        end
    end
end)

do
local function StartV3Loop()
local AUTO_V3_RANGE = 150
local AUTO_V3_COOLDOWN = 1.5

local function ConsiderEnemy(hrp, myPos, best, myHRP)
    if not hrp or hrp == myHRP then return best end
    local dist = (hrp.Position - myPos).Magnitude
    if not best or dist < best then return dist end
    return best
end

local function GetNearestEnemyDistance(limit)
    local myHRP = GetHRP(LocalPlayer)
    if not myHRP then return nil end
    local myPos = myHRP.Position
    local best = nil
    if CurrentTarget and CurrentTarget ~= LocalPlayer then
        best = ConsiderEnemy(GetHRP(CurrentTarget), myPos, best, myHRP)
    end
    if not best or not limit or best > limit then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local hum = GetHumanoid(plr)
                if hum and hum.Health > 0 then
                    best = ConsiderEnemy(GetHRP(plr), myPos, best, myHRP)
                end
            end
        end
    end
    if best and limit and best <= limit then return best end
    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then
        for _, model in ipairs(enemies:GetChildren()) do
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                best = ConsiderEnemy(model:FindFirstChild("HumanoidRootPart"), myPos, best, myHRP)
                if best and limit and best <= limit then break end
            end
        end
    end
    return best
end

local function V3Ready()
    local char = LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local transformed = char:FindFirstChild("RaceTransformed")
    if transformed and transformed.Value then return false end
    return true
end

local function V3Wanted()
    local char = LocalPlayer.Character
    if char and char:GetAttribute("InCombat") == true then return true end
    local myHRP = GetHRP(LocalPlayer)
    if myHRP and CurrentTarget and CurrentTarget ~= LocalPlayer then
        local targetHRP = GetHRP(CurrentTarget)
        if targetHRP and (targetHRP.Position - myHRP.Position).Magnitude <= AUTO_V3_RANGE then
            return true
        end
    end
    local dist = GetNearestEnemyDistance(AUTO_V3_RANGE)
    return dist ~= nil and dist <= AUTO_V3_RANGE
end

local V3NextAt = 0

local function V3Step()
    if not Settings.AutoV3 then return "off" end
    if not GetHRP(LocalPlayer) then return "no_char" end
    if not V3Ready() then return "busy" end
    if tick() < V3NextAt then return "wait" end
    if not V3Wanted() then return "no_enemy" end
    pcall(function() CommE:FireServer("ActivateAbility") end)
    V3NextAt = tick() + AUTO_V3_COOLDOWN
    return "fired"
end

task.spawn(function()
    while not GetHRP(LocalPlayer) do
        task.wait(0.5)
    end
    while true do
        task.wait(0.5)
        pcall(V3Step)
    end
end)
end

StartV3Loop()
end

do
local function GetAwakeningRemote()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local awakening = backpack and backpack:FindFirstChild("Awakening")
    if awakening and awakening:FindFirstChild("RemoteFunction") then
        return awakening.RemoteFunction
    end
    local char = LocalPlayer.Character
    local charAwakening = char and char:FindFirstChild("Awakening")
    if charAwakening and charAwakening:FindFirstChild("RemoteFunction") then
        return charAwakening.RemoteFunction
    end
    return nil
end

task.spawn(function()
    while true do
        task.wait(0.5)
        local char = LocalPlayer.Character
        local energy = char and char:FindFirstChild("RaceEnergy")
        local transformed = char and char:FindFirstChild("RaceTransformed")
        if energy and transformed and energy.Value >= 1 and not transformed.Value then
            local remote = GetAwakeningRemote()
            if remote then
                pcall(function() remote:InvokeServer(true) end)
            end
        end
        task.wait(1)
    end
end)
end

local function SoruTo(targetPosition)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return false end
    local startCFrame = hrp.CFrame
    local finalCFrame = RJR:SafeGoal((startCFrame - startCFrame.Position) + targetPosition + Vector3.new(0, hrp.Size.Y * 1.5, 0), false)
    pcall(function()
        CommE:FireServer("Soru", startCFrame, finalCFrame, workspace:GetServerTimeNow(), math.random(1, 999999999))
    end)
    return true
end

local function SoruToTarget()
    if tick() - SoruLastTime < 10 then return end
    local targetRoot = CurrentTargetRoot
    local myRoot = GetHRP(LocalPlayer)
    if not targetRoot or not targetRoot.Parent or not myRoot then return end
    local distance = (targetRoot.Position - myRoot.Position).Magnitude
    if distance > 900 then return end
    local targetPos = (targetRoot.CFrame * CFrame.new(0, 0, 3)).Position
    if SoruTo(targetPos) then
        SoruLastTime = tick()
    end
end

task.spawn(function()
    while true do
        task.wait(1)
        if Settings.AutoSoru and Settings.AutoBounty then
            SafeCall(SoruToTarget)
        end
    end
end)

do
    local FLEE_ASCEND = 1500
    local FLEE_PLAYER_RANGE = 1500

    local FleeReturnPos = nil
    local FleeStartY = nil
    -- With Gravity: F-teleport far away, come back once HP is recovered.
    local FLEE_GRAVITY_POS = CFrame.new(9999999, 99999, 9999999)
    local FLEE_GRAVITY_MIN_Y = 5000
    local FleeGravity = false
    local FleeGravityRetry = 0

    local function PlayersWithinRange(range)
        local myHRP = GetHRP(LocalPlayer)
        if not myHRP then return 0 end
        local myPos = myHRP.Position
        local count = 0
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local hum = GetHumanoid(plr)
                local hrp = GetHRP(plr)
                if hum and hrp and hum.Health > 0
                    and (hrp.Position - myPos).Magnitude <= range then
                    count = count + 1
                end
            end
        end
        return count
    end

    local function ClearFleeState()
        FleeActive = false
        FleeReturnPos = nil
        FleeStartY = nil
        FleeGravity = false
    end

    local function StopFleeFly()
        FlyStop()
        ClearFlightComponents()
        local char = LocalPlayer.Character
        if char then SetCharNoclip(char, false) end
    end

    task.spawn(function()
        while true do
            task.wait(0.1)
            if RJR.VEscapeActive or not Settings.AutoFlee or not Settings.AutoBounty then
                if FleeActive then StopFleeFly() end
                ClearFleeState()
                continue
            end
            local hum = GetHumanoid(LocalPlayer)
            local hrp = GetHRP(LocalPlayer)
            if not hum or hum.Health <= 0 then
                if FleeActive then StopFleeFly() end
                ClearFleeState()
                continue
            end
            if not hrp then continue end

            local hpPercent = (hum.Health / hum.MaxHealth) * 100
            if FleeGravity then
                if RJR.GravityTPActive or tick() < FleeGravityRetry then continue end
                if hpPercent > Settings.AutoFleeHP then
                    local root = CurrentTargetRoot
                    local goal = root and root.Parent and (hrp.CFrame.Rotation + root.Position + Vector3.new(0, 3, 0))
                        or FleeReturnPos
                    if not goal or RJR.GravityTeleport(RJR:SafeGoal(goal, false)) then
                        ClearFleeState()
                    else
                        FleeGravityRetry = tick() + 1.5
                    end
                elseif Vector2.new(hrp.Position.X, hrp.Position.Z).Magnitude < 1e6 or hrp.Position.Y < FLEE_GRAVITY_MIN_Y then
                    if not RJR.GravityTeleport(FLEE_GRAVITY_POS) then
                        FleeGravityRetry = tick() + 1.5
                    end
                end
                continue
            end
            if hpPercent <= Settings.AutoFleeHP then
                if not FleeActive then
                    FleeActive = true
                    FleeReturnPos = hrp.CFrame
                    FleeStartY = hrp.Position.Y
                    StopTween()
                end
                if Settings.GravityTP and RJR.GravityTool and RJR.GravityTool() then
                    StopFleeFly()
                    FleeGravity = true
                    FleeGravityRetry = 0
                    continue
                end
                local climbed = hrp.Position.Y - (FleeStartY or hrp.Position.Y)
                if climbed < FLEE_ASCEND or PlayersWithinRange(FLEE_PLAYER_RANGE) > 0 then
                    SafeCall(FleeUpLogic)
                else
                    FlyStop()
                end
            elseif FleeActive then
                StopFleeFly()
                local returnPos = FleeReturnPos
                ClearFleeState()
                if returnPos then
                    MoveTo(returnPos, RJR:Speed())
                end
            end
        end
    end)
end

do
    local ESCAPE_SPEED = 200

    local function GetVArena(hrp)
        local origin = Workspace:FindFirstChild("_WorldOrigin")
        local arena = origin and origin:FindFirstChild("VArenaDimension")
        if not arena or not hrp then return nil end
        local center = arena:GetPivot().Position
        local offset = hrp.Position - center
        if math.abs(offset.Y) > 600 or Vector2.new(offset.X, offset.Z).Magnitude > 1100 then return nil end
        return arena, center
    end

    local function IsOwnDimension(char)
        return char:GetAttribute("DimensionSpawned") == true and char:GetAttribute("DimensionCancel") == false
    end

    local EscapeConn = nil
    local function StopEscape()
        if EscapeConn then EscapeConn:Disconnect() EscapeConn = nil end
        if RJR.VEscapeActive then
            RJR.VEscapeActive = false
            local char = LocalPlayer.Character
            if char then SetCharNoclip(char, false) end
        end
    end

    task.spawn(function()
        while true do
            task.wait(0.15)
            local char = LocalPlayer.Character
            local hum = GetHumanoid(LocalPlayer)
            local hrp = GetHRP(LocalPlayer)
            local arena = hrp and hum and hum.Health > 0 and GetVArena(hrp)
            if not arena or IsOwnDimension(char) then
                StopEscape()
                continue
            end
            if not RJR.VEscapeActive then
                RJR.VEscapeActive = true
                StopTween()
                NoclipStop()
                FlyStop()
                ClearFlightComponents()
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
            end
            if not EscapeConn then
                EscapeConn = RunService.Heartbeat:Connect(function(dt)
                    local root = GetHRP(LocalPlayer)
                    local a, center = GetVArena(root)
                    if not a then return end
                    local eye = a:FindFirstChild("PortalEye")
                    local goal = eye and eye.Position or center + Vector3.new(0, 192, 0)
                    local dir = goal - root.Position
                    if dir.Magnitude > 0.5 then
                        root.CFrame = CFrame.new(root.Position + dir.Unit * math.min(dir.Magnitude, ESCAPE_SPEED * dt))
                    end
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    SetCharNoclip(root.Parent, true)
                end)
            end
        end
    end)
end

local function GetSkillUI()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    return main and main:FindFirstChild("Skills")
end

local function SkillList(weaponTip)
    if Settings.V4Only[weaponTip] then
        local char = LocalPlayer.Character
        local v4 = char and char:FindFirstChild("RaceTransformed")
        if not v4 or v4.Value ~= true then return {} end
    end
    if weaponTip == "Melee" then return Settings.MeleeSkills or {} end
    if weaponTip == "Sword" then return Settings.SwordSkills or {} end
    if weaponTip == "Blox Fruit" then return Settings.FruitSkills or {} end
    if weaponTip == "Gun" then return Settings.GunSkills or {} end
    return {}
end

local DEFAULT_SKILL_HOLD = 0.1

local function HoldTime(weaponTip, key)
    local holds = Settings.Hold[weaponTip]
    if holds and tonumber(holds[key]) then
        return holds[key]
    end
    return DEFAULT_SKILL_HOLD
end

local function SkillFrameReady(frame)
    local title = frame:FindFirstChild("Title")
    local cd = frame:FindFirstChild("Cooldown")
    if not title or not cd then return false end
    local white = title.TextColor3 == Color3.new(1, 1, 1)
    local empty = cd.Size == UDim2.new(0, 0, 1, -1) or cd.Size == UDim2.new(1, 0, 1, -1)
    return white and empty
end

local function FindSkillHolder(ui, tool)
    local holder = ui:FindFirstChild(tool.Name)
    if holder then return holder end
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local loose = nil
    for _, child in ipairs(ui:GetChildren()) do
        local name = child.Name
        local item = (char and char:FindFirstChild(name))
            or (backpack and backpack:FindFirstChild(name))
        if item and item:IsA("Tool") and item.ToolTip == tool.ToolTip then
            return child
        end
        if not loose and #name >= 4
            and (string.find(tool.Name, name, 1, true) or string.find(name, tool.Name, 1, true)) then
            loose = child
        end
    end
    return loose
end

local TransformGuard = { Gap = 12, Last = { } }

local function CollectReadySkills(weaponTip, tool)
    if not tool then return nil end
    local ui = GetSkillUI()
    if not ui then return nil end
    local holder = FindSkillHolder(ui, tool)
    if not holder then return "prep" end
    local ready = {}
    local now = tick()
    for _, key in ipairs(SkillList(weaponTip)) do
        local frame = holder:FindFirstChild(key)
        if frame and frame:IsA("Frame") then
            local title = frame:FindFirstChild("Title")
            local titleText = title and title.Text
            local isTransform = (type(titleText) == "string" and string.find(titleText, "Transformation"))
                or string.find(frame.Name, "Transformation")
            local gapOk = true
            if isTransform then
                local lastAt = TransformGuard.Last[weaponTip .. key]
                gapOk = lastAt == nil or (now - lastAt) >= TransformGuard.Gap
            end
            if gapOk and SkillFrameReady(frame) then
                if isTransform then TransformGuard.Last[weaponTip .. key] = now end
                table.insert(ready, key)
            end
        end
    end
    return ready
end

local function SendSkillKey(key, hold)
    local code = Enum.KeyCode[string.upper(key)]
    if not code then return false end
    VirtualInputManager:SendKeyEvent(true, code, false, game)
    task.wait(math.clamp(tonumber(hold) or DEFAULT_SKILL_HOLD, 0.1, 1))
    VirtualInputManager:SendKeyEvent(false, code, false, game)
    return true
end

local SkillCastToken = 0
local LastSkillCastTime = 0

local function CastSkill(weaponTip, key, tool)
    if not Settings.AutoBounty or not table.find(SkillList(weaponTip), key) then return false end
    local root = CurrentTargetRoot
    if not root or not root.Parent then return false end
    local hold = HoldTime(weaponTip, key)
    SkillCastToken += 1
    local token = SkillCastToken
    LastSkillCastTime = tick()
    LockWeapon("skill", hold + 0.12)
    Aim.Part = root
    Aim.Pos = root.CFrame
    InstallAimHooks(tool)
    local ok = SendSkillKey(key, hold)
    task.delay(0.35, function()
        if SkillCastToken == token then
            Aim.Pos = nil
            Aim.Part = nil
        end
    end)
    return ok
end

local SkillRotation = { Order = { "Melee", "Sword", "Blox Fruit", "Gun" }, Index = 0 }

local function NextSkillTip()
    for _ = 1, #SkillRotation.Order do
        SkillRotation.Index = SkillRotation.Index % #SkillRotation.Order + 1
        local tip = SkillRotation.Order[SkillRotation.Index]
        if #SkillList(tip) > 0 and FindWeaponTool(tip) then
            return tip
        end
    end
    return nil
end

local function AutoSkillStep()
    if RJR.GravityTPActive then return end
    local root = CurrentTargetRoot
    local myRoot = GetHRP(LocalPlayer)
    if not root or not root.Parent or not myRoot then return end
    if (root.Position - myRoot.Position).Magnitude > 120 then return end

    local targetPlayer = CurrentTarget
    local weaponTip = NextSkillTip()
    if not weaponTip then return end
    local tool = FindWeaponTool(weaponTip)
    if not tool then return end

    LockWeapon("skill-prep", 0.4)
    if not EquipTool(tool) then return end

    local ready = CollectReadySkills(weaponTip, tool)
    local tries = 0
    while ready == "prep" and tries < 4 do
        task.wait(0.05)
        ready = CollectReadySkills(weaponTip, tool)
        tries += 1
    end
    if ready == "prep" or not ready or #ready == 0 then return end

    for _, key in ipairs(ready) do
        if not Settings.AutoBounty or CurrentTarget ~= targetPlayer
            or not CurrentTargetRoot or not CurrentTargetRoot.Parent then return end
        CastSkill(weaponTip, key, tool)
    end
end

local function StartSkillLoop()
    if SkillLoopThread then return end
    SkillLoopThread = task.spawn(function()
        while true do
            if Settings.AutoBounty then
                SafeCall(AutoSkillStep)
            end
            task.wait(0.1)
        end
    end)
end

task.spawn(function()
    while true do
        task.wait(0.5)
        if Settings.AutoBounty and not IsWeaponLocked()
            and (tick() - LastSkillCastTime) > 1.5 then
            local char = LocalPlayer.Character
            if char then
                local equipped = char:FindFirstChildOfClass("Tool")
                if not equipped or equipped.ToolTip ~= Settings.HoldWeapon then
                    local tool = FindWeaponTool(Settings.HoldWeapon)
                    if tool then
                        SafeCall(EquipTool, tool)
                    end
                end
            end
        end
    end
end)

do
    local GRAVITY_TP_MIN = 1000
    local GRAVITY_TP_COOLDOWN = 4
    local GravityTPLast = 0

    local function FindGravityTool()
        for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
            for _, item in ipairs(container and container:GetChildren() or {}) do
                if item:IsA("Tool") and item.ToolTip == "Blox Fruit" and item.Name:find("Gravity", 1, true)
                    and item:FindFirstChild("InFlight") then
                    return item
                end
            end
        end
        return nil
    end

    -- The tool's real skill remote is an unnamed RemoteFunction under Humanoid; there are
    -- several (one per weapon), so call all of them. Returns a counter of calls still running.
    local function InvokeBlankRemotes(hum, ...)
        local args = table.pack(...)
        local state = { Pending = 0 }
        for _, remote in ipairs(hum:GetChildren()) do
            if remote:IsA("RemoteFunction") and remote.Name == "" then
                state.Pending += 1
                task.spawn(function()
                    pcall(function() remote:InvokeServer(table.unpack(args, 1, args.n)) end)
                    state.Pending -= 1
                end)
            end
        end
        return state
    end

    function RJR.GravityTool()
        local tool = FindGravityTool()
        local level = tool and tool:FindFirstChild("Level")
        if tool and (not level or level.Value >= 50) then return tool end
        return nil
    end

    -- F with a target CFrame: the server places us there and starts gravity flight.
    -- The release is ignored until the cast finishes (~1s), so resend it until we drop.
    -- Returns true when the server moved us (flight started).
    function RJR.GravityTeleport(goal, aim)
        local tool, myRoot, hum = RJR.GravityTool(), GetHRP(LocalPlayer), GetHumanoid(LocalPlayer)
        if RJR.GravityTPActive or not tool or tool.InFlight.Value then return false end
        if not myRoot or not hum or hum.Health <= 0 or hum.Sit then return false end
        RJR.GravityTPActive = true
        LockWeapon("gravity-tp", 5)
        StopTween()
        local arrived = false
        SafeCall(function()
            if not EquipTool(tool) then return end
            local cast = InvokeBlankRemotes(hum, "F", true, goal, aim or goal.Position, true)
            local deadline, settle = tick() + 3, nil
            while not tool.InFlight.Value and tick() < deadline do
                if cast.Pending == 0 then
                    settle = settle or tick() + 0.3
                    if tick() > settle then break end
                end
                task.wait()
            end
            arrived = tool.InFlight.Value
            deadline = tick() + 3
            while tool.InFlight.Value and tool.Parent and tick() < deadline do
                InvokeBlankRemotes(hum, "F", myRoot.CFrame)
                task.wait(0.2)
            end
        end)
        RJR.GravityTPActive = false
        GravityTPLast = tick()
        return arrived
    end

    local function GravityTPStep()
        if FleeActive or RJR.VEscapeActive or HopActive() then return end
        if tick() - GravityTPLast < GRAVITY_TP_COOLDOWN or tick() - LastSkillCastTime < 0.5 then return end
        local targetRoot, myRoot = CurrentTargetRoot, GetHRP(LocalPlayer)
        if not targetRoot or not targetRoot.Parent or not myRoot then return end
        if (targetRoot.Position - myRoot.Position).Magnitude <= GRAVITY_TP_MIN then return end
        local aim = targetRoot.Position
        if not RJR.GravityTeleport(RJR:SafeGoal(myRoot.CFrame.Rotation + aim + Vector3.new(0, 3, 0), false), aim) then
            GravityTPLast = tick() - GRAVITY_TP_COOLDOWN + 1.5
        end
    end

    -- A late server reply can start the flight after we stopped waiting: cancel it.
    local function ReleaseStrayFlight()
        local tool, myRoot, hum = FindGravityTool(), GetHRP(LocalPlayer), GetHumanoid(LocalPlayer)
        if tool and myRoot and hum and tool.Parent == LocalPlayer.Character and tool.InFlight.Value
            and tick() - GravityTPLast > 1.5 then
            InvokeBlankRemotes(hum, "F", myRoot.CFrame)
        end
    end

    task.spawn(function()
        while true do
            task.wait(0.2)
            if Settings.GravityTP and Settings.AutoBounty and not RJR.GravityTPActive then
                SafeCall(ReleaseStrayFlight)
                SafeCall(GravityTPStep)
            end
        end
    end)
end

local AttackState = {
    FoundRemote = nil,
    FoundRemoteId = nil
}

task.spawn(function()
    local folders = {
        ReplicatedStorage:FindFirstChild("Util"),
        ReplicatedStorage:FindFirstChild("Common"),
        ReplicatedStorage:FindFirstChild("Remotes"),
        ReplicatedStorage:FindFirstChild("Assets"),
        ReplicatedStorage:FindFirstChild("FX")
    }
    local function checkChild(child)
        if child:IsA("RemoteEvent") and child:GetAttribute("Id") then
            AttackState.FoundRemoteId = child:GetAttribute("Id")
            AttackState.FoundRemote = child
        end
    end
    for _, folder in ipairs(folders) do
        if folder then
            for _, child in ipairs(folder:GetChildren()) do checkChild(child) end
            folder.ChildAdded:Connect(checkChild)
        end
    end
end)

local M1_RANGE = 500

local function AddAttackTarget(list, seen, model, myPos)
    if not model or seen[model] then return end
    local root = model:FindFirstChild("HumanoidRootPart")
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end
    if (root.Position - myPos).Magnitude > M1_RANGE then return end
    seen[model] = true
    list[#list + 1] = { Model = model, Root = root, Head = model:FindFirstChild("Head") or root }
end

local function GetAttackTargets()
    local myRoot = GetHRP(LocalPlayer)
    if not myRoot then return {} end
    local myPos = myRoot.Position
    local myChar = LocalPlayer.Character
    local targets, seen = {}, {}
    if CurrentTargetRoot and CurrentTargetRoot.Parent then
        AddAttackTarget(targets, seen, CurrentTarget and CurrentTarget.Character, myPos)
    end
    for _, model in ipairs((Workspace:FindFirstChild("Enemies") or Workspace):GetChildren()) do
        if model ~= myChar then
            AddAttackTarget(targets, seen, model, myPos)
        end
    end
    for _, model in ipairs((Workspace:FindFirstChild("Characters") or Workspace):GetChildren()) do
        if model ~= myChar then
            AddAttackTarget(targets, seen, model, myPos)
        end
    end
    return targets
end

do
local function PerformFastAttack()
    local char = LocalPlayer.Character
    if not char then return end
    if not (char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")) then return end
    local targets = GetAttackTargets()
    if #targets == 0 then return end
    if not AttackState.AttackRemote then
        AttackState.AttackRemote = Net:WaitForChild("RE/RegisterAttack")
        AttackState.HitRemote = Net:WaitForChild("RE/RegisterHit")
        AttackState.Seed = Net:FindFirstChild("seed")
    end
    local mainTarget = targets[1]
    local hitList = {}
    for _, target in ipairs(targets) do
        table.insert(hitList, { target.Model, target.Root })
    end
    pcall(function()
        AttackState.AttackRemote:FireServer(0)
        AttackState.HitRemote:FireServer(mainTarget.Head, hitList)
    end)
    if AttackState.FoundRemote and AttackState.FoundRemoteId then
        pcall(function()
            local seedValue = AttackState.Seed and AttackState.Seed:InvokeServer() or 1
            local encryptedId = bit32.bxor(AttackState.FoundRemoteId + 909090, seedValue * 2)
            local rawName = "RE/RegisterHit"
            local timestamp = math.floor(Workspace:GetServerTimeNow() / 10 % 10) + 1
            local encryptedName = string.gsub(rawName, ".", function(c)
                return string.char(bit32.bxor(string.byte(c), timestamp))
            end)
            AttackState.FoundRemote:FireServer(encryptedName, encryptedId, mainTarget.Head, hitList)
        end)
    end
end

task.spawn(function()
    while true do
        if not Settings.FastAttack then
            task.wait(0.2)
            continue
        end
        local startTime = tick()
        SafeCall(PerformFastAttack)
        local elapsed = tick() - startTime
        task.wait(math.max(0.05 - elapsed, 0.001))
    end
end)
end

local function GetPlayerFruit()
    local char = LocalPlayer.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                return tool
            end
        end
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                return tool
            end
        end
    end
    return nil
end

local function GetMaxCombo(tool)
    if not tool then return 5 end
    local n = tool.Name
    if n == "T-Rex-T-Rex" then return 4 end
    if n == "Blade-Blade" then return 2 end
    if n == "Pain-Pain" then return 4 end
    if n == "Control-Control" then return 4 end
    if n == "Gas-Gas" then return 5 end
    if n == "Dragon-Dragon" then
        local char = LocalPlayer.Character
        return (char and char:FindFirstChild("DragonHybrid")) and 5 or 3
    end
    return 5
end

task.spawn(function()
    while true do
        task.wait(0.1)
        if not Settings.FruitM1 then continue end
        local fruit = GetPlayerFruit()
        local remote = fruit and fruit:FindFirstChild("LeftClickRemote")
        if not remote then continue end
        local myRoot = GetHRP(LocalPlayer)
        if not myRoot then continue end
        local myChar = LocalPlayer.Character
        local function hit(model)
            if not model or model == myChar then return end
            local root = model:FindFirstChild("HumanoidRootPart")
            local hum = model:FindFirstChildOfClass("Humanoid")
            if not root or not hum or hum.Health <= 0 then return end
            if (root.Position - myRoot.Position).Magnitude > M1_RANGE then return end
            local dir = (root.Position - myRoot.Position).Unit
            pcall(function()
                remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true)
            end)
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then hit(plr.Character) end
        end
        local enemies = Workspace:FindFirstChild("Enemies")
        if enemies then
            for _, npc in ipairs(enemies:GetChildren()) do hit(npc) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if not Settings.VoidFruitM1 then continue end
        local fruit = GetPlayerFruit()
        local remote = fruit and fruit:FindFirstChild("LeftClickRemote")
        if not remote then continue end
        local maxCombo = GetMaxCombo(fruit)
        pcall(function()
            remote:FireServer(Vector3.new(9e30, 9e30, 9e30), maxCombo, true)
        end)
    end
end)

local Dragon = {
    Ready = false,
    ShootFunc = nil,
    Index = nil,
    Limbs = {
        "Head", "UpperTorso", "LowerTorso",
        "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
        "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
        "HumanoidRootPart"
    }
}

local function InitDragon()
    if Dragon.Ready then return end
    if type(debug) ~= "table" or type(debug.getupvalues) ~= "function" then return end
    local ok = pcall(function()
        local controller = require(ReplicatedStorage:WaitForChild("Controllers"):WaitForChild("CombatController"))
        for _, value in ipairs(debug.getupvalues(controller.Attack)) do
            if type(value) == "function" then
                for i, upvalue in ipairs(debug.getupvalues(value)) do
                    if upvalue == 727595 then
                        Dragon.ShootFunc = value
                        Dragon.Index = { u25 = i - 3, u21 = i - 2, u24 = i - 1, u20 = i, u22 = i + 1, u23 = i + 2, u26 = i + 3 }
                        break
                    end
                end
                if Dragon.ShootFunc then break end
            end
        end
    end)
    if ok and Dragon.ShootFunc then
        Dragon.Ready = true
    end
end

do
local function FireDragonShot(pos, hit)
    if not Dragon.ShootFunc or not Dragon.Index then return end
    local idx = Dragon.Index
    local u20 = debug.getupvalue(Dragon.ShootFunc, idx.u20)
    local u21 = debug.getupvalue(Dragon.ShootFunc, idx.u21)
    local u22 = debug.getupvalue(Dragon.ShootFunc, idx.u22)
    local u23 = debug.getupvalue(Dragon.ShootFunc, idx.u23)
    local u24 = debug.getupvalue(Dragon.ShootFunc, idx.u24)
    local u25 = debug.getupvalue(Dragon.ShootFunc, idx.u25)
    local u26 = debug.getupvalue(Dragon.ShootFunc, idx.u26)
    local u79 = u25 * u21
    local u80 = (u24 * u21 + u25 * u20) % u22
    u80 = (u80 * u22 + u79) % u23
    u24 = math.floor(u80 / u22)
    u25 = u80 - u24 * u22
    u26 += 1
    debug.setupvalue(Dragon.ShootFunc, idx.u24, u24)
    debug.setupvalue(Dragon.ShootFunc, idx.u25, u25)
    debug.setupvalue(Dragon.ShootFunc, idx.u26, u26)
    ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Validator2"):FireServer(math.floor(u80 / u23 * 16777215), u26)
    Net:WaitForChild("RE/ShootGunEvent"):FireServer(pos, { hit })
end

task.spawn(function()
    while not Dragon.Ready do
        InitDragon()
        task.wait(1)
    end
    while true do
        task.wait()
        if not Settings.Dragonstorm or IsWeaponLocked() then continue end
        local char = LocalPlayer.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not tool or tool.Name ~= "Dragonstorm" then continue end
        local targetRoot = CurrentTargetRoot
        local myRoot = GetHRP(LocalPlayer)
        if not targetRoot or not targetRoot.Parent or not myRoot then continue end
        if (targetRoot.Position - myRoot.Position).Magnitude > 450 then continue end
        FireDragonShot(targetRoot.Position, targetRoot)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        local loopOk = pcall(function()
        if not Settings.AutoBounty then
            if CurrentTarget then ResetTarget() end
            return
        end

        if not ChaseActive then StartChase() end

        if CurrentTarget then
            Stay:UpdateEngagement(CurrentTarget)
            local valid = EvaluateTarget(CurrentTarget)
            local gone = not CurrentTarget:IsDescendantOf(Players)
            if valid and not gone then
                TargetInvalidSince = nil
                CurrentTargetRoot = CurrentTarget.Character
                    and CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
            else
                ResetTarget()
                TargetInvalidSince = nil
            end
        end

        if CurrentTarget and TargetLockStart > 0
            and tick() - TargetLockStart >= Settings.LockTime then
            TempSkipUntil[CurrentTarget] = tick() + TARGET_SKIP_TIME
            ResetTarget()
            TargetInvalidSince = nil
        end

        if not CurrentTarget and not Stay.Armed then
            if tick() >= NextTargetSwitch then
                NextTargetSwitch = tick() + 0.5
                LastScanTime = tick()
                local nearest = GetNearestTarget()
                if nearest then
                    SetTarget(nearest)
                end
            end
        end

        if CurrentTarget and HopActive() and not Stay.Armed then
            HopPhase = "idle"
            HopInterruptedByDanger = false
        end

        if not CurrentTarget and LastScanTime >= TargetLostTime then
            if IsBountyAtRisk() then
                HopInterruptedByDanger = true
                if not HopActive() then
                    DoServerHop()
                end
            elseif not HopActive() and tick() >= HopCooldownUntil then
                DoServerHop()
            end
        end

        UpdateAimTarget()
        end)
        if not loopOk then
            LastCaughtError = "Main loop error (auto recovered)"
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.2)
    ChaseSample = nil
    StopTween()
    NoclipStop()
    SetCollide()
    local hum = GetHumanoid(LocalPlayer)
    if hum then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
    UpdateAimTarget()
    local team = LocalPlayer.Team
    if not team or team.Name ~= Settings.SelectTeam then
        ApplyTeam(Settings.SelectTeam)
    end
    if HopActive() then
        HopPhase = "idle"
        ServerHopCache.List = nil
        TargetLockStart = tick()
        HopCooldownUntil = tick() + HOP_LANDING_GRACE
    end
end)
end

do
local function StartAntiSit()
local AntiSitBound = nil

local function UnsitNow()
    local hum = GetHumanoid(LocalPlayer)
    if not hum or not hum.Sit then return false end
    pcall(function() hum.Sit = false end)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    return true
end

local function BindAntiSit()
    local hum = GetHumanoid(LocalPlayer)
    if not hum or hum == AntiSitBound then return end
    AntiSitBound = hum
    hum:GetPropertyChangedSignal("Sit"):Connect(function()
        if hum.Sit then UnsitNow() end
    end)
    hum.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Seated then UnsitNow() end
    end)
end

BindAntiSit()

LocalPlayer.CharacterAdded:Connect(function()
    AntiSitBound = nil
    task.wait(0.2)
    BindAntiSit()
end)

task.spawn(function()
    while true do
        task.wait(0.25)
        if GetHumanoid(LocalPlayer) ~= AntiSitBound then BindAntiSit() end
        UnsitNow()
    end
end)
end

StartAntiSit()

do
    local function CheckAndDestroyLava(v)
        if not v then return end
        local name = v.Name
        if name == "Lava" then
            pcall(function() v:Destroy() end)
        elseif name == "LavaParts" then
            local parent = v.Parent
            if parent then
                local pName = parent.Name
                if pName == "CircleIsland" or pName == "GhostShipInterior" then
                    local grandParent = parent.Parent
                    if grandParent and grandParent.Name == "Map" then
                        pcall(function() v:Destroy() end)
                    end
                end
            end
        end
    end

    local function SweepLava(container)
        if not container then return end
        pcall(function()
            for _, v in ipairs(container:GetDescendants()) do
                CheckAndDestroyLava(v)
            end
        end)
    end

    SweepLava(Workspace)
    SweepLava(ReplicatedStorage)

    pcall(function()
        Workspace.DescendantAdded:Connect(CheckAndDestroyLava)
        ReplicatedStorage.DescendantAdded:Connect(CheckAndDestroyLava)
    end)

    task.spawn(function()
        while true do
            task.wait(Settings.FPSBoost and 60 or 10)
            SweepLava(Workspace)
        end
    end)
end

Players.PlayerRemoving:Connect(function(plr)
    if plr == CurrentTarget then
        ResetTarget()
    end
end)
end

local ESPObjects = {}

local function RemoveESP(p)
    local objs = ESPObjects[p]
    if objs then
        if objs.Highlight and objs.Highlight.Parent then objs.Highlight:Destroy() end
        if objs.Billboard and objs.Billboard.Parent then objs.Billboard:Destroy() end
        ESPObjects[p] = nil
    end
    if p and p.Character then
        local h = p.Character:FindFirstChild("ESP_Highlight")
        if h then h:Destroy() end
        local head = p.Character:FindFirstChild("Head")
        if head then
            local bill = head:FindFirstChild("ESP_Billboard")
            if bill then bill:Destroy() end
        end
    end
end

local function CreateESP(p)
    if p == LocalPlayer then return end
    local char = p.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end

    local objs = ESPObjects[p] or {}
    ESPObjects[p] = objs

    if not objs.Highlight or not objs.Highlight.Parent then
        local h = char:FindFirstChild("ESP_Highlight")
        if not h then
            h = Instance.new("Highlight")
            h.Name = "ESP_Highlight"
            h.FillColor = Color3.fromRGB(255, 80, 80)
            h.OutlineColor = Color3.fromRGB(255, 255, 255)
            h.FillTransparency = 0.6
            h.OutlineTransparency = 0.1
            h.Adornee = char
            h.Parent = char
        end
        objs.Highlight = h
    end

    if not objs.Billboard or not objs.Billboard.Parent then
        local bill = head:FindFirstChild("ESP_Billboard")
        if not bill then
            bill = Instance.new("BillboardGui")
            bill.Name = "ESP_Billboard"
            bill.AlwaysOnTop = true
            bill.Size = UDim2.new(0, 200, 0, 110)
            bill.StudsOffset = Vector3.new(0, 4.5, 0)
            -- The game's localizer reruns on every text change; with many players that kills fps.
            bill.AutoLocalize = false
            bill.Adornee = head
            bill.Parent = head

            local info = Instance.new("TextLabel", bill)
            info.Name = "InfoLabel"
            info.AutoLocalize = false
            info.Size = UDim2.new(1, 0, 0, 80)
            info.BackgroundTransparency = 1
            info.TextStrokeTransparency = 0.1
            info.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            info.Font = Enum.Font.GothamBold
            info.TextSize = Settings.ESP_FontSize
            info.TextColor3 = Color3.fromRGB(255, 255, 255)
            info.RichText = true
            info.TextYAlignment = Enum.TextYAlignment.Bottom

            local barBG = Instance.new("Frame", bill)
            barBG.Name = "HealthBarBG"
            barBG.Size = UDim2.new(0, 110, 0, 5)
            barBG.Position = UDim2.new(0.5, -55, 0, 92)
            barBG.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            barBG.BorderSizePixel = 0
            local c1 = Instance.new("UICorner", barBG)
            c1.CornerRadius = UDim.new(1, 0)

            local barFG = Instance.new("Frame", barBG)
            barFG.Name = "HealthBarFG"
            barFG.Size = UDim2.new(1, 0, 1, 0)
            barFG.BackgroundColor3 = Color3.fromRGB(0, 255, 130)
            barFG.BorderSizePixel = 0
            local c2 = Instance.new("UICorner", barFG)
            c2.CornerRadius = UDim.new(1, 0)
        end
        objs.Billboard = bill
        objs.Info = bill:FindFirstChild("InfoLabel")
        objs.BarBG = bill:FindFirstChild("HealthBarBG")
        objs.BarFG = objs.BarBG and objs.BarBG:FindFirstChild("HealthBarFG")
        objs.Text, objs.TextSize, objs.BarPct, objs.BarShown = nil, nil, nil, nil
    end
end

-- Only touch GUI properties when the value actually changed.
do
local function UpdateESPText(p, objs, hum, hrp, myHRP)
    local info, barBG, barFG = objs.Info, objs.BarBG, objs.BarFG
    if info then
        local parts = {}
        if Settings.ESP_ShowName then
            parts[#parts + 1] = "<b>" .. p.Name .. "</b>"
        end
        if Settings.ESP_ShowLevel then
            parts[#parts + 1] = '<font color="#FFFFFF">Lv. ' .. tostring(GetLevel(p) or "???") .. '</font>'
        end
        if Settings.ESP_ShowPVP then
            if IsPVPEnabled(p) then
                parts[#parts + 1] = '<font color="#00FF88">' .. "[ PVP ON ]" .. '</font>'
            else
                parts[#parts + 1] = '<font color="#FF4D4D">' .. "[ PVP OFF ]" .. '</font>'
            end
        end
        local line = ""
        if Settings.ESP_ShowHealth then
            line = '<font color="#FFFFFF">HP: ' .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth) .. '</font> '
        end
        if Settings.ESP_ShowDistance and myHRP then
            line = line .. '<font color="#FFFFFF">[' .. math.floor((myHRP.Position - hrp.Position).Magnitude) .. 'm]</font>'
        end
        if line ~= "" then parts[#parts + 1] = line end
        local display = table.concat(parts, "\n")
        if objs.Text ~= display then
            objs.Text = display
            info.Text = display
        end
        if objs.TextSize ~= Settings.ESP_FontSize then
            objs.TextSize = Settings.ESP_FontSize
            info.TextSize = Settings.ESP_FontSize
        end
    end
    if barBG and barFG then
        local shown = Settings.ESP_ShowHealth
        if objs.BarShown ~= shown then
            objs.BarShown = shown
            barBG.Visible = shown
        end
        if shown then
            local pct = math.floor(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) * 100 + 0.5) / 100
            if objs.BarPct ~= pct then
                objs.BarPct = pct
                barFG.Size = UDim2.fromScale(pct, 1)
                if pct > 0.5 then
                    barFG.BackgroundColor3 = Color3.fromRGB(255 * (1 - pct) * 2, 255, 50)
                else
                    barFG.BackgroundColor3 = Color3.fromRGB(255, 255 * pct * 2, 50)
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.2)
        if Settings.ESP then
            local myHRP = GetHRP(LocalPlayer)
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local char = p.Character
                    local head = char and char:FindFirstChild("Head")
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if head and hrp and hum and hum.Health > 0 then
                        CreateESP(p)
                        local objs = ESPObjects[p]
                        if objs and objs.Billboard then
                            UpdateESPText(p, objs, hum, hrp, myHRP)
                        end
                    elseif ESPObjects[p] then
                        RemoveESP(p)
                    end
                end
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    RemoveESP(p)
end)

UI["AutoBounty"] = Tabs.Bounty:Toggle({
    Title = "Auto Bounty",
    Desc = "",
    Value = Settings.AutoBounty,
    Callback = function(value)
        if not AutoBountySyncing and SetAutoBountyState then
            SetAutoBountyState(value)
        end
    end
})

-- Keep the mini-dashboard control independent of the large menu's click handler.
-- Both controls share one state transition so the hunt loops are started/stopped once.
SetAutoBountyState = function(value)
    value = value == true
    local changed = Settings.AutoBounty ~= value
    Settings.AutoBounty = value

    if InfoLabels and InfoLabels.AutoBountyButton then
        InfoLabels.AutoBountyButton.Text = value and "PAUSE BOUNTY" or "START BOUNTY"
        if InfoLabels.ApplyTheme then InfoLabels.ApplyTheme() end
    end

    if changed then
        if value then
            TargetLockStart = tick()
            StartChase()
            StartSkillLoop()
            InstallAimHooks()
        else
            StopChase()
            ResetTarget()
        end
    end

    local autoBountyToggle = UI["AutoBounty"]
    if autoBountyToggle and type(autoBountyToggle.Set) == "function" then
        AutoBountySyncing = true
        pcall(function() autoBountyToggle:Set(value) end)
        AutoBountySyncing = false
    end
end
end

local WeaponSkillKeys = {
    Melee      = { "Z", "X", "C" },
    Sword      = { "Z", "X" },
    ["Blox Fruit"] = { "Z", "X", "C", "V", "F" },
    Gun        = { "Z", "X" }
}

local function AddSkillConfig(weaponTip, title, defaultSkills, idxPrefix)
    local keys = WeaponSkillKeys[weaponTip]
    UI[idxPrefix .. "Skills"] = Tabs.Skills:Dropdown({
        Title = title .. " Skills",
        Values = keys,
        Multi = true,
        AllowNone = true,
        Value = defaultSkills,
        Callback = function(value)
            local selected = {}
            if type(value) == "table" then
                for key, on in pairs(value) do
                    if on == true then
                        table.insert(selected, key)
                    elseif type(on) == "string" then
                        table.insert(selected, on)
                    end
                end
            elseif type(value) == "string" then
                local current = {}
                for _, key in ipairs(Settings[idxPrefix .. "Skills"] or {}) do
                    current[key] = true
                end
                current[value] = not current[value]
                for key, on in pairs(current) do
                    if on then table.insert(selected, key) end
                end
            end
            table.sort(selected)
            Settings[idxPrefix .. "Skills"] = selected
        end
    })
    UI[idxPrefix .. "V4Only"] = Tabs.Skills:Toggle({
        Title = title .. " · " .. "V4 Only",
        Desc = "Only cast this category's selected skills while transformed into V4",
        Value = Settings.V4Only[weaponTip],
        Callback = function(value) Settings.V4Only[weaponTip] = value == true end
    })
    local holds = Settings.Hold[weaponTip]
    for _, key in ipairs(keys) do
        if holds[key] ~= nil then
            UI[idxPrefix .. "Hold" .. key] = Tabs.Skills:Slider({
                Title = title .. " " .. key .. " Charge",
                Value = { Min = 0.1, Max = 1, Default = holds[key] },
                Step = 0.1,
                IsTextbox = true,
                Callback = function(value)
                    holds[key] = math.clamp(math.floor(value * 10 + 0.5) / 10, 0.1, 1)
                end
            })
        end
    end
end

AddSkillConfig("Melee", "Melee", { "Z", "X", "C" }, "Melee")
AddSkillConfig("Sword", "Sword", { "Z", "X" }, "Sword")
AddSkillConfig("Blox Fruit", "Fruit", { "X" }, "Fruit")
AddSkillConfig("Gun", "Gun", { "Z", "X" }, "Gun")

UI["FastAttack"] = Tabs.Attacks:Toggle({
    Title = "Fast Attack",
    Value = Settings.FastAttack,
    Callback = function(value)
        Settings.FastAttack = value
    end
})

UI["FruitM1"] = Tabs.Attacks:Toggle({
    Title = "Fruit M1",
    Value = false,
    Callback = function(value)
        Settings.FruitM1 = value
    end
})

UI["Dragonstorm"] = Tabs.Attacks:Toggle({
    Title = "Dragonstorm",
    Value = false,
    Callback = function(value)
        Settings.Dragonstorm = value
    end
})

UI["VoidFruitM1"] = Tabs.Attacks:Toggle({
    Title = "Void Fruit M1",
    Value = false,
    Callback = function(value)
        Settings.VoidFruitM1 = value
    end
})

AddSeparator(Tabs.Attacks, "Combat Assist")

UI["AutoEnablePVP"] = Tabs.Attacks:Toggle({
    Title = "Auto Enable PvP",
    Value = Settings.AutoEnablePVP,
    Callback = function(v)
        Settings.AutoEnablePVP = v
    end
})

UI["AutoHaki"] = Tabs.Attacks:Toggle({
    Title = "Auto Buso",
    Desc = "",
    Value = Settings.AutoHaki,
    Callback = function(v)
        Settings.AutoHaki = v
    end
})

UI["AutoKen"] = Tabs.Attacks:Toggle({
    Title = "Auto Ken",
    Desc = "",
    Value = Settings.AutoKen,
    Callback = function(v)
        Settings.AutoKen = v
    end
})

UI["AutoV3"] = Tabs.Attacks:Toggle({
    Title = "Auto V3",
    Desc = "Auto use race V3 ability",
    Value = Settings.AutoV3,
    Callback = function(v)
        Settings.AutoV3 = v
    end
})

UI["AutoSoru"] = Tabs.Attacks:Toggle({
    Title = "Auto Soru",
    Desc = "",
    Value = Settings.AutoSoru,
    Callback = function(v)
        Settings.AutoSoru = v
    end
})

UI["GravityTP"] = Tabs.Attacks:Toggle({
    Title = "Gravity F Teleport",
    Desc = "With Gravity fruit, uses F to teleport to targets over 1000 studs away, then cancels the flight",
    Value = Settings.GravityTP,
    Callback = function(v)
        Settings.GravityTP = v
    end
})

UI["AutoFlee"] = Tabs.Attacks:Toggle({
    Title = "Auto Flee",
    Desc = "",
    Value = Settings.AutoFlee,
    Callback = function(v)
        Settings.AutoFlee = v
    end
})

UI["AutoFleeHP"] = Tabs.Attacks:Slider({
    Title = "Flee HP threshold (%)",
    Value = { Min = 1, Max = 100, Default = Settings.AutoFleeHP },
    Step = 1,
    IsTextbox = true,
    Callback = function(v)
        Settings.AutoFleeHP = v
    end
})

UI["ESP"] = Tabs.ESP:Toggle({
    Title = "Enable ESP",
    Value = Settings.ESP,
    Callback = function(v)
        Settings.ESP = v
        if not v then
            for _, p in ipairs(Players:GetPlayers()) do RemoveESP(p) end
        end
    end
})

UI["ESP_ShowName"] = Tabs.ESP:Toggle({
    Title = "Show Name",
    Value = Settings.ESP_ShowName,
    Callback = function(v) Settings.ESP_ShowName = v end
})

UI["ESP_ShowLevel"] = Tabs.ESP:Toggle({
    Title = "Show Level",
    Value = Settings.ESP_ShowLevel,
    Callback = function(v) Settings.ESP_ShowLevel = v end
})

UI["ESP_ShowHealth"] = Tabs.ESP:Toggle({
    Title = "Show Health",
    Value = Settings.ESP_ShowHealth,
    Callback = function(v) Settings.ESP_ShowHealth = v end
})

UI["ESP_ShowDistance"] = Tabs.ESP:Toggle({
    Title = "Show Distance",
    Value = Settings.ESP_ShowDistance,
    Callback = function(v) Settings.ESP_ShowDistance = v end
})

UI["ESP_ShowPVP"] = Tabs.ESP:Toggle({
    Title = "Show PvP State",
    Value = Settings.ESP_ShowPVP,
    Callback = function(v) Settings.ESP_ShowPVP = v end
})

UI["ESP_FontSize"] = Tabs.ESP:Slider({
    Title = "Font Size",
    Value = { Min = 8, Max = 28, Default = Settings.ESP_FontSize },
    Step = 1,
    IsTextbox = true,
    Callback = function(v) Settings.ESP_FontSize = v end
})

UI["ServerRegion"] = Tabs.Server:Dropdown({
    Title = "Server Region",
    Desc = "",
    Values = { "Random", "Oregon", "Florida", "Texas", "California", "Hong Kong", "Germany", "Brazil", "Singapore" },
    Multi = false,
    Value = Settings.ServerRegion,
    Callback = function(v) Settings.ServerRegion = v end
})

UI["HopPlayerRange"] = Tabs.Server:Dropdown({
    Title = "Hop Player Range",
    Desc = "Only hop to servers within this player range",
    Values = { "1-12", "3-12", "5-12", "7-12", "9-12" },
    Multi = false,
    Value = Settings.HopPlayerRange,
    Callback = function(v)
        Settings.HopPlayerRange = v
        ApplyPlayerRange(v)
    end
})

UI["HopBountyRange"] = Tabs.Server:Dropdown({
    Title = "Hop Bounty Range",
    Desc = "Only hop to servers above this bounty",
    Values = { "> 3M", "> 5M", "> 10M", "> 15M", "> 25M", "> 35M", "> 50M" },
    Multi = false,
    Value = Settings.HopBountyRange,
    Callback = function(v)
        Settings.HopBountyRange = v
        ApplyBountyRange(v)
    end
})

Tabs.Server:Button({
    Title = "Manual Hop",
    Desc = "",
    Callback = function()
        HopPhase = "idle"
        ServerHopCache.List = nil
        DoServerHop()
    end
})

Tabs.Server:Section({
    Title = "Current Server ID",
    Desc = game.JobId
})

UI["MaxStaySeconds"] = Tabs.Server:Slider({
    Title = "Max Stay Per Server (s)",
    Desc = "",
    Value = { Min = 60, Max = 1800, Default = Settings.MaxStaySeconds },
    Step = 30,
    IsTextbox = true,
    Callback = function(v)
        Settings.MaxStaySeconds = v
    end
})

UI["LockTimeBounty"] = Tabs.Bounty:Slider({
    Title = "Lock Time",
    Desc = "",
    Value = { Min = 60, Max = 150, Default = Settings.LockTime },
    Step = 1,
    IsTextbox = true,
    Callback = function(value)
        Settings.LockTime = value
    end
})

UI["HoldWeapon"] = Tabs.Bounty:Dropdown({
    Title = "Hold Weapon",
    Desc = "",
    Values = { "Melee", "Sword", "Blox Fruit", "Gun" },
    Multi = false,
    Value = Settings.HoldWeapon,
    Callback = function(v) Settings.HoldWeapon = v end
})

UI["SelectTeam"] = Tabs.Bounty:Dropdown({
    Title = "Select Team",
    Desc = "",
    Values = { "Pirates", "Marines" },
    Multi = false,
    Value = Settings.SelectTeam,
    Callback = function(v)
        Settings.SelectTeam = v
        if not ConfigLoading then
            ApplyTeam(v)
        end
    end
})

local HttpService = game:GetService("HttpService")
local CONFIG_FOLDER = "AutoBountyMain"
local LEGACY_CONFIG_FILE = CONFIG_FOLDER .. "/config.json"

local function GetAccountTag()
    local name = "unknown"
    local id = "0"
    if LocalPlayer then
        name = tostring(LocalPlayer.Name or name)
        if LocalPlayer.UserId then id = tostring(LocalPlayer.UserId) end
    end
    name = name:gsub("[^%w_%-]", "_")
    return name .. "_" .. id
end

local ACCOUNT_TAG = GetAccountTag()
local CONFIG_FILE = CONFIG_FOLDER .. "/config_" .. ACCOUNT_TAG .. ".json"
local CONFIG_FALLBACK_FILE = "AutoBountyMain_config_" .. ACCOUNT_TAG .. ".json"
local PROFILE_FOLDER = CONFIG_FOLDER .. "/profiles_" .. ACCOUNT_TAG
local PROFILE_INDEX_FILE = PROFILE_FOLDER .. "/profiles_index.json"
local PROFILE_PREFERENCES_FILE = CONFIG_FOLDER .. "/profiles_autoload_" .. ACCOUNT_TAG .. ".json"

local function EnsureConfigFolder()
    if type(isfolder) == "function" and type(makefolder) == "function" then
        if not isfolder(CONFIG_FOLDER) then
            pcall(makefolder, CONFIG_FOLDER)
        end
        return true
    end
    return false
end

local function ListToMap(list)
    local map = {}
    if type(list) == "table" then
        for _, key in ipairs(list) do map[key] = true end
    end
    return map
end

local SYNC_ITEMS = {
    { "AutoBounty", "toggle", function() return Settings.AutoBounty end },
    { "MeleeSkills", "multi", function() return ListToMap(Settings.MeleeSkills) end },
    { "SwordSkills", "multi", function() return ListToMap(Settings.SwordSkills) end },
    { "FruitSkills", "multi", function() return ListToMap(Settings.FruitSkills) end },
    { "GunSkills", "multi", function() return ListToMap(Settings.GunSkills) end },
    { "MeleeV4Only", "toggle", function() return Settings.V4Only.Melee end },
    { "SwordV4Only", "toggle", function() return Settings.V4Only.Sword end },
    { "FruitV4Only", "toggle", function() return Settings.V4Only["Blox Fruit"] end },
    { "GunV4Only", "toggle", function() return Settings.V4Only.Gun end },
    { "FPSBoost", "toggle", function() return Settings.FPSBoost end },
    { "WaterWalk", "toggle", function() return Settings.WaterWalk end },
    { "FastAttack", "toggle", function() return Settings.FastAttack end },
    { "FruitM1", "toggle", function() return Settings.FruitM1 end },
    { "Dragonstorm", "toggle", function() return Settings.Dragonstorm end },
    { "VoidFruitM1", "toggle", function() return Settings.VoidFruitM1 end },
    { "AutoEnablePVP", "toggle", function() return Settings.AutoEnablePVP end },
    { "AutoHaki", "toggle", function() return Settings.AutoHaki end },
    { "AutoKen", "toggle", function() return Settings.AutoKen end },
    { "AutoV3", "toggle", function() return Settings.AutoV3 end },
    { "AutoSoru", "toggle", function() return Settings.AutoSoru end },
    { "GravityTP", "toggle", function() return Settings.GravityTP end },
    { "AutoFlee", "toggle", function() return Settings.AutoFlee end },
    { "AutoFleeHP", "value", function() return Settings.AutoFleeHP end },
    { "HoldWeapon", "dropdown", function() return Settings.HoldWeapon end },
    { "SelectTeam", "dropdown", function() return Settings.SelectTeam end },
    { "ESP", "toggle", function() return Settings.ESP end },
    { "ESP_ShowName", "toggle", function() return Settings.ESP_ShowName end },
    { "ESP_ShowLevel", "toggle", function() return Settings.ESP_ShowLevel end },
    { "ESP_ShowHealth", "toggle", function() return Settings.ESP_ShowHealth end },
    { "ESP_ShowDistance", "toggle", function() return Settings.ESP_ShowDistance end },
    { "ESP_ShowPVP", "toggle", function() return Settings.ESP_ShowPVP end },
    { "ESP_FontSize", "value", function() return Settings.ESP_FontSize end },
    { "ServerRegion", "dropdown", function() return Settings.ServerRegion end },
    { "HopPlayerRange", "dropdown", function() return Settings.HopPlayerRange end },
    { "HopBountyRange", "dropdown", function() return Settings.HopBountyRange end },
    { "LockTimeBounty", "value", function() return Settings.LockTime end },
    { "MaxStaySeconds", "value", function() return Settings.MaxStaySeconds end },
    { "AutoLoadConfig", "toggle", function() return Settings.AutoLoadConfig end },
    { "AutoSaveConfig", "toggle", function() return Settings.AutoSaveConfig end },
    { "MainMenuTheme", "dropdown", function() return Settings.MainMenuTheme end },
    { "MiniDashboardTheme", "dropdown", function() return Settings.MiniDashboardTheme end },
    { "MiniDashboardTransparency", "value", function() return Settings.MiniDashboardTransparency end },
    { "AutoLoadNamedProfile", "toggle", function() return Settings.AutoLoadNamedProfile end },
    { "LastNamedProfile", "dropdown", function()
        return Settings.LastNamedProfile ~= "" and Settings.LastNamedProfile or nil
    end }
}

for weaponTip, prefix in pairs({ Melee = "Melee", Sword = "Sword", ["Blox Fruit"] = "Fruit", Gun = "Gun" }) do
    local keys = WeaponSkillKeys[weaponTip]
    for _, key in ipairs(keys) do
        local id = prefix .. "Hold" .. key
        table.insert(SYNC_ITEMS, { id, "value", function()
            local holds = Settings.Hold[weaponTip]
            return holds and holds[key] or DEFAULT_SKILL_HOLD
        end })
    end
end

local function SetWidgetValue(widget, kind, value)
    local preferSelect = (kind == "dropdown" or kind == "multi")
    local order = preferSelect and { "Select", "Set" } or { "Set", "Select" }
    for _, name in ipairs(order) do
        local fn = widget[name]
        if type(fn) == "function" then
            if select(1, pcall(fn, widget, value)) then return true end
        end
    end
    return false
end

local function SyncUITo()
    for _, item in ipairs(SYNC_ITEMS) do
        local id, kind, getter = item[1], item[2], item[3]
        local widget = UI[id]
        if widget then
            local value = getter()
            if kind == "toggle" then
                value = value == true
            elseif type(value) == "table" then
                local list = {}
                for key, on in pairs(value) do
                    if on then list[#list + 1] = key end
                end
                value = list
            end
            SetWidgetValue(widget, kind, value)
        end
    end
end

local LastSaveError = nil
local LastSaveOk = false

function SaveConfig(silent)
    if type(writefile) ~= "function" then
        LastSaveError = "Executor does not support writefile"
        LastSaveOk = false
        return false
    end
    EnsureConfigFolder()
    for _, key in ipairs({ "BountyBase", "AutoBountyBountyBase", "AutoBountyEarned", "AutoBountyRunTime" }) do
        Settings[key] = nil
    end
    local ok, encoded = pcall(function() return HttpService:JSONEncode(Settings) end)
    if not ok then
        LastSaveError = "Serialize failed: " .. tostring(encoded)
        LastSaveOk = false
        return false
    end

    local ok2, err = pcall(writefile, CONFIG_FILE, encoded)
    if not ok2 then
        local ok3, err3 = pcall(writefile, CONFIG_FALLBACK_FILE, encoded)
        if ok3 then
            CONFIG_FILE = CONFIG_FALLBACK_FILE
            ok2, err = true, nil
        else
            err = tostring(err) .. " / fallback failed too: " .. tostring(err3)
        end
    end

    if ok2 then
        LastSaveError = nil
        LastSaveOk = true
    else
        LastSaveError = tostring(err)
        LastSaveOk = false
    end

    return ok2 == true
end

local function LoadConfig(silent)
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return false
    end
    local source = CONFIG_FILE
    if not isfile(CONFIG_FILE) then
        if type(isfile) == "function" and isfile(CONFIG_FALLBACK_FILE) then
            source = CONFIG_FALLBACK_FILE
        elseif isfile(LEGACY_CONFIG_FILE) then
            source = LEGACY_CONFIG_FILE
        else
            return false
        end
    end
    local ok, raw = pcall(readfile, source)
    if not ok or type(raw) ~= "string" or raw == "" then
        return false
    end
    local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok2 or type(data) ~= "table" then
        return false
    end

    ApplyConfigTable(data)

    ApplyPlayerRange(Settings.HopPlayerRange)
    ApplyBountyRange(Settings.HopBountyRange)

    local loadedVersion = tonumber(data.ConfigVersion) or 1
    if loadedVersion < 2 then
        for _, holds in pairs(Settings.Hold) do
            for key in pairs(holds) do
                holds[key] = DEFAULT_SKILL_HOLD
            end
        end
        Settings.ConfigVersion = 2
    end
    ConfigLoading = true
    SyncUITo()
    ConfigLoading = false
    if InfoLabels and InfoLabels.ApplyTheme then
        pcall(InfoLabels.ApplyTheme)
    end
    if source ~= CONFIG_FILE then
        SaveConfig(true)
    end
    return true
end

-- Named profiles are stored separately from the existing quick-save config.
local function EnsureProfileFolder()
    EnsureConfigFolder()

    if type(isfolder) == "function" then
        local checkOk, exists = pcall(isfolder, PROFILE_FOLDER)
        if checkOk and exists then return true end
    end

    if type(makefolder) ~= "function" then return false end
    local makeOk = pcall(makefolder, PROFILE_FOLDER)
    if makeOk then return true end

    if type(isfolder) == "function" then
        local checkOk, exists = pcall(isfolder, PROFILE_FOLDER)
        return checkOk and exists == true
    end
    return false
end

local function NormalizeProfileName(rawName)
    if type(rawName) ~= "string" then return nil end

    local name = rawName:gsub("^%s+", ""):gsub("%s+$", "")
    name = name:gsub("[^%w _%-]", "")
    name = name:gsub("%s+", " ")
    name = name:sub(1, 32):gsub("^%s+", ""):gsub("%s+$", "")

    if name == "" or string.lower(name) == "profiles_index" then
        return nil
    end
    return name
end

local function ProfilePath(name)
    return PROFILE_FOLDER .. "/" .. name .. ".json"
end

local function AddProfileName(names, seen, rawName)
    local name = NormalizeProfileName(rawName)
    if not name or seen[name] then return end

    local path = ProfilePath(name)
    if type(isfile) == "function" then
        local checkOk, exists = pcall(isfile, path)
        if not checkOk or not exists then return end
    end

    seen[name] = true
    table.insert(names, name)
end

local function ListNamedProfiles()
    local names, seen = {}, {}
    if not EnsureProfileFolder() then return names end

    -- Read the index first; this does not depend on executor listfiles support.
    if type(isfile) == "function" and type(readfile) == "function" then
        local indexExists = false
        local checkOk, exists = pcall(isfile, PROFILE_INDEX_FILE)
        indexExists = checkOk and exists == true
        if indexExists then
            local readOk, raw = pcall(readfile, PROFILE_INDEX_FILE)
            if readOk and type(raw) == "string" and raw ~= "" then
                local decodeOk, savedNames = pcall(function()
                    return HttpService:JSONDecode(raw)
                end)
                if decodeOk and type(savedNames) == "table" then
                    for _, name in ipairs(savedNames) do
                        AddProfileName(names, seen, name)
                    end
                end
            end
        end
    end

    -- Also discover existing profile files if listfiles is available.
    if type(listfiles) == "function" then
        local listOk, files = pcall(listfiles, PROFILE_FOLDER)
        if listOk and type(files) == "table" then
            for _, filePath in ipairs(files) do
                local normalizedPath = tostring(filePath):gsub("\\", "/")
                local fileName = normalizedPath:match("([^/]+)%.json$")
                if fileName and string.lower(fileName) ~= "profiles_index" then
                    AddProfileName(names, seen, fileName)
                end
            end
        end
    end

    table.sort(names, function(a, b)
        return string.lower(a) < string.lower(b)
    end)
    return names
end

local function SaveProfileIndex(names)
    if type(writefile) ~= "function" then return false end
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(names)
    end)
    if not ok then return false end
    return pcall(writefile, PROFILE_INDEX_FILE, encoded)
end

local function BuildProfileSnapshot()
    local snapshot = {}

    local function CloneValue(value)
        if type(value) ~= "table" then return value end
        local copy = {}
        for key, nested in pairs(value) do
            copy[key] = CloneValue(nested)
        end
        return copy
    end

    for key, value in pairs(Settings) do
        if not IsSkippedConfigKey(key)
            and key ~= "AutoLoadNamedProfile"
            and key ~= "LastNamedProfile" then
            snapshot[key] = CloneValue(value)
        end
    end
    return snapshot
end

local function SaveNamedProfile(rawName)
    local name = NormalizeProfileName(rawName)
    if not name then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Enter a valid profile name first.",
            Type = "Warning",
            Duration = 3,
        })
        return false
    end

    if type(writefile) ~= "function" or not EnsureProfileFolder() then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "The executor could not create the profiles folder.",
            Type = "Error",
            Duration = 4,
        })
        return false
    end

    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(BuildProfileSnapshot())
    end)
    if not ok then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Could not serialize this profile: " .. tostring(encoded),
            Type = "Error",
            Duration = 4,
        })
        return false
    end

    local writeOk, writeErr = pcall(writefile, ProfilePath(name), encoded)
    if not writeOk then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Could not save profile: " .. tostring(writeErr),
            Type = "Error",
            Duration = 4,
        })
        return false
    end

    local names = ListNamedProfiles()
    local found = false
    for _, existing in ipairs(names) do
        if existing == name then found = true break end
    end
    if not found then
        table.insert(names, name)
        table.sort(names, function(a, b)
            return string.lower(a) < string.lower(b)
        end)
    end
    SaveProfileIndex(names)

    WindUI:Notify({
        Title = "Named Profiles",
        Content = "Profile saved: " .. name,
        Type = "Success",
        Duration = 3,
    })
    return true, name
end

local function SaveNamedProfilePreferences()
    if type(writefile) ~= "function" or not EnsureProfileFolder() then
        return false
    end

    local preferences = {
        AutoLoadNamedProfile = Settings.AutoLoadNamedProfile == true,
        LastNamedProfile = NormalizeProfileName(Settings.LastNamedProfile) or "",
    }
    local encodeOk, encoded = pcall(function()
        return HttpService:JSONEncode(preferences)
    end)
    if not encodeOk then return false end

    local writeOk = pcall(writefile, PROFILE_PREFERENCES_FILE, encoded)
    return writeOk == true
end

local function LoadNamedProfilePreferences()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return false
    end

    local checkOk, exists = pcall(isfile, PROFILE_PREFERENCES_FILE)
    if not checkOk or not exists then return false end

    local readOk, raw = pcall(readfile, PROFILE_PREFERENCES_FILE)
    if not readOk or type(raw) ~= "string" or raw == "" then return false end

    local decodeOk, preferences = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not decodeOk or type(preferences) ~= "table" then return false end

    if type(preferences.AutoLoadNamedProfile) == "boolean" then
        Settings.AutoLoadNamedProfile = preferences.AutoLoadNamedProfile
    end
    if type(preferences.LastNamedProfile) == "string" then
        Settings.LastNamedProfile = NormalizeProfileName(preferences.LastNamedProfile) or ""
    end
    return true
end

local function LoadNamedProfile(rawName)
    local name = NormalizeProfileName(rawName)
    if not name then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Select a saved profile first.",
            Type = "Warning",
            Duration = 3,
        })
        return false
    end

    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "The executor does not support reading saved files.",
            Type = "Error",
            Duration = 4,
        })
        return false
    end

    local path = ProfilePath(name)
    local existsOk, exists = pcall(isfile, path)
    if not existsOk or not exists then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Profile not found: " .. name,
            Type = "Warning",
            Duration = 3,
        })
        return false
    end

    local readOk, raw = pcall(readfile, path)
    if not readOk or type(raw) ~= "string" or raw == "" then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Could not read profile: " .. name,
            Type = "Error",
            Duration = 4,
        })
        return false
    end

    local decodeOk, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not decodeOk or type(data) ~= "table" then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "This profile file is invalid.",
            Type = "Error",
            Duration = 4,
        })
        return false
    end

    ApplyConfigTable(data)
    ApplyPlayerRange(Settings.HopPlayerRange)
    ApplyBountyRange(Settings.HopBountyRange)

    local loadedVersion = tonumber(data.ConfigVersion) or 1
    if loadedVersion < 2 then
        for _, holds in pairs(Settings.Hold) do
            for key in pairs(holds) do
                holds[key] = DEFAULT_SKILL_HOLD
            end
        end
        Settings.ConfigVersion = 2
    end

    ConfigLoading = true
    local syncOk, syncErr = pcall(SyncUITo)
    ConfigLoading = false
    if InfoLabels and InfoLabels.ApplyTheme then
        pcall(InfoLabels.ApplyTheme)
    end
    if not syncOk then
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Profile loaded, but some controls could not refresh: " .. tostring(syncErr),
            Type = "Warning",
            Duration = 5,
        })
        return false
    end

    if TeamConfigReady then
        pcall(ApplyTeam, Settings.SelectTeam)
    end

    Settings.LastNamedProfile = name
    SaveNamedProfilePreferences()

    WindUI:Notify({
        Title = "Named Profiles",
        Content = "Profile loaded: " .. name,
        Type = "Success",
        Duration = 3,
    })
    return true
end

LoadNamedProfilePreferences()

UI["WaterWalk"] = Tabs.Settings:Toggle({
    Title = "Water Walk / Water Protection",
    Desc = "Thickens the water plane and protects chase/Soru destinations",
    Value = Settings.WaterWalk,
    Callback = function(value)
        Settings.WaterWalk = value == true
        RJR:ApplyWaterWalk(Settings.WaterWalk)
    end
})

UI["FPSBoost"] = Tabs.Settings:Toggle({
    Title = "FPS Boost",
    Desc = "Simplifies map and effects with frame-batched processing",
    Value = Settings.FPSBoost,
    Callback = function(value)
        Settings.FPSBoost = value == true
        Stay.Performance:SetEnabled(Settings.FPSBoost)
    end
})
Stay.Performance:SetEnabled(Settings.FPSBoost)

AddSeparator(Tabs.Settings, "Config Save")

UI["AutoSaveConfig"] = Tabs.Settings:Toggle({
    Title = "Auto Save On Change",
    Desc = "",
    Value = Settings.AutoSaveConfig,
    Callback = function(v)
        Settings.AutoSaveConfig = v
    end
})

UI["AutoLoadConfig"] = Tabs.Settings:Toggle({
    Title = "Auto Load On Start",
    Desc = "",
    Value = Settings.AutoLoadConfig,
    Callback = function(v)
        Settings.AutoLoadConfig = v
    end
})

Tabs.Settings:Button({
    Title = "Save Config",
    Callback = function() SaveConfig(false) end
})

AddSeparator(Tabs.Settings, "Named Profiles")

local ProfileNameInput = Tabs.Settings:Input({
    Title = "Profile Name",
    Desc = "Enter a name for the current settings",
    Placeholder = "e.g. PvP Setup",
    Value = "",
    MaxLength = 32,
    AutoSave = false,
})

local SelectedProfileName = nil
local ProfileDropdown = Tabs.Settings:Dropdown({
    Title = "Saved Profiles",
    Desc = "Choose a profile to load",
    Values = ListNamedProfiles(),
    Value = Settings.LastNamedProfile ~= "" and Settings.LastNamedProfile or nil,
    AllowNone = true,
    AutoSave = false,
    Callback = function(value)
        SelectedProfileName = type(value) == "string" and value or nil
        Settings.LastNamedProfile = SelectedProfileName or ""
        if not ConfigLoading then
            SaveNamedProfilePreferences()
        end
    end,
})
UI["LastNamedProfile"] = ProfileDropdown

UI["AutoLoadNamedProfile"] = Tabs.Settings:Toggle({
    Title = "Auto Load Selected Profile",
    Desc = "Automatically load the last selected named profile when the script starts",
    Value = Settings.AutoLoadNamedProfile,
    AutoSave = false,
    Callback = function(value)
        Settings.AutoLoadNamedProfile = value == true
        if not ConfigLoading then
            SaveNamedProfilePreferences()
        end
    end,
})

local function RefreshNamedProfileList(preferredName)
    local names = ListNamedProfiles()
    if preferredName then
        local found = false
        for _, name in ipairs(names) do
            if name == preferredName then found = true break end
        end
        if not found then table.insert(names, preferredName) end
        table.sort(names, function(a, b)
            return string.lower(a) < string.lower(b)
        end)
    end

    ProfileDropdown:Refresh(names)
    if preferredName then
        ProfileDropdown:Select(preferredName)
    end
    return #names
end

Tabs.Settings:Button({
    Title = "Save Named Profile",
    Desc = "Save the current settings under the name above",
    AutoSave = false,
    Callback = function()
        local ok, name = SaveNamedProfile(ProfileNameInput.Value)
        if ok and name then
            Settings.LastNamedProfile = name
            SelectedProfileName = name
            SaveNamedProfilePreferences()
            ProfileNameInput:Set(name)
            RefreshNamedProfileList(name)
        end
    end
})

Tabs.Settings:Button({
    Title = "Refresh Profile List",
    AutoSave = false,
    Callback = function()
        local count = RefreshNamedProfileList()
        WindUI:Notify({
            Title = "Named Profiles",
            Content = "Found " .. tostring(count) .. " saved profile(s).",
            Type = "Info",
            Duration = 3,
        })
    end
})

Tabs.Settings:Button({
    Title = "Load Selected Profile",
    Desc = "Apply the profile selected in Saved Profiles",
    AutoSave = false,
    Callback = function()
        LoadNamedProfile(SelectedProfileName)
    end
})

local ConfigExport = {}

do
    local KEYWORDS = {
        ["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true, ["elseif"] = true,
        ["end"] = true, ["false"] = true, ["for"] = true, ["function"] = true, ["if"] = true,
        ["in"] = true, ["local"] = true, ["nil"] = true, ["not"] = true, ["or"] = true,
        ["repeat"] = true, ["return"] = true, ["then"] = true, ["true"] = true,
        ["until"] = true, ["while"] = true
    }

    local function IsIdentifierKey(key)
        return type(key) == "string"
            and key:match("^[%a_][%w_]*$") ~= nil
            and not KEYWORDS[key]
    end

    local function Quote(text)
        local escaped = text:gsub("\\", "\\\\"):gsub("\"", "\\\"")
        escaped = escaped:gsub("%c", function(c)
            if c == "\n" then return "\\n" end
            if c == "\r" then return "\\r" end
            if c == "\t" then return "\\t" end
            return string.format("\\%d", string.byte(c))
        end)
        return "\"" .. escaped .. "\""
    end

    local function KeyToLua(key)
        if IsIdentifierKey(key) then return key end
        if type(key) == "number" and key == math.floor(key) then
            return "[" .. string.format("%d", key) .. "]"
        end
        return "[" .. Quote(tostring(key)) .. "]"
    end

    local ToLua

    ToLua = function(value, indent)
        local kind = type(value)
        if kind == "number" then
            if value ~= value or value == math.huge or value == -math.huge then return "0" end
            if value == math.floor(value) and math.abs(value) < 1e15 then
                return string.format("%d", value)
            end
            return string.format("%.14g", value)
        elseif kind == "boolean" then
            return value and "true" or "false"
        elseif kind == "string" then
            return Quote(value)
        elseif kind == "table" then
            local pad = string.rep("    ", indent)
            local inner = string.rep("    ", indent + 1)
            local parts = {}
            local arrayLen = #value
            for i = 1, arrayLen do
                parts[#parts + 1] = inner .. ToLua(value[i], indent + 1)
            end
            local keys = {}
            for key in pairs(value) do
                local isArrayIndex = type(key) == "number" and key >= 1 and key <= arrayLen
                    and key == math.floor(key)
                if not isArrayIndex then
                    keys[#keys + 1] = key
                end
            end
            table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
            for _, key in ipairs(keys) do
                parts[#parts + 1] = inner .. KeyToLua(key) .. " = " .. ToLua(value[key], indent + 1)
            end
            if #parts == 0 then return "{}" end
            return "{\n" .. table.concat(parts, ",\n") .. ",\n" .. pad .. "}"
        end
        return "nil"
    end

    function ConfigExport.Text(data)
        local clean = {}
        for key, value in pairs(data or {}) do
            if not IsSkippedConfigKey(key) then
                clean[key] = value
            end
        end
        return "getgenv().Config = " .. ToLua(clean, 0)
    end
end

local function CopyToClipboard(text)
    if type(text) ~= "string" then return false end
    local writers = {
        setclipboard,
        toclipboard,
        writeclipboard,
        type(syn) == "table" and syn.write_clipboard or nil
    }
    for _, writer in ipairs(writers) do
        if type(writer) == "function" then
            if select(1, pcall(writer, text)) then return true end
        end
    end
    return false
end

Tabs.Settings:Section({
    Title = "Appearance",
    Icon = "palette",
})

UI["MainMenuTheme"] = Tabs.Settings:Dropdown({
    Title = "Color Theme",
    Desc = "Choose a menu color preset",
    Values = WindUI.ThemeOrder,
    Value = Settings.MainMenuTheme or WindUI:GetCurrentTheme(),
    SearchBarEnabled = true,
    AutoSave = false,
    Callback = function(themeName)
        if type(themeName) ~= "string" or not WindUI.Themes[themeName] then return end
        Settings.MainMenuTheme = themeName
        WindUI:SetTheme(themeName)
    end
})

Tabs.Settings:Slider({
    Title = "Glass Transparency",
    Desc = "Adjust the menu background transparency",
    Value = { Min = 45, Max = 90, Default = 76 },
    Step = 1,
    AutoSave = false,
    Callback = function(value)
        WindUI:SetTransparency(value / 100)
    end
})

Tabs.Settings:Section({
    Title = "Mini Dashboard",
    Icon = "layout-dashboard",
})

local MiniDashboardThemeOptions = { "Match Main Theme" }
for _, themeName in ipairs(WindUI.ThemeOrder or {}) do
    table.insert(MiniDashboardThemeOptions, themeName)
end

UI["MiniDashboardTheme"] = Tabs.Settings:Dropdown({
    Title = "Mini Dashboard Theme",
    Desc = "Match the main menu or choose a separate color preset",
    Values = MiniDashboardThemeOptions,
    Value = Settings.MiniDashboardTheme,
    SearchBarEnabled = true,
    AutoSave = false,
    Callback = function(themeName)
        if type(themeName) ~= "string" then return end
        Settings.MiniDashboardTheme = themeName
        if InfoLabels and InfoLabels.ApplyTheme then
            InfoLabels.ApplyTheme()
        end
    end
})

UI["MiniDashboardTransparency"] = Tabs.Settings:Slider({
    Title = "Dashboard Transparency",
    Desc = "Higher values make the mini dashboard more see-through",
    Value = { Min = 20, Max = 80, Default = Settings.MiniDashboardTransparency },
    Step = 1,
    AutoSave = false,
    Callback = function(value)
        Settings.MiniDashboardTransparency = math.clamp(math.floor(tonumber(value) or 48), 20, 80)
        if InfoLabels and InfoLabels.ApplyTheme then
            InfoLabels.ApplyTheme()
        end
    end
})

Tabs.Settings:Keybind({
    Title = "Toggle Menu Key",
    Desc = "Change the key used to open or close the menu",
    Value = "G",
    ChangedCallback = function(keyName)
        local keyCode = Enum.KeyCode[keyName]
        if keyCode then
            Window:SetToggleKey(keyCode)
        end
    end
})

Tabs.Settings:Button({
    Title = "Export Config to Clipboard",
    Desc = "Copies getgenv().Config = {...}; paste it before the loader line to import",
    AutoSave = false,
    Callback = function()
        CopyToClipboard(ConfigExport.Text(Settings))
    end
})

Tabs.Settings:Button({
    Title = "Load Config",
    Callback = function() LoadConfig(false) end
})

Tabs.Settings:Button({
    Title = "Delete Config",
    AutoSave = false,
    Callback = function()
        if type(delfile) == "function" and type(isfile) == "function" and isfile(CONFIG_FILE) then
            pcall(delfile, CONFIG_FILE)
        end
    end
})

local LastSavedSnapshot = nil
task.spawn(function()
    while true do
        task.wait(1)
        if Settings.AutoSaveConfig and type(writefile) == "function" and not ConfigLoading then
            local ok, snapshot = pcall(function() return HttpService:JSONEncode(Settings) end)
            if ok and snapshot then
                if snapshot ~= LastSavedSnapshot then
                    SaveConfig(true)
                    LastSavedSnapshot = snapshot
                end
            end
        end
    end
end)

local function StartNamedProfileAutoLoad()
    task.spawn(function()
        task.wait(0.35)

        -- Re-read the account-level preference after the ordinary config has loaded.
        LoadNamedProfilePreferences()

        ConfigLoading = true
        RefreshNamedProfileList(Settings.LastNamedProfile ~= "" and Settings.LastNamedProfile or nil)
        SyncUITo()
        ConfigLoading = false

        if not Settings.AutoLoadNamedProfile then return end

        local profileName = NormalizeProfileName(Settings.LastNamedProfile)
        if not profileName then
            WindUI:Notify({
                Title = "Named Profiles",
                Content = "Auto-load is enabled, but no saved profile is selected.",
                Type = "Warning",
                Duration = 4,
            })
            return
        end

        local existsOk, exists = false, false
        if type(isfile) == "function" then
            existsOk, exists = pcall(isfile, ProfilePath(profileName))
        end
        if not existsOk or not exists then
            WindUI:Notify({
                Title = "Named Profiles",
                Content = "The selected auto-load profile was not found: " .. profileName,
                Type = "Warning",
                Duration = 4,
            })
            return
        end

        SelectedProfileName = profileName
        local loaded = LoadNamedProfile(profileName)
        if loaded then
            ProfileNameInput:Set(profileName)
            RefreshNamedProfileList(profileName)
        end
    end)
end

Window:SelectTab(Tabs.Bounty.Index)

if Settings.AutoLoadConfig then
    task.spawn(function()
        task.wait(0.5)
        LoadConfig(true)
        if InjectedConfig then
            ConfigLoading = true
            ApplyConfigTable(InjectedConfig)
            SyncUITo()
            ConfigLoading = false
            if Settings.AutoSaveConfig then
                SaveConfig(true)
            end
        end
        ConfigLoading = false
        TeamConfigReady = true
        local ok, snapshot = pcall(function() return HttpService:JSONEncode(Settings) end)
        if ok then LastSavedSnapshot = snapshot end
        StartNamedProfileAutoLoad()
    end)
else
    ConfigLoading = false
    if InjectedConfig then
        ApplyConfigTable(InjectedConfig)
        SyncUITo()
    end
    TeamConfigReady = true
    if Settings.AutoSaveConfig then
        SaveConfig(true)
        local ok, snapshot = pcall(function() return HttpService:JSONEncode(Settings) end)
        if ok then LastSavedSnapshot = snapshot end
    end
    StartNamedProfileAutoLoad()
end


if getgenv then getgenv().AutoBountyMainReady = true end


