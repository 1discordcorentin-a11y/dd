-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_hyuga_tigre_zenith.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--[[ HYUGA : LE TIGRE DU ZENITH (sub_hyuga_tigre_zenith, rang S ; 29/11/2026)
Le lanceur s'eleve dans les airs, poings charges de chakra : le ciel s'ouvre au-dessus de lui en un vortex d'encre et
d'orage, le tigre geant a l'encre en sort et tourne sous le vortex. Le lanceur vise alors le sol (le viseur montre la
zone) et le lache d'un clic gauche (au bout de `zenith_visee` s, il part seul) : le tigre plonge et s'ecrase sur le
point vise, puis le lanceur redescend doucement (30/11, retour relaye par Slayn : « comme la video de reference,
monte en l'air et viser ou envoyer le tigre »).
  1. L'APPEL ET LA VISEE : le lanceur flotte, fige. Un etourdissement, la mort ou un depart l'interrompent avant le
     lacher : le tigre se dissipe, la moitie de la recharge est rendue (`zenith_rate_recharge`), il redescend.
  2. LA PLONGEE puis L'IMPACT au point vise (`zenith_portee` au plus, a l'horizontale) : un eclair frappe le point vise
     des le lacher (on voit ou il tombe), puis grosse zone (`zenith_degats` plein dans `zenith_rayon_plein`, puis
     jusqu'a `zenith_part_bord` au bord de `zenith_rayon`), court etourdissement, cibles soulevees ; un mur protege.
  3. LE TOURBILLON BLANC (`zenith_tourbillon_duree`) au point d'impact : petits degats a chaque tic et ralentissement.
Avec les LIONS JUMEAUX DU HAKKE actifs (sub_hyuga_lions_jumeaux), les lions des mains s'envolent vers le ciel :
`zenith_bonus_jumeaux` de degats en plus, et le buff des Lions Jumeaux se termine.
Logique : ce fichier ; rendu : subjutsu/cl_hyuga_tigre_zenith.lua. Nombres : SUB_JUTSU_TREE (panel).
]]
ARK_TIGRE_ZENITH = ARK_TIGRE_ZENITH or {}
local L = ARK_TIGRE_ZENITH
local JID = "sub_hyuga_tigre_zenith"
L.JID = JID
L.NET = "ArkTigreZenith"
L.LANCER, L.IMPACT, L.FIN, L.ENVOI = 1, 2, 3, 4
-- la version RP (sub_hyuga_tigre_zenith_rp, 02/12) : le nuage seul s'ouvre au-dessus du lanceur, puis se referme
L.JID_RP = "sub_hyuga_tigre_zenith_rp"
L.RP_OUVRIR, L.RP_FERMER = 5, 6
L.BITS = 3
L.COUCHE_RALENTI = "tigre_zenith"

local function Num(v, d)
    v = tonumber(v)
    if v == nil then return d end
    return v
end
L.Num = Num

local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

--- Config d'un niveau (panel d'equilibrage applique), avec les valeurs internes (choregraphie, sons, gestes).
--- `jid` : une autre fiche (la version RP), le Tigre par defaut.
function L.Config(level, jid)
    jid = jid or JID
    level = math.max(1, math.floor(Num(level, 1)))
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[jid]
    if not entry or not entry.levels then return end
    local base = entry.levels[level] or entry.levels[#entry.levels]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(jid, level) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[jid]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, jid, level)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

--- Les instants de la choregraphie (s depuis le lancement), partages : le client les rejoue depuis t0. L'impact n'est
--- connu qu'au lacher (`envoi` + duree de la plongee) : avant, il est repousse tres loin.
function L.Temps(cfg)
    cfg = cfg or {}
    local T = {
        envol = Num(cfg.t_envol, 0.4),           -- les lions des mains s'envolent (Lions Jumeaux actifs)
        ouverture = Num(cfg.t_ouverture, 0.7),   -- le ciel commence a s'ouvrir (orage, eclairs)
        eclat = Num(cfg.t_eclat, 1.7),           -- eclat blanc au coeur du vortex
        sortie = Num(cfg.t_sortie, 1.9),         -- le tigre sort du ciel
        orbite = Num(cfg.t_orbite, 2.8),         -- il a rejoint sa ronde sous le vortex
        vise = Num(cfg.t_visee, 3.2),            -- la main au lanceur : viseur, clic gauche
        flash = Num(cfg.t_flash, 0.8),           -- (apres l'impact) le flash blanc, le tourbillon se leve
        impact = 1e5,
    }
    T.arrivee = T.impact - 0.4
    return T
end

--- duree de la plongee (s) du vortex au point vise : plus loin, plus long, bornee
function L.Plongee(cfg, V, cible)
    local d = V:Distance(cible)
    return math.Clamp(Num(cfg.plongee_base, 0.7) + d / math.max(Num(cfg.plongee_vitesse, 2600), 100),
        Num(cfg.plongee_min, 1.2), Num(cfg.plongee_max, 1.8))
end

--- Le point vise au sol (partage : le viseur du lanceur est la ou le serveur fera tomber le tigre) : le regard du
--- lanceur jusqu'au sol, a `portee` au plus a l'horizontale ; un regard vers le ciel vise au bout de la portee. nil si
--- rien sous le point (vide, ou dans un batiment plus haut que le lanceur).
function L.Cible(ply, portee)
    local oeil = ply:EyePos()
    local dir = ply:GetAimVector()
    portee = math.max(Num(portee, 1800), 100)
    local h = Vector(dir.x, dir.y, 0)
    if h:LengthSqr() < 0.0001 then h = ply:GetForward() h.z = 0 end
    h:Normalize()
    local p
    if dir.z < -0.02 then
        local tr = util.TraceLine({ start = oeil, endpos = oeil + dir * (portee * 3), mask = MASK_SOLID_BRUSHONLY,
            filter = ply })
        p = tr.Hit and (tr.HitPos - dir * 6) or tr.HitPos
    else
        p = oeil + h * portee
    end
    local dx, dy = p.x - oeil.x, p.y - oeil.y
    local dh = math.sqrt(dx * dx + dy * dy)
    if dh > portee then
        p = Vector(oeil.x + dx / dh * portee, oeil.y + dy / dh * portee, math.max(p.z, oeil.z))
    end
    local tr = util.TraceLine({ start = p + Vector(0, 0, 8), endpos = p - Vector(0, 0, 4000), mask = MASK_SOLID_BRUSHONLY })
    if not tr.Hit or tr.StartSolid then return nil end
    return tr.HitPos, tr.HitNormal
end

-- ── LE VOL DU LANCEUR (partage : la prediction du client fait le meme calcul) ──────────────────────────────────────
-- Il decolle d'un coup (pas de lissage au depart : sous ~250 u/s le moteur le garderait au sol), flotte en ondulant,
-- puis redescend en douceur (vitesse nulle a l'arrivee : pas de degats de chute). Position imposee par la vitesse,
-- recalculee a chaque tic (les collisions restent celles du moteur), comme l'Ascension de Minato.
L.VOL = { montee = 0.9, descente = 1.3, houle = 7 }
local function HautVol(t, H)
    local m = L.VOL.montee
    local x = math.Clamp(t / m, 0, 1)
    return H * (1 - (1 - x) ^ 2.6) + L.VOL.houle * math.sin(math.max(t - m, 0) * 2.2) * Lisse((t - m) / 0.5)
end

--- hauteur du lanceur au-dessus de son point de depart a l'instant ct (nil : il ne vole pas)
function L.VolHauteur(ply, ct)
    local t0 = ply:GetNW2Float("ArkZenith_VolT0", 0)
    if t0 <= 0 or ct < t0 then return nil end
    local fin = ply:GetNW2Float("ArkZenith_VolFin", 0)
    if fin > 0 and ct >= fin then return nil end
    local H = ply:GetNW2Float("ArkZenith_VolH", 0)
    local desc = ply:GetNW2Float("ArkZenith_VolDesc", 0)
    if desc > 0 and ct > desc then
        return HautVol(desc - t0, H) * (1 - Lisse((ct - desc) / L.VOL.descente))
    end
    return HautVol(ct - t0, H)
end

function L.EnVol(ply)
    local t0 = ply:GetNW2Float("ArkZenith_VolT0", 0)
    if t0 <= 0 then return false end
    local fin = ply:GetNW2Float("ArkZenith_VolFin", 0)
    return fin <= 0 or CurTime() < fin
end

hook.Add("Move", "ArkTigreZenith_Vol", function(ply, mv)
    local ct = CurTime()
    local h = L.VolHauteur(ply, ct)
    if not h or ply:GetMoveType() ~= MOVETYPE_WALK then return end
    local dt = FrameTime()
    if dt <= 0 then dt = engine.TickInterval() end
    local A = ply:GetNW2Vector("ArkZenith_VolA", mv:GetOrigin())
    local h2 = L.VolHauteur(ply, ct + dt) or 0
    local v = (Vector(A.x, A.y, A.z + h2) - mv:GetOrigin()) / dt
    if v:LengthSqr() > 2400 * 2400 then v:Normalize() v:Mul(2400) end
    mv:SetVelocity(v)
end)

-- LE LANCEUR FIGE PENDANT L'APPEL ET LE VOL (partage). Ark_CombatFrozen ne bloque pas la marche
-- (sv_gel_lanceur.lua) : on annule l'entree de deplacement et la vitesse au sol jusqu'a ArkZenith_Fige.
hook.Add("SetupMove", "ArkTigreZenith_Fige", function(ply, mv)
    local fin = ply:GetNW2Float("ArkZenith_Fige", 0)
    if fin <= 0 or CurTime() >= fin then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
    if ply:IsOnGround() and not L.EnVol(ply) then
        local v = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    end
end)

-- LE CLIC GAUCHE EN VOL (partage) : jamais transmis a l'arme (pas de coup au corps a corps en l'air) ; pendant la
-- visee, un appui lache le tigre (front montant : un clic tenu avant la visee ne part pas tout seul).
-- 06/12/2026 nuit : StartCommand tourne cote client AVANT l'envoi de la commande ; un RemoveKey(IN_ATTACK) cote client
-- effacait le clic avant qu'il parte, le serveur ne le voyait jamais et le tigre ne partait qu'a la fin de la visee.
-- Le client relaie donc le clic dans le bit inutilise IN_BULLRUSH (comme le QTE du Fuinjutsu et ArkInv_Clics) ; le
-- serveur lit l'un ou l'autre, puis efface les deux (l'arme ne frappe toujours pas en l'air).
local CLIC_TOUS = bit.bor(IN_ATTACK, IN_BULLRUSH)
hook.Add("StartCommand", "ArkTigreZenith_Clic", function(ply, cmd)
    if not L.EnVol(ply) then return end
    local b = cmd:GetButtons()
    local bas = bit.band(b, CLIC_TOUS) ~= 0
    b = bit.band(b, bit.bnot(CLIC_TOUS))
    if CLIENT and bas then b = bit.bor(b, IN_BULLRUSH) end
    cmd:SetButtons(b)
    if SERVER then
        local A = L.actifs and L.actifs[ply]
        if A then
            if bas and not A.clic and A.phase == "visee" then A.lacher = true end
            A.clic = bas
        end
    end
end)

if CLIENT then
    include("subjutsu/cl_hyuga_tigre_zenith.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_hyuga_tigre_zenith.lua")

util.AddNetworkString(L.NET)

hook.Add("InitPostEntity", "ArkTigreZenith_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for k, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.sub(k, 1, 4) == "son_" then util.PrecacheSound(v) end
    end
    if isstring(entry and entry.interne and entry.interne.modele) then util.PrecacheModel(entry.interne.modele) end
end)

--- Le lanceur possede la technique (sub-jutsu appris, donne par le staff, ou kit de l'equilibreur) ; `jid` : la
--- version RP, le Tigre par defaut.
local function Possede(ply, jid)
    jid = jid or JID
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, jid)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[jid]) or 0) >= 1
end
L.Possede = Possede

