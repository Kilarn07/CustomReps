local ADDON_NAME = ...

local db
local mainFrame
local emptyText
local rows = {}
local ShowQuestJournal
local ShowRepDetail
local ShowImportList
local RefreshList
local CountRepQuests

local BAR_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"
local QUEST_JOURNAL_ICON = "Interface\\Icons\\INV_Misc_Book_09"
local LOGO_TEXTURE = "Interface\\AddOns\\CustomReps\\Media\\Logo"
local LOGOMINIMAP_TEXTURE = "Interface\\AddOns\\CustomReps\\Media\\Logo_low_pixel_bg"
local atan2 = math.atan2 or math.atan
local BACKDROP_TEMPLATE = BackdropTemplateMixin and "BackdropTemplate" or nil
local PANEL_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true,
    tileSize = 32,
    edgeSize = 32,
    insets = { left = 8, right = 8, top = 8, bottom = 8 },
}
local RED_BUTTON_UP = "Interface\\Buttons\\UI-DialogBox-Button-Up"
local RED_BUTTON_DOWN = "Interface\\Buttons\\UI-DialogBox-Button-Down"
local ROW_HEIGHT = 40
local ROW_SPACING = 8
local FRAME_WIDTH = 300
local QUEST_FRAME_WIDTH = 320
local MAIN_HEADER = 84

local MIN_VALUE = -42000
local MAX_VALUE = 42000

local STANDINGS = {
    { name = "Haïe",      color = { 0.8, 0, 0 },          min = -42000, max = -6000 },
    { name = "Inamicale", color = { 0.8, 0, 0 },          min = -6000,  max = -3000 },
    { name = "Incertain", color = { 0.75, 0.27, 0 },      min = -3000,  max = 0 },
    { name = "Neutre",    color = { 0.9, 0.7, 0 },        min = 0,      max = 3000 },
    { name = "Amicale",   color = { 0, 0.6, 0.1 },        min = 3000,   max = 9000 },
    { name = "Honorée",   color = { 0, 0.6, 0.1 },        min = 9000,   max = 21000 },
    { name = "Révérée",   color = { 0, 0.6, 0.1 },        min = 21000,  max = 42000 },
    { name = "Exaltée",   color = { 0, 0.6, 0.1 },        min = 42000,  max = 42000 },
}

local function SetTextureColor(tex, r, g, b, a)
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a)
    else
        tex:SetTexture(r, g, b, a)
    end
end

local function BuildRedButton(parent, name, text, width)
    local btn = CreateFrame("Button", name, parent)
    btn:SetSize(width or 100, 32)
    btn:SetNormalTexture(RED_BUTTON_UP)
    btn:SetPushedTexture(RED_BUTTON_DOWN)
    btn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("CENTER", btn, "CENTER", 0, 2)
    fs:SetText(text)
    btn.text = fs
    return btn
end

local function BuildPanelBase(frame, r, g, b, a)
    local base = frame:CreateTexture(nil, "BACKGROUND")
    base:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -12)
    base:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 12)
    SetTextureColor(base, r or 0.05, g or 0.045, b or 0.04, a or 0.95)
    return base
end



local function GetCharacterKey()
    local name, realm = UnitFullName("player")
    if not name or name == "" then
        name = GetUnitName("player", true)
    end
    if not realm or realm == "" then
        realm = GetRealmName()
    end
    if not name or name == "" then
        name = "Joueur"
    end
    if not realm or realm == "" then
        realm = "Royaume"
    end
    return name .. " - " .. realm
end

local function EnsureDB()
    if type(CustomRepsDB) ~= "table" then
        CustomRepsDB = {}
    end
    if type(CustomRepsDB.characters) ~= "table" then
        CustomRepsDB.characters = {}
    end
    if CustomRepsDB.reputations or CustomRepsDB.quests or CustomRepsDB.order then
        local migrated = {}
        for k, v in pairs(CustomRepsDB) do
            if k ~= "characters" then
                migrated[k] = v
            end
        end
        CustomRepsDB.characters[GetCharacterKey()] = migrated
        CustomRepsDB.reputations = nil
        CustomRepsDB.quests = nil
        CustomRepsDB.order = nil
    end
    db = CustomRepsDB.characters[GetCharacterKey()]
    if type(db) ~= "table" then
        db = {}
        CustomRepsDB.characters[GetCharacterKey()] = db
    end
    if type(db.reputations) ~= "table" then
        db.reputations = {}
    end
    if type(db.quests) ~= "table" then
        db.quests = {}
    end
    if type(db.order) ~= "table" then
        db.order = {}
    end
    local known = {}
    for i = #db.order, 1, -1 do
        if not db.reputations[db.order[i]] or known[db.order[i]] then
            table.remove(db.order, i)
        else
            known[db.order[i]] = true
        end
    end
    for name in pairs(db.reputations) do
        if not known[name] then
            table.insert(db.order, name)
        end
    end
    for _, rep in pairs(db.reputations) do
        rep.value = math.max(MIN_VALUE, math.min(MAX_VALUE, rep.value or 0))
        rep.goal = nil
    end
end

local function GetSortedNames()
    local names = {}
    local seen = {}
    for _, name in ipairs(db.order) do
        if db.reputations[name] and not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end
    local rest = {}
    for name in pairs(db.reputations) do
        if not seen[name] then
            table.insert(rest, name)
        end
    end
    table.sort(rest, function(a, b)
        return string.lower(a) < string.lower(b)
    end)
    for _, name in ipairs(rest) do
        table.insert(names, name)
    end
    return names
end

