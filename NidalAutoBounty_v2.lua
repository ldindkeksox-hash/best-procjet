-- Nidal Hub UI edition for RJR Auto Bounty - loader v2.
-- Only the UI dependency, window appearance and tab icons are changed.
-- RJR gameplay/configuration logic is downloaded unchanged from a pinned commit.

local VERSION = "NIDAL-AUTOBOUNTY-UI-V2"
local AUTOBOUNTY_URL = "https://raw.githubusercontent.com/realkismile/RJRHub/9c4e91ee1112822b877b399dad079c3bd38b5ae6/AutoBounty"
local NIDAL_UI_URL = "https://raw.githubusercontent.com/ldindkeksox-hash/UI/32830ecaeec95ecbcc88c324861c24023c5f473b/ui.lua"

print("[Nidal Hub] " .. VERSION .. " starting")

local function ReplaceExactlyOnce(source, oldText, newText, label)
    local first, last = string.find(source, oldText, 1, true)
    if not first then
        error("[Nidal Hub V2] Patch not found: " .. label, 0)
    end
    if string.find(source, oldText, last + 1, true) then
        error("[Nidal Hub V2] Duplicate patch target: " .. label, 0)
    end
    return string.sub(source, 1, first - 1) .. newText .. string.sub(source, last + 1)
end

local function ReplaceAll(source, oldText, newText, label)
    local output = {}
    local cursor = 1
    local replacements = 0

    while true do
        local first, last = string.find(source, oldText, cursor, true)
        if not first then
            table.insert(output, string.sub(source, cursor))
            break
        end

        table.insert(output, string.sub(source, cursor, first - 1))
        table.insert(output, newText)
        cursor = last + 1
        replacements = replacements + 1
    end

    if replacements == 0 then
        error("[Nidal Hub V2] Patch not found: " .. label, 0)
    end

    return table.concat(output), replacements
end

if type(loadstring) ~= "function" then
    error("[Nidal Hub V2] This executor does not provide loadstring.", 0)
end

local ok, source = pcall(function()
    return game:HttpGet(AUTOBOUNTY_URL)
end)

if not ok or type(source) ~= "string" or #source < 10000 then
    error("[Nidal Hub V2] Could not download the pinned RJR source.", 0)
end

local oldUiUrl = "https://raw.githubusercontent.com/realkismile/RJRHub/refs/heads/main/UI"
local replacementCount
source, replacementCount = ReplaceAll(source, oldUiUrl, NIDAL_UI_URL, "UI dependency")

local oldWindow = [=[local Window = WindUI:CreateWindow({
    Title = "Auto Bounty",
    Author = T(".gg/rjrhub"),
    Folder = "AutoBountyMain",
    Size = UDim2.fromOffset(640, 520),
    Theme = "Dark",
    Font = "ComicNeueAngular",
    HideSearchBar = true,
    OpenButton = {
        Title = "RJR Hub",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        OnlyMobile = false,
        Draggable = true,
        OnlyIcon = false,
        Color = ColorSequence.new(
            Color3.fromHex("#FF4444"),
            Color3.fromHex("#FF8800")
        )
    }
})]=]

local newWindow = [=[WindUI:AddTheme({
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
    OpenButton = {
        Title = "Nidal Hub",
        Icon = "star",
        CornerRadius = UDim.new(0, 14),
        StrokeThickness = 2,
        Enabled = true,
        OnlyMobile = false,
        Draggable = true,
        OnlyIcon = false,
        Color = ColorSequence.new(
            Color3.fromRGB(151, 105, 255),
            Color3.fromRGB(30, 211, 235)
        ),
    },
    ToggleKey = Enum.KeyCode.RightShift,
})]=]

source = ReplaceExactlyOnce(source, oldWindow, newWindow, "window appearance")

local oldTabs = [=[local Tabs = {
    Discord = Window:Tab({ Title = "Discord" }),
    Bounty = Window:Tab({ Title = T("自动赏金") }),
    Skills = Window:Tab({ Title = T("技能配置") }),
    Attacks = Window:Tab({ Title = T("战斗设置") }),
    ESP = Window:Tab({ Title = "ESP" }),
    Server = Window:Tab({ Title = T("服务器") }),
    Settings = Window:Tab({ Title = T("设置") })
}]=]

local newTabs = [=[local Tabs = {
    Discord = Window:Tab({ Title = "Discord", Icon = "message-circle" }),
    Bounty = Window:Tab({ Title = T("自动赏金"), Icon = "target" }),
    Skills = Window:Tab({ Title = T("技能配置"), Icon = "sliders-horizontal" }),
    Attacks = Window:Tab({ Title = T("战斗设置"), Icon = "swords" }),
    ESP = Window:Tab({ Title = "ESP", Icon = "eye" }),
    Server = Window:Tab({ Title = T("服务器"), Icon = "server" }),
    Settings = Window:Tab({ Title = T("设置"), Icon = "settings" })
}]=]

source = ReplaceExactlyOnce(source, oldTabs, newTabs, "tab navigation")

if string.find(source, oldUiUrl, 1, true) then
    error("[Nidal Hub V2] An old RJR UI URL remains after patching.", 0)
end

local compiled, compileError = loadstring(source)
if type(compiled) ~= "function" then
    error("[Nidal Hub V2] Patched RJR source failed to compile: " .. tostring(compileError), 0)
end

print("[Nidal Hub] UI patched successfully; " .. tostring(replacementCount) .. " old UI references replaced")
return compiled()