--- Clan requis (`clan` de la fiche, Hyuga) ; le personnage d'equilibrage passe, comme au declencheur du menu de combat.
local function ClanAutorise(ply)
    if ARK_EquilibrageLibre and ARK_EquilibrageLibre(ply) then return true end
    local def = (ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsu and ARK_SUBJUTSU_SV.GetJutsu(JID))
        or (SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID])
    local requis = (def and isstring(def.clan) and def.clan ~= "") and def.clan or "Hyuga"
    local c = ply.Ark_CharacterData and ply.Ark_CharacterData.ark_clan or ""
    return string.lower(tostring(c)) == string.lower(requis)
end
L.ClanAutorise = ClanAutorise

local function Niveau(ply)
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, JID)
    if eq and eq >= 1 then return eq end
    return math.max(1, (ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)) or 1)
end

--- une cible possible : joueur ou mannequin, vivant, hors mode staff, pas le lanceur
local function EstCible(e, ply)
    if not IsValid(e) or e == ply then return false end
    if not (ARK_EstCibleCombat and ARK_EstCibleCombat(e)) then return false end
    if e.Alive and not e:Alive() then return false end
    if ARK_EstModeStaff and ARK_EstModeStaff(e) then return false end
    -- 19/12 : son camp (escouade, lien, joueur interdit) n'est ni frappe, ni etourdi, ni souleve, ni ralenti
    if ARK_AlliesProteges and ARK_AlliesProteges(ply, e) then return false end
    return true
