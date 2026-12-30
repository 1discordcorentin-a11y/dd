-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/cl_hud_liaisons.lua
if not CLIENT then return end

-- Le HUD lit les mêmes états que les anciens écrans. Les opérations restent
-- dans leurs addons : inventaire, escouade, raccourcis et combat.
local H = ArkHUD
H.DrawPortrait = function(ply, cx, cy, radius)
    if Ark_DrawHUDPortrait then Ark_DrawHUDPortrait(ply, cx, cy, radius) end
end
-- Ce portrait-là pose lui-même son masque rond : le HUD ne le pose plus avant lui (17/12, FPS).
H.PortraitAutoMasque = H.DrawPortrait

function H.Health(ply)
    if ply:GetNWBool("Ark_IsWaterClone", false) then
        local clone = _G.ARK_CloneHP
        return (clone and clone.current) or ply:GetNWInt("Ark_CloneCurrentHP", 0),
            (clone and clone.max) or ply:GetNWInt("Ark_CloneMaxHP", 100)
    elseif ply:GetNWBool("Ark_Itononome_CloneMode", false) then
        return ply:GetNWInt("Ark_Itononome_CoffinHP", 0), ply:GetNWInt("Ark_Itononome_CoffinMaxHP", 1)
    end
    return (ARK_GetHP and ARK_GetHP(ply)) or ply:Health(), ply:GetNWInt("Ark_MaxHP", 100)
end

local function DisplayName(ply, fallback)
    if IsValid(ply) and ply ~= LocalPlayer() and ARK_KnowList_ClientIsKnown
        and not ARK_KnowList_ClientIsKnown(ply) then return "???" end
    return fallback or (IsValid(ply) and ply:GetNWString("CharacterName", "???")) or "???"
end

function H.SyncSquad()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local tele = _G.ARK_TELEPATHIE_STATE
    local linked = tele and tele.active and #(tele.members or {}) > 0
    local source = linked and tele.members or (_G.SquadMembers or {})
    if #source == 0 then H.ClearSquad() return end
    local members, leader, leaderName = {}, false, ""
    for _, m in ipairs(source) do
        local ply = m.ply
        local chief = linked and ply == tele.caster or (not linked and m.isLeader)
        local name = DisplayName(ply, m.name)
        -- LA VIE D'UN ESPRIT RELIE SE LIT SUR LE JOUEUR LUI-MEME. L'escouade
        -- recoit hp/maxHp du serveur ; la telepathie ne les envoie pas, et la
        -- barre restait vide. Les PV Ark sont une variable reseau : on les a
        -- des que l'entite est la, ce qui est le cas a portee de lien.
        local hp
        if linked then
            local cur, max = 0, 100
            if IsValid(ply) then cur, max = H.Health(ply) end
            hp = math.Clamp((tonumber(cur) or 0) / math.max(1, tonumber(max) or 100), 0, 1)
        else
            hp = math.Clamp((tonumber(m.hp) or 0) / math.max(1, tonumber(m.maxHp) or 100), 0, 1)
        end
        members[#members + 1] = {
            ply = ply, steamid = m.steamid, name = name, isLeader = chief,
            hp = hp,
        }
        if chief then leaderName = name; leader = ply == lp end
    end
    table.sort(members, function(a, b)
        if a.isLeader ~= b.isLeader then return a.isLeader == true end
        return tostring(a.steamid or a.name) < tostring(b.steamid or b.name)
    end)
    H.SetSquad(linked and "Lien télépathique" or ("de " .. leaderName), members, leader)
    H.Squad.telepathy = linked
    -- La resistance partagee, a cote du titre « Escouade » : elle BOUGE a
    -- chaque esprit relie en plus, et sans le chiffre on ne peut pas juger si
    -- relier une personne de plus vaut encore le coup.
    H.Squad.resist = linked and tonumber(tele.resist) or nil
end

-- Portrait d'un membre : DrawHeadPreview (ark_escouade) efface le masque et pose le sien. Les deux opérations d'échec
-- du masque, qu'il ne règle pas, gardent la valeur que le HUD posait avant lui (17/12, FPS).
hook.Remove("ArkHUD_DrawSquadPortrait", "ArkHUD_Portraits")
function H.PortraitEscouade(member, cx, cy, radius)
    if not DrawHeadPreview or not IsValid(member.ply) then return end
    if H.Allege() then return end   -- 19/12 : bataille, le rond reste noir ; nom et barre de vie sont gardés
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    DrawHeadPreview(cx, cy, radius * 2, member.ply)
end

