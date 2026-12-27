local CR = CustomReps
local db

local pages = {}
local journalFilter = "open"
local journalRep

function CR.ShowPage(name, arg)
    if not CR.rightPane then
        return
    end
    if (name == "rep" or name == "repedit" or name == "journal") and not arg then
        name = "home"
    end
    if name == "quest" or name == "questedit" then
        if not arg or (name == "quest" and not arg.title) then
            name = "home"
        end
    end
    CR.currentPage = { name = name, arg = arg }
    for _, page in pairs(pages) do
        page:Hide()
    end
    local page = pages[name]
    if not page then
        return
    end
    db = CR.GetDB()
    if page.prepare then
        CR.SafeCall(function()
            page.prepare(arg)
        end)
    end
    page:Show()
end

function CR.RefreshPage()
    if CR.currentPage then
        CR.ShowPage(CR.currentPage.name, CR.currentPage.arg)
    end
end

local function NewPage(pageName, backTarget)
    local frameName = "CustomRepsPage" .. pageName:sub(1, 1):upper() .. pageName:sub(2)
    local page = CreateFrame("Frame", frameName, CR.rightPane)
    page:SetAllPoints(CR.rightPane)

    if backTarget then
        local back = CreateFrame("Button", frameName .. "BackButton", page, "UIPanelButtonTemplate")
        back:SetSize(80, 22)
        back:SetPoint("TOPRIGHT", page, "TOPRIGHT", -22, -14)
        back:SetText("Retour")
        back:SetScript("OnClick", function()
            if type(backTarget) == "function" then
                backTarget()
            else
                CR.ShowPage(backTarget)
            end
        end)
        page.backButton = back
    end

    page:Hide()
    pages[pageName] = page
    return page
end

local function AddLabel(parent, text, x, y)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    return fs
end

local function BuildMultiLineEditBox(parent, width, height, name)
    local box = CreateFrame("Frame", nil, parent, CR.BACKDROP_TEMPLATE)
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
    CR.SetTextureColor(boxBase, 0.02, 0.02, 0.02, 0.75)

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
        popup = CreateFrame("Frame", nil, holder, CR.BACKDROP_TEMPLATE)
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
        CR.SetTextureColor(popupBase, 0.02, 0.02, 0.02, 0.95)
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
    holder.SetSelected = function(self, value)
        current = value
        btn:SetText(value or "-")
    end
    return holder
end

-- ===== Page d'accueil =====

local function BuildHomePage()
    local page = NewPage("home", nil)
    page.prepare = nil

    local logo = CR.BuildLogo(page, 260, 171, CR.LOGO_TEXTURE_HOME)
    logo:SetPoint("TOP", page, "TOP", 0, -24)

    local welcome = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    welcome:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -220)
    welcome:SetPoint("RIGHT", page, "RIGHT", -24, 0)
    welcome:SetJustifyH("CENTER")
    welcome:SetText("Bienvenue dans CustomRep !\n\nCréez vos propres réputations, assignez leurs des quêtes et suivez votre progression RP ! Vous pouvez aussi importer des réputations préconstruites pour commencer de nouvelles aventures !\n\nLe volet de gauche est votre liste actuelle de réputations. Le volet de droite est interactif selon vos actions. Naviguer dans CustomRep pour découvrir toutes ses fonctionnalités !")

    local createBtn = CreateFrame("Button", "CustomRepsHomeCreateButton", page, "UIPanelButtonTemplate")
    createBtn:SetSize(240, 26)
    createBtn:SetPoint("TOP", welcome, "BOTTOM", 0, -28)
    createBtn:SetText("Créer une nouvelle réputation")
    createBtn:SetScript("OnClick", function()
        CR.ShowPage("create")
    end)

    local importBtn = CreateFrame("Button", "CustomRepsHomeImportButton", page, "UIPanelButtonTemplate")
    importBtn:SetSize(240, 26)
    importBtn:SetPoint("TOP", createBtn, "BOTTOM", 0, -12)
    importBtn:SetText("Importer une réputation")
    importBtn:SetScript("OnClick", function()
        CR.ShowPage("import")
    end)