end

local function Degager(a, b)
    return not util.TraceLine({ start = a, endpos = b, mask = MASK_SOLID_BRUSHONLY }).Hit
end

local function Son(pos, chemin, niveau, pitch, vol)
    if isstring(chemin) and chemin ~= "" then sound.Play(chemin, pos, niveau or 100, pitch or 100, vol or 1) end
end

--- un son et ses couches eventuelles (<cle>_2, <cle>_3 ; volume <cle>_vol) ; <cle>_hauteur impose le pitch
local function Sons(cfg, cle, pos, niveau, pitch)
    for _, c in ipairs({ cle, cle .. "_2", cle .. "_3" }) do
        local h = cfg[c .. "_hauteur"]
        Son(pos, cfg[c], niveau, h ~= nil and Num(h, 100) or pitch, Num(cfg[c .. "_vol"], 1))
    end
end

local function Envoyer(phase, ply, ecrire)
    net.Start(L.NET)
        net.WriteUInt(phase, L.BITS)
        net.WriteEntity(ply)
        if ecrire then ecrire() end
    net.Broadcast()
end

--- Hauteur du vortex au-dessus du lanceur : le ciel libre, borne (un plafond bas le rapproche et rapetisse tout).
function L.Hauteur(pos, maxi)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos + Vector(0, 0, maxi + 80),
        mask = MASK_SOLID_BRUSHONLY })
    local h = tr.Hit and (tr.HitPos.z - pos.z - 80) or maxi
    return math.Clamp(h, 120, maxi)
end

--- Hauteur du vol du lanceur : sa boite libre au-dessus de lui, sous la moitie du vortex
function L.HauteurVol(ply, pos, maxi, H)
    local tr = util.TraceHull({ start = pos + Vector(0, 0, 4), endpos = pos + Vector(0, 0, maxi + 28),
        mins = ply:OBBMins(), maxs = ply:OBBMaxs(), mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply })
    local h = tr.Hit and (tr.HitPos.z - pos.z - 24) or maxi
    return math.Clamp(math.min(h, H * 0.5), 0, maxi)
end

L.actifs = L.actifs or {}