local function GetStanding(value)
    for i = 1, #STANDINGS do
        if value < STANDINGS[i].max then
            return STANDINGS[i]
        end
    end
    return STANDINGS[#STANDINGS]
end

local function AddPoints(name, amount)
    local rep = db.reputations[name]
    if not rep then
        return
    end
    rep.value = math.max(MIN_VALUE, math.min(MAX_VALUE, rep.value + amount))
end

local function RemoveRep(name)
    db.reputations[name] = nil
    for i, n in ipairs(db.order) do
        if n == name then
            table.remove(db.order, i)
            break
        end
    end
    if db.quests then
        for i = #db.quests, 1, -1 do
            if db.quests[i].rep == name then
                table.remove(db.quests, i)
            end
        end
    end
end

local function CreateRep(name)
    name = strtrim(name)
    if name == "" or db.reputations[name] then
        return false
    end
    db.reputations[name] = { value = 0 }
    table.insert(db.order, name)
    return true
end

local function MoveRep(name, delta)
    for i, n in ipairs(db.order) do
        if n == name then
            local j = i + delta
            if j >= 1 and j <= #db.order then
                db.order[i], db.order[j] = db.order[j], db.order[i]
            end
            return
        end
    end
end

local function ConfirmRemoveRep(name)
    if CountRepQuests(name) > 0 then
        StaticPopup_Show("CUSTREP_REMOVE_QUESTS", name, CountRepQuests(name), name)
    else
        StaticPopup_Show("CUSTREP_REMOVE", name, nil, name)
    end
end

local function BuildRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row:SetWidth(FRAME_WIDTH - 20)
    row:SetHeight(ROW_HEIGHT)

    row.nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.nameText:SetPoint("TOPLEFT", row, "TOPLEFT", 36, -1)
    row.nameText:SetJustifyH("LEFT")

    row.totalText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.totalText:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, -1)

    local bar = CreateFrame("StatusBar", nil, row)
    bar:SetHeight(16)
    bar:SetPoint("TOPLEFT", row, "TOPLEFT", 36, -17)
    bar:SetPoint("RIGHT", row, "RIGHT", -52, 0)
    bar:SetMinMaxValues(0, 1)
    bar:SetStatusBarTexture(BAR_TEXTURE)
    row.bar = bar

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    SetTextureColor(bg, 0.08, 0.08, 0.08, 0.8)

    local barText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    barText:SetAllPoints(bar)
    barText:SetJustifyH("CENTER")
    barText:SetJustifyV("MIDDLE")
    row.barText = barText

    local function BuildArrow(x, delta, tooltip)
        local arrow = CreateFrame("Button", nil, row)
        arrow:SetSize(14, 16)
        arrow:SetPoint("TOPLEFT", row, "TOPLEFT", x, -17)
        arrow.moveDelta = delta
        local tex = arrow:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints(arrow)
        tex:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
        if delta == -1 then
            tex:SetTexCoord(1, 0, 0, 0, 1, 1, 0, 1)
        else
            tex:SetTexCoord(0, 1, 1, 1, 0, 0, 1, 0)
        end
        arrow:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:SetText(tooltip, 1, 1, 1)
            GameTooltip:Show()
        end)
        arrow:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        arrow:SetScript("OnClick", function(self)
            local name = self:GetParent().repName
            if name then
                MoveRep(name, delta)
                RefreshList()
            end
        end)
        return arrow
    end
    BuildArrow(0, -1, "Monter")
    BuildArrow(16, 1, "Descendre")

    local journalBtn = CreateFrame("Button", nil, row)
    journalBtn:SetSize(20, 20)
    journalBtn:SetPoint("LEFT", bar, "RIGHT", 6, 0)
    local journalTex = journalBtn:CreateTexture(nil, "ARTWORK")
    journalTex:SetAllPoints(journalBtn)
    journalTex:SetTexture(QUEST_JOURNAL_ICON)
    journalBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("Journal de quêtes", 1, 1, 1)
        GameTooltip:Show()
    end)
    journalBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    journalBtn:SetScript("OnClick", function(self)
        local name = self:GetParent().repName
        if name and ShowQuestJournal then
            ShowQuestJournal(name)
        end
    end)

    bar:EnableMouse(true)
    bar:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then
            local name = self:GetParent().repName
            if name and ShowRepDetail then
                ShowRepDetail(name)
            end
        end
    end)
    bar:SetScript("OnEnter", function(self)
        local name = self:GetParent().repName
        local rep = name and db.reputations[name]
        if not rep then
            return
        end
        local st = GetStanding(rep.value)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(name, 1, 1, 1)
        GameTooltip:AddLine(st.name, unpack(st.color))
        if st.max > st.min then
            GameTooltip:AddLine(format("Progression vers %s : %d / %d", GetStanding(st.max).name, rep.value - st.min, st.max - st.min))
        else
            GameTooltip:AddLine("Palier maximum atteint")
        end
        GameTooltip:AddLine(format("Total : %d points", rep.value))
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("|cff33ff33Clic droit|r : détails, description et édition", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    bar:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return row
end

local function UpdateRow(row)
    local rep = row.repName and db.reputations[row.repName]
    if not rep then
        return
    end
    local st = GetStanding(rep.value)
    local span = st.max - st.min
    local ratio
    if span <= 0 then
        ratio = 1
    else
        ratio = math.max(0, math.min(1, (rep.value - st.min) / span))
    end

    row.nameText:SetText(row.repName)
    row.totalText:SetText(format("Total : %d", rep.value))

    if span <= 0 then
        row.barText:SetText(st.name .. ", maximum")
    else
        row.barText:SetText(format("%s, %d/%d", st.name, rep.value - st.min, span))
    end

    row.bar:SetMinMaxValues(0, 1)
    row.bar:SetValue(ratio)
    row.bar:SetStatusBarColor(unpack(st.color))
end

RefreshList = function()
    if not mainFrame then
        return
    end

    local count = 0
    for _, name in ipairs(GetSortedNames()) do
        local row = rows[name]
        if not row then
            row = BuildRow(mainFrame)
            rows[name] = row
        end
        row.repName = name
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 14, -MAIN_HEADER - count * (ROW_HEIGHT + ROW_SPACING))
        row:Show()
        UpdateRow(row)
        count = count + 1
    end

    for name, row in pairs(rows) do
        if not db.reputations[name] then
            row.repName = nil
            row:Hide()
        end
    end

    if count == 0 then
        emptyText:Show()
        mainFrame:SetHeight(MAIN_HEADER + 50)
    else
        emptyText:Hide()
        mainFrame:SetHeight(MAIN_HEADER + count * ROW_HEIGHT + (count - 1) * ROW_SPACING + 12)
    end
end

local function ShowList()
    mainFrame:Show()
    local ok, err = pcall(RefreshList)
    if not ok then
        print("|cffff3333Réputations perso :|r erreur d'affichage : " .. tostring(err))
    end
end

local function ToggleList()
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        ShowList()
    end
end

local function BuildLogo(parent, size)
    local logo = CreateFrame("Frame", nil, parent)
    logo:SetSize(size, size)

    local tex = logo:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints(logo)
    tex:SetTexture(LOGO_TEXTURE)

    return logo
end

local function BuildMinimapButton()
    local mm = CreateFrame("Button", "CustomRepsMinimapButton", Minimap)
    mm:SetFrameStrata("MEDIUM")
    mm:SetSize(31, 31)
    mm:SetFrameLevel(8)
    mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local icon = mm:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(LOGOMINIMAP_TEXTURE)
    icon:SetSize(24, 24)
    icon:SetPoint("CENTER", mm, "CENTER", 0, 0)

    local halo = mm:CreateTexture(nil, "ARTWORK")
    halo:SetSize(32, 32)
    halo:SetPoint("CENTER", mm, "CENTER", 0, 0)
    halo:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight")
    halo:SetBlendMode("ADD")
    halo:SetVertexColor(0.45, 0.65, 1)
    halo:SetAlpha(0.7)
    halo:SetDrawLayer("ARTWORK", 1)
    halo:Hide()

    local border = mm:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", mm, "TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    local function UpdatePosition()
        local angle = math.rad(db.minimapAngle or 220)
        mm:ClearAllPoints()
        mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * 78, math.sin(angle) * 78)
    end
    UpdatePosition()

    mm:RegisterForDrag("LeftButton")
    mm:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function(self)
            local mx, my = Minimap:GetCenter()
            local scale = Minimap:GetEffectiveScale()
            local px, py = GetCursorPosition()
            px, py = px / scale, py / scale
            db.minimapAngle = math.deg(atan2(py - my, px - mx)) % 360
            UpdatePosition()
        end)
    end)
    mm:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    mm:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText("Réputations Perso", 1, 1, 1)
        GameTooltip:AddLine("|cff33ff33Clic gauche|r : ouvrir / fermer", 0.8, 0.8, 0.8)
        GameTooltip:AddLine("|cff33ff33Glisser|r : déplacer le bouton", 0.8, 0.8, 0.8)
        GameTooltip:Show()
        halo:Show()
    end)
    mm:SetScript("OnLeave", function()
        GameTooltip:Hide()
        halo:Hide()
    end)
    mm:SetScript("OnClick", function(self, button)
        ToggleList()
    end)
end

local function BuildMainFrame()
    mainFrame = CreateFrame("Frame", "CustomRepsFrame", UIParent, BACKDROP_TEMPLATE)
    mainFrame:SetSize(FRAME_WIDTH, 112)
    mainFrame:SetPoint("CENTER")
    mainFrame:SetFrameStrata("DIALOG")
    mainFrame:SetClampedToScreen(true)
    mainFrame:SetMovable(true)
    mainFrame:EnableMouse(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:SetScript("OnDragStart", mainFrame.StartMoving)
    mainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        db.x = self:GetLeft()
        db.y = self:GetBottom()
    end)
    mainFrame:SetScript("OnHide", function()
        GameTooltip:Hide()
    end)
    mainFrame:SetBackdrop(PANEL_BACKDROP)
    mainFrame:SetBackdropColor(1, 1, 1, 1)
    BuildPanelBase(mainFrame)

    local title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", mainFrame, "TOP", 0, -10)
    title:SetText("CustomRep")

    local close = CreateFrame("Button", nil, mainFrame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function()
        mainFrame:Hide()
    end)

    local logo = BuildLogo(mainFrame, 48)
    logo:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 14, -26)
	
    local createButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    createButton:SetSize(190, 22)
    createButton:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 74, -24)
    createButton:SetText("Créer une nouvelle réputation")
    createButton:SetScript("OnClick", function()
        StaticPopup_Show("CUSTREP_CREATE_REP")
    end)

    local importButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    importButton:SetSize(190, 22)
    importButton:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 74, -52)
    importButton:SetText("Importer une réputation")
    importButton:SetScript("OnClick", function()
        if ShowImportList then
            ShowImportList()
        end
    end)

    local separator = mainFrame:CreateTexture(nil, "ARTWORK")
    separator:SetSize(272, 2)
    separator:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 14, -78)
    SetTextureColor(separator, 1, 0.82, 0, 0.35)

    emptyText = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    emptyText:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 16, -MAIN_HEADER)
    emptyText:SetPoint("RIGHT", mainFrame, "RIGHT", -16, 0)
    emptyText:SetJustifyH("LEFT")
    emptyText:SetText("Aucune réputation. Créez-en une ci-dessus.")
    emptyText:Hide()