end

-- ===== Page de création =====

local function BuildCreatePage()
    local page = NewPage("create", "home")

    local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -16)
    title:SetText("Nouvelle réputation")

    AddLabel(page, "Nom :", 16, -44)
    local nameBox = CreateFrame("EditBox", "CustomRepsCreateNameBox", page, "InputBoxTemplate")
    nameBox:SetSize(280, 22)
    nameBox:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -62)
    nameBox:SetAutoFocus(false)
    nameBox:SetMaxLetters(40)

    local descLabel = AddLabel(page, "Description :", 16, -96)
    descLabel:ClearAllPoints()
    descLabel:SetPoint("TOPLEFT", nameBox, "BOTTOMLEFT", 0, -16)
    local descBox = BuildMultiLineEditBox(page, 340, 84, "CustomRepsCreateDescBox")
    descBox:SetPoint("TOPLEFT", descLabel, "BOTTOMLEFT", 0, -6)

    local tierLabel = AddLabel(page, "Palier de départ :", 16, -210)
    tierLabel:ClearAllPoints()
    tierLabel:SetPoint("TOPLEFT", descBox, "BOTTOMLEFT", 0, -16)
    local tierNames = {}
    for _, tier in ipairs(CR.STANDINGS) do
        table.insert(tierNames, tier.name)
    end
    local dropdown = BuildDropdown(page, 200, tierNames, "Neutre", "CustomRepsCreateTierDropdown")
    dropdown:SetPoint("TOPLEFT", tierLabel, "BOTTOMLEFT", 0, -6)

    local saveBtn = CreateFrame("Button", "CustomRepsCreateSaveButton", page, "UIPanelButtonTemplate")
    saveBtn:SetSize(180, 26)
    saveBtn:SetPoint("TOPLEFT", dropdown, "BOTTOMLEFT", 0, -16)
    saveBtn:SetText("Créer la réputation")
    saveBtn:SetScript("OnClick", function()
        local name = strtrim(nameBox:GetText())
        if name == "" then
            print("|cffff3333CustomRep :|r le nom de la réputation est requis.")
            return
        end
        local tier = CR.GetTierByName(dropdown:GetSelected())
        if CR.CreateRep(name, tier and tier.min or 0, descBox.editBox:GetText()) then
            CR.RefreshList()
            print(format("|cff33ff33CustomRep :|r « %s » créée (départ : %s).", name, dropdown:GetSelected()))
            CR.ShowPage("rep", name)
        else
            print("|cffff3333CustomRep :|r nom vide ou déjà utilisé.")
        end
    end)

    page.prepare = function()
        nameBox:SetText("")
        descBox.editBox:SetText("")
        dropdown:SetSelected("Neutre")
    end
end

-- ===== Page d'import =====

