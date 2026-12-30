-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_id_character.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

local sam, command = sam, sam.command

if CLIENT then
    ARK_SAM_IdCharComboActive = ARK_SAM_IdCharComboActive or {}
    ARK_SAM_IdCharCache = ARK_SAM_IdCharCache or {}   -- [sid64] = { {id=, label=}, ... }

    -- Peuple la combo active depuis une liste { {id, label} }. Partage par le cache
    -- (instantane) ET la reponse reseau.
    function ARK_SAM_ApplyIdCharList(list)
        local combo = ARK_SAM_IdCharComboActive.panel
        local setResult = ARK_SAM_IdCharComboActive.set_result
        local body = ARK_SAM_IdCharComboActive.body
        if not IsValid(combo) or not setResult then return end

        combo:Clear()
        combo._charIds = {}

        if not list or #list == 0 then
            combo:SetValue(ARK_SAM_IdCharComboActive.hint or "Personnage")
            combo:AddChoice("Aucun personnage")
            setResult(nil)
            if body and body._charSelectedCallbacks then
                for _, cb in ipairs(body._charSelectedCallbacks) do cb(nil) end
            end
            return
        end

        for _, e in ipairs(list) do
            combo:AddChoice(e.label)
            combo._charIds[#combo._charIds + 1] = e.id
        end

        -- Pre-selection : le personnage EN LIGNE du joueur cible si dispo (list.activeId),
        -- sinon le 1er de la liste. Plus besoin d'ouvrir la liste dans le cas courant.
        local selIdx = 1
        if list.activeId and list.activeId > 0 then
            for i, e in ipairs(list) do
                if e.id == list.activeId then selIdx = i break end
            end
        end

        combo._selectedCharId = combo._charIds[selIdx]   -- fallback pour OnSelect (anti clic fantome)
        combo:SetValue(combo:GetOptionText(selIdx))
        setResult(combo._charIds[selIdx])
        if body and body._charSelectedCallbacks then
            for _, cb in ipairs(body._charSelectedCallbacks) do cb(combo._charIds[selIdx]) end
        end
    end

    net.Receive("ARK_SAM_SendIdCharList", function()
        local token = net.ReadUInt(16)
        local activeId = net.ReadUInt(32)   -- perso actuellement joue par la cible (0 = hors ligne)
        local count = net.ReadUInt(8)
        local list = {}
        list.activeId = activeId
        for i = 1, count do
            local id = net.ReadUInt(32)
            local label = net.ReadString()
            list[#list + 1] = { id = id, label = label }
        end

        -- Cache par joueur : la prochaine selection du meme joueur est INSTANTANEE (plus
        -- de fenetre ou le bouton Run est grise le temps de la requete DB = fini le "clic
        -- fantome"). On met le cache a jour meme si la reponse est perimee.
        local sid = ARK_SAM_IdCharComboActive.pendingSid
        if sid then ARK_SAM_IdCharCache[sid] = list end

        -- Applique seulement la reponse du DERNIER joueur selectionne (anti-desordre).
        if token ~= (ARK_SAM_IdCharComboActive.token or 0) then return end
        ARK_SAM_ApplyIdCharList(list)
    end)
end

if SERVER then
    util.AddNetworkString("ARK_SAM_RequestIdCharList")
    util.AddNetworkString("ARK_SAM_SendIdCharList")

    local function canRequest(ply)
        if not IsValid(ply) then return false end
        if ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(ply) then return true end
        if ply:IsAdmin() then return true end
        return false
    end

    -- CADENCE PAR STAFF : une lecture en base toutes les 0,2 s au plus, comme
    -- l'annuaire. Une demande arrivee trop tot n'est pas perdue : elle remplace
    -- celle qui attend et part a la fin de la fenetre (le client n'ecoute que
    -- la reponse a sa derniere demande).
    local CADENCE = 0.2
    local function Cadencer(ply, servir)
        local now = CurTime()
        local libre = ply._ark_idchar_libre or 0
        if libre <= now then
            ply._ark_idchar_libre = now + CADENCE
            return servir()
        end
        local dejaPrevue = ply._ark_idchar_attente ~= nil
        ply._ark_idchar_attente = servir
        if dejaPrevue then return end
        timer.Simple(libre - now, function()
            if not IsValid(ply) then return end
            local suite = ply._ark_idchar_attente
            ply._ark_idchar_attente = nil
            if not suite then return end
            ply._ark_idchar_libre = CurTime() + CADENCE
            suite()
        end)
    end

    net.Receive("ARK_SAM_RequestIdCharList", function(_, ply)
        if not canRequest(ply) then return end

        local token = net.ReadUInt(16)
        local steamID64 = net.ReadString() or ""
        if #steamID64 ~= 17 or not string.match(steamID64, "^%d+$") then return end
        if not ArkaiaDB or not ArkaiaDB.ArkaiaRunQuery or not ArkaiaDB.connection then return end

        Cadencer(ply, function()
            local q = string.format([[
                SELECT c.ark_char_id, c.ark_firstname, c.ark_faction, c.ark_is_dead
                FROM ark_characters c
                INNER JOIN ark_players p ON c.ark_player_id = p.ark_id
                WHERE p.ark_steamid = '%s'
                ORDER BY c.ark_is_dead ASC, c.ark_char_id ASC;
            ]], ARK_SQLEscape(steamID64))

            -- Personnage ACTUELLEMENT joue par la cible si elle est en ligne : le client le
            -- pre-selectionne d'office (plus besoin d'ouvrir la liste dans 90% des cas).
            local activeCharId = 0
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:SteamID64() == steamID64 then
                    activeCharId = tonumber(p.ark_char_id) or p:GetNWInt("CharacterId", 0) or 0
                    break
                end
            end

            ArkaiaDB:ArkaiaRunQuery(q, function(rows)
                -- Proprietaire de chaque personnage liste : sert au controle
                -- d'appartenance quand la commande sera lancee (ark_steamid64.lua).
                if ARK_SAM_CIBLE and istable(rows) then
                    for _, row in ipairs(rows) do
                        ARK_SAM_CIBLE.NoterProprio(row.ark_char_id, steamID64)
                    end
                end
                if not IsValid(ply) then return end
                net.Start("ARK_SAM_SendIdCharList")
                    net.WriteUInt(token, 16)  -- echo pour que le client ignore les reponses perimees
                    net.WriteUInt(activeCharId, 32)
                    local list = rows or {}
                    net.WriteUInt(#list, 8)
                    for _, row in ipairs(list) do
                        local firstname = row.ark_firstname or "?"
                        local faction = row.ark_faction or "?"
                        local cid = tonumber(row.ark_char_id) or 0
                        local dead = tonumber(row.ark_is_dead) == 1
                        local status = dead and "MORT" or (cid == activeCharId and cid > 0 and "EN LIGNE" or "Vivant")
                        local label = string.format("#%s - %s (%s) [%s]",
                            tostring(row.ark_char_id), firstname, faction, status)
                        net.WriteUInt(cid, 32)
                        net.WriteString(label)
                    end
                net.Send(ply)
            end)
        end)
    end)
end

command.new_argument("ark_id_character")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        local charId = tonumber(input)
        if not charId or charId <= 0 or charId ~= math.floor(charId) then
            if IsValid(ply) then ply:ChatPrint("[ARK] ID de personnage invalide.") else MsgN("[ARK] ID de personnage invalide.") end
            return false
        end

        -- LE PERSONNAGE DOIT ETRE CELUI DU JOUEUR CHOISI, ET CE JOUEUR CIBLABLE.
        -- Seul le numero sert a l'action : sans ce test, l'immunite verifiee sur
        -- le joueur ne protegeait rien (voir ark_steamid64.lua).
        if SERVER and ARK_SAM_CIBLE and not sam.isconsole(ply) then
            local sidAttendu
            for i = n - 1, 1, -1 do
                local v = result[i]
                if isstring(v) and #v == 17 and string.match(v, "^7656%d+$") then
                    sidAttendu = v
                    break
                end
            end

            local ok, why, proprio = ARK_SAM_CIBLE.VerifierPerso(charId, sidAttendu)
            if ok and not arg.allow_higher_target then
                ok, why = ARK_SAM_CIBLE.PeutCibler(ply, proprio)
            end
            if not ok then
                if IsValid(ply) then ply:ChatPrint(why) else MsgN(why) end
                return false
            end
        end
        result[n] = charId
    end)
    :Menu(function(set_result, body, buttons, arg)
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        local hookMode = (body.has_steamid64_arg == true)

        local steamEntry = nil
        if not hookMode then
            steamEntry = buttons:Add("SAM.TextEntry")
            steamEntry:SetTall(25)
            steamEntry:SetUpdateOnType(true)
            steamEntry:SetPlaceholder("SteamID64 (17 chiffres)")
        end

        local combo = buttons:Add("SAM.ComboBox")
        combo:SetTall(25)
        combo:SetValue(arg.hint or "Personnage")
        combo._charIds = {}

        ARK_SAM_IdCharComboActive.panel = combo
        ARK_SAM_IdCharComboActive.set_result = setResult
        ARK_SAM_IdCharComboActive.hint = arg.hint or "Personnage"
        ARK_SAM_IdCharComboActive.body = body

        local function clearCombo()
            if not IsValid(combo) then return end
            combo:Clear()
            combo._charIds = {}
            combo._selectedCharId = nil   -- pas de fallback tant que rien n'est charge
            combo:SetValue(arg.hint or "Personnage")
            setResult(nil)
        end

        local function requestList(sid)
            -- Token incremente a chaque requete : seule la reponse du DERNIER joueur
            -- selectionne pourra remplir la combo (voir net.Receive).
            ARK_SAM_IdCharComboActive.token = ((ARK_SAM_IdCharComboActive.token or 0) % 65535) + 1
            ARK_SAM_IdCharComboActive.pendingSid = sid
            if not sid then clearCombo() return end

            -- Cache present -> on peuple INSTANTANEMENT (bouton Run actif tout de suite,
            -- plus de clic fantome), puis on rafraichit en fond. Sinon "Chargement...".
            if ARK_SAM_IdCharCache[sid] then
                ARK_SAM_ApplyIdCharList(ARK_SAM_IdCharCache[sid])
            else
                clearCombo()
                if IsValid(combo) then combo:SetValue("Chargement...") end
            end

            net.Start("ARK_SAM_RequestIdCharList")
                net.WriteUInt(ARK_SAM_IdCharComboActive.token, 16)
                net.WriteString(sid)
            net.SendToServer()
        end

        function combo:OnSelect()
            local idx = self:GetSelectedID()
            local charId = (idx and self._charIds[idx]) or self._selectedCharId
            -- IMPORTANT : SAM.ComboBox:SetValue peut re-declencher OnSelect avec un
            -- GetSelectedID() invalide. Avant, on faisait setResult(nil) -> le char etait
            -- desarme apres l'auto-select -> bouton Run grise = "clic fantome" (double clic
            -- necessaire). Maintenant on RETOMBE sur le dernier charId valide au lieu de nil.
            if not charId then
                setResult(nil)
                if body._charSelectedCallbacks then
                    for _, cb in ipairs(body._charSelectedCallbacks) do cb(nil) end
                end
                return
            end
            self._selectedCharId = charId
            setResult(charId)
            if body._charSelectedCallbacks then
                for _, cb in ipairs(body._charSelectedCallbacks) do cb(charId) end
            end
        end

        function combo:OnRemove()
            if ARK_SAM_IdCharComboActive.panel == self then
                ARK_SAM_IdCharComboActive.panel = nil
                ARK_SAM_IdCharComboActive.set_result = nil
            end
        end

        if hookMode then

            body.onSteamID64Change = function(sid)
                requestList(sid)
            end

            timer.Simple(0, function()
                if body.steamid64_value then
                    requestList(body.steamid64_value)
                end
            end)
        else

            local function isValidSID64(s)
                return type(s) == "string" and #s == 17 and string.match(s, "^%d+$") ~= nil
            end

            steamEntry:SetCheck(function(input)
                if isValidSID64(input) then
                    requestList(input)
                    return input
                end
                clearCombo()
                return false
            end)
        end

        return steamEntry or combo
    end)
    :AutoComplete(function(arg, result, text)
        text = tonumber(text)
        if text and text > 0 then
            table.insert(result, tostring(text))
        end
    end)
:End()