-- ── fins ──────────────────────────────────────────────────────────────────────────────────────────────────────
local function Liberer(ply)
    if not IsValid(ply) then return end
    ply:SetNW2Float("ArkZenith_Fige", 0)
    ply:SetNW2Float("ArkZenith_Visee", 0)
    -- le gel ne tombe que si rien d'autre ne le tient (un etourdissement recu pendant le lancer). 19/12 : y compris celui
    -- qu'une technique pose a la main (NW IsStunned + Ark_CombatFrozen : Fragmentation, moine d'encre), seul motif sur
    -- lequel le Think annule le Tigre sans que Gele ni Ark_Stunned ne le voient
    if not ((ARK_CC and ARK_CC.Gele and ARK_CC.Gele(ply)) or ply.Ark_Stunned or ply:GetNWBool("IsStunned", false)) then
        ply.Ark_CombatFrozen = false
        ply.Ark_AnimLocked = nil   -- 19/12 : celui d'un etourdissement recu entre-temps reste
    end
end

--- le lanceur redescend a partir de `desc` (rien si deja en descente plus tot) ; rend l'instant ou il est pose
local function Descendre(ply, desc)
    if not IsValid(ply) or ply:GetNW2Float("ArkZenith_VolT0", 0) <= 0 then return CurTime() end
    local d0 = ply:GetNW2Float("ArkZenith_VolDesc", 0)
    if d0 > 0 and d0 <= desc then return ply:GetNW2Float("ArkZenith_VolFin", 0) end
    local fin = desc + L.VOL.descente + 0.1
    ply:SetNW2Float("ArkZenith_VolDesc", desc)
    ply:SetNW2Float("ArkZenith_VolFin", fin)
    return fin
end

--- plus de vol du tout (mort, depart, changement de personnage)
local function CouperVol(ply)
    if not IsValid(ply) then return end
    ply:SetNW2Float("ArkZenith_VolT0", 0)
    ply:SetNW2Float("ArkZenith_VolDesc", 0)
    ply:SetNW2Float("ArkZenith_VolFin", 0)
end

--- l'appel est interrompu avant le lacher : rien n'est inflige, la moitie de la recharge qui court est rendue, le
--- lanceur redescend
function L.Annuler(ply, raison)
    local A = L.actifs[ply]
    if not A then return end
    L.actifs[ply] = nil
    Liberer(ply)
    if IsValid(ply) then Descendre(ply, CurTime()) end
    if A.sonCiel then A.sonCiel:FadeOut(0.4) A.sonCiel = nil end
    if IsValid(ply) and (A.phase == "appel" or A.phase == "visee") then
        local cds = ARK_COMBAT_Cooldowns and ARK_COMBAT_Cooldowns[ply]
        local now = CurTime()
        local exp = cds and cds[JID]
        if exp and exp > now then
            local reste = (exp - now) * math.Clamp(Num(A.cfg.zenith_rate_recharge, 0.5), 0, 1)
            cds[JID] = now + reste
            net.Start("ArkCombat_UpdateCooldowns")
                net.WriteUInt(1, 8)
                net.WriteString(JID)
                net.WriteFloat(reste)
            net.Send(ply)
        end
        if ARK_ANIM and ARK_ANIM.Stop and ply:Alive() then ARK_ANIM:Stop(ply) end
    end
    if IsValid(ply) and ARK_RemoveSlow then pcall(ARK_RemoveSlow, ply, L.COUCHE_RALENTI) end
    L.DernierEchec = raison
    Envoyer(L.FIN, ply, function() net.WriteString(tostring(raison or "")) end)
end