local function BuildImportPage()
    local page = NewPage("import", "home")
    local widgets = {}
    local selected

    local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -16)
    title:SetText("Importer une réputation")

    local emptyText = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    emptyText:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -48)
    emptyText:SetPoint("RIGHT", page, "RIGHT", -40, 0)
    emptyText:SetJustifyH("LEFT")
    emptyText:SetText("Aucune réputation à importer.\nDéposez un fichier dans le dossier Imports et ajoutez une ligne correspondante dans le fichier CustomReps.toc.")

    local confirmBtn = CreateFrame("Button", "CustomRepsImportConfirmButton", page, "UIPanelButtonTemplate")
    confirmBtn:SetSize(110, 22)
    confirmBtn:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 16, 16)
    confirmBtn:SetText("Importer")
    confirmBtn:SetScript("OnClick", function()
        if not selected then
            print("|cffff3333CustomRep :|r sélectionnez d'abord une réputation dans la liste.")
            return
        end
        if CR.ApplyImport(selected) then
            CR.RefreshList()
            print(format("|cff33ff33CustomRep :|r réputation « %s » importée avec %d quête(s).", selected.name, #selected.quests))
            CR.ShowPage("rep", selected.name)
        else
            print("|cffff3333CustomRep :|r réputation déjà existante.")
        end
    end)

    page.prepare = function()
        CR.WipeWidgets(widgets)
        selected = nil
        local entries = CR.GetImportEntries()
        if #entries == 0 then
            emptyText:Show()
            return
        end
        emptyText:Hide()

        local y = -48
        for _, parsed in ipairs(entries) do
            local exists = db.reputations[parsed.name] ~= nil

            local rowBtn = CreateFrame("Button", nil, page)
            rowBtn:SetSize(340, 34)
            rowBtn:SetPoint("TOPLEFT", page, "TOPLEFT", 16, y)
            rowBtn.parsed = parsed

            local nameText = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            nameText:SetPoint("TOPLEFT", rowBtn, "TOPLEFT", 4, -4)
            nameText:SetPoint("RIGHT", rowBtn, "RIGHT", -4, 0)
            nameText:SetJustifyH("LEFT")
            if exists then
                nameText:SetText(parsed.name .. " |cffff8800(déjà existante)|r")
            else
                nameText:SetText(parsed.name)
            end

            local countText = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            countText:SetPoint("BOTTOMLEFT", rowBtn, "BOTTOMLEFT", 4, 4)
            countText:SetJustifyH("LEFT")
            countText:SetText(#parsed.quests .. " quête(s)")

            local selection = rowBtn:CreateTexture(nil, "BACKGROUND")
            selection:SetAllPoints(rowBtn)
            selection:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
            selection:SetBlendMode("ADD")
            selection:SetAlpha(0.45)
            selection:Hide()
            rowBtn.selection = selection

            local highlight = rowBtn:CreateTexture(nil, "HIGHLIGHT")
            highlight:SetAllPoints(rowBtn)
            highlight:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
            highlight:SetBlendMode("ADD")
            highlight:SetAlpha(0.3)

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
                selected = self.parsed
                for _, other in ipairs(widgets) do
                    if other.selection then
                        other.selection:Hide()
                    end
                end
                self.selection:Show()
            end)

            table.insert(widgets, rowBtn)
            y = y - 40
        end
    end
end

-- ===== Fiche de réputation (clic droit) =====

local function BuildRepPage()
    local page = NewPage("rep", "home")

    local titleFS = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titleFS:SetPoint("TOP", page, "TOP", 0, -16)

    local bar = CreateFrame("StatusBar", "CustomRepsRepBar", page)
    bar:SetHeight(18)
    bar:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -44)
    bar:SetPoint("RIGHT", page, "RIGHT", -40, 0)
    bar:SetMinMaxValues(0, 1)
    bar:SetStatusBarTexture(CR.BAR_TEXTURE)

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    CR.SetTextureColor(bg, 0.08, 0.08, 0.08, 0.8)

    local barText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    barText:SetAllPoints(bar)
    barText:SetJustifyH("CENTER")
    barText:SetJustifyV("MIDDLE")

    local questText = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    questText:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -12)
    questText:SetJustifyH("LEFT")

    local descText = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descText:SetPoint("TOPLEFT", questText, "BOTTOMLEFT", 0, -16)
    descText:SetPoint("RIGHT", page, "RIGHT", -40, 0)
    descText:SetJustifyH("LEFT")

    local editBtn = CreateFrame("Button", "CustomRepsRepEditButton", page, "UIPanelButtonTemplate")
    editBtn:SetSize(90, 22)
    editBtn:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 16, 16)
    editBtn:SetText("Editer")
    editBtn:SetScript("OnClick", function()
        if CR.currentPage then
            CR.ShowPage("repedit", CR.currentPage.arg)
        end
    end)

    local deleteBtn = CreateFrame("Button", "CustomRepsRepDeleteButton", page, "UIPanelButtonTemplate")
    deleteBtn:SetSize(110, 22)
    deleteBtn:SetPoint("LEFT", editBtn, "RIGHT", 10, 0)
    deleteBtn:SetText("Supprimer")
    deleteBtn:SetScript("OnClick", function()
        if CR.currentPage and CR.currentPage.arg then
            CR.ConfirmRemoveRep(CR.currentPage.arg)
        end
    end)

    page.prepare = function(rep)
        local data = rep and db.reputations[rep]
        if not data then
            return
        end
        titleFS:SetText(rep)

        if data.desc and data.desc ~= "" then
            descText:SetText(data.desc)
            descText:SetTextColor(0.95, 0.95, 0.95)
        else
            descText:SetText("Aucune description.")
            descText:SetTextColor(0.6, 0.6, 0.6)
        end

        local st = CR.GetStanding(data.value)
        local span = st.max - st.min
        local ratio = span <= 0 and 1 or math.max(0, math.min(1, (data.value - st.min) / span))
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(ratio)
        bar:SetStatusBarColor(unpack(st.color))
        if span <= 0 then
            barText:SetText(st.name .. ", maximum")
        else
            barText:SetText(format("%s, %d/%d", st.name, data.value - st.min, span))
        end

        local done, total = CR.CountDoneQuests(rep)
        questText:SetText(format("Quêtes terminées : %d/%d", done, total))
    end
