-- Options.lua: the options window (switches, sliders, dropdowns).
-- Also listed under the game's Options > AddOns.
local _, ns = ...
local St, L = ns.St, ns.L

local format, floor = string.format, math.floor

local Options = {}
ns.Options = Options

local W = 380
local PAD = 16
local COL_W = (W - PAD * 2 - 8) / 2
local BAR_H, FOOT_H = 38, 66              -- title bar on top, button + hint at the bottom
local MIN_W, MIN_H, MAX_W, MAX_H = 340, 220, 760, 900

local frame
local controls = {}

local function Apply()
    local o = ns.db.opts
    controls.tooltip:SetChecked(o.tooltip)
    controls.tooltipPlaces:SetChecked(o.tooltipPlaces)
    controls.tooltipAH:SetChecked(o.tooltipAH)
    controls.realmOnly:SetChecked(o.realmOnly)
    controls.scale:SetValue(floor((o.scale or 1) * 100 + 0.5))
    controls.minimap:SetChecked(not o.minimapHide)
    controls.titleSurname:SetChecked(o.titleSurname == true)
    controls.style:Update()
    controls.corners:Update()
    controls.header:Update()
    controls.ahSource:Update()
end

local function Build()
    frame = St.Window("NibbelzStockOptionsFrame", W, 400, L["Options"], "options")
    frame:Place({ "CENTER", UIParent, "CENTER", 0, 60 })
    frame:SetFrameStrata("DIALOG")
    frame:Hide()
    tinsert(UISpecialFrames, "NibbelzStockOptionsFrame")

    local logo = frame.bar:CreateTexture(nil, "OVERLAY")
    logo:SetSize(16, 16)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")
    logo:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.title:ClearAllPoints()
    frame.title:SetPoint("LEFT", logo, "RIGHT", 6, 0)
    frame.title:SetText(St.BrandTitle(L["Options"]))

    -- The sections sit in a scroll area: the window can be made smaller than what's
    -- in it (mouse wheel scrolls) or wider (everything stretches).
    local scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", 0, -BAR_H)
    scroll:SetPoint("BOTTOMRIGHT", 0, FOOT_H)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(W, 1)
    scroll:SetScrollChild(content)
    local thumb = St.Fill(scroll, { 1, 1, 1, 0.18 }, "OVERLAY")
    thumb:SetWidth(3)
    local function UpdateThumb()
        local range = scroll:GetVerticalScrollRange()
        local h = scroll:GetHeight()
        if range <= 0.5 or h <= 0 then thumb:Hide() return end
        local th = math.max(20, h * h / (h + range))
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", -3, -(h - th) * scroll:GetVerticalScroll() / range)
        thumb:Show()
    end
    local function ScrollTo(v)
        scroll:SetVerticalScroll(math.max(0, math.min(scroll:GetVerticalScrollRange(), v)))
        UpdateThumb()
    end
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta) ScrollTo(self:GetVerticalScroll() - delta * 40) end)
    scroll:SetScript("OnSizeChanged", function(self, w)
        content:SetWidth(w)
        ScrollTo(self:GetVerticalScroll())
    end)
    scroll:SetScript("OnScrollRangeChanged", function(self) ScrollTo(self:GetVerticalScroll()) end)

    -- Sections fold: a click on the header hides / shows what's under it
    -- (saved in opts.optFolded); the window gets as tall as what's open, unless
    -- its height was set by dragging the grip.
    ns.db.opts.optFolded = ns.db.opts.optFolded or {}
    local sections = {}
    local body, y          -- the section being built and the height used in it
    local Layout

    local function Section(key, text)
        local header = CreateFrame("Button", nil, content)
        header:SetHeight(20)
        local arrow = St.Text(header, 12)
        arrow:SetPoint("LEFT", PAD - 2, 0)
        arrow:SetWidth(12)
        local fs = St.Section(header, text)
        fs:SetPoint("LEFT", arrow, "RIGHT", 2, 0)
        local line = St.Fill(header, { 1, 1, 1, 0.06 }, "BORDER")
        line:SetPoint("LEFT", fs, "RIGHT", 8, 0)
        line:SetPoint("RIGHT", header, "RIGHT", -PAD, 0)
        line:SetHeight(1)
        header:SetScript("OnClick", function()
            local folded = ns.db.opts.optFolded
            folded[key] = not folded[key] or nil
            Layout()
        end)
        header:SetScript("OnEnter", function() fs:SetTextColor(St.Accent()) end)
        header:SetScript("OnLeave", function() fs:SetTextColor(St.SectionColor()) end)
        body = CreateFrame("Frame", nil, content)
        y = 4
        sections[#sections + 1] = { key = key, header = header, arrow = arrow, body = body }
    end
    local function EndSection()
        sections[#sections].h = y + 4
    end
    local function Full(widget, h)
        widget:SetPoint("TOPLEFT", PAD, -y)
        widget:SetPoint("TOPRIGHT", -PAD, -y)
        y = y + h
    end
    local function Note(text)
        local fs = St.Text(body, 10)
        fs:SetPoint("TOPLEFT", PAD, -y)
        fs:SetPoint("RIGHT", body, "RIGHT", -PAD, 0)
        fs:SetWordWrap(true)
        fs:SetText(text)
        fs:SetTextColor(1, 1, 1, 0.5)
        y = y + 30
    end
    local function Switch(key, label)
        controls[key] = St.Checkbox(body, label, function(on)
            ns.db.opts[key] = on
            ns.Notify()
        end)
        Full(controls[key], 26)
    end

    -- Tooltip
    Section("tooltip", L["TOOLTIP"])
    Switch("tooltip", L["Show the counts in item tooltips"])
    Switch("tooltipPlaces", L["Split by bags / bank / mail"])
    Switch("tooltipAH", L["Show the AH value"])
    Switch("realmOnly", L["Only characters of this realm"])
    EndSection()

    -- Display
    Section("display", L["DISPLAY"])
    controls.scale = St.Slider(body, L["Window size"], 60, 150, 5,
        function(v) return v .. "%" end,
        function(v)
            ns.db.opts.scale = v / 100
            ns.Overview:ApplyScale()
        end)
    Full(controls.scale, 44)
    controls.titleSurname = St.Checkbox(body, L["Show the surname in window titles"], function(on)
        ns.db.opts.titleSurname = on or nil
        St.RefreshTitles()
    end)
    Full(controls.titleSurname, 26)
    controls.minimap = St.Checkbox(body, L["Show minimap button"], function(on)
        ns.Minimap:SetShown(on)
    end)
    Full(controls.minimap, 26)

    -- Where the AH value comes from: automatic = the first addon that knows a price.
    local function SourceLabel(key)
        for _, src in ipairs(ns.AH_SOURCES) do
            if src.key == key then return src.label end
        end
        return L["Automatic (newest scan)"]
    end
    controls.ahSource = St.Dropdown(body, W - PAD * 2, 22, function()
        return L["AH prices: "] .. SourceLabel(ns.db.opts.ahSource or "auto")
    end, function()
        local cur = ns.db.opts.ahSource or "auto"
        local function Pick(key)
            return function()
                ns.db.opts.ahSource = key
                ns.ResetPrices()
                controls.ahSource:Update()
                ns.Notify()
            end
        end
        local items = { { L["Automatic (newest scan)"], Pick("auto"), nil, cur == "auto" } }
        for _, src in ipairs(ns.AH_SOURCES) do
            local text = src.label
            if not src.available() then text = "|cff777777" .. text .. " (" .. L["not installed"] .. ")|r" end
            items[#items + 1] = { text, Pick(src.key), nil, cur == src.key }
        end
        return items
    end)
    Full(controls.ahSource, 28)

    -- Window style: a new style needs a UI reload.
    local function StyleLabel(key)
        local t = St.THEME_BY_KEY[key] or St.THEME_BY_KEY.nibbelz
        return L[t.label]
    end
    local function Reload()
        St.ReloadPrompt(L["The new window style is used after a UI reload. Reload now?"])
    end
    -- The six new colour sets first, then the Nibbelz style and Classic.
    controls.style = St.Dropdown(body, W - PAD * 2, 22, function()
        return L["Style: "] .. StyleLabel(ns.db.opts.theme)
    end, function()
        local items = {}
        for _, t in ipairs(St.THEMES) do
            local key = t.key
            items[#items + 1] = { L[t.label], function()
                if ns.db.opts.theme == key then return end
                ns.db.opts.theme = key
                controls.style:Update()
                controls.corners:Update()
                controls.header:Update()
                Reload()
            end, nil, key == ns.db.opts.theme }
        end
        return items
    end)
    Full(controls.style, 28)
    -- Corners and title bar of the six new styles (greyed for the others).
    local function IsNew()
        local t = St.THEME_BY_KEY[ns.db.opts.theme]
        return t and t.new
    end
    local function Choice(list, key)
        for _, c in ipairs(list) do
            if c.key == key then return c end
        end
        return list[1]
    end
    local function OptionMenu(prefix, list, optKey)
        local dd
        dd = St.Dropdown(body, W - PAD * 2, 22, function()
            local text = L[prefix] .. L[Choice(list, ns.db.opts[optKey]).label]
            if not IsNew() then text = "|cff777777" .. text .. "|r" end
            return text
        end, function()
            local items = {}
            for _, c in ipairs(list) do
                local key = c.key
                items[#items + 1] = { L[c.label], function()
                    if Choice(list, ns.db.opts[optKey]).key == key then return end
                    ns.db.opts[optKey] = key
                    dd:Update()
                    if IsNew() then Reload() end
                end, nil, key == Choice(list, ns.db.opts[optKey]).key }
            end
            if not IsNew() then
                items[#items + 1] = { "|cff777777" .. L["Only for the six new styles"] .. "|r", function() end }
            end
            return items
        end)
        return dd
    end
    controls.corners = OptionMenu("Corners: ", St.CORNERS, "corners")
    Full(controls.corners, 28)
    controls.header = OptionMenu("Title bar: ", St.HEADERS, "header")
    Full(controls.header, 28)
    local choose = St.Button(body, L["Choose your style"], W - PAD * 2, 22, function() ns.StyleChoice:Show() end)
    Full(choose, 28)
    EndSection()

    -- Characters
    Section("characters", L["CHARACTERS"])
    Note(L["Bank and mail are read when you open them. Mail you send to your own characters is counted right away."])
    local forget
    forget = St.Dropdown(body, COL_W, 22, function() return L["Forget a character..."] end, function()
        local items = {}
        for _, entry in ipairs(ns.SortedChars()) do
            local key, c = entry.key, entry.c
            items[#items + 1] = { ns.CharLabel(c), function()
                St.Confirm(format(L["Forget all data of %s?"], ns.CharLabel(c)), function()
                    ns.ForgetChar(key)
                    if ns.Overview then ns.Overview:Refresh() end
                end)
            end }
        end
        return items
    end)
    -- Two halves of the width, whatever the width is.
    forget:SetPoint("TOPLEFT", PAD, -y)
    forget:SetPoint("RIGHT", body, "CENTER", -4, 0)
    local rescan = St.Button(body, L["Rescan now"], COL_W, 22, function()
        ns.ScanBags()
        ns.ScanBank()
        ns.ScanMail()
        ns.Print(L["Bags scanned."])
    end)
    rescan:SetPoint("TOPLEFT", body, "TOP", 4, -y)
    rescan:SetPoint("RIGHT", -PAD, 0)
    y = y + 28
    EndSection()

    -- Always visible at the bottom.
    local open = St.Button(frame, L["Open overview"], W - PAD * 2, 24, function() ns.Overview:Toggle() end)
    open:SetActive(true)
    open:SetPoint("BOTTOMLEFT", PAD, 32)
    open:SetPoint("BOTTOMRIGHT", -PAD, 32)
    local hint = St.Text(frame, 10)
    hint:SetText("/stock   ·   /stock <item>   ·   /stock options   ·   /stock style")
    hint:SetTextColor(1, 1, 1, 0.35)
    hint:SetPoint("BOTTOMLEFT", PAD, 12)
    hint:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)

    -- Headers one under the other, an open section's content below its header.
    Layout = function()
        local folded = ns.db.opts.optFolded
        local cy = 0
        for _, s in ipairs(sections) do
            s.header:ClearAllPoints()
            s.header:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -cy)
            s.header:SetPoint("RIGHT", content, "RIGHT", 0, 0)
            cy = cy + 22
            local isOpen = not folded[s.key]
            s.arrow:SetText(isOpen and "-" or "+")
            s.arrow:SetTextColor(1, 1, 1, 0.5)
            s.body:ClearAllPoints()
            if isOpen then
                s.body:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -cy)
                s.body:SetPoint("RIGHT", content, "RIGHT", 0, 0)
                s.body:SetHeight(s.h)
                s.body:Show()
                cy = cy + s.h + 4
            else
                s.body:Hide()
                cy = cy + 4
            end
        end
        content:SetHeight(cy)
        if not frame.sizing then
            frame:SetHeight(frame:UserHeight() or math.min(MAX_H, BAR_H + cy + FOOT_H))
        end
        frame.defaultH = BAR_H + cy + FOOT_H   -- double-click on the grip: fit to what's open
        ScrollTo(scroll:GetVerticalScroll())
    end
    frame:HookScript("OnShow", Apply)
    St.Resizable(frame, MIN_W, MIN_H, MAX_W, MAX_H, function() Layout() end)   -- before Layout: it uses frame:UserHeight()
    frame:HookScript("OnSizeChanged", UpdateThumb)
    Layout()
end

-- An entry under Options > AddOns that opens the window.
local function RegisterBlizzard()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    panel.name = "Nibbelz Stock"
    local title = St.Text(panel, 16)
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cff0cd29fNibbelz|r Stock")
    local note = St.Text(panel, 11)
    note:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    note:SetText(L["Settings are in their own window."])
    note:SetTextColor(1, 1, 1, 0.7)
    local open = St.Button(panel, L["Open options"], 180, 24, function()
        if SettingsPanel and SettingsPanel:IsShown() then pcall(HideUIPanel, SettingsPanel) end
        Options:Open()
    end)
    open:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -14)
    local category = Settings.RegisterCanvasLayoutCategory(panel, "Nibbelz Stock")
    Settings.RegisterAddOnCategory(category)
end

function Options:Init()
    Build()
    pcall(RegisterBlizzard)
end

-- After a change from elsewhere (the style choice): show the current values.
function Options:Sync()
    if frame and frame:IsShown() then Apply() end
end

function Options:Open()
    if not frame then return end
    frame:Show()
    frame:Raise()
end

function Options:Toggle()
    if not frame then return end
    if frame:IsShown() then frame:Hide() else self:Open() end
end