end

-- ===== Journal de quêtes =====

local questFrame
local questContent
local questWidgets = {}
local currentJournalRep
local questScroll
local questListContent
local currentJournalFilter = "open"

CountRepQuests = function(name)
    local n = 0
    for _, q in ipairs(db.quests) do
        if q.rep == name then
            n = n + 1
        end
    end
    return n
end

local questFormFrame
local questFormTitle
local questFormWidgets = {}
local questFormFields = {}
local editingQuest

local ShowQuestForm
local ShowQuestDetail
local ShowQuestList
local CompleteQuest

local function SafeCall(fn)
    local ok, err = pcall(fn)
    if not ok then
        print("|cffff3333Réputations perso :|r erreur d'affichage : " .. tostring(err))
    end
end

local function WipeWidgets(store)
    for _, w in ipairs(store) do
        w:Hide()
        w:SetParent(nil)
    end
    for i = #store, 1, -1 do
        store[i] = nil
    end
end

local function GetRepQuests(rep)
    local list = {}
    for _, q in ipairs(db.quests) do
        if q.rep == rep then
            table.insert(list, q)
        end
    end
    return list
end

local function BuildMultiLineEditBox(parent, width, height, name, onGrow)
    local box = CreateFrame("Frame", nil, parent, BACKDROP_TEMPLATE)
    box:SetSize(width, height)
    box:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 12,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    box:SetBackdropColor(0, 0, 0, 0.6)
    box:SetBackdropBorderColor(0.6, 0.5, 0.2, 0.8)

    local boxBase = box:CreateTexture(nil, "BACKGROUND")
    boxBase:SetPoint("TOPLEFT", box, "TOPLEFT", 2, -2)
    boxBase:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -2, 2)
    SetTextureColor(boxBase, 0.02, 0.02, 0.02, 0.75)

    local eb = CreateFrame("EditBox", name, box)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetFontObject("GameFontHighlight")
    eb:SetTextInsets(4, 6, 4, 3)
    eb:SetPoint("TOPLEFT", box, "TOPLEFT", 3, -3)
    eb:SetPoint("TOPRIGHT", box, "TOPRIGHT", -8, -3)
    eb:SetHeight(height - 6)
    eb:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)
    eb:SetScript("OnCursorChanged", function(self, _, y, _, h)
        local want = -y + h + 6
        if want > box:GetHeight() then
            box:SetHeight(want)
            self:SetHeight(want - 6)
            if onGrow then
                onGrow()
            end
        end
    end)
    eb:SetScript("OnEditFocusGained", function()
        box:SetBackdropBorderColor(1, 0.82, 0, 1)
    end)
    eb:SetScript("OnEditFocusLost", function()
        box:SetBackdropBorderColor(0.6, 0.5, 0.2, 0.8)
    end)
    box:SetScript("OnMouseDown", function()
        eb:SetFocus()
    end)

    box.editBox = eb
    return box
end

local function BuildDropdown(parent, width, options, initial, name)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(width, 22)
    holder:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)

    local btn = CreateFrame("Button", name, holder, "UIPanelButtonTemplate")
    btn:SetAllPoints(holder)

    local current = initial
    btn:SetText(current or "-")

    local popup
    btn:SetScript("OnClick", function()
        if popup then
            popup:Hide()
            popup:SetParent(nil)
            popup = nil
            return
        end
        popup = CreateFrame("Frame", nil, holder, BACKDROP_TEMPLATE)
        popup:SetFrameStrata("TOOLTIP")
        popup:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        popup:SetBackdropColor(0, 0, 0, 0.95)
        local popupBase = popup:CreateTexture(nil, "BACKGROUND")
        popupBase:SetAllPoints(popup)
        SetTextureColor(popupBase, 0.02, 0.02, 0.02, 0.95)
        popup:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -4)
        popup:SetWidth(width)
        popup:SetHeight(#options * 20 + 8)
        for i, opt in ipairs(options) do
            local ob = CreateFrame("Button", nil, popup)
            ob:SetSize(width - 8, 20)
            ob:SetPoint("TOPLEFT", popup, "TOPLEFT", 4, -4 - (i - 1) * 20)
            local txt = ob:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            txt:SetAllPoints(ob)
            txt:SetText(opt)
            ob:SetScript("OnClick", function()
                current = opt
                btn:SetText(opt)
                popup:Hide()
                popup:SetParent(nil)
                popup = nil
            end)
        end
        popup:Show()
    end)

    holder.GetSelected = function()
        return current
    end
    return holder
end

CompleteQuest = function(quest)
    if quest.done then
        return
    end
    quest.done = true
    AddPoints(quest.rep, quest.reward)
    RefreshList()
    SafeCall(function()
        ShowQuestDetail(quest)
    end)
    print(format("|cff33ff33Réputations perso :|r quête « %s » terminée ! |cff33ff33+%d|r points de réputation « %s ».", quest.title, quest.reward, quest.rep))
end

-- ===== Fenêtre réputation (clic droit) =====

local repFrame
local repTitle
local repBar
local repBarText
local repDescText
local repContent
local repEditContent
local repNameBox
local repDescBox
local repValueBox
local currentRep

local ShowRepEdit