end

-- ===== Édition de réputation =====

local function BuildRepEditPage()
    local page = NewPage("repedit", function()
        if CR.currentPage and CR.currentPage.arg then
            CR.ShowPage("rep", CR.currentPage.arg)
        end
    end)

    local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -16)
    title:SetText("Editer la réputation")

    AddLabel(page, "Nom :", 16, -44)
    local nameBox = CreateFrame("EditBox", "CustomRepsRepNameBox", page, "InputBoxTemplate")
    nameBox:SetSize(280, 22)
    nameBox:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -62)
    nameBox:SetAutoFocus(false)
    nameBox:SetMaxLetters(40)

    local descLabel = AddLabel(page, "Description :", 16, -96)
    descLabel:ClearAllPoints()
    descLabel:SetPoint("TOPLEFT", nameBox, "BOTTOMLEFT", 0, -16)
    local descBox = BuildMultiLineEditBox(page, 340, 84, "CustomRepsRepDescBox")
    descBox:SetPoint("TOPLEFT", descLabel, "BOTTOMLEFT", 0, -6)

    local valueLabel = AddLabel(page, "Valeur actuelle :", 16, -210)
    valueLabel:ClearAllPoints()
    valueLabel:SetPoint("TOPLEFT", descBox, "BOTTOMLEFT", 0, -16)
    local valueBox = CreateFrame("EditBox", "CustomRepsRepValueBox", page, "InputBoxTemplate")
    valueBox:SetSize(80, 22)
    valueBox:SetPoint("TOPLEFT", valueLabel, "BOTTOMLEFT", 0, -6)
    valueBox:SetAutoFocus(false)
    valueBox:SetMaxLetters(9)
    valueBox:SetNumeric(true)

    local saveBtn = CreateFrame("Button", "CustomRepsRepSaveButton", page, "UIPanelButtonTemplate")
    saveBtn:SetSize(110, 22)
    saveBtn:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 16, 40)
    saveBtn:SetText("Enregistrer")

    page.prepare = function(rep)
        local data = rep and db.reputations[rep]
        if not data then
            return
        end
        page.currentRep = rep
        title:SetText("Editer : " .. rep)
        nameBox:SetText(rep)
        descBox.editBox:SetText(data.desc or "")
        valueBox:SetText(tostring(data.value))
    end

    saveBtn:SetScript("OnClick", function()
        local currentRep = page.currentRep
        local data = currentRep and db.reputations[currentRep]
        if not data then
            return
        end
        local newName = strtrim(nameBox:GetText())
        if newName == "" then
            print("|cffff3333CustomRep :|r le nom de la réputation est requis.")
            return
        end
        if newName ~= currentRep then
            if db.reputations[newName] then
                print("|cffff3333CustomRep :|r une réputation porte déjà ce nom.")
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
            currentRep = newName
        end
        local value = tonumber(valueBox:GetText())
        if not value then
            print("|cffff3333CustomRep :|r la valeur actuelle doit être une valeur numérique.")
            return
        end
        data.value = math.max(CR.MIN_VALUE, math.min(CR.MAX_VALUE, math.floor(value)))
        data.desc = descBox.editBox:GetText()
        CR.RefreshList()
        print("|cff33ff33CustomRep :|r réputation « " .. currentRep .. " » mise à jour.")
        CR.ShowPage("rep", currentRep)
    end)
