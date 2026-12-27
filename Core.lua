local ADDON_NAME = ...

CustomReps = CustomReps or {}
local CR = CustomReps

local db

CR.MIN_VALUE = -42000
CR.MAX_VALUE = 42000
CR.BAR_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"
CR.LOGO_TEXTURE = "Interface\\AddOns\\CustomReps\\Media\\Logo"
CR.LOGO_TEXTURE_HOME = "Interface\\AddOns\\CustomReps\\Media\\Logo_Accueil"
CR.LOGOMINIMAP_TEXTURE = "Interface\\AddOns\\CustomReps\\Media\\Logo_low_pixel_bg"
CR.ROW_HEIGHT = 40
CR.ROW_SPACING = 8
CR.atan2 = math.atan2 or math.atan
CR.BACKDROP_TEMPLATE = BackdropTemplateMixin and "BackdropTemplate" or nil

CR.STANDINGS = {
    { name = "Haïe",      color = { 0.8, 0, 0 },          min = -42000, max = -6000 },
    { name = "Inamicale", color = { 0.8, 0, 0 },          min = -6000,  max = -3000 },
    { name = "Incertain", color = { 0.75, 0.27, 0 },      min = -3000,  max = 0 },
    { name = "Neutre",    color = { 0.9, 0.7, 0 },        min = 0,      max = 3000 },
    { name = "Amicale",   color = { 0, 0.6, 0.1 },        min = 3000,   max = 9000 },
    { name = "Honorée",   color = { 0, 0.6, 0.1 },        min = 9000,   max = 21000 },
    { name = "Révérée",   color = { 0, 0.6, 0.1 },        min = 21000,  max = 42000 },
    { name = "Exaltée",   color = { 0, 0.6, 0.1 },        min = 42000,  max = 42000 },
}

function CR.SetTextureColor(tex, r, g, b, a)
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a)
    else
        tex:SetTexture(r, g, b, a)
    end
end

function CR.SafeCall(fn)
    local ok, err = pcall(fn)
    if not ok then
        print("|cffff3333CustomRep :|r erreur d'affichage : " .. tostring(err))
    end
end

function CR.WipeWidgets(store)
    for _, w in ipairs(store) do
        w:Hide()
        w:SetParent(nil)
    end
    for i = #store, 1, -1 do
        store[i] = nil
    end
end

function CR.GetDB()
    return db
end

function CR.GetCharacterKey()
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

function CR.EnsureDB()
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
        CustomRepsDB.characters[CR.GetCharacterKey()] = migrated
        CustomRepsDB.reputations = nil
        CustomRepsDB.quests = nil
        CustomRepsDB.order = nil
    end
    db = CustomRepsDB.characters[CR.GetCharacterKey()]
    if type(db) ~= "table" then
        db = {}
        CustomRepsDB.characters[CR.GetCharacterKey()] = db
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
        rep.value = math.max(CR.MIN_VALUE, math.min(CR.MAX_VALUE, rep.value or 0))
        rep.goal = nil
    end
end

function CR.GetSortedNames()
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

function CR.GetStanding(value)
    for i = 1, #CR.STANDINGS do
        if value < CR.STANDINGS[i].max then
            return CR.STANDINGS[i]
        end
    end
    return CR.STANDINGS[#CR.STANDINGS]
end

function CR.GetTierByName(name)
    for _, tier in ipairs(CR.STANDINGS) do
        if tier.name == name then
            return tier
        end
    end
    return nil
end

function CR.AddPoints(name, amount)
    local rep = db.reputations[name]
    if not rep then
        return
    end
    rep.value = math.max(CR.MIN_VALUE, math.min(CR.MAX_VALUE, rep.value + amount))
end

function CR.RemoveRep(name)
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

function CR.CreateRep(name, value, desc)
    name = strtrim(name or "")
    if name == "" or db.reputations[name] then
        return false
    end
    value = tonumber(value) or 0
    db.reputations[name] = {
        value = math.max(CR.MIN_VALUE, math.min(CR.MAX_VALUE, math.floor(value))),
        desc = desc or "",
    }
    table.insert(db.order, name)
    return true
end

function CR.MoveRep(name, delta)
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

function CR.GetRepQuests(rep)
    local list = {}
    for _, q in ipairs(db.quests) do
        if q.rep == rep then
            table.insert(list, q)
        end
    end
    return list
end

function CR.CountRepQuests(name)
    return #CR.GetRepQuests(name)
end

function CR.CountDoneQuests(name)
    local done, total = 0, 0
    for _, q in ipairs(db.quests) do
        if q.rep == name then
            total = total + 1
            if q.done then
                done = done + 1
            end
        end
    end
    return done, total
end

function CR.CompleteQuest(quest)
    if quest.done then
        return
    end
    quest.done = true
    CR.AddPoints(quest.rep, quest.reward)
    CR.RefreshList()
    print(format("|cff33ff33CustomRep :|r quête « %s » terminée ! |cff33ff33+%d|r points de réputation « %s ».", quest.title, quest.reward, quest.rep))
    if CR.currentPage and CR.currentPage.name == "quest" then
        CR.RefreshPage()
    end
end

function CR.ConfirmRemoveRep(name)
    local count = CR.CountRepQuests(name)
    if count > 0 then
        StaticPopup_Show("CUSTREP_REMOVE_QUESTS", name, count, name)
    else
        StaticPopup_Show("CUSTREP_REMOVE", name, nil, name)
    end
end

function CR.BuildLogo(parent, width, height, texture)
    local logo = CreateFrame("Frame", nil, parent)
    logo:SetSize(width, height)

    local tex = logo:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints(logo)
    tex:SetTexture(texture or CR.LOGO_TEXTURE)

    return logo
end

local function OnRemoveRepAccept(self, data)
    CR.RemoveRep(data)
    CR.RefreshList()
    if CR.currentPage and (CR.currentPage.name == "rep" or CR.currentPage.name == "repedit" or CR.currentPage.name == "journal") then
        CR.ShowPage("home")
    else
        CR.RefreshPage()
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
        CR.RefreshList()
        if CR.currentPage and CR.currentPage.name == "quest" then
            CR.ShowPage("journal", CR.currentPage.arg and CR.currentPage.arg.rep)
        else
            CR.RefreshPage()
        end
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    preferredIndex = 3,
}

local function PrintHelp()
    print("|cff33ff33CustomRep|r — commandes :")
    print("  |cffffff33/crep|r — afficher/masquer la fenêtre principale")
    print("  |cffffff33/crep add <nom>|r — créer une réputation")
    print("  |cffffff33/crep remove <nom>|r — supprimer une réputation")
    print("  |cffffff33/crep list|r — lister vos réputations")
    print("  Volet gauche : clic gauche sur une réputation = journal de quêtes, clic droit = fiche détaillée.")
    print("  Volet droit : page d'accueil, création, import, journal, fiches et formulaires d'édition.")
    print("  Paliers : Haïe, Inamicale, Incertain, Neutre, Amicale, Honorée, Révérée, Exaltée.")
    print("  Supprimer une réputation supprime aussi ses quêtes associées (confirmation demandée).")
end

SLASH_CUSTOMREPS1 = "/crep"
SLASH_CUSTOMREPS2 = "/customreps"
SlashCmdList.CUSTOMREPS = function(msg)
    msg = strtrim(msg or "")
    local command, rest = msg:match("^(%S*)%s*(.*)$")
    command = string.lower(command)

    if command == "toggle" or command == "" then
        CR.ToggleWindow()
    elseif command == "show" then
        CR.ToggleWindow()
    elseif command == "add" then
        local name = strtrim(rest)
        if name ~= "" and CR.CreateRep(name) then
            CR.RefreshList()
            print("|cff33ff33CustomRep :|r « " .. name .. " » créée (départ : Neutre).")
        else
            print("|cffff3333CustomRep :|r nom vide ou déjà utilisé.")
        end
    elseif command == "remove" then
        local name = strtrim(rest)
        if name ~= "" and db.reputations[name] then
            CR.ConfirmRemoveRep(name)
        else
            print("|cffff3333CustomRep :|r réputation inconnue.")
        end
    elseif command == "list" then
        local names = CR.GetSortedNames()
        if #names == 0 then
            print("|cff33ff33CustomRep :|r aucune réputation enregistrée.")
        end
        for _, name in ipairs(names) do
            local rep = db.reputations[name]
            local st = CR.GetStanding(rep.value)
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
        CR.EnsureDB()
        CR.BuildMainWindow()
        CR.BuildPages()
        CR.BuildMinimapButton()
        if db.x and db.y then
            CR.mainFrame:ClearAllPoints()
            CR.mainFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.x, db.y)
        end
        if db.shown == false then
            CR.mainFrame:Hide()
        end
        CR.ShowPage("home")
        CR.RefreshList()
        CR.mainFrame:SetScript("OnHide", function()
            db.shown = false
            GameTooltip:Hide()
        end)
        CR.mainFrame:SetScript("OnShow", function()
            db.shown = true
            CR.RefreshList()
        end)
    elseif event == "PLAYER_LOGIN" then
        print("|cff33ff33CustomRep|r chargé pour " .. CR.GetCharacterKey() .. ". /crep pour ouvrir, /crep help pour l'aide.")
    end
end)
