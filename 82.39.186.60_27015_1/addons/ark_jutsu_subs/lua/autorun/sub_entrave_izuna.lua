-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_entrave_izuna.lua
-- ═══════════════════════════════════════════════════════════════
--  L'ENTRAVE D'IZUNA — sub_entrave_izuna (genjutsu)
-- ═══════════════════════════════════════════════════════════════
--
-- Le lanceur vise un joueur. La victime, et elle seule :
--  · voit son ecran se troubler et s'assombrir pendant TOUT le silence, et
--    des mots qui la provoquent pendant `duree_flou` (un message reseau a elle
--    seule : durees + graine de tirage) ;
--  · reste sous SILENCE `duree_silence` (ARK_CC, type existant : plus aucune
--    technique) ;
--  · ne peut pas se mettre en mode combat pendant ce silence-la. Ce refus est
--    propre a cette technique : les autres silences du jeu ne le posent pas.
--
-- CE N'EST PAS UN ETOURDISSEMENT : aucun gel, aucune animation imposee, aucune
-- sortie forcee du mode combat. Une victime deja en combat y reste ; le silence
-- suffit, elle ne lance plus rien.
--
-- IMMUNITES. Une cible ARK_IsPerceptionImmune n'a rien du tout. Les immunites au
-- silence s'appliquent d'elles-memes par ARK_CC ; si ARK_CC refuse le silence,
-- le refus du mode combat n'est pas pose non plus (les deux vont ensemble).

ARK_ENTRAVE = ARK_ENTRAVE or {}
local JID = "sub_entrave_izuna"
ARK_ENTRAVE.JID = JID
ARK_ENTRAVE.NET = "ARK_EntraveIzuna"

--- Les reglages de rendu et les textes (table `interne`, hors panel).
function ARK_ENTRAVE.Interne()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    return entry and entry.interne
end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("subjutsu/cl_entrave_izuna.lua")
else
    include("subjutsu/cl_entrave_izuna.lua")
    return
end

util.AddNetworkString(ARK_ENTRAVE.NET)