local lastSquadAction = 0
function H.SquadAction(action, index, target)
    local now = RealTime()
    if now < lastSquadAction then return end
    local s = H.Squad
    if s and s.telepathy then return end
    if action == "invite" and not target then H.OpenInviteMenu() return end
    local message
    if action == "leave" and s then
        message = s.leader and "ARK_Escouade_Dissolve" or "ARK_Escouade_Leave"
    elseif (action == "kick" or action == "promote") and s and s.leader then
        target = target or (s.members[index] and s.members[index].ply)
        local found = false
        for _, m in ipairs(s.members) do if m.ply == target and not m.isLeader then found = true break end end
        if not found then return end
        message = action == "promote" and "ARK_Escouade_Promote" or "ARK_Escouade_Kick"
    elseif action == "invite" and (not s or s.leader) then
        message = "ARK_Escouade_InvitePlayer"
    end
    if not message then return end
    if action ~= "leave" and (not IsValid(target) or target == LocalPlayer()) then return end
    lastSquadAction = now + (action == "invite" and 2.1 or (action == "promote" and 1.1 or 0.5))
    net.Start(message)
    if action ~= "leave" then net.WriteEntity(target) end
    net.SendToServer()
    H.CloseSquadMenu()
end

local volumePending, volumeAt
hook.Add("ArkHUD_RadioVolume", "ArkHUD_Volume", function(value)
    volumePending, volumeAt = value, RealTime()+0.15
end)

function H.GetGameBinds()
    local out = {}
    for _, b in ipairs((ARK_KEYBINDINGS and ARK_KEYBINDINGS.Binds) or {}) do
        -- une touche reservee (un clan...) ne se montre qu'a qui peut s'en servir
        if b.visible and not b.visible() then continue end
        local id = b.id
        out[#out + 1] = {
            id = id, label = b.name,
            defaultCode = (ARK_KEYBINDINGS.KeyNameToID or {})[string.lower(b.default or "")] or 0,
            get = function() return (Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction(id)) or 0 end,
            save = function(code)
                local name = code == 0 and "" or input.GetKeyName(code)
                if not name or not Ark_SaveKeyForAction then return end
                Ark_SaveKeyForAction(id, name)
                hook.Run("ARK_KeybindsChanged")
            end,
        }
    end
    return out
end

function H.OpenMemberVolume(ply, name)
    if not IsValid(ply) or not ARK_SQUAD_VOICE then return end
    local choices = {}
    for _, value in ipairs({0, 0.25, 0.5, 0.75, 1}) do
        choices[#choices+1] = {label = math.floor(value*100).." %", action = function()
            if IsValid(ply) then ARK_SQUAD_VOICE.Set(ply, value) end
        end}
    end
    H.OpenChoice("Volume : "..name, choices)
end

function H.OpenInviteMenu()
    local choices, lp = {}, LocalPlayer()
    if not IsValid(lp) then return end
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= lp and ARK_MenuPeutMontrer(ply) and ply:GetPos():DistToSqr(lp:GetPos()) <= 500*500 then
            local alreadyMember = false
            for _, m in ipairs((H.Squad and H.Squad.members) or {}) do
                if m.ply == ply then alreadyMember = true break end
            end
            if not alreadyMember then
                choices[#choices+1] = {label = DisplayName(ply), action = function()
                    if not ARK_MenuPeutMontrer(ply) then
                        ARK_SendNotification("Escouade", "Ce joueur est trop loin pour être invité.", "error", 5)
                        return
                    end
                    H.SquadAction("invite", nil, ply)
                end}
            end
        end
    end
    H.OpenChoice("Inviter dans l’escouade", choices, {refresh=H.OpenInviteMenu})
end

function H.ReceiveInvitation(leader)
    local function respond(accept)
        if not IsValid(leader) then return end
        net.Start("ARK_Escouade_RespondToInvite")
        net.WriteEntity(leader)
        net.WriteBool(accept)
        net.SendToServer()
    end
    H.OpenChoice("Invitation de "..DisplayName(leader), {
        {label = "Accepter", action = function() respond(true) end},
        {label = "Refuser", action = function() respond(false) end},
    })