local function BuildRepFrame()
    repFrame = CreateFrame("Frame", "CustomRepsRepFrame", UIParent, BACKDROP_TEMPLATE)
    repFrame:SetSize(QUEST_FRAME_WIDTH, 160)
    repFrame:SetPoint("CENTER", 0, 120)
    repFrame:SetFrameStrata("DIALOG")
    repFrame:SetClampedToScreen(true)
    repFrame:SetMovable(true)
    repFrame:EnableMouse(true)
    repFrame:RegisterForDrag("LeftButton")
    repFrame:SetScript("OnDragStart", repFrame.StartMoving)
    repFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        db.rX = self:GetLeft()
        db.rY = self:GetBottom()
    end)
    repFrame:SetScript("OnHide", function()
        GameTooltip:Hide()
    end)
    repFrame:SetBackdrop(PANEL_BACKDROP)
    repFrame:SetBackdropColor(1, 1, 1, 1)
    BuildPanelBase(repFrame)

    repTitle = repFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    repTitle:SetPoint("TOPLEFT", repFrame, "TOPLEFT", 16, -12)
    repTitle:SetJustifyH("LEFT")

    local close = CreateFrame("Button", nil, repFrame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", repFrame, "TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function()
        repFrame:Hide()
    end)

    repContent = CreateFrame("Frame", "CustomRepsRepContent", repFrame)
    repContent:SetAllPoints(repFrame)

    repBar = CreateFrame("StatusBar", nil, repContent)
    repBar:SetHeight(18)
    repBar:SetPoint("TOPLEFT", repContent, "TOPLEFT", 12, -34)
    repBar:SetPoint("RIGHT", repContent, "RIGHT", -12, 0)
    repBar:SetMinMaxValues(0, 1)
    repBar:SetStatusBarTexture(BAR_TEXTURE)

    local bg = repBar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(repBar)
    SetTextureColor(bg, 0.08, 0.08, 0.08, 0.8)

    repBarText = repBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    repBarText:SetAllPoints(repBar)
    repBarText:SetJustifyH("CENTER")
    repBarText:SetJustifyV("MIDDLE")

    local descLabel = repContent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    descLabel:SetPoint("TOPLEFT", repContent, "TOPLEFT", 16, -62)
    descLabel:SetJustifyH("LEFT")
    descLabel:SetText("Description :")

    repDescText = repContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    repDescText:SetPoint("TOPLEFT", repContent, "TOPLEFT", 16, -76)
    repDescText:SetPoint("RIGHT", repContent, "RIGHT", -16, 0)
    repDescText:SetJustifyH("LEFT")

    local editBtn = BuildRedButton(repContent, "CustomRepsRepEditButton", "Editer", 90)
    editBtn:SetPoint("BOTTOMLEFT", repFrame, "BOTTOMLEFT", 14, 14)
    editBtn:SetScript("OnClick", function()
        SafeCall(function()
            ShowRepEdit(currentRep)
        end)
    end)

    local delBtn = BuildRedButton(repContent, "CustomRepsRepDeleteButton", "Supprimer", 110)
    delBtn:SetPoint("LEFT", editBtn, "RIGHT", 10, 0)
    delBtn:SetScript("OnClick", function()
        ConfirmRemoveRep(currentRep)
    end)

    repEditContent = CreateFrame("Frame", "CustomRepsRepEditContent", repFrame)
    repEditContent:SetAllPoints(repFrame)
    repEditContent:Hide()

    local nameLabel = repEditContent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    nameLabel:SetPoint("TOPLEFT", repEditContent, "TOPLEFT", 16, -32)
    nameLabel:SetJustifyH("LEFT")
    nameLabel:SetText("Nom :")

    repNameBox = CreateFrame("EditBox", "CustomRepsRepNameBox", repEditContent, "InputBoxTemplate")
    repNameBox:SetSize(200, 22)
    repNameBox:SetPoint("TOPLEFT", repEditContent, "TOPLEFT", 12, -46)
    repNameBox:SetAutoFocus(false)
    repNameBox:SetMaxLetters(40)

    local formDescLabel = repEditContent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    formDescLabel:SetPoint("TOPLEFT", repEditContent, "TOPLEFT", 16, -76)
    formDescLabel:SetJustifyH("LEFT")
    formDescLabel:SetText("Description :")

    local function SyncRepEditHeight()
        repFrame:SetHeight(180 + repDescBox:GetHeight())
    end

    repDescBox = BuildMultiLineEditBox(repEditContent, QUEST_FRAME_WIDTH - 32, 84, "CustomRepsRepDescBox", SyncRepEditHeight)
    repDescBox:SetPoint("TOPLEFT", repEditContent, "TOPLEFT", 16, -92)

    local valueLabel = repEditContent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    valueLabel:SetPoint("TOPLEFT", repDescBox, "BOTTOMLEFT", 0, -8)
    valueLabel:SetJustifyH("LEFT")
    valueLabel:SetText("Valeur actuelle :")

    repValueBox = CreateFrame("EditBox", "CustomRepsRepValueBox", repEditContent, "InputBoxTemplate")
    repValueBox:SetSize(80, 22)
    repValueBox:SetPoint("TOPLEFT", valueLabel, "BOTTOMLEFT", 0, -2)
    repValueBox:SetAutoFocus(false)
    repValueBox:SetMaxLetters(9)
    repValueBox:SetNumeric(true)

    local saveBtn = CreateFrame("Button", "CustomRepsRepSaveButton", repEditContent, "UIPanelButtonTemplate")
    saveBtn:SetSize(110, 22)
    saveBtn:SetPoint("TOPLEFT", repValueBox, "BOTTOMLEFT", 0, -12)
    saveBtn:SetText("Enregistrer")

    local cancelBtn = CreateFrame("Button", nil, repEditContent, "UIPanelButtonTemplate")
    cancelBtn:SetSize(70, 22)
    cancelBtn:SetPoint("LEFT", saveBtn, "RIGHT", 8, 0)
    cancelBtn:SetText("Annuler")
    cancelBtn:SetScript("OnClick", function()
        SafeCall(function()
            ShowRepDetail(currentRep)
        end)
    end)

    saveBtn:SetScript("OnClick", function()
        local data = db.reputations[currentRep]
        if not data then
            return
        end
        local newName = strtrim(repNameBox:GetText())
        if newName == "" then
            print("|cffff3333Réputations perso :|r le nom de la réputation est requis.")
            return
        end
        if newName ~= currentRep then
            if db.reputations[newName] then
                print("|cffff3333Réputations perso :|r une réputation porte déjà ce nom.")
                return
            end
            db.reputations[newName] = data
            db.reputations[currentRep] = nil
            for i, n in ipairs(db.order) do
                if n == currentRep then
                    db.order[i] = newName
                    break
                end
            end
            for _, q in ipairs(db.quests) do
                if q.rep == currentRep then
                    q.rep = newName
                end
            end
            if rows[currentRep] then
                rows[currentRep].repName = nil
                rows[currentRep]:Hide()
                rows[currentRep] = nil
            end
            if currentJournalRep == currentRep then
                currentJournalRep = newName
            end
            currentRep = newName
        end
        local value = tonumber(repValueBox:GetText())
        if not value then
            print("|cffff3333Réputations perso :|r la valeur actuelle doit être une valeur numérique.")
            return
        end
        data.value = math.max(MIN_VALUE, math.min(MAX_VALUE, math.floor(value)))
        data.desc = repDescBox.editBox:GetText()
        RefreshList()
        print("|cff33ff33Réputations perso :|r réputation « " .. currentRep .. " » mise à jour.")
        SafeCall(function()
            ShowRepDetail(currentRep)
        end)
    end)

    repFrame:Hide()
end

ShowRepDetail = function(rep)
    local data = rep and db.reputations[rep]
    if not data then
        return
    end
    currentRep = rep
    if not repFrame then
        BuildRepFrame()
    end
    repContent:Show()
    repEditContent:Hide()
    if db.rX and db.rY then
        repFrame:ClearAllPoints()
        repFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.rX, db.rY)
    end
    repTitle:SetText(rep)

    local st = GetStanding(data.value)
    local span = st.max - st.min
    local ratio = span <= 0 and 1 or math.max(0, math.min(1, (data.value - st.min) / span))
    repBar:SetMinMaxValues(0, 1)
    repBar:SetValue(ratio)
    repBar:SetStatusBarColor(unpack(st.color))
    if span <= 0 then
        repBarText:SetText(st.name .. ", maximum")
    else
        repBarText:SetText(format("%s, %d/%d", st.name, data.value - st.min, span))
    end

    if data.desc and data.desc ~= "" then
        repDescText:SetText(data.desc)
        repDescText:SetTextColor(0.95, 0.95, 0.95)
    else
        repDescText:SetText("Aucune description.")
        repDescText:SetTextColor(0.6, 0.6, 0.6)
    end
    repFrame:SetHeight(120 + repDescText:GetHeight())
    repFrame:Show()
end

