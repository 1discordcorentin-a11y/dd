-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/ark_steamid64.lua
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

local function validateSteamID64(input)
    input = tostring(input or ""):Trim()
    if #input ~= 17 then return nil end
    if not string.match(input, "^%d+$") then return nil end
    if not string.StartWith(input, "7656") then return nil end
    return input
end

-- ───────────────────────────────────────────────────────────────
-- Annuaire joueurs : même rendu que la liste de joueurs native SAM
-- (SAM.PlayerLine : avatar, pseudo, chip de rank, steamid), mais
-- alimenté par TOUS les joueurs connus (ark_players), connectés ou
-- non. Les connectés sont toujours en tête de liste.
-- ───────────────────────────────────────────────────────────────

if SERVER then
    util.AddNetworkString("ARK_SAM_RequestPlayerDirectory")
    util.AddNetworkString("ARK_SAM_SendPlayerDirectory")

    -- ───────────────────────────────────────────────────────────────
    -- IMMUNITE DE RANG ET APPARTENANCE DU PERSONNAGE
    --
    -- L'argument `steamid` natif de SAM refuse une cible de rang superieur
    -- (CanTarget en ligne, rang de sam_players hors ligne). Cet annuaire ne le
    -- faisait pas : un admin pouvait RPK, vider, renommer ou retirer les ryos
    -- d'un gerant hors ligne. Et `ark_id_character` acceptait n'importe quel
    -- numero, meme celui d'un personnage d'un autre compte que le joueur
    -- choisi : l'immunite se contournait en choisissant un joueur de rang bas
    -- puis le personnage d'un rang haut.
    --
    -- SAM lance la commande dans la foulee de la lecture des arguments : une
    -- requete en base ne peut pas la retarder. Le rang hors ligne et le
    -- proprietaire d'un personnage sont donc tenus en cache, remplis quand
    -- l'annuaire et la liste des personnages sont servis au menu (le cas
    -- courant n'attend rien). Sinon la lecture part, la commande est refusee
    -- avec un message, et la relance passe.
    -- ───────────────────────────────────────────────────────────────
    ARK_SAM_CIBLE = ARK_SAM_CIBLE or {}
    local CIBLE = ARK_SAM_CIBLE
    local RANG_TTL, PROPRIO_TTL, LECTURE_TTL = 150, 600, 10
    CIBLE.Rangs    = CIBLE.Rangs or {}      -- [sid64]  = { rang = "admin", expire = t }
    CIBLE.Proprios = CIBLE.Proprios or {}   -- [charId] = { sid = "7656..." ("" = introuvable), expire = t }
    CIBLE.EnCours  = CIBLE.EnCours or {}    -- lectures en vol, avec echeance (une erreur SQL ne rappelle pas)

    function CIBLE.NoterRang(sid64, rang)
        if not validateSteamID64(sid64) then return end
        CIBLE.Rangs[sid64] = { rang = tostring(rang or "user"), expire = CurTime() + RANG_TTL }
    end

    function CIBLE.NoterProprio(charId, sid64)
        charId = tonumber(charId)
        if not charId or charId <= 0 then return end
        CIBLE.Proprios[charId] = { sid = validateSteamID64(sid64) or "", expire = CurTime() + PROPRIO_TTL }
    end

    local function Lire(cle, lancer)
        if (CIBLE.EnCours[cle] or 0) > CurTime() then return end
        CIBLE.EnCours[cle] = CurTime() + LECTURE_TTL
        lancer(function() CIBLE.EnCours[cle] = nil end)
    end

    local function ChargerRang(sid64)
        local SQL = sam and sam.SQL
        local sid32 = util.SteamIDFrom64(sid64)
        if not SQL or not sid32 then return end
        Lire("r" .. sid64, function(fin)
            SQL.Query(string.format("SELECT `rank` FROM `sam_players` WHERE `steamid` = %s LIMIT 1",
                SQL.Escape(sid32)), function(row)
                fin()
                -- Absent de sam_players = jamais promu : rang de base.
                CIBLE.NoterRang(sid64, istable(row) and row.rank or "user")
            end, true)
        end)
    end

    local function ChargerProprio(charId)
        if not (ArkaiaDB and ArkaiaDB.ArkaiaRunQuery) then return end
        Lire("p" .. charId, function(fin)
            ArkaiaDB:ArkaiaRunQuery(string.format([[
                SELECT p.ark_steamid FROM ark_characters c
                INNER JOIN ark_players p ON c.ark_player_id = p.ark_id
                WHERE c.ark_char_id = %d LIMIT 1;
            ]], charId), function(rows, err)
                fin()
                if err then return end
                CIBLE.NoterProprio(charId, rows and rows[1] and tostring(rows[1].ark_steamid or "") or "")
            end)
        end)
    end

    -- true si `ply` peut agir sur le compte `sid64` ; sinon false + message.
    function CIBLE.PeutCibler(ply, sid64)
        if sam.isconsole(ply) or not IsValid(ply) then return true end
        if sid64 == ply:SteamID64() then return true end

        local cible = player.GetBySteamID64(sid64)
        if IsValid(cible) then
            if ply:CanTarget(cible) then return true end
            return false, "[ARK] Ce joueur a un rang superieur au votre."
        end

        local r = CIBLE.Rangs[sid64]
        if not r or r.expire < CurTime() then
            ChargerRang(sid64)
            return false, "[ARK] Verification du rang de ce joueur hors ligne... relancez la commande."
        end
        if ply:CanTargetRank(r.rang) then return true end
        return false, "[ARK] Ce joueur a un rang superieur au votre."
    end

    -- true + sid64 du proprietaire si `charId` existe et appartient a `sidAttendu`
    -- (quand un joueur a ete choisi avant) ; sinon false + message.
    function CIBLE.VerifierPerso(charId, sidAttendu)
        local p = CIBLE.Proprios[charId]
        if not p or p.expire < CurTime() then
            ChargerProprio(charId)
            return false, "[ARK] Verification du personnage #" .. charId .. "... relancez la commande."
        end
        if p.sid == "" then
            return false, "[ARK] Personnage #" .. charId .. " introuvable."
        end
        if sidAttendu and sidAttendu ~= p.sid then
            return false, "[ARK] Le personnage #" .. charId .. " n'appartient pas au joueur choisi."
        end
        return true, nil, p.sid
    end

    -- Un rang change : la valeur en cache ne vaut plus rien.
    hook.Add("SAM.ChangedSteamIDRank", "ARK_SAM_Cible_Rang", function(steamid)
        local s64 = util.SteamIDTo64(tostring(steamid or ""))
        if s64 then CIBLE.Rangs[s64] = nil end
    end)
    hook.Add("SAM.ChangedPlayerRank", "ARK_SAM_Cible_RangJoueur", function(pl)
        if IsValid(pl) then CIBLE.Rangs[pl:SteamID64() or ""] = nil end
    end)

    local MAX_RESULTS = 30

    local function canRequest(ply)
        if not IsValid(ply) then return false end
        if ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(ply) then return true end
        if ply:IsAdmin() then return true end
        return false
    end

    local function finishAndSend(ply, token, order, found)
        if not IsValid(ply) then return end

        -- connectés toujours en tête
        local sorted = {}
        for _, sid64 in ipairs(order) do
            if IsValid(player.GetBySteamID64(sid64)) then sorted[#sorted + 1] = sid64 end
        end
        for _, sid64 in ipairs(order) do
            if not IsValid(player.GetBySteamID64(sid64)) then sorted[#sorted + 1] = sid64 end
        end

        net.Start("ARK_SAM_SendPlayerDirectory")
            net.WriteUInt(token, 16)
            net.WriteUInt(#sorted, 8)
            for _, sid64 in ipairs(sorted) do
                local e = found[sid64]
                local online = player.GetBySteamID64(sid64)
                local isOnline = IsValid(online)
                local pseudo = (isOnline and online:Nick()) or e.steamName or "Inconnu"
                local rank = (isOnline and online:GetUserGroup()) or e.rank or "user"

                -- Rang hors ligne lu a l'instant dans sam_players : il servira au
                -- controle d'immunite quand ce joueur sera choisi.
                if not isOnline and e.rank then CIBLE.NoterRang(sid64, e.rank) end

                net.WriteString(sid64)
                net.WriteString(string.sub(tostring(pseudo), 1, 60))
                net.WriteString(string.sub(tostring(e.persos or ""), 1, 110))
                net.WriteString(string.sub(tostring(rank), 1, 30))
                net.WriteBool(isOnline)
            end
        net.Send(ply)
    end

    net.Receive("ARK_SAM_RequestPlayerDirectory", function(_, ply)
        if not canRequest(ply) then return end

        local token = net.ReadUInt(16)
        local search = string.Trim(string.sub(tostring(net.ReadString() or ""), 1, 64))

        local now = CurTime()
        if (ply._ark_dir_next or 0) > now then return end
        ply._ark_dir_next = now + 0.15

        if not (ArkaiaDB and ArkaiaDB.ArkaiaRunQuery and ArkaiaDB.connection) then return end

        local SQL = sam and sam.SQL
        local found, order = {}, {}

        local function touch(sid64)
            local e = found[sid64]
            if not e then
                if #order >= MAX_RESULTS then return nil end
                e = {}
                found[sid64] = e
                order[#order + 1] = sid64
            end
            return e
        end

        -- les connectés qui matchent la recherche sont toujours présents,
        -- même s'ils sortiraient de la limite SQL
        local lowerSearch = string.lower(search)
        for _, pl in ipairs(player.GetAll()) do
            local sid64 = pl:SteamID64()
            if sid64 then
                local matches = (search == "")
                    or string.find(string.lower(pl:Nick() or ""), lowerSearch, 1, true)
                    or string.find(pl:SteamID() or "", search, 1, true)
                    or string.find(sid64, search, 1, true)
                if matches then
                    touch(sid64)
                end
            end
        end

        -- étape 3 : pseudo Steam + rank des joueurs hors ligne (sam_players)
        local function backfillSteamNames()
            if not SQL then finishAndSend(ply, token, order, found) return end

            local missing = {}
            for _, sid64 in ipairs(order) do
                if not found[sid64].steamName and not IsValid(player.GetBySteamID64(sid64)) then
                    local sid32 = util.SteamIDFrom64(sid64)
                    if sid32 then missing[#missing + 1] = SQL.Escape(sid32) end
                end
            end
            if #missing == 0 then finishAndSend(ply, token, order, found) return end

            SQL.Query(string.format(
                "SELECT `steamid`, `name`, `rank` FROM `sam_players` WHERE `steamid` IN (%s)",
                table.concat(missing, ",")), function(rows)
                if istable(rows) then
                    for _, row in ipairs(rows) do
                        local sid64 = util.SteamIDTo64(tostring(row.steamid or ""))
                        local e = found[sid64]
                        if e then
                            e.steamName = tostring(row.name or "")
                            e.rank = tostring(row.rank or "user")
                        end
                    end
                end
                finishAndSend(ply, token, order, found)
            end)
        end

        -- étape 2 : recherche par pseudo Steam (couvre aussi les joueurs sans personnage)
        local function searchSteamNames()
            if search == "" or not SQL then backfillSteamNames() return end

            SQL.Query(string.format(
                "SELECT `steamid`, `name`, `rank` FROM `sam_players` WHERE `name` LIKE %s ORDER BY `last_join` DESC LIMIT %d",
                SQL.Escape("%" .. search .. "%"), MAX_RESULTS), function(rows)
                if istable(rows) then
                    for _, row in ipairs(rows) do
                        local sid64 = util.SteamIDTo64(tostring(row.steamid or ""))
                        if validateSteamID64(sid64) then
                            local e = touch(sid64)
                            if e then
                                e.steamName = tostring(row.name or "")
                                e.rank = tostring(row.rank or "user")
                            end
                        end
                    end
                end
                backfillSteamNames()
            end)
        end

        -- étape 1 : source principale — ark_players + personnages (ark_player_id)
        local seeded = {}
        for _, sid64 in ipairs(order) do
            seeded[#seeded + 1] = "'" .. sid64 .. "'"
        end
        local seedClause = (#seeded > 0) and ("p.ark_steamid IN (" .. table.concat(seeded, ",") .. ")") or nil

        local filter = ""
        if search ~= "" then
            local kw = ARK_SQLEscape("%" .. search .. "%")
            filter = string.format([[
                WHERE p.ark_steamid LIKE '%s'
                   OR EXISTS (
                        SELECT 1 FROM ark_characters c2
                        WHERE c2.ark_player_id = p.ark_id AND c2.ark_firstname LIKE '%s'
                   )
            ]], kw, kw)
            if seedClause then
                filter = filter .. " OR " .. seedClause
            end
        end

        -- les connectés (seedClause) passent devant pour ne jamais être coupés par LIMIT
        local orderBy = seedClause
            and string.format("ORDER BY (%s) DESC, p.ark_id DESC", seedClause)
            or "ORDER BY p.ark_id DESC"

        local q = string.format([[
            SELECT p.ark_steamid AS sid,
                   GROUP_CONCAT(c.ark_firstname ORDER BY c.ark_char_id SEPARATOR ', ') AS persos
            FROM ark_players p
            LEFT JOIN ark_characters c ON c.ark_player_id = p.ark_id
            %s
            GROUP BY p.ark_id, p.ark_steamid
            %s
            LIMIT %d;
        ]], filter, orderBy, MAX_RESULTS)

        ArkaiaDB:ArkaiaRunQuery(q, function(rows)
            if istable(rows) then
                for _, row in ipairs(rows) do
                    local sid64 = validateSteamID64(row.sid)
                    if sid64 then
                        local e = touch(sid64) or found[sid64]
                        if e and row.persos and row.persos ~= "" then
                            e.persos = tostring(row.persos)
                        end
                    end
                end
            end
            searchSteamNames()
        end)
    end)
end

if CLIENT then
    ARK_SAM_PlayerDirActive = ARK_SAM_PlayerDirActive or {}

    net.Receive("ARK_SAM_SendPlayerDirectory", function()
        local token = net.ReadUInt(16)
        local count = net.ReadUInt(8)
        local entries = {}
        for i = 1, count do
            entries[i] = {
                sid64  = net.ReadString(),
                pseudo = net.ReadString(),
                persos = net.ReadString(),
                rank   = net.ReadString(),
                online = net.ReadBool(),
            }
        end
        if ARK_SAM_PlayerDirActive.populate then
            ARK_SAM_PlayerDirActive.populate(token, entries)
        end
    end)
end

command.new_argument("ark_steamid64")
    :OnExecute(function(arg, input, ply, cmd, result, n)
        input = tostring(input or ""):Trim()

        -- 1) SteamID64 direct (7656...)
        local steamID = validateSteamID64(input)

        -- 2) Format STEAM_0:X:Y -> SteamID64
        if not steamID and string.match(input, "^STEAM_%d:%d:%d+$") then
            local sid64 = util.SteamIDTo64(input)
            if sid64 and sid64 ~= "0" then steamID = sid64 end
        end

        -- 3) Pseudo d'un joueur connecte (exact prioritaire, sinon substring unique)
        if not steamID and input ~= "" then
            local low = string.lower(input)
            local exact, subMatch, subCount = nil, nil, 0
            for _, p in ipairs(player.GetAll()) do
                local nick = string.lower(p:Nick())
                if nick == low then exact = p break end
                if string.find(nick, low, 1, true) then subMatch = p subCount = subCount + 1 end
            end
            local pick = exact or (subCount == 1 and subMatch or nil)
            if IsValid(pick) then steamID = pick:SteamID64() end
        end

        if not steamID then
            local msg = "[ARK] Cible invalide : donne un SteamID64 (7656...), un STEAM_0:X:Y, ou le pseudo exact d'un joueur connecte."
            if IsValid(ply) then ply:ChatPrint(msg) else MsgN(msg) end
            return false
        end

        -- Meme regle que l'argument steamid de SAM : pas de cible de rang
        -- superieur, sauf commande de lecture (allow_higher_target).
        if SERVER and not arg.allow_higher_target and ARK_SAM_CIBLE then
            local ok, why = ARK_SAM_CIBLE.PeutCibler(ply, steamID)
            if not ok then
                if IsValid(ply) then ply:ChatPrint(why) else MsgN(why) end
                return false
            end
        end
        result[n] = steamID
    end)
    :Menu(function(set_result, body, buttons, arg, childs)
        local SUI = sam.SUI
        local setResult = ARK_SAM_UI and ARK_SAM_UI.WrapSetResult(set_result) or set_result

        body.has_steamid64_arg = true
        body.steamid64_value   = nil

        -- réutilisation de la colonne existante (même pattern que l'argument player natif)
        local dir = body.ark_player_dir
        if dir and IsValid(dir.left_body) then
            dir.set_result = setResult
            dir.selectedSid = nil
            dir.left_body:Show()
            if IsValid(dir.search) then dir.search:SetText("") end
            dir.request("")
            return
        end

        dir = { set_result = setResult, selectedSid = nil }
        body.ark_player_dir = dir

        local function applySteamID(steamID)
            if dir.set_result then dir.set_result(steamID) end
            body.steamid64_value = steamID
            if body.onSteamID64Change then
                body.onSteamID64Change(steamID)
            end
        end

        -- colonne de joueurs identique à celle de l'argument player natif
        local SetVisible = FindMetaTable("Panel").SetVisible

        local left_body = body:Add("SAM.Panel")
        left_body:Dock(LEFT)
        left_body:DockMargin(0, 0, 5, 0)
        left_body:SetWide(0)
        left_body.no_remove = true
        left_body.no_change = "ark_steamid64"

        SetVisible(left_body, false)
        left_body.SetVisible = function(s, visible)
            if visible == s:IsVisible() or visible == s.visible_state then return end

            if visible then
                SetVisible(s, true)
                s:InvalidateLayout(true)
            end

            s.visible_state = visible
            s:Stop()

            s:SizeTo(visible and SUI.Scale(320) or 0, -1, 0.2, 0, 0, function()
                SetVisible(s, visible)
                s:InvalidateParent(true)
            end)
        end
        left_body:Show()
        table.insert(childs, left_body)
        dir.left_body = left_body

        local ply_list = left_body:Add("SAM.ScrollPanel")
        ply_list:Dock(FILL)
        ply_list:Background(Color(34, 34, 34), 3)
        ply_list.Paint = function(s, w, h)
            s:RoundedBox("Background", 3, 0, 0, w, h, SUI.GetColor("text_entry_bg"))
        end
        dir.list = ply_list

        local search_entry = left_body:Add("SAM.TextEntry")
        search_entry:Dock(TOP)
        search_entry:DockMargin(0, 0, 0, 5)
        search_entry:SetPlaceholder("Search... (pseudo/prenom RP/steamid)")
        search_entry:SetBackground(Color(34, 34, 34))
        search_entry:SetTall(25)
        search_entry:SetNoBar(true)
        dir.search = search_entry

        local reqToken = 0
        local rowButtons = {}
        local SEARCH_TIMER = "ark_sam_dir_search_" .. tostring(left_body)

        dir.request = function(txt)
            reqToken = (reqToken + 1) % 65536
            ARK_SAM_PlayerDirActive.token = reqToken
            net.Start("ARK_SAM_RequestPlayerDirectory")
                net.WriteUInt(reqToken, 16)
                net.WriteString(tostring(txt or ""))
            net.SendToServer()
        end

        local ONLINE_DOT = Color(80, 210, 120)

        local function populate(token, entries)
            if token ~= ARK_SAM_PlayerDirActive.token then return end
            if not IsValid(ply_list) then return end

            ply_list:Clear()
            rowButtons = {}

            for _, e in ipairs(entries) do
                local sid32 = util.SteamIDFrom64(e.sid64) or e.sid64

                local btn = ply_list:Add("SAM.Button")
                btn:Dock(TOP)
                btn:DockMargin(0, 0, 0, 2)
                btn:DockPadding(4, 4, 4, 4)
                btn:SetContained(false)
                btn:SetText("")
                if e.persos ~= "" then
                    btn:SetTooltip("Personnages: " .. e.persos)
                end

                local line = btn:Add("SAM.PlayerLine")
                line:SetMouseInputEnabled(false)
                line:SetInfo({
                    steamid = sid32,
                    name = e.pseudo,
                    rank = e.rank,
                })

                btn:InvalidateLayout(true)
                btn:SizeToChildren(false, true)

                btn.Selected = (dir.selectedSid == e.sid64)

                btn.PaintOver = function(s, w, h)
                    if e.online then
                        draw.RoundedBox(4, w - 14, math.floor(h * 0.5) - 4, 8, 8, ONLINE_DOT)
                    end
                end

                btn.DoClick = function(s)
                    for _, other in ipairs(rowButtons) do
                        other.Selected = false
                    end
                    s.Selected = true
                    dir.selectedSid = e.sid64
                    applySteamID(e.sid64)
                end

                rowButtons[#rowButtons + 1] = btn
            end
        end

        ARK_SAM_PlayerDirActive.populate = populate

        -- recherche au fil de la frappe (même mécanisme que la liste native)
        function search_entry:OnValueChange(text)
            if text == nil then text = self:GetValue() end
            timer.Create(SEARCH_TIMER, 0.25, 1, function()
                if IsValid(search_entry) then
                    dir.request(text)
                end
            end)
        end

        local myPopulate = populate
        left_body.OnRemove = function()
            timer.Remove(SEARCH_TIMER)
            if ARK_SAM_PlayerDirActive.populate == myPopulate then
                ARK_SAM_PlayerDirActive.populate = nil
            end
            if body.ark_player_dir == dir then
                body.ark_player_dir = nil
            end
        end

        -- premier remplissage : connectés en tête puis derniers joueurs enregistrés
        dir.request("")
    end)
    :AutoComplete(function(arg, result, text)
        text = tostring(text or ""):Trim()
        if validateSteamID64(text) then
            table.insert(result, text)
        end
    end)
:End()

