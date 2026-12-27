local CR = CustomReps
local db

local BAR_TEXTURE = CR.BAR_TEXTURE
local atan2 = CR.atan2

local rows = {}

function CR.BuildMinimapButton()
    local mm = CreateFrame("Button", "CustomRepsMinimapButton", Minimap)
    mm:SetFrameStrata("MEDIUM")
    mm:SetSize(31, 31)
    mm:SetFrameLevel(8)
    mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local icon = mm:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(CR.LOGOMINIMAP_TEXTURE)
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
        CR.ToggleWindow()
    end)
end

function CR.ShowWindow()
    if not CR.mainFrame then
        return
    end
    CR.mainFrame:Show()
    CR.SafeCall(CR.RefreshList)
end

function CR.HideWindow()
    if CR.mainFrame then
        CR.mainFrame:Hide()
    end
end

function CR.ToggleWindow()
    if not CR.mainFrame then
        return
    end
    if CR.mainFrame:IsShown() then
        CR.mainFrame:Hide()
    else
        CR.ShowWindow()
    end
end

local function UpdateRow(row)
    local rep = row.repName and db.reputations[row.repName]
    if not rep then
        return
    end
    local st = CR.GetStanding(rep.value)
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

local function BuildRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetWidth(width)
    row:SetHeight(CR.ROW_HEIGHT)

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
    CR.SetTextureColor(bg, 0.08, 0.08, 0.08, 0.8)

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
                CR.MoveRep(name, delta)
                CR.RefreshList()
            end
        end)
        return arrow
    end
    BuildArrow(0, -1, "Monter")
    BuildArrow(16, 1, "Descendre")

    row:EnableMouse(true)
    row:SetScript("OnMouseUp", function(self, button)
        local name = self.repName
        if not name then
            return
        end
        if button == "RightButton" then
            CR.ShowPage("rep", name)
        else
            CR.ShowPage("journal", name)
        end
    end)
    row:SetScript("OnEnter", function(self)
        local name = self.repName
        local rep = name and db.reputations[name]
        if not rep then
            return
        end
        local st = CR.GetStanding(rep.value)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(name, 1, 1, 1)
        GameTooltip:AddLine(st.name, unpack(st.color))
        if st.max > st.min then
            GameTooltip:AddLine(format("Progression vers %s : %d / %d", CR.GetStanding(st.max).name, rep.value - st.min, st.max - st.min))
        else
            GameTooltip:AddLine("Palier maximum atteint")
        end
        GameTooltip:AddLine(format("Total : %d points", rep.value))
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("|cff33ff33Clic gauche|r : journal de quêtes", 0.8, 0.8, 0.8)
        GameTooltip:AddLine("|cff33ff33Clic droit|r : fiche détaillée", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return row
end

function CR.RefreshList()
    if not CR.listContent or not db then
        return
    end

    local count = 0
    for _, name in ipairs(CR.GetSortedNames()) do
        local row = rows[name]
        if not row then
            row = BuildRow(CR.listContent, CR.LEFT_WIDTH)
            rows[name] = row
        end
        row.repName = name
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", CR.listContent, "TOPLEFT", 0, -count * (CR.ROW_HEIGHT + CR.ROW_SPACING))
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
        CR.emptyText:Show()
    else
        CR.emptyText:Hide()
    end
    if CR.listScroll then
        CR.listScroll:UpdateScrollChildRect()
    end
end

function CR.BuildMainWindow()
    db = CR.GetDB()

    local width = UIParent:GetWidth() * 0.8
    local height = UIParent:GetHeight() * 0.8

    local mainFrame = CreateFrame("Frame", "CustomRepsFrame", UIParent, CR.BACKDROP_TEMPLATE)
    CR.mainFrame = mainFrame
    mainFrame:SetSize(width, height)
    mainFrame:SetPoint("CENTER")
    mainFrame:SetFrameStrata("DIALOG")
    if mainFrame.SetBackdrop then
        mainFrame:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        mainFrame:SetBackdropColor(0, 0, 0, 0.85)
        mainFrame:SetBackdropBorderColor(0.8, 0.65, 0, 1)
    end
    mainFrame:SetClampedToScreen(true)
    mainFrame:SetMovable(true)
    mainFrame:EnableMouse(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    mainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        db.x = self:GetLeft()
        db.y = self:GetBottom()
    end)

    local header = CreateFrame("Frame", "CustomRepsHeader", mainFrame)
    header:SetHeight(CR.HEADER_HEIGHT)
    header:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", 0, 0)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function()
        mainFrame:StartMoving()
    end)
    header:SetScript("OnDragStop", function()
        mainFrame:StopMovingOrSizing()
        db.x = mainFrame:GetLeft()
        db.y = mainFrame:GetBottom()
    end)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", header, "LEFT", 14, 0)
    title:SetText("CustomRep")

    local logo = CR.BuildLogo(header, 36)
    logo:SetPoint("TOPLEFT", header, "TOPLEFT", 14, -4)

    local close = CreateFrame("Button", nil, header, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", header, "TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function()
        CR.HideWindow()
    end)

    local separator = mainFrame:CreateTexture(nil, "ARTWORK")
    separator:SetWidth(2)
    separator:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", width / 2, -CR.HEADER_HEIGHT)
    separator:SetPoint("BOTTOMLEFT", mainFrame, "BOTTOMLEFT", width / 2, 10)
    CR.SetTextureColor(separator, 1, 0.82, 0, 0.35)

    local paneTop = -CR.HEADER_HEIGHT - 8
    local paneW = width / 2 - 20

    local leftPane = CreateFrame("Frame", "CustomRepsLeftPane", mainFrame)
    leftPane:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 12, paneTop)
    leftPane:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMLEFT", width / 2 - 8, 12)

    local listScroll = CreateFrame("ScrollFrame", "CustomRepsListScroll", leftPane, "UIPanelScrollFrameTemplate")
    CR.listScroll = listScroll
    listScroll:SetPoint("TOPLEFT", leftPane, "TOPLEFT", 6, -6)
    listScroll:SetPoint("BOTTOMRIGHT", leftPane, "BOTTOMRIGHT", -8, 6)

    local listContent = CreateFrame("Frame", "CustomRepsListContent", listScroll)
    CR.listContent = listContent
    CR.LEFT_WIDTH = paneW - 28
    listContent:SetWidth(CR.LEFT_WIDTH)
    listContent:SetHeight(10)
    listScroll:SetScrollChild(listContent)

    local sb = listScroll.ScrollBar
    if type(sb) == "table" and sb.ClearAllPoints then
        sb:ClearAllPoints()
        sb:SetPoint("TOPLEFT", leftPane, "TOPLEFT", -12, -20)
        sb:SetPoint("BOTTOMLEFT", leftPane, "BOTTOMLEFT", -12, 20)
    end

    local emptyText = listContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    CR.emptyText = emptyText
    emptyText:SetPoint("TOPLEFT", listContent, "TOPLEFT", 4, 0)
    emptyText:SetPoint("RIGHT", listContent, "RIGHT", -4, 0)
    emptyText:SetJustifyH("LEFT")
    emptyText:SetText("Aucune réputation.\nUtilisez le volet de droite pour en créer une.")
    emptyText:Hide()

    local rightPane = CreateFrame("Frame", "CustomRepsRightPane", mainFrame)
    CR.rightPane = rightPane
    rightPane:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", width / 2 + 8, paneTop)
    rightPane:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -12, 12)
end