ShowRepEdit = function(rep)
    local data = rep and db.reputations[rep]
    if not data then
        return
    end
    currentRep = rep
    if not repFrame then
        BuildRepFrame()
    end
    repContent:Hide()
    repEditContent:Show()
    if db.rX and db.rY then
        repFrame:ClearAllPoints()
        repFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.rX, db.rY)
    end
    repTitle:SetText(rep)
    repNameBox:SetText(rep)
    repDescBox:SetHeight(84)
    repDescBox.editBox:SetHeight(78)
    repDescBox.editBox:SetText(data.desc or "")
    repValueBox:SetText(tostring(data.value))
    repDescBox.editBox:SetCursorPosition(0)
    repDescBox.editBox:SetCursorPosition(#repDescBox.editBox:GetText())
    repFrame:SetHeight(180 + repDescBox:GetHeight())
    repFrame:Show()
end

-- ===== Import de réputations =====

local importFrame
local importListRows = {}
local importParsed = {}
local importSelected
local importEmptyText

local function ParseImportText(text)
    if type(text) ~= "string" or strtrim(text) == "" then
        return nil
    end
    local parsed = { name = nil, value = 0, desc = {}, quests = {} }
    local section = nil
    local quest = nil
    local lastField = nil

    for line in string.gmatch(text, "[^\r\n]+") do
        local indent = line:match("^(%s*)")
        local content = line:match("^%s*(.-)%s*$")

        local nom = content:match("^Nom:%s*(.+)$")
        local valeur = content:match("^Valeur:%s*(-?%d+)")
        local isDesc = content:match("^Description:")
        local isQuetes = content:match("^Quêtes:")

        if nom and section == nil and indent == "" then
            parsed.name = strtrim(nom)
        elseif valeur and section == nil then
            parsed.value = math.max(MIN_VALUE, math.min(MAX_VALUE, tonumber(valeur)))
        elseif isDesc and indent == "" and section ~= "quests" then
            section = "desc"
            local rest = content:match("^Description:%s*(.+)$")
            if rest then
                table.insert(parsed.desc, rest)
            end
        elseif isQuetes then
            section = "quests"
        elseif section == "quests" and content:match("^%-") then
            quest = {
                title = strtrim(content:match("^%-%s*Titre:%s*(.-)%s*$") or ""),
                reward = 0,
                desc = "",
                success = "",
            }
            table.insert(parsed.quests, quest)
            lastField = nil
        elseif section == "quests" and quest then
            local reward = content:match("^Récompense:%s*(-?%d+)")
            local qdesc = content:match("^Description:%s*(.*)$")
            local cond = content:match("^Conditions:%s*(.*)$")
            if reward then
                quest.reward = tonumber(reward)
                lastField = nil
            elseif qdesc and indent ~= "" then
                quest.desc = quest.desc == "" and qdesc or (quest.desc .. "\n" .. qdesc)
                lastField = "desc"
            elseif cond and indent ~= "" then
                quest.success = quest.success == "" and cond or (quest.success .. "\n" .. cond)
                lastField = "success"
            elseif indent ~= "" and lastField then
                if lastField == "desc" then
                    quest.desc = quest.desc .. "\n" .. content
                else
                    quest.success = quest.success .. "\n" .. content
                end
            end
        elseif section == "desc" and content ~= "" then
            table.insert(parsed.desc, content)
        end
    end

    parsed.desc = strtrim(table.concat(parsed.desc, "\n"))
    if not parsed.name or parsed.name == "" then
        return nil
    end
    return parsed
end

local function BuildImportFrame()
    importFrame = CreateFrame("Frame", "CustomRepsImportFrame", UIParent, BACKDROP_TEMPLATE)
    importFrame:SetSize(QUEST_FRAME_WIDTH, 180)
    importFrame:SetPoint("CENTER", 0, 180)
    importFrame:SetFrameStrata("DIALOG")
    importFrame:SetClampedToScreen(true)
    importFrame:SetMovable(true)
    importFrame:EnableMouse(true)
    importFrame:RegisterForDrag("LeftButton")
    importFrame:SetScript("OnDragStart", importFrame.StartMoving)
    importFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        db.iX = self:GetLeft()
        db.iY = self:GetBottom()
    end)
    importFrame:SetScript("OnHide", function()
        GameTooltip:Hide()
    end)
    importFrame:SetBackdrop(PANEL_BACKDROP)
    importFrame:SetBackdropColor(1, 1, 1, 1)
    BuildPanelBase(importFrame)

    local title = importFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", importFrame, "TOP", 0, -10)
    title:SetText("Importer une réputation")

    local close = CreateFrame("Button", nil, importFrame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", importFrame, "TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function()
        importFrame:Hide()
    end)

    importEmptyText = importFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    importEmptyText:SetPoint("TOPLEFT", importFrame, "TOPLEFT", 12, -34)
    importEmptyText:SetPoint("RIGHT", importFrame, "RIGHT", -12, 0)
    importEmptyText:SetJustifyH("LEFT")
    importEmptyText:SetText("Aucune réputation à importer.\nDéposez un fichier dans le dossier Imports et ajoutez une ligne correspondante dans le fichier CustomReps.toc.")

    local confirmBtn = BuildRedButton(importFrame, "CustomRepsImportConfirmButton", "Importer", 110)
    confirmBtn:SetPoint("BOTTOMLEFT", importFrame, "BOTTOMLEFT", 14, 14)
    confirmBtn:SetScript("OnClick", function()
        local parsed = importSelected
        if not parsed or db.reputations[parsed.name] then
            return
        end
        if not CreateRep(parsed.name) then
            return
        end
        local data = db.reputations[parsed.name]
        data.value = parsed.value
        data.desc = parsed.desc
        for _, q in ipairs(parsed.quests) do
            table.insert(db.quests, {
                rep = parsed.name,
                title = q.title,
                desc = q.desc,
                success = q.success,
                reward = q.reward,
                done = false,
            })
        end
        RefreshList()
        print(format("|cff33ff33Réputations perso :|r réputation « %s » importée avec %d quête(s).", parsed.name, #parsed.quests))
        importFrame:Hide()
    end)

    local cancelBtn = BuildRedButton(importFrame, nil, "Fermer", 80)
    cancelBtn:SetPoint("BOTTOMRIGHT", importFrame, "BOTTOMRIGHT", -14, 14)
    cancelBtn:SetScript("OnClick", function()
        importFrame:Hide()
    end)

    importFrame:Hide()
end

ShowImportList = function()
    if not importFrame then
        BuildImportFrame()
    end
    if db.iX and db.iY then
        importFrame:ClearAllPoints()
        importFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.iX, db.iY)
    end

    importSelected = nil
    importParsed = {}
    if type(CustomRepsImports) == "table" then
        for _, text in ipairs(CustomRepsImports) do
            local parsed = ParseImportText(text)
            if parsed then
                table.insert(importParsed, parsed)
            end
        end
    end

    for _, row in ipairs(importListRows) do
        row:Hide()
        row:SetParent(nil)
    end
    importListRows = {}

    local y = -34
    for _, parsed in ipairs(importParsed) do
        local exists = db.reputations[parsed.name] ~= nil

        local rowBtn = CreateFrame("Button", nil, importFrame)
        rowBtn:SetSize(QUEST_FRAME_WIDTH - 24, 34)
        rowBtn:SetPoint("TOPLEFT", importFrame, "TOPLEFT", 12, y)
        rowBtn.parsed = parsed

        local nameText = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        nameText:SetPoint("TOPLEFT", rowBtn, "TOPLEFT", 0, -4)
        nameText:SetPoint("RIGHT", rowBtn, "RIGHT", 0, 0)
        nameText:SetJustifyH("LEFT")
        if exists then
            nameText:SetText(parsed.name .. " |cffff8800(déjà existante)|r")
        else
            nameText:SetText(parsed.name)
        end

        local countText = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        countText:SetPoint("BOTTOMLEFT", rowBtn, "BOTTOMLEFT", 0, 4)
        countText:SetJustifyH("LEFT")
        countText:SetText(#parsed.quests .. " quête(s)")

        local highlight = rowBtn:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetAllPoints(rowBtn)
        highlight:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
        highlight:SetBlendMode("ADD")
        highlight:SetAlpha(0.3)

        local selection = rowBtn:CreateTexture(nil, "BACKGROUND")
        selection:SetAllPoints(rowBtn)
        selection:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
        selection:SetBlendMode("ADD")
        selection:SetAlpha(0.45)
        selection:Hide()
        rowBtn.selection = selection

        rowBtn:SetScript("OnEnter", function()
            GameTooltip:SetOwner(rowBtn, "ANCHOR_RIGHT")
            GameTooltip:SetText(parsed.name, 1, 1, 1)
            if exists then
                GameTooltip:AddLine("Cette réputation existe déjà.", 1, 0.6, 0)
            elseif parsed.desc ~= "" then
                GameTooltip:AddLine(parsed.desc, 0.8, 0.8, 0.8, true)
            end
            GameTooltip:Show()
        end)
        rowBtn:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        rowBtn:SetScript("OnClick", function(self)
            if exists then
                return
            end
            importSelected = self.parsed
            for _, other in ipairs(importListRows) do
                other.selection:Hide()
            end
            self.selection:Show()
        end)

        table.insert(importListRows, rowBtn)
        y = y - 40
    end

    local count = #importParsed
    if count == 0 then
        importEmptyText:Show()
        importFrame:SetHeight(150)
    else
        importEmptyText:Hide()
        importFrame:SetHeight(76 + count * 40)
    end
    importFrame:Show()
end

local function BuildQuestFrame()
    questFrame = CreateFrame("Frame", "CustomRepsQuestFrame", UIParent, BACKDROP_TEMPLATE)
    questFrame:SetSize(QUEST_FRAME_WIDTH, 160)
    questFrame:SetPoint("CENTER", 0, 60)
    questFrame:SetFrameStrata("DIALOG")
    questFrame:SetClampedToScreen(true)
    questFrame:SetMovable(true)
    questFrame:EnableMouse(true)
    questFrame:RegisterForDrag("LeftButton")
    questFrame:SetScript("OnDragStart", questFrame.StartMoving)
    questFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        db.qX = self:GetLeft()
        db.qY = self:GetBottom()
    end)
    questFrame:SetScript("OnHide", function()
        GameTooltip:Hide()
    end)
    questFrame:SetBackdrop(PANEL_BACKDROP)
    questFrame:SetBackdropColor(1, 1, 1, 1)
    BuildPanelBase(questFrame)

    local title = questFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", questFrame, "TOP", 0, -10)
    title:SetText("Journal de quêtes")

    local close = CreateFrame("Button", nil, questFrame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", questFrame, "TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function()
        questFrame:Hide()
    end)

    questScroll = CreateFrame("ScrollFrame", "CustomRepsQuestScroll", questFrame, "UIPanelScrollFrameTemplate")
    questScroll:SetPoint("TOPLEFT", questFrame, "TOPLEFT", 30, -80)
    questScroll:SetPoint("BOTTOMRIGHT", questFrame, "BOTTOMRIGHT", -8, 8)
    questScroll:Hide()

    questListContent = CreateFrame("Frame", "CustomRepsQuestListContent", questScroll)
    questListContent:SetWidth(282)
    questListContent:SetHeight(10)
    questScroll:SetScrollChild(questListContent)

    local sb = questScroll.ScrollBar
    if type(sb) == "table" and sb.ClearAllPoints then
        sb:ClearAllPoints()
        sb:SetPoint("TOPLEFT", questFrame, "TOPLEFT", 12, -94)
        sb:SetPoint("BOTTOMLEFT", questFrame, "BOTTOMLEFT", 12, 24)
    end

    questContent = CreateFrame("Frame", "CustomRepsQuestContent", questFrame)
    questContent:SetAllPoints(questFrame)

    questFrame:Hide()
end

ShowQuestList = function()
    WipeWidgets(questWidgets)
    questScroll:Show()
    questScroll:SetVerticalScroll(0)

    local rep = currentJournalRep
    local repFS = questFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    repFS:SetPoint("TOPLEFT", questFrame, "TOPLEFT", 12, -34)
    repFS:SetJustifyH("LEFT")
    local repData = db.reputations[rep]
    if repData then
        local st = GetStanding(repData.value)
        repFS:SetText(format("Réputation : %s (%s)", rep, st.name))
        repFS:SetTextColor(unpack(st.color))
    else
        repFS:SetText("Réputation inconnue")
    end
    table.insert(questWidgets, repFS)

    local function BuildTab(x, label, value)
        local tab = CreateFrame("Button", nil, questFrame, "UIPanelButtonTemplate")
        tab:SetSize(92, 22)
        tab:SetPoint("TOPLEFT", questFrame, "TOPLEFT", x, -50)
        tab:SetText(label)
        tab.filter = value
        tab:SetScript("OnClick", function()
            currentJournalFilter = value
            SafeCall(ShowQuestList)
        end)
        table.insert(questWidgets, tab)
        return tab
    end
    local tabOpen = BuildTab(12, "En cours", "open")
    local tabDone = BuildTab(110, "Terminées", "done")
    if currentJournalFilter == "done" then
        tabDone:LockHighlight()
    else
        tabOpen:LockHighlight()
    end

    local createBtn = CreateFrame("Button", nil, questFrame, "UIPanelButtonTemplate")
    createBtn:SetSize(70, 22)
    createBtn:SetPoint("TOPRIGHT", questFrame, "TOPRIGHT", -12, -50)
    createBtn:SetText("Créer")
    createBtn:SetScript("OnClick", function()
        ShowQuestForm(nil, currentJournalRep)
    end)
    table.insert(questWidgets, createBtn)

    local quests = {}
    for _, q in ipairs(GetRepQuests(rep)) do
        if currentJournalFilter == "done" then
            if q.done then
                table.insert(quests, q)
            end
        elseif not q.done then
            table.insert(quests, q)
        end
    end

    local y = -8
    local contentHeight
    if #quests == 0 then
        local empty = questListContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        empty:SetPoint("TOPLEFT", questListContent, "TOPLEFT", 12, y)
        empty:SetPoint("RIGHT", questListContent, "RIGHT", -12, 0)
        empty:SetJustifyH("LEFT")
        if currentJournalFilter == "done" then
            empty:SetText("Aucune quête terminée.")
        else
            empty:SetText("Aucune quête en cours.")
        end
        table.insert(questWidgets, empty)
        contentHeight = 30
    else
        for _, q in ipairs(quests) do
            local rowBtn = CreateFrame("Button", nil, questListContent)
            rowBtn:SetSize(258, 28)
            rowBtn:SetPoint("TOPLEFT", questListContent, "TOPLEFT", 12, y)
            rowBtn:SetScript("OnClick", function()
                SafeCall(function()
                    ShowQuestDetail(q)
                end)
            end)

            local highlight = rowBtn:CreateTexture(nil, "HIGHLIGHT")
            highlight:SetAllPoints(rowBtn)
            highlight:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
            highlight:SetBlendMode("ADD")
            highlight:SetAlpha(0.3)

            local book = rowBtn:CreateTexture(nil, "ARTWORK")
            book:SetSize(16, 16)
            book:SetPoint("TOPLEFT", rowBtn, "TOPLEFT", 0, -6)
            book:SetTexture(QUEST_JOURNAL_ICON)
            if q.done then
                book:SetVertexColor(0.4, 1, 0.4)
            else
                book:SetVertexColor(1, 0.35, 0.35)
            end

            local titleFS = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            titleFS:SetPoint("TOPLEFT", rowBtn, "TOPLEFT", 22, -5)
            titleFS:SetPoint("RIGHT", rowBtn, "RIGHT", -64, 0)
            titleFS:SetJustifyH("LEFT")
            if q.done then
                titleFS:SetText("|cff33ff33[terminée]|r " .. q.title)
            else
                titleFS:SetText(q.title)
            end

            local rewardFS = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            rewardFS:SetPoint("TOPRIGHT", rowBtn, "TOPRIGHT", 0, -6)
            rewardFS:SetText(format("+%d", q.reward))
            rewardFS:SetTextColor(0.53, 0.75, 0.94)

            table.insert(questWidgets, rowBtn)
            y = y - 32
        end
        contentHeight = 8 + #quests * 32
    end

    questListContent:SetHeight(contentHeight)
    questFrame:SetHeight(84 + math.min(contentHeight, 256) + 8)
    questScroll:UpdateScrollChildRect()
end

ShowQuestDetail = function(quest)
    WipeWidgets(questWidgets)
    questScroll:Hide()
    local y = -36

    local titleFS = questContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleFS:SetPoint("TOPLEFT", questContent, "TOPLEFT", 16, y)
    titleFS:SetPoint("RIGHT", questContent, "RIGHT", -16, 0)
    titleFS:SetJustifyH("LEFT")
    titleFS:SetText(quest.title)
    table.insert(questWidgets, titleFS)
    y = y - titleFS:GetHeight() - 10

    local function AddText(text, r, g, b)
        local fs = questContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("TOPLEFT", questContent, "TOPLEFT", 16, y)
        fs:SetPoint("RIGHT", questContent, "RIGHT", -16, 0)
        fs:SetJustifyH("LEFT")
        fs:SetText(text)
        fs:SetTextColor(r or 0.9, g or 0.9, b or 0.9)
        table.insert(questWidgets, fs)
        y = y - fs:GetHeight() - 6
    end

    AddText(format("Réputation concernée : %s", quest.rep), 1, 0.82, 0)
    AddText(format("Récompense : +%d points de réputation", quest.reward), 1, 0.82, 0)
    if quest.done then
        AddText("Statut : |cff33ff33Terminée|r", 1, 0.82, 0)
    else
        AddText("Statut : en cours", 1, 0.82, 0)
    end
    AddText("Description :", 1, 0.82, 0)
    AddText(quest.desc or "-")
    AddText("Conditions de succès :", 1, 0.82, 0)
    AddText(quest.success or "-")

    local editBtn = BuildRedButton(questContent, nil, "Editer", 80)
    editBtn:SetPoint("BOTTOMLEFT", questFrame, "BOTTOMLEFT", 14, 14)
    editBtn:SetScript("OnClick", function()
        SafeCall(function()
            ShowQuestForm(quest, quest.rep)
        end)
    end)
    table.insert(questWidgets, editBtn)

    local delBtn = BuildRedButton(questContent, nil, "Supprimer", 100)
    delBtn:SetPoint("LEFT", editBtn, "RIGHT", 10, 0)
    delBtn:SetScript("OnClick", function()
        StaticPopup_Show("CUSTREP_QUEST_REMOVE", quest.title, nil, quest)
    end)
    table.insert(questWidgets, delBtn)

    if not quest.done then
        local doneBtn = BuildRedButton(questContent, nil, "Quête terminée", 140)
        doneBtn:SetPoint("BOTTOMLEFT", questFrame, "BOTTOMLEFT", 14, 54)
        doneBtn:SetScript("OnClick", function()
            CompleteQuest(quest)
        end)
        table.insert(questWidgets, doneBtn)
    end

    local backBtn = BuildRedButton(questContent, nil, "Retour", 80)
    backBtn:SetPoint("BOTTOMRIGHT", questFrame, "BOTTOMRIGHT", -14, 14)
    backBtn:SetScript("OnClick", function()
        SafeCall(ShowQuestList)
    end)
    table.insert(questWidgets, backBtn)

    questFrame:SetHeight(-y + 98)
end

local function BuildQuestForm()
    questFormFrame = CreateFrame("Frame", "CustomRepsQuestForm", UIParent, BACKDROP_TEMPLATE)
    questFormFrame:SetSize(340, 380)
    questFormFrame:SetPoint("CENTER")
    questFormFrame:SetFrameStrata("DIALOG")
    questFormFrame:SetClampedToScreen(true)
    questFormFrame:SetMovable(true)
    questFormFrame:EnableMouse(true)
    questFormFrame:RegisterForDrag("LeftButton")
    questFormFrame:SetScript("OnDragStart", questFormFrame.StartMoving)
    questFormFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        db.fX = self:GetLeft()
        db.fY = self:GetBottom()
    end)
    questFormFrame:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    questFormFrame:SetBackdropColor(0, 0, 0, 0.9)
    BuildPanelBase(questFormFrame)

    questFormTitle = questFormFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    questFormTitle:SetPoint("TOPLEFT", questFormFrame, "TOPLEFT", 12, -8)
    questFormTitle:SetText("Nouvelle quête")

    local function AddLabel(text, x, y)
        local fs = questFormFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetPoint("TOPLEFT", questFormFrame, "TOPLEFT", x, y)
        fs:SetJustifyH("LEFT")
        fs:SetText(text)
        return fs
    end

    AddLabel("Titre :", 12, -30)
    local titleBox = CreateFrame("EditBox", "CustomRepsQuestTitleBox", questFormFrame, "InputBoxTemplate")
    titleBox:SetSize(300, 22)
    titleBox:SetPoint("TOPLEFT", questFormFrame, "TOPLEFT", 12, -48)
    titleBox:SetAutoFocus(false)
    titleBox:SetMaxLetters(60)

    AddLabel("Description :", 12, -78)
    local descBox = BuildMultiLineEditBox(questFormFrame, 316, 84, "CustomRepsQuestDescBox", function()
        if questFormFrame.SyncFormHeight then
            questFormFrame.SyncFormHeight()
        end
    end)
    descBox:SetPoint("TOPLEFT", questFormFrame, "TOPLEFT", 12, -94)

    local condLabel = questFormFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    condLabel:SetPoint("TOPLEFT", descBox, "BOTTOMLEFT", 0, -8)
    condLabel:SetJustifyH("LEFT")
    condLabel:SetText("Conditions de succès :")
    local condBox = BuildMultiLineEditBox(questFormFrame, 316, 56, "CustomRepsQuestCondBox", function()
        if questFormFrame.SyncFormHeight then
            questFormFrame.SyncFormHeight()
        end
    end)
    condBox:SetPoint("TOPLEFT", condLabel, "BOTTOMLEFT", 0, -4)

    local rewardLabel = questFormFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    rewardLabel:SetPoint("TOPLEFT", condBox, "BOTTOMLEFT", 0, -8)
    rewardLabel:SetJustifyH("LEFT")
    rewardLabel:SetText("Récompense (points) :")
    local rewardBox = CreateFrame("EditBox", "CustomRepsQuestRewardBox", questFormFrame, "InputBoxTemplate")
    rewardBox:SetSize(80, 22)
    rewardBox:SetPoint("TOPLEFT", rewardLabel, "BOTTOMLEFT", 0, -2)
    rewardBox:SetAutoFocus(false)
    rewardBox:SetMaxLetters(9)
    rewardBox:SetNumeric(true)

    local repLabel = questFormFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    repLabel:SetPoint("TOPLEFT", rewardBox, "BOTTOMLEFT", 0, -10)
    repLabel:SetJustifyH("LEFT")
    repLabel:SetText("Réputation concernée :")
    local repHolder = CreateFrame("Frame", nil, questFormFrame)
    repHolder:SetSize(200, 22)
    repHolder:SetPoint("TOPLEFT", repLabel, "BOTTOMLEFT", 0, -2)

    local saveBtn = CreateFrame("Button", "CustomRepsQuestSaveButton", questFormFrame, "UIPanelButtonTemplate")
    saveBtn:SetSize(130, 22)
    saveBtn:SetPoint("TOPLEFT", repHolder, "BOTTOMLEFT", 0, -12)
    saveBtn:SetText("Créer la quête")

    local cancelBtn = CreateFrame("Button", nil, questFormFrame, "UIPanelButtonTemplate")
    cancelBtn:SetSize(70, 22)
    cancelBtn:SetPoint("LEFT", saveBtn, "RIGHT", 8, 0)
    cancelBtn:SetText("Annuler")
    cancelBtn:SetScript("OnClick", function()
        questFormFrame:Hide()
    end)

    local function SyncFormHeight()
        questFormFrame:SetHeight(248 + descBox:GetHeight() + condBox:GetHeight())
    end
    questFormFrame.SyncFormHeight = SyncFormHeight

    questFormFields = {
        title = titleBox,
        desc = descBox.editBox,
        cond = condBox.editBox,
        descBox = descBox,
        condBox = condBox,
        reward = rewardBox,
        repHolder = repHolder,
        dropdown = nil,
    }

    questFormFrame:SetScript("OnHide", function()
        titleBox:ClearFocus()
        questFormFields.desc:ClearFocus()
        questFormFields.cond:ClearFocus()
        questFormFields.reward:ClearFocus()
    end)

    saveBtn:SetScript("OnClick", function()
        local title = strtrim(questFormFields.title:GetText())
        local reward = tonumber(questFormFields.reward:GetText())
        local rep = questFormFields.dropdown and questFormFields.dropdown:GetSelected()
        if title == "" then
            print("|cffff3333Réputations perso :|r le titre de la quête est requis.")
            return
        end
        if not reward then
            print("|cffff3333Réputations perso :|r la récompense doit être une valeur numérique.")
            return
        end
        if not rep or not db.reputations[rep] then
            print("|cffff3333Réputations perso :|r réputation concernée inconnue.")
            return
        end
        reward = math.floor(reward)
        if editingQuest then
            editingQuest.title = title
            editingQuest.desc = questFormFields.desc:GetText()
            editingQuest.success = questFormFields.cond:GetText()
            editingQuest.reward = reward
            editingQuest.rep = rep
            print("|cff33ff33Réputations perso :|r quête « " .. title .. " » mise à jour.")
        else
            table.insert(db.quests, {
                rep = rep,
                title = title,
                desc = questFormFields.desc:GetText(),
                success = questFormFields.cond:GetText(),
                reward = reward,
                done = false,
            })
            print("|cff33ff33Réputations perso :|r quête « " .. title .. " » créée (+" .. reward .. " points).")
        end
        questFormFrame:Hide()
        ShowQuestJournal(rep)
    end)

    questFormFrame:Hide()