end

-- ===== Journal de quêtes =====

local function BuildJournalPage()
    local page = NewPage("journal", "home")
    local widgets = {}

    local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -16)
    title:SetText("Journal de quêtes")

    local repFS = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    repFS:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -44)
    repFS:SetJustifyH("LEFT")

    local scroll = CreateFrame("ScrollFrame", "CustomRepsJournalScroll", page, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT", 24, -118)
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -32, 12)

    local content = CreateFrame("Frame", "CustomRepsJournalContent", scroll)
    content:SetWidth(340)
    content:SetHeight(10)
    scroll:SetScrollChild(content)

    local function BuildTab(x, label, value)
        local tab = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        tab:SetSize(92, 22)
        tab:SetPoint("TOPLEFT", page, "TOPLEFT", x, -84)
        tab:SetText(label)
        tab.filter = value
        tab:SetScript("OnClick", function()
            journalFilter = value
            CR.RefreshPage()
        end)
        table.insert(widgets, tab)
        return tab
    end

    local createBtn = CreateFrame("Button", "CustomRepsJournalCreateButton", page, "UIPanelButtonTemplate")
    createBtn:SetSize(70, 22)
    createBtn:SetPoint("TOPRIGHT", page, "TOPRIGHT", -40, -84)
    createBtn:SetText("Créer")
    createBtn:SetScript("OnClick", function()
        if CR.currentPage then
            CR.ShowPage("questedit", { rep = CR.currentPage.arg })
        end
    end)

    page.prepare = function(rep)
        CR.WipeWidgets(widgets)
        if journalRep ~= rep then
            journalFilter = "open"
            journalRep = rep
        end
        scroll:SetVerticalScroll(0)

        local repData = rep and db.reputations[rep]
        if repData then
            local st = CR.GetStanding(repData.value)
            repFS:SetText(format("Réputation : %s (%s)", rep, st.name))
            repFS:SetTextColor(unpack(st.color))
        else
            repFS:SetText("Réputation inconnue")
        end

        local tabOpen = BuildTab(16, "En cours", "open")
        local tabDone = BuildTab(114, "Terminées", "done")
        if journalFilter == "done" then
            tabDone:LockHighlight()
        else
            tabOpen:LockHighlight()
        end

        local quests = {}
        for _, q in ipairs(CR.GetRepQuests(rep)) do
            if journalFilter == "done" then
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
            local empty = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            empty:SetPoint("TOPLEFT", content, "TOPLEFT", 4, y)
            empty:SetPoint("RIGHT", content, "RIGHT", -4, 0)
            empty:SetJustifyH("LEFT")
            if journalFilter == "done" then
                empty:SetText("Aucune quête terminée.")
            else
                empty:SetText("Aucune quête en cours.")
            end
            table.insert(widgets, empty)
            contentHeight = 30
        else
            for _, q in ipairs(quests) do
                local rowBtn = CreateFrame("Button", nil, content)
                rowBtn:SetHeight(28)
                rowBtn:SetPoint("TOPLEFT", content, "TOPLEFT", 4, y)
                rowBtn:SetPoint("RIGHT", scroll, "RIGHT", -24, 0)
                rowBtn.quest = q
                rowBtn:SetScript("OnMouseUp", function(self, button)
                    if button == "RightButton" then
                        CR.ShowPage("questedit", { rep = rep, quest = q })
                    else
                        CR.ShowPage("quest", q)
                    end
                end)

                local highlight = rowBtn:CreateTexture(nil, "HIGHLIGHT")
                highlight:SetAllPoints(rowBtn)
                highlight:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
                highlight:SetBlendMode("ADD")
                highlight:SetAlpha(0.3)

                local book = rowBtn:CreateTexture(nil, "ARTWORK")
                book:SetSize(16, 16)
                book:SetPoint("TOPLEFT", rowBtn, "TOPLEFT", 0, -6)
                book:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
                if q.done then
                    book:SetVertexColor(0.4, 1, 0.4)
                end

                local titleFS2 = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                titleFS2:SetPoint("TOPLEFT", rowBtn, "TOPLEFT", 22, -5)
                titleFS2:SetPoint("RIGHT", rowBtn, "RIGHT", -64, 0)
                titleFS2:SetJustifyH("LEFT")
                titleFS2:SetText(q.title)
                if q.done then
                    titleFS2:SetTextColor(0.2, 1, 0.2)
                end

                local rewardIcon = rowBtn:CreateTexture(nil, "ARTWORK")
                rewardIcon:SetSize(16, 16)
                rewardIcon:SetPoint("RIGHT", scroll, "RIGHT", -24, 0)
                rewardIcon:SetPoint("TOP", rowBtn, "TOP", 0, -6)
                rewardIcon:SetTexture("Interface\\Icons\\Achievement_Reputation_01")

                local rewardFS = rowBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                rewardFS:SetPoint("RIGHT", rewardIcon, "LEFT", -4, 0)
                rewardFS:SetPoint("TOP", rowBtn, "TOP", 0, -7)
                rewardFS:SetJustifyH("RIGHT")
                rewardFS:SetText(format("+%d", q.reward))
                rewardFS:SetTextColor(0.53, 0.75, 0.94)

                table.insert(widgets, rowBtn)
                y = y - 32
            end
            contentHeight = 8 + #quests * 32
        end

        content:SetHeight(contentHeight)
        scroll:UpdateScrollChildRect()
    end