--- Les valeurs du niveau (panel compris) et `interne` recollee par-dessous.
function ARK_ENTRAVE.Config(level)
    if not ARK_SUBJUTSU_SV or not ARK_SUBJUTSU_SV.GetJutsuConfig then return end
    local base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level or 1)
    if not base then return end
    local entry = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
    local interne = (entry and entry.interne) or ARK_ENTRAVE.Interne() or {}
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(interne) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function Utilisable(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and not p:InVehicle()
        and not (ARK_EstModeStaff and ARK_EstModeStaff(p))
end

--- Le joueur vise, ou nil. Boite de largeur `hitbox`, arretee par les murs.
local function Viser(lanceur, cfg)
    local portee = tonumber(cfg.portee) or 0
    if portee <= 0 then return end
    local h = math.max(0, tonumber(cfg.hitbox) or 0)
    local depart = lanceur:EyePos()
    local fin = depart + lanceur:GetAimVector() * portee
    local tr
    if h > 0 then
        tr = util.TraceHull({ start = depart, endpos = fin, filter = lanceur, mask = MASK_SHOT,
            mins = Vector(-h, -h, -h), maxs = Vector(h, h, h) })
    else
        tr = util.TraceLine({ start = depart, endpos = fin, filter = lanceur, mask = MASK_SHOT })
    end
    local cible = tr.Entity
    if not tr.Hit or not Utilisable(cible) or cible == lanceur then return end
    return cible
end

--- Vrai tant que le refus du mode combat tient : l'echeance de la technique
--- n'est pas passee ET son silence a elle est toujours la. Un purificateur qui
--- retire ce silence (ARK_CC.Remove / Clear) leve donc aussi le refus ; un
--- silence venu d'une autre technique ne le prolonge pas.
function ARK_ENTRAVE.Active(ply)
    local fin = IsValid(ply) and ply.Ark_EntraveIzunaUntil
    if not fin then return false end
    local now = CurTime()
    local silence = ply._CC and ply._CC.silence and ply._CC.silence[JID]
    if now >= fin or not silence or silence <= now then
        ply.Ark_EntraveIzunaUntil = nil
        return false
    end
    return true
end

--- Pose l'effet sur la victime. Rend vrai si le silence a ete accepte.
function ARK_ENTRAVE.Appliquer(lanceur, victime, cfg)
    local silence = tonumber(cfg.duree_silence) or 0
    local accepte = silence > 0 and ARK_CC and ARK_CC.Add(victime, "silence", JID, silence, lanceur) == true
    if accepte then
        victime.Ark_EntraveIzunaUntil = CurTime() + silence
    end
    -- L'ecran trouble : un message a la victime seule. Le flou dure tout le
    -- silence REEL (la tenacite l'a peut-etre raccourci) ; les mots, eux,
    -- `duree_flou`. Silence refuse : le flou ne dure que le temps des mots.
    local mots = tonumber(cfg.duree_flou) or 0
    local flou = mots
    local fin = accepte and victime._CC and victime._CC.silence and victime._CC.silence[JID]
    if fin then flou = math.max(mots, fin - CurTime()) end
    net.Start(ARK_ENTRAVE.NET)
        net.WriteFloat(flou)
        net.WriteFloat(mots)
        net.WriteUInt(math.random(0, 65535), 16)
    net.Send(victime)
    return accepte
end

ARK_JUTSU_HANDLER[JID] = function(lanceur)
    if not Utilisable(lanceur) then return end
    if lanceur:GetNWBool("IsMudrasActive", false) or lanceur:GetNWBool("Ark_BlockActions", false)
        or (ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(lanceur, "jutsu")) then return end
    if ARK_IsOnCooldown(lanceur, JID) then return end
    local niveau = ARK_GetSubJutsuLevel(lanceur, JID)
    if not niveau or niveau <= 0 then return end
    local cfg = ARK_ENTRAVE.Config(niveau)
    if not cfg then return end

    -- Visee ratee ou cible immunisee : ni chakra, ni recharge.
    local victime = Viser(lanceur, cfg)
    if not victime then return end
    if ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(victime) then return end

    if not ARK_TryConsumeChakra(lanceur, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(lanceur, JID, cfg.cooldown)

    if ARK_ANIM and ARK_ANIM.Play and cfg.anim_lanceur then
        local duree = ARK_ANIM:Play(lanceur, cfg.anim_lanceur)
        if duree and duree > 0 then lanceur.Ark_AnimLocked = CurTime() + duree end
    end

    ARK_ENTRAVE.Appliquer(lanceur, victime, cfg)
end

-- ── Le mode combat reste ferme pendant l'Entrave ─────────────────────────
-- Meme porte que les actions RP (sh_rp_action.lua) : le bascule de mode
-- combat n'a pas a connaitre cette technique.
hook.Add("ARK_CanEnterCombatMode", "ARK_EntraveIzuna_BloqueCombat", function(ply)
    if not ARK_ENTRAVE.Active(ply) then return end
    if ARK_SendNotification then
        local I = ARK_ENTRAVE.Interne() or {}
        ARK_SendNotification(ply, I.refus_titre or "", I.refus_texte or "", "warning", tonumber(I.refus_duree) or 3)
    end
    return false
end)

-- ── Nettoyage ─────────────────────────────────────────────────────────────
local function Oublier(ply)
    if not IsValid(ply) then return end
    ply.Ark_EntraveIzunaUntil = nil
    if ARK_CC and ARK_CC.Remove then ARK_CC.Remove(ply, "silence", JID) end
end
ARK_ENTRAVE.Oublier = Oublier
hook.Add("PlayerDeath", "ARK_EntraveIzuna_Mort", Oublier)
hook.Add("PlayerDisconnected", "ARK_EntraveIzuna_Deco", Oublier)