end

ShowQuestForm = function(quest, defaultRep)
    if #GetSortedNames() == 0 then
        print("|cffff3333Réputations perso :|r créez d'abord une réputation.")
        return
    end
    editingQuest = quest

    if not questFormFrame then
        BuildQuestForm()
    end
    WipeWidgets(questFormWidgets)

    questFormFields.descBox:SetHeight(84)
    questFormFields.descBox.editBox:SetHeight(78)
    questFormFields.condBox:SetHeight(56)
    questFormFields.condBox.editBox:SetHeight(50)
    questFormTitle:SetText(quest and "Éditer la quête" or "Nouvelle quête")
    questFormFields.title:SetText(quest and quest.title or "")
    questFormFields.desc:SetText(quest and (quest.desc or "") or "")
    questFormFields.cond:SetText(quest and (quest.success or "") or "")
    questFormFields.reward:SetText(quest and tostring(quest.reward) or "")
    questFormFields.desc:SetCursorPosition(0)
    questFormFields.desc:SetCursorPosition(#questFormFields.desc:GetText())
    questFormFields.cond:SetCursorPosition(0)
    questFormFields.cond:SetCursorPosition(#questFormFields.cond:GetText())
    questFormFrame.SyncFormHeight()

    local options = GetSortedNames()
    local initial = (quest and quest.rep) or defaultRep
    if not initial or not db.reputations[initial] then
        initial = options[1]
    end
    questFormFields.dropdown = BuildDropdown(questFormFields.repHolder, 200, options, initial, "CustomRepsQuestRepDropdown")
    table.insert(questFormWidgets, questFormFields.dropdown)

    if db.fX and db.fY then
        questFormFrame:ClearAllPoints()
        questFormFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.fX, db.fY)
    end
    questFormFrame:Show()
end

ShowQuestJournal = function(rep)
    currentJournalRep = rep
    if not questFrame then
        BuildQuestFrame()
    end
    if db.qX and db.qY then
        questFrame:ClearAllPoints()
        questFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.qX, db.qY)
    end
    questFrame:Show()
    SafeCall(ShowQuestList)