end

-- ===== Détail d'une quête =====

local function BuildQuestPage()
    local page = NewPage("quest", function()
        if CR.currentPage and CR.currentPage.arg then
            CR.ShowPage("journal", CR.currentPage.arg.rep)
        end
    end)

    local repTitle = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    repTitle:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -16)
    repTitle:SetPoint("RIGHT", page, "RIGHT", -60, 0)
    repTitle:SetJustifyH("LEFT")

    local questTitle = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    questTitle:SetPoint("TOPLEFT", repTitle, "BOTTOMLEFT", 0, -6)
    questTitle:SetPoint("RIGHT", page, "RIGHT", -40, 0)
    questTitle:SetJustifyH("LEFT")

    local statusLabel = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    statusLabel:SetPoint("TOPLEFT", questTitle, "BOTTOMLEFT", 0, -20)
    statusLabel:SetJustifyH("LEFT")
    statusLabel:SetText("Statut :")

    local statusValue = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusValue:SetPoint("LEFT", statusLabel, "RIGHT", 6, 0)
    statusValue:SetJustifyH("LEFT")

    local descLabel = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    descLabel:SetPoint("TOPLEFT", statusLabel, "BOTTOMLEFT", 0, -20)
    descLabel:SetJustifyH("LEFT")
    descLabel:SetText("Description :")

    local descValue = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descValue:SetPoint("TOPLEFT", descLabel, "BOTTOMLEFT", 0, -6)
    descValue:SetPoint("RIGHT", page, "RIGHT", -40, 0)
    descValue:SetJustifyH("LEFT")

    local condLabel = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    condLabel:SetPoint("TOPLEFT", descValue, "BOTTOMLEFT", 0, -20)
    condLabel:SetJustifyH("LEFT")
    condLabel:SetText("Conditions de succès :")

    local condValue = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    condValue:SetPoint("TOPLEFT", condLabel, "BOTTOMLEFT", 0, -6)
    condValue:SetPoint("RIGHT", page, "RIGHT", -40, 0)
    condValue:SetJustifyH("LEFT")

    local rewardLabel = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    rewardLabel:SetPoint("TOPLEFT", condValue, "BOTTOMLEFT", 0, -20)
    rewardLabel:SetJustifyH("LEFT")
    rewardLabel:SetText("Récompense :")

    local rewardLine = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    rewardLine:SetPoint("TOPLEFT", rewardLabel, "BOTTOMLEFT", 0, -6)
    rewardLine:SetJustifyH("LEFT")
    rewardLine:SetText("Vous recevrez :")

    local rewardValue = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    rewardValue:SetPoint("LEFT", rewardLine, "RIGHT", 6, 0)
    rewardValue:SetJustifyH("LEFT")

    local rewardIcon = page:CreateTexture(nil, "ARTWORK")
    rewardIcon:SetSize(16, 16)
    rewardIcon:SetPoint("LEFT", rewardValue, "RIGHT", 6, 0)
    rewardIcon:SetTexture("Interface\\Icons\\Achievement_Reputation_01")

    local editBtn = CreateFrame("Button", "CustomRepsQuestEditButton", page, "UIPanelButtonTemplate")
    editBtn:SetSize(80, 22)
    editBtn:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 16, 16)
    editBtn:SetText("Editer")
    editBtn:SetScript("OnClick", function()
        if CR.currentPage and CR.currentPage.arg then
            CR.ShowPage("questedit", { rep = CR.currentPage.arg.rep, quest = CR.currentPage.arg })
        end
    end)

    local deleteBtn = CreateFrame("Button", "CustomRepsQuestDeleteButton", page, "UIPanelButtonTemplate")
    deleteBtn:SetSize(110, 22)
    deleteBtn:SetPoint("LEFT", editBtn, "RIGHT", 10, 0)
    deleteBtn:SetText("Supprimer")
    deleteBtn:SetScript("OnClick", function()
        if CR.currentPage and CR.currentPage.arg then
            StaticPopup_Show("CUSTREP_QUEST_REMOVE", CR.currentPage.arg.title, nil, CR.currentPage.arg)
        end
    end)

    local doneBtn = CreateFrame("Button", "CustomRepsQuestDoneButton", page, "UIPanelButtonTemplate")
    doneBtn:SetSize(140, 22)
    doneBtn:SetPoint("LEFT", deleteBtn, "RIGHT", 10, 0)
    doneBtn:SetText("Quête terminée")
    doneBtn:SetScript("OnClick", function()
        if CR.currentPage and CR.currentPage.arg then
            CR.CompleteQuest(CR.currentPage.arg)
        end
    end)

    page.prepare = function(quest)
        if not quest then
            return
        end
        repTitle:SetText(quest.rep)
        questTitle:SetText(quest.title)

        if quest.done then
            statusValue:SetText("Terminée")
            statusValue:SetTextColor(0.2, 1, 0.2)
        else
            statusValue:SetText("En cours")
            statusValue:SetTextColor(1, 0.6, 0.15)
        end
        descValue:SetText(quest.desc or "-")
        condValue:SetText(quest.success or "-")
        rewardValue:SetText(format("+%d", quest.reward))

        doneBtn:SetShown(not quest.done)
    end