-- ── l'impact ──────────────────────────────────────────────────────────────────────────────────────────────────
--- degats de zone : pleins dans le rayon plein, puis jusqu'a la part du bord au rayon ; un mur protege
function L.Zone(ply, centre, cfg, bonus)
    local R = math.max(Num(cfg.zenith_rayon, 460), 10)
    local Rp = math.Clamp(Num(cfg.zenith_rayon_plein, 230), 0, R)
    local bord = math.Clamp(Num(cfg.zenith_part_bord, 0.6), 0, 1)
    local dmg = math.max(Num(cfg.zenith_degats, 640), 0)
    if bonus then dmg = dmg * (1 + math.max(Num(cfg.zenith_bonus_jumeaux, 0.3), 0)) end
    local st = math.max(Num(cfg.zenith_stun, 1), 0)
    local recul = math.max(Num(cfg.zenith_recul, 380), 0)
    local oeil = centre + Vector(0, 0, 48)
    local opts = { jutsu_id = JID }
    local touches = {}
    for _, e in ipairs(ents.FindInSphere(centre, R + 120)) do
        if EstCible(e, ply) then
            local c = e:WorldSpaceCenter()
            local dx, dy, dz = c.x - centre.x, c.y - centre.y, c.z - centre.z
            local d = math.sqrt(dx * dx + dy * dy)
            if d <= R and dz > -160 and dz < 320 and Degager(oeil, c) then
                local k = d <= Rp and 1 or Lerp((d - Rp) / math.max(R - Rp, 1), 1, bord)
                local inflige = 0
                if dmg > 0 and CombatDamage and CombatDamage.ApplyJutsu then
                    local ok, r = pcall(CombatDamage.ApplyJutsu, CombatDamage, ply, e, math.floor(dmg * k + 0.5), nil, opts)
                    if ok then inflige = tonumber(r) or 0 else ErrorNoHalt("[Tigre du Zenith] " .. tostring(r) .. "\n") end
                end
                if st > 0 and ARK_CC and ARK_CC.Add and (not e.Alive or e:Alive()) then
                    ARK_CC.Add(e, "stun", JID, st, ply)
                end
                if recul > 0 and e:IsPlayer() and e:Alive() then
                    local dir = Vector(dx, dy, 0)
                    if dir:LengthSqr() < 1 then dir = VectorRand() dir.z = 0 end
                    dir:Normalize()
                    -- au tic suivant (la simulation du joueur ecraserait la vitesse) et decolle du sol
                    timer.Simple(0, function()
                        if not IsValid(e) or not e:Alive() then return end
                        -- 29/11 : les cibles sont soulevees sur place, presque sans recul (au banc, meme 180 de recul
                        -- les sortait du tourbillon blanc : aucun tic)
                        local v = dir * recul * 0.2 + Vector(0, 0, recul * 1.1)
                        -- 19/12 : par le point commun des poussees (camp, immunite, refus) ; decolle seulement si elle passe
                        if ARK_ApplyKnockback then
                            if not ARK_ApplyKnockback(e, v, ply) then return end
                        else
                            e:SetVelocity(v)
                        end
                        if e:IsOnGround() then e:SetPos(e:GetPos() + Vector(0, 0, 2)) end
                        e:SetGroundEntity(NULL)
                    end)
                end
                touches[#touches + 1] = { e = e, k = k, inflige = inflige }
            end
        end
    end
    return touches
end

function L.Impact(ply, A)
    local cfg = A.cfg
    local centre = A.cible
    A.phase = "tourbillon"
    A.centre = centre
    local now = CurTime()
    -- le lanceur redescend juste apres l'impact (video de reference : il flotte encore pendant le souffle)
    A.finVol = Descendre(ply, now + Num(cfg.descente_delai, 0.45))
    ply:SetNW2Float("ArkZenith_Fige", A.finVol)
    local touches = L.Zone(ply, centre, cfg, A.bonus)
    L.DernierImpact = { t = now, n = #touches, touches = touches, bonus = A.bonus, centre = centre }
    local R = Num(cfg.zenith_rayon, 460)
    util.ScreenShake(centre, 16, 40, 1.2, R * 4)
    Sons(cfg, "son_impact", centre, 140, math.random(94, 102))
    if A.sonCiel then A.sonCiel:FadeOut(0.9) A.sonCiel = nil end
    local duree = math.max(Num(cfg.zenith_tourbillon_duree, 3), 0)
    A.finTourbillon = now + duree
    A.tic = math.max(Num(cfg.zenith_tourbillon_tic, 0.5), 0.1)
    A.prochainTic = now + A.tic
    -- le flash blanc (le tourbillon se leve avec lui, cote client)
    local tf = A.T.flash
    timer.Simple(tf, function()
        if L.actifs[ply] == A then Sons(cfg, "son_flash", centre, 125, 100) end
    end)
    if duree > 0 then
        timer.Simple(math.min(tf, duree), function()
            if L.actifs[ply] ~= A or not IsValid(ply) then return end
            -- la boucle de vent suit le lanceur (une boucle sur une entite qu'on sait arreter ; jamais un sound.Play
            -- d'une boucle, qui ne s'arreterait plus) ; le point d'impact a ses sons ponctuels
            A.son = CreateSound(ply, cfg.son_tourbillon or "")
            if A.son then A.son:PlayEx(0.9, 100) A.son:FadeOut(math.max(duree - tf, 0.3) + 0.2) end
        end)
        if ARK_StartDuration then ARK_StartDuration(ply, JID, "Tourbillon du Zénith", duree, { 200, 215, 255 }) end
    end
    Envoyer(L.IMPACT, ply, function()
        net.WriteVector(centre)
        net.WriteFloat(R)
        net.WriteFloat(duree)
        net.WriteFloat(Num(cfg.zenith_tourbillon_rayon, 300))
        net.WriteUInt(math.min(#touches, 255), 8)
    end)
end

--- un tic du tourbillon blanc au point d'impact
local function Tic(ply, A)
    local cfg = A.cfg
    local R = math.max(Num(cfg.zenith_tourbillon_rayon, 300), 10)
    local dmg = math.max(Num(cfg.zenith_tourbillon_degats, 34), 0)
    local ralenti = math.Clamp(Num(cfg.zenith_tourbillon_ralenti, 0.2), 0, 0.9)
    local c = A.centre
    local oeil = c + Vector(0, 0, 48)
    local opts = { jutsu_id = JID }
    for _, e in ipairs(ents.FindInSphere(c, R + 80)) do
        if EstCible(e, ply) then
            local p = e:WorldSpaceCenter()
            local dx, dy, dz = p.x - c.x, p.y - c.y, p.z - c.z
            if dx * dx + dy * dy <= R * R and dz > -120 and dz < 260 and Degager(oeil, p) then
                if dmg > 0 and CombatDamage and CombatDamage.ApplyJutsu then
                    pcall(CombatDamage.ApplyJutsu, CombatDamage, ply, e, dmg, nil, opts)
                end
                if ralenti > 0 and e:IsPlayer() and ARK_ApplySlow then
                    pcall(ARK_ApplySlow, e, L.COUCHE_RALENTI, 1 - ralenti, A.tic + 0.15, ply)
                end
            end
        end
    end
end

-- ── le lancement ──────────────────────────────────────────────────────────────────────────────────────────────
local function Dire(ply, texte)
    if ARK_SendNotification then ARK_SendNotification(ply, "Tigre du Zénith", texte, "warning", 3) end
end

function L.Lancer(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if L.actifs[ply] then return end
    if not Possede(ply) then return end
    if not ClanAutorise(ply) then Dire(ply, "Technique réservée au clan Hyuga") return end
    local lvl = Niveau(ply)
    local cfg = L.Config(lvl)
    if not cfg then return end
    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID) then return end
    if not ply:IsOnGround() then Dire(ply, "Il faut avoir les pieds au sol") return end
    if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 200)) then return end
    if ARK_SetJutsuCooldown then ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 90)) end
    local T = L.Temps(cfg)
    local now = CurTime()
    local bonus = ply._SubHyugaLionsActive == true
    local pos = ply:GetPos()
    local H = L.Hauteur(pos, math.max(Num(cfg.hauteur_ciel, 1150), 200))
    local Hvol = L.HauteurVol(ply, pos, math.max(Num(cfg.vol_hauteur, 420), 0), H)
    local yaw = ply:EyeAngles().y
    local visee = math.max(Num(cfg.zenith_visee, 4), 0.2)
    -- au pire (visee jusqu'au bout, plongee la plus longue) : bornes de securite du vol et du gel, ramenees a
    -- l'impact (jamais un lanceur bloque en l'air si quelque chose casse)
    local descPire = now + T.vise + visee + Num(cfg.plongee_max, 1.8) + Num(cfg.descente_delai, 0.45)
    L.actifs[ply] = { phase = "appel", t0 = now, T = T, cfg = cfg, lvl = lvl, bonus = bonus, envolFait = false,
        pos = pos, V = pos + Vector(0, 0, H), visee = visee, portee = Num(cfg.zenith_portee, 1800) }
    ply:SetNW2Vector("ArkZenith_VolA", pos)
    ply:SetNW2Float("ArkZenith_VolH", Hvol)
    ply:SetNW2Float("ArkZenith_VolDesc", descPire)
    ply:SetNW2Float("ArkZenith_VolFin", descPire + L.VOL.descente + 0.1)
    ply:SetNW2Float("ArkZenith_VolT0", now)
    ply:SetNW2Float("ArkZenith_Fige", descPire + L.VOL.descente + 0.1)
    ply:SetGroundEntity(NULL)
    ply.Ark_CombatFrozen = true
    ply.Ark_AnimLocked = descPire + L.VOL.descente
    if ARK_ANIM and ARK_ANIM.Play and isstring(cfg.geste_appel) then ARK_ANIM:Play(ply, cfg.geste_appel) end
    if ARK_StartDuration then ARK_StartDuration(ply, JID, "Tigre du Zénith", T.vise, { 150, 175, 255 }) end
    Sons(cfg, "son_appel", ply:WorldSpaceCenter(), 95, 100)
    Sons(cfg, "son_decollage", ply:WorldSpaceCenter(), 95, 100)
    Envoyer(L.LANCER, ply, function()
        net.WriteFloat(now)
        net.WriteVector(pos)
        net.WriteFloat(H)
        net.WriteFloat(yaw)
        net.WriteBool(bonus)
        net.WriteUInt(math.Clamp(lvl, 0, 15), 4)
        net.WriteFloat(Hvol)
    end)