end

function H.SyncMission()
    local api = ARK_MISSIONS
    local state = api and api.Client
    local config = state and state.ActiveMission and api.GetMissionConfig(state.ActiveMission)
    if not config or not api.HUDObjectiveProgress then H.ClearMission() return end
    local text, sum, count = {}, 0, 0
    for _, obj in ipairs(config.objectives or {}) do
        local ratio = api.HUDObjectiveProgress(obj, state.ActiveProgress or {})
        sum, count = sum + ratio, count + 1
        text[#text+1] = (obj.description or "Objectif").." · "..math.floor(ratio*100).." %"
    end
    local progress = count > 0 and sum/count or 0
    -- carte de cl_hud_mission.lua : le pied dit ou la valider, en or une fois finie
    H.SetMission({name = config.name or config.title or "Mission", objective = table.concat(text, "\n"),
        progress = progress,
        footer = progress >= 1 and "Retourne au tableau des missions pour la valider" or "À valider au tableau des missions"})
end

local potionItems = {}
local function SyncPotions()
    local bag = ArkInventory and ArkInventory.ClientData and ArkInventory.ClientData.bag
    local alchemy = ARK_CRAFT and ARK_CRAFT.ALCHIMIE
    local candidates, seen = {}, {}
    for slot, stack in pairs(bag or {}) do
        local cfg = stack.item and ArkItemConfig and ArkItemConfig[stack.item]
        if cfg and alchemy and alchemy.Effets[stack.item] and not seen[stack.item] then
            seen[stack.item] = true
            candidates[#candidates+1] = {id = stack.item, slot = slot, icon = cfg.icon}
        end
    end
    table.sort(candidates, function(a, b) return a.id < b.id end)
    for i = 1, 3 do
        local value = candidates[i]
        if not potionItems[i] or not value or potionItems[i].id ~= value.id or potionItems[i].icon ~= value.icon then
            H.SetPotionSlot(i, value and value.icon)
        end
        potionItems[i] = value
    end
end

local nextPotion = 0
concommand.Add("ark_hud_potion_use", function()
    if not H.IsEnabled() or RealTime() < nextPotion then return end
    SyncPotions()
    local entry = potionItems[H.GetMainPotion()]
    if entry and ARK_INV and ARK_INV.Reseau then
        nextPotion = RealTime()+0.4
        ARK_INV.Reseau.Consommer(entry.slot)
    end
end)

local nextSync, character = 0, nil
hook.Add("Think", "ArkHUD_Synchroniser", function()
    if not H.IsEnabled() or RealTime() < nextSync then return end
    nextSync = RealTime() + 0.2
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local cid = ply:GetNWInt("CharacterId", 0)
    if character ~= cid then
        character = cid
        H.HasMissive = false
        H.CloseSquadMenu()
        H.CloseBindMenu()
    end
    H.SyncSquad()
    if volumePending and RealTime() >= volumeAt and ARK_SQUAD_VOICE then
        for _, m in ipairs((H.Squad and H.Squad.members) or {}) do
            if IsValid(m.ply) and m.ply ~= ply then ARK_SQUAD_VOICE.Set(m.ply, volumePending) end
        end
        volumePending = nil
    end
    H.SyncMission()
    SyncPotions()
    if ARK_GetRadioMuteState then
        H.RadioReceptionCut, H.RadioCut = ARK_GetRadioMuteState()
    end
    -- Les nouvelles actions restent sans touche tant que le joueur n'en a
    -- pas choisi une. E conserve ses usages en jeu.
    if ARK_KEYBINDINGS and not H.PotionBindsRegistered then
        H.PotionBindsRegistered = true
        table.insert(ARK_KEYBINDINGS.Binds, {id="hud_potion_next", name="Changer de potion rapide", default="", cmd="ark_hud_potion_next"})
        table.insert(ARK_KEYBINDINGS.Binds, {id="hud_potion_use", name="Boire la potion rapide", default="", cmd="ark_hud_potion_use"})
        hook.Run("ARK_KeybindsChanged")
    end
end)

hook.Add("ShutDown", "ArkHUD_Fermer", function()
    H.CloseSquadMenu()
    H.CloseBindMenu()
end)