end

-- ===== Formulaire de quête (création / édition) =====

local function BuildQuestEditPage()
    local page = NewPage("questedit", function()
        local arg = CR.currentPage and CR.currentPage.arg
        if arg and arg.quest then
            CR.ShowPage("quest", arg.quest)
        elseif arg and arg.rep then
            CR.ShowPage("journal", arg.rep)
        else
            CR.ShowPage("home")
        end
    end)

    local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -16)

    AddLabel(page, "Titre :", 16, -44)
    local titleBox = CreateFrame("EditBox", "CustomRepsQuestTitleBox", page, "InputBoxTemplate")
    titleBox:SetSize(300, 22)
    titleBox:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -62)
    titleBox:SetAutoFocus(false)
    titleBox:SetMaxLetters(60)

    local descLabel = AddLabel(page, "Description :", 16, -96)
    descLabel:ClearAllPoints()
    descLabel:SetPoint("TOPLEFT", titleBox, "BOTTOMLEFT", 0, -16)
    local descBox = BuildMultiLineEditBox(page, 340, 84, "CustomRepsQuestDescBox")
    descBox:SetPoint("TOPLEFT", descLabel, "BOTTOMLEFT", 0, -6)

    local condLabel = AddLabel(page, "Conditions de succès :", 16, -210)
    condLabel:ClearAllPoints()
    condLabel:SetPoint("TOPLEFT", descBox, "BOTTOMLEFT", 0, -16)
    local condBox = BuildMultiLineEditBox(page, 340, 56, "CustomRepsQuestCondBox")
    condBox:SetPoint("TOPLEFT", condLabel, "BOTTOMLEFT", 0, -6)

    local rewardLabel = AddLabel(page, "Récompense (points) :", 16, -296)
    rewardLabel:ClearAllPoints()
    rewardLabel:SetPoint("TOPLEFT", condBox, "BOTTOMLEFT", 0, -16)
    local rewardBox = CreateFrame("EditBox", "CustomRepsQuestRewardBox", page, "InputBoxTemplate")
    rewardBox:SetSize(80, 22)
    rewardBox:SetPoint("TOPLEFT", rewardLabel, "BOTTOMLEFT", 0, -6)
    rewardBox:SetAutoFocus(false)
    rewardBox:SetMaxLetters(9)
    rewardBox:SetNumeric(true)

    local saveBtn = CreateFrame("Button", "CustomRepsQuestSaveButton", page, "UIPanelButtonTemplate")
    saveBtn:SetSize(140, 22)
    saveBtn:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 16, 40)
    saveBtn:SetText("Enregistrer")

    page.prepare = function(arg)
        local quest = arg and arg.quest
        page.currentQuest = quest or false
        page.currentRep = (arg and arg.rep) or false
        title:SetText(quest and "Editer la quête" or "Nouvelle quête")
        titleBox:SetText(quest and quest.title or "")
        descBox.editBox:SetText(quest and (quest.desc or "") or "")
        condBox.editBox:SetText(quest and (quest.success or "") or "")
        rewardBox:SetText(quest and tostring(quest.reward) or "")
    end

    saveBtn:SetScript("OnClick", function()
        local quest = page.currentQuest
        if quest == false then
            quest = nil
        end
        local rep = (quest and quest.rep) or page.currentRep
        if rep == false then
            rep = nil
        end
        local titleText = strtrim(titleBox:GetText())
        local reward = tonumber(rewardBox:GetText())
        if titleText == "" then
            print("|cffff3333CustomRep :|r le titre de la quête est requis.")
            return
        end
        if not reward then
            print("|cffff3333CustomRep :|r la récompense doit être une valeur numérique.")
            return
        end
        if not rep or not db.reputations[rep] then
            print("|cffff3333CustomRep :|r réputation concernée inconnue.")
            return
        end
        reward = math.floor(reward)
        if quest then
            quest.title = titleText
            quest.desc = descBox.editBox:GetText()
            quest.success = condBox.editBox:GetText()
            quest.reward = reward
            print("|cff33ff33CustomRep :|r quête « " .. titleText .. " » mise à jour.")
            CR.ShowPage("quest", quest)
        else
            table.insert(db.quests, {
                rep = rep,
                title = titleText,
                desc = descBox.editBox:GetText(),
                success = condBox.editBox:GetText(),
                reward = reward,
                done = false,
            })
            print("|cff33ff33CustomRep :|r quête « " .. titleText .. " » créée (+" .. reward .. " points).")
            CR.RefreshList()
            CR.ShowPage("journal", rep)
        end
    end)
end

function CR.BuildPages()
    db = CR.GetDB()
    BuildHomePage()
    BuildCreatePage()
    BuildImportPage()
    BuildRepPage()
    BuildRepEditPage()
    BuildJournalPage()
    BuildQuestPage()
    BuildQuestEditPage()
end