end

--- le tigre part vers le point vise (clic gauche, ou la fin de la visee)
local function Envoi(ply, A)
    local cfg = A.cfg
    local cible = L.Cible(ply, A.portee) or A.derniere
    if not cible then
        local tr = util.TraceLine({ start = A.pos + Vector(0, 0, 20), endpos = A.pos - Vector(0, 0, 400),
            mask = MASK_SOLID_BRUSHONLY })
        cible = tr.Hit and tr.HitPos or A.pos
    end
    local now = CurTime()
    local Tp = L.Plongee(cfg, A.V, cible)
    A.phase = "plongee"
    A.te = now
    A.cible = cible
    A.tImpact = now + Tp
    ply:SetNW2Float("ArkZenith_Visee", 0)
    -- la descente de securite suit l'impact connu
    local desc = A.tImpact + Num(cfg.descente_delai, 0.45)
    ply:SetNW2Float("ArkZenith_VolDesc", desc)
    ply:SetNW2Float("ArkZenith_VolFin", desc + L.VOL.descente + 0.1)
    ply:SetNW2Float("ArkZenith_Fige", desc + L.VOL.descente + 0.1)
    local ciel = A.V - Vector(0, 0, 300)
    Sons(cfg, "son_rugissement", ciel, 130, A.bonus and 88 or 96)
    Sons(cfg, "son_plongee", ciel, 115, 100)
    Sons(cfg, "son_lacher", ply:WorldSpaceCenter(), 95, 100)
    if ARK_ANIM and ARK_ANIM.Play and isstring(cfg.geste_lacher) then
        local d = tonumber(ARK_ANIM:Play(ply, cfg.geste_lacher))
        -- le lancer fini, il reprend sa pose de vol jusqu'a ce qu'il se pose (sinon : la pose de chute du moteur)
        if d and d > 0 and isstring(cfg.geste_vol) then
            timer.Simple(d * 0.92, function()
                if IsValid(ply) and L.actifs[ply] == A and not A.pose and ply:Alive() then
                    ARK_ANIM:Play(ply, cfg.geste_vol, true)
                end
            end)
        end
    end
    if ARK_StartDuration then ARK_StartDuration(ply, JID, "Tigre du Zénith", Tp, { 150, 175, 255 }) end
    Envoyer(L.ENVOI, ply, function()
        net.WriteFloat(now)
        net.WriteVector(cible)
        net.WriteFloat(Tp)
    end)