end

local function CreateRepFromInput(name)
    if CreateRep(name) then
        RefreshList()
        print("|cff33ff33Réputations perso :|r « " .. strtrim(name) .. " » créée (départ : Neutre).")
    else
        print("|cffff3333Réputations perso :|r nom vide ou déjà utilisé.")
    end
end

local function GetPopupEditBox(self)
    local eb = self.editBox or self.EditBox
    if not eb and self.GetName then
        eb = _G[self:GetName() .. "EditBox"]
    end
    return eb
end

StaticPopupDialogs["CUSTREP_CREATE_REP"] = {
    text = "Nom de la nouvelle réputation :",
    button1 = OKAY,
    button2 = CANCEL,
    hasEditBox = 1,
    maxLetters = 40,
    OnShow = function(self)
        local eb = GetPopupEditBox(self)
        if eb then
            eb:SetText("")
            eb:SetFocus()
        end
    end,
    OnAccept = function(self)
        local eb = GetPopupEditBox(self)
        CreateRepFromInput(eb and eb:GetText() or "")
    end,
    EditBoxOnEnterPressed = function(self)
        CreateRepFromInput(self:GetText())
        self:GetParent():Hide()
    end,
    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}

StaticPopupDialogs["CUSTREP_QUEST_REMOVE"] = {
    text = "Supprimer la quête %s ?",
    button1 = OKAY,
    button2 = CANCEL,
    OnAccept = function(self, data)
        for i, q in ipairs(db.quests) do
            if q == data then
                table.remove(db.quests, i)
                break
            end
        end
        SafeCall(ShowQuestList)
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}

