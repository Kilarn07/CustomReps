local CR = CustomReps
local db

local MIN_VALUE = CR.MIN_VALUE
local MAX_VALUE = CR.MAX_VALUE

CR.ParseImportText = function(text)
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

function CR.GetImportEntries()
    db = CR.GetDB()
    local entries = {}
    if type(CustomRepsImports) == "table" then
        for _, text in ipairs(CustomRepsImports) do
            local parsed = CR.ParseImportText(text)
            if parsed then
                table.insert(entries, parsed)
            end
        end
    end
    return entries
end

function CR.ApplyImport(parsed)
    if not parsed or not parsed.name or db.reputations[parsed.name] then
        return false
    end
    if not CR.CreateRep(parsed.name, parsed.value, parsed.desc) then
        return false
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
    return true
end