end

--- lacher le tigre (le clic gauche passe par StartCommand ; le banc l'appelle aussi)
function L.Lacher(ply)
    local A = L.actifs[ply]
    if A and A.phase == "visee" then A.lacher = true end
end

hook.Add("Think", "ArkTigreZenith", function()
    if next(L.actifs) == nil then return end
    local now = CurTime()
    for ply, A in pairs(L.actifs) do
        if not IsValid(ply) then
            L.actifs[ply] = nil
        elseif A.phase == "appel" or A.phase == "visee" then
            local t = now - A.t0
            if not ply:Alive() then
                L.Annuler(ply, "mort")
            elseif ply:GetNWBool("IsStunned", false) or (ARK_CC and ARK_CC.Gele and ARK_CC.Gele(ply)) then
                L.Annuler(ply, "interrompu")
            else
                if not A.envolFait and t >= A.T.envol then
                    A.envolFait = true
                    -- les lions des mains s'envolent : le buff des Lions Jumeaux se termine ici
                    if A.bonus and ply._SubHyugaLionsActive and SubHyugaLions_EndBuff then SubHyugaLions_EndBuff(ply) end
                    if A.bonus then Sons(A.cfg, "son_envol", ply:WorldSpaceCenter(), 95, 105) end
                end
                if not A.ouvertFait and t >= A.T.ouverture then
                    A.ouvertFait = true
                    Sons(A.cfg, "son_ciel", A.V - Vector(0, 0, 400), 120, 92)
                    -- le grondement du vortex (le vortex noir des cinematiques du jeu), coupe a l'impact
                    if isstring(A.cfg.son_ciel_boucle) then
                        A.sonCiel = CreateSound(ply, A.cfg.son_ciel_boucle)
                        if A.sonCiel then A.sonCiel:PlayEx(Num(A.cfg.son_ciel_boucle_vol, 0.8), 100) end
                    end
                end
                if not A.eclatFait and t >= A.T.eclat then
                    A.eclatFait = true
                    Sons(A.cfg, "son_eclat_ciel", A.V - Vector(0, 0, 300), 125, 100)
                end
                if not A.sortieFaite and t >= A.T.sortie then
                    A.sortieFaite = true
                    Sons(A.cfg, "son_rugissement", A.V - Vector(0, 0, 300), 130, A.bonus and 88 or 96)
                    Sons(A.cfg, "son_sortie", A.V - Vector(0, 0, 300), 115, 100)
                end
                if A.phase == "appel" and t >= A.T.vise then
                    A.phase = "visee"
                    A.finVisee = now + A.visee
                    ply:SetNW2Float("ArkZenith_Visee", A.finVisee)
                    if ARK_ANIM and ARK_ANIM.Play and isstring(A.cfg.geste_vol) then ARK_ANIM:Play(ply, A.cfg.geste_vol, true) end
                    if ARK_StartDuration then
                        ARK_StartDuration(ply, JID, "Vise — clic gauche", A.visee, { 120, 225, 255 })
                    end
                end
                if A.phase == "visee" then
                    local c = L.Cible(ply, A.portee)
                    if c then A.derniere = c end
                    if A.lacher or now >= A.finVisee then Envoi(ply, A) end
                end
            end
        elseif A.phase == "plongee" then
            if not A.arriveeFaite and now >= A.tImpact - 0.4 then
                A.arriveeFaite = true
                Sons(A.cfg, "son_arrivee", A.cible + Vector(0, 0, 120), 115, 100)
            end
            if now >= A.tImpact then L.Impact(ply, A) end
        elseif A.phase == "tourbillon" then
            if not A.pose and now >= (A.finVol or 0) then
                A.pose = true
                Liberer(ply)
                if ARK_ANIM and ARK_ANIM.Stop and ply:Alive() then ARK_ANIM:Stop(ply) end
            end
            if not ply:Alive() then
                if A.son then A.son:Stop() A.son = nil end
                Liberer(ply)
                CouperVol(ply)
                L.actifs[ply] = nil
            elseif now >= A.finTourbillon then
                if A.son then A.son:Stop() A.son = nil end
                if A.pose then L.actifs[ply] = nil end
            elseif now >= A.prochainTic then
                A.prochainTic = A.prochainTic + A.tic
                Tic(ply, A)
            end
        end
    end
end)

function L.Nettoyer(ply)
    local A = L.actifs[ply]
    if not A then
        if IsValid(ply) then Liberer(ply) CouperVol(ply) end
        return
    end
    if A.son then A.son:Stop() A.son = nil end
    if A.sonCiel then A.sonCiel:Stop() A.sonCiel = nil end
    if A.phase == "appel" or A.phase == "visee" then
        L.Annuler(ply, "coupe")
    else
        L.actifs[ply] = nil
        Liberer(ply)
        Envoyer(L.FIN, ply, function() net.WriteString("coupe") end)
    end
    CouperVol(ply)
end

hook.Add("PlayerDeath", "ArkTigreZenith_Mort", function(v) L.Nettoyer(v) end)
hook.Add("PlayerDisconnected", "ArkTigreZenith_Depart", function(v) L.Nettoyer(v) end)
hook.Add("ARK_OnCharacterSelected", "ArkTigreZenith_Personnage", function(v) L.Nettoyer(v) end)
-- (filet) un vol ou un gel orphelin ne survit pas a une reapparition ; Ark_CombatFrozen n'est pas touche ici : d'autres
-- systemes le posent a l'apparition
hook.Add("PlayerSpawn", "ArkTigreZenith_Apparition", function(v)
    if L.actifs[v] then return end
    v:SetNW2Float("ArkZenith_Fige", 0)
    v:SetNW2Float("ArkZenith_Visee", 0)
    CouperVol(v)
end)

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply) L.Lancer(ply) end