local function OnRemoveRepAccept(self, data)
    RemoveRep(data)
    RefreshList()
    if repFrame and repFrame:IsShown() then
        repFrame:Hide()
    end
end

StaticPopupDialogs["CUSTREP_REMOVE"] = {
    text = "Supprimer la réputation %s ?",
    button1 = OKAY,
    button2 = CANCEL,
    OnAccept = OnRemoveRepAccept,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}

StaticPopupDialogs["CUSTREP_REMOVE_QUESTS"] = {
    text = "Supprimer la réputation %s ?\n\n|cffff8800%d quête(s) associée(s) seront également supprimées.|r",
    button1 = OKAY,
    button2 = CANCEL,
    OnAccept = OnRemoveRepAccept,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}

local function PrintHelp()
    print("|cff33ff33Réputations perso|r — commandes :")
    print("  |cffffff33/crep|r — afficher/masquer la fenêtre principale")
    print("  |cffffff33/crep show|r — afficher/masquer la liste des réputations")
    print("  |cffffff33/crep add <nom>|r — créer une réputation")
    print("  |cffffff33/crep remove <nom>|r — supprimer une réputation")
    print("  |cffffff33/crep list|r — lister vos réputations")
    print("  Bouton autour de la minimap : un clic ouvre / ferme la fenêtre.")
    print("  Ajout/retrait de points : clic droit sur une barre puis Editer (valeur actuelle).")
    print("  Paliers : Haïe, Inamicale, Incertain, Neutre, Amicale, Honorée, Révérée, Exaltée.")
    print("  Journal de quêtes : icône livre sur chaque barre ; validez une quête pour gagner sa récompense.")
    print("  Clic droit sur une barre : détails de la réputation (description, édition, suppression).")
    print("  Importer : bouton « Importer une réputation » (fichiers du dossier Imports, listés dans CustomReps.toc).")
    print("  Réordonnez vos réputations avec les flèches à droite de chaque barre.")
    print("  Journal : onglets En cours / Terminées ; la liste défile si nécessaire.")
    print("  Supprimer une réputation supprime aussi ses quêtes associées (confirmation demandée).")
end

SLASH_CUSTOMREPS1 = "/crep"
SLASH_CUSTOMREPS2 = "/customreps"
SlashCmdList.CUSTOMREPS = function(msg)
    msg = strtrim(msg or "")
    local command, rest = msg:match("^(%S*)%s*(.*)$")
    command = string.lower(command)

    if command == "toggle" or command == "" then
        if mainFrame:IsShown() then
            mainFrame:Hide()
        else
            mainFrame:Show()
        end
    elseif command == "show" then
        ToggleList()
    elseif command == "add" then
        local name = strtrim(rest)
        if name ~= "" and CreateRep(name) then
            ShowList()
            print("|cff33ff33Réputations perso :|r « " .. name .. " » créée (départ : Neutre).")
        else
            print("|cffff3333Réputations perso :|r nom vide ou déjà utilisé.")
        end
    elseif command == "remove" then
        local name = strtrim(rest)
        if name ~= "" and db.reputations[name] then
            ConfirmRemoveRep(name)
        else
            print("|cffff3333Réputations perso :|r réputation inconnue.")
        end
    elseif command == "list" then
        local names = GetSortedNames()
        if #names == 0 then
            print("|cff33ff33Réputations perso :|r aucune réputation enregistrée.")
        end
        for _, name in ipairs(names) do
            local rep = db.reputations[name]
            local st = GetStanding(rep.value)
            print(format("  %s : %s, %d points au total", name, st.name, rep.value))
        end
    else
        PrintHelp()
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        EnsureDB()
        BuildMainFrame()
        BuildMinimapButton()
        if db.x and db.y then
            mainFrame:ClearAllPoints()
            mainFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.x, db.y)
        end
        if db.shown == false then
            mainFrame:Hide()
        end
        RefreshList()
        mainFrame:SetScript("OnHide", function()
            db.shown = false
            GameTooltip:Hide()
        end)
        mainFrame:SetScript("OnShow", function()
            db.shown = true
            RefreshList()
        end)
    elseif event == "PLAYER_LOGIN" then
        print("|cff33ff33Réputations perso|r chargé. /crep pour ouvrir, /crep help pour l'aide.")
    end
end)