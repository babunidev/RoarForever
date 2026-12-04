local _, RF = ...
local L = RF.locale.ui
local panel

local function Checkbox(parent, label, x, y, onClick)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(26, 26)
    check:SetPoint("TOPLEFT", x, y)
    local text = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("LEFT", check, "RIGHT", 4, 0)
    text:SetText(label)
    check:SetScript("OnClick", function(self) onClick(self:GetChecked() and true or false) end)
    return check
end

local function BuildPanel()
    panel = CreateFrame("Frame", "RoarForeverOptions", UIParent, "BasicFrameTemplateWithInset")
    panel:SetSize(540, 581)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    panel.TitleText:SetText("Roar Forever")
    panel:Hide()
    table.insert(UISpecialFrames, "RoarForeverOptions")

    panel.master = Checkbox(panel, L.enabled, 18, -34, RF.SetAddonEnabled)
    panel.announce = Checkbox(panel, L.announce, 18, -65, function(enabled)
        RF.SettingsDB().announceTrain = enabled
    end)
    panel.minimap = Checkbox(panel, L.minimap, 18, -96, function(enabled)
        RF.SetMinimapButtonShown(enabled)
    end)
    local heading = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    heading:SetPoint("TOPLEFT", 24, -131)
    heading:SetText(L.emote)
    local previewHeading = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    previewHeading:SetPoint("TOPRIGHT", -53, -131)
    previewHeading:SetText(L.listen)

    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 18, -153)
    scroll:SetPoint("BOTTOMRIGHT", -40, 20)
    local content = CreateFrame("Frame", nil, scroll)
    local skyborneListen = {
        { key = "ursera", emote = "bearroar" },
        { key = "prideclaw", emote = "catroar" },
        { key = "galestrider", emote = "travelroar" },
    }
    content:SetSize(476, (#RF.order + #skyborneListen) * 31)
    scroll:SetScrollChild(content)
    panel.rows = {}
    for index, emote in ipairs(RF.order) do
        local key = emote
        local check = Checkbox(content, RF.locale.labels[key], 0, -(index - 1) * 31, function(enabled)
            RF.SettingsDB().emotes[key] = enabled
        end)
        panel.rows[key] = check
        local speaker = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
        speaker:SetSize(32, 25)
        speaker:SetPoint("TOPRIGHT", -4, -(index - 1) * 31)
        local icon = speaker:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("CENTER")
        icon:SetTexture("Interface\\Common\\VoiceChat-Speaker")
        speaker:SetScript("OnClick", function()
            if not RF.Preview(key) then print("Roar Forever: " .. L.failed) end
        end)
        speaker:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L.preview, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        speaker:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    for index, entry in ipairs(skyborneListen) do
        local y = -(#RF.order + index - 1) * 31
        local key = entry.key
        local check = Checkbox(content, RF.locale.labels[key], 0, y, function(enabled)
            RF.SettingsDB().emotes[key] = enabled
        end)
        panel.rows[key] = check
        local speaker = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
        speaker:SetSize(32, 25)
        speaker:SetPoint("TOPRIGHT", -4, y)
        local icon = speaker:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("CENTER")
        icon:SetTexture("Interface\\Common\\VoiceChat-Speaker")
        local formEmote = entry.emote
        speaker:SetScript("OnClick", function()
            if not RF.Preview(formEmote, "SkyborneFemale") then print("Roar Forever: " .. L.failed) end
        end)
        speaker:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L.preview, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        speaker:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    panel:SetScript("OnShow", function(self)
        self.master:SetChecked(RF.AddonEnabled())
        self.announce:SetChecked(RF.SettingsDB().announceTrain ~= false)
        self.minimap:SetChecked(RF.MinimapButtonShown())
        for emote, check in pairs(self.rows) do check:SetChecked(RF.EmoteEnabled(emote)) end
    end)
end

function RF.OpenOptions()
    if not panel then BuildPanel() end
    if panel:IsShown() then panel:Hide() else panel:Show() end
end

-- Minimap button. The saved table has LibDBIcon's shape (hide, minimapPos),
-- so both paths below read and write the same setting.
local ICON = "Interface\\AddOns\\RoarForever\\Media\\RoarForever"
local DEFAULT_ANGLE = 200
local dbIcon
local ownButton

local function MinimapDB()
    local db = RF.SettingsDB()
    if type(db.minimap) ~= "table" then db.minimap = {} end
    return db.minimap
end

local function ShowTooltip(tooltip)
    tooltip:AddLine("Roar Forever")
    tooltip:AddLine(L.minimapClick, 1, 1, 1)
    tooltip:AddLine(L.minimapDrag, 1, 1, 1)
end

-- Another addon may already have loaded LibDBIcon. Registering through it
-- makes the button behave like other library buttons for collectors and
-- broker displays. Roar Forever does not ship the library itself.
local function RegisterWithLibDBIcon()
    local stub = rawget(_G, "LibStub")
    if type(stub) ~= "table" then return nil end
    local ok, ldb = pcall(stub, "LibDataBroker-1.1", true)
    local okIcon, icon = pcall(stub, "LibDBIcon-1.0", true)
    if not ok or not okIcon or not ldb or not icon then return nil end
    local registered = pcall(function()
        local launcher = ldb:GetDataObjectByName("RoarForever") or ldb:NewDataObject("RoarForever", {
            type = "launcher",
            text = "Roar Forever",
            icon = ICON,
            OnClick = function() RF.OpenOptions() end,
            OnTooltipShow = ShowTooltip,
        })
        icon:Register("RoarForever", launcher, MinimapDB())
    end)
    return registered and icon or nil
end

local function PlaceOwnButton()
    local angle = math.rad(MinimapDB().minimapPos or DEFAULT_ANGLE)
    local x, y = math.cos(angle), math.sin(angle)
    local w = Minimap:GetWidth() / 2 + 5
    local h = Minimap:GetHeight() / 2 + 5
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    if shape == "SQUARE" then
        -- Push the point out to the square's edge, then clamp to it.
        local edge = math.max(math.abs(x), math.abs(y))
        x, y = x / edge, y / edge
    end
    ownButton:ClearAllPoints()
    ownButton:SetPoint("CENTER", Minimap, "CENTER", x * w, y * h)
end

local function DragOwnButton()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    px, py = px / scale, py / scale
    MinimapDB().minimapPos = math.deg(math.atan2(py - my, px - mx)) % 360
    PlaceOwnButton()
end

-- A named button parented to the minimap, built like a LibDBIcon button.
-- Minimap button collectors gather named minimap children like this one.
local function CreateOwnButton()
    local button = CreateFrame("Button", "RoarForeverMinimapButton", Minimap)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:SetSize(31, 31)
    button:RegisterForClicks("AnyUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local overlay = button:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")
    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetSize(20, 20)
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetPoint("TOPLEFT", 7, -5)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17)
    icon:SetTexture(ICON)
    icon:SetPoint("TOPLEFT", 7, -6)
    button.icon = icon
    button:SetScript("OnClick", function() RF.OpenOptions() end)
    button:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", DragOwnButton)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        ShowTooltip(GameTooltip)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return button
end

function RF.MinimapButtonShown()
    return MinimapDB().hide ~= true
end

function RF.SetMinimapButtonShown(shown)
    MinimapDB().hide = not shown
    if dbIcon then
        if shown then dbIcon:Show("RoarForever") else dbIcon:Hide("RoarForever") end
    elseif ownButton then
        if shown then ownButton:Show() else ownButton:Hide() end
    end
end

local function SetUpMinimapButton()
    if dbIcon or ownButton or not Minimap then return end
    dbIcon = RegisterWithLibDBIcon()
    if dbIcon then return end
    ownButton = CreateOwnButton()
    PlaceOwnButton()
    if not RF.MinimapButtonShown() then ownButton:Hide() end
end

-- Saved variables are only loaded by PLAYER_LOGIN, and by then every other
-- addon that might bring LibDBIcon has loaded too.
local loginFrame = CreateFrame("Frame")
loginFrame:RegisterEvent("PLAYER_LOGIN")
loginFrame:SetScript("OnEvent", SetUpMinimapButton)

-- The client's addon compartment calls this (## AddonCompartmentFunc).
function RoarForever_OnAddonCompartmentClick()
    RF.OpenOptions()
end