-- ── LA VERSION RP (sub_hyuga_tigre_zenith_rp ; Slayn 02/12 : « une version toute simple, sans degats, sans rien,
-- juste avec un nuage qui est en haut ») ──────────────────────────────────────────────────────────────────────────
-- Le nuage du Tigre (le vortex d'encre et de nuages) s'ouvre au-dessus du lanceur et reste la ou il a ete appele, avec
-- son grondement. Rien d'autre : ni tigre, ni vol, ni eclairs, ni camera, ni effet d'ecran, aucun degat ; le lanceur
-- garde ses mouvements. Relancer la touche le referme ; il se referme aussi seul au bout de `duree_max`, a la mort, a
-- la deconnexion, au changement de personnage. Donnee par le staff (fiche cachee, sans parchemin).
local JID_RP = L.JID_RP
local DRAPEAU_RP = "Ark_TigreZenithRP"
L.rp = L.rp or {}

local function FermerRP(ply)
    local C = L.rp[ply]
    if not C then return end
    L.rp[ply] = nil
    if C.son then C.son:FadeOut(1.5) end
    local ancre = C.ancre
    if IsValid(ancre) then timer.Simple(1.6, function() if IsValid(ancre) then ancre:Remove() end end) end
    if IsValid(ply) then ply:SetNWBool(DRAPEAU_RP, false) end
    net.Start(L.NET)
        net.WriteUInt(L.RP_FERMER, L.BITS)
        net.WriteEntity(IsValid(ply) and ply or NULL)
        net.WriteUInt(C.id, 16)
    net.Broadcast()
end
L.FermerRP = FermerRP

local function OuvrirRP(ply, cfg)
    local pos = ply:GetPos()
    local H = L.Hauteur(pos, math.max(Num(cfg.hauteur_ciel, 1150), 200))
    local now = CurTime()
    local duree = math.max(Num(cfg.duree_max, 300), 5)
    L.rpN = ((L.rpN or 0) % 65535) + 1
    local C = { id = L.rpN, fin = now + duree }
    -- le grondement du nuage, au point d'appel : une ancre invisible (il reste la meme si le lanceur s'eloigne) ; une
    -- boucle sur une entite qu'on sait arreter, jamais un sound.Play d'une boucle
    if isstring(cfg.son_ciel_boucle) and cfg.son_ciel_boucle ~= "" then
        local ancre = ents.Create("prop_dynamic")
        if IsValid(ancre) then
            ancre:SetModel("models/props_junk/PopCan01a.mdl")
            ancre:SetPos(pos + Vector(0, 0, 120))
            ancre:Spawn()
            ancre:SetNoDraw(true)
            ancre:SetSolid(SOLID_NONE)
            ancre:SetMoveType(MOVETYPE_NONE)
            ancre:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
            C.ancre = ancre
            C.son = CreateSound(ancre, cfg.son_ciel_boucle)
            if C.son then
                C.son:SetSoundLevel(Num(cfg.son_ciel_boucle_niveau, 85))
                C.son:PlayEx(0.01, 100)
                C.son:ChangeVolume(Num(cfg.son_ciel_boucle_vol, 0.6), 2)
            end
        end
    end
    L.rp[ply] = C
    ply:SetNWBool(DRAPEAU_RP, true)
    net.Start(L.NET)
        net.WriteUInt(L.RP_OUVRIR, L.BITS)
        net.WriteEntity(ply)
        net.WriteUInt(C.id, 16)
        net.WriteFloat(now)
        net.WriteVector(pos)
        net.WriteFloat(H)
        net.WriteFloat(duree)
    net.Broadcast()
end

ARK_JUTSU_HANDLER[JID_RP] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if L.rp[ply] then FermerRP(ply) return end
    if not Possede(ply, JID_RP) then return end
    if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID_RP) then return end
    local cfg = L.Config(1, JID_RP)
    if not cfg then return end
    if ARK_SetJutsuCooldown then ARK_SetJutsuCooldown(ply, JID_RP, Num(cfg.cooldown, 3)) end
    OuvrirRP(ply, cfg)
end

timer.Create("ArkTigreZenithRP_Fin", 1, 0, function()
    if next(L.rp) == nil then return end
    local now = CurTime()
    for ply, C in pairs(L.rp) do
        if not IsValid(ply) or now >= C.fin then FermerRP(ply) end
    end
end)

hook.Add("PlayerDeath", "ArkTigreZenithRP_Mort", FermerRP)
hook.Add("PlayerSpawn", "ArkTigreZenithRP_Apparition", FermerRP)
hook.Add("PlayerDisconnected", "ArkTigreZenithRP_Depart", FermerRP)
hook.Add("ARK_OnCharacterSelected", "ArkTigreZenithRP_Personnage", FermerRP)

