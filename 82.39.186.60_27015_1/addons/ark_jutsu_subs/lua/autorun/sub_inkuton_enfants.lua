-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_inkuton_enfants.lua
--[[
    INKUTON : MEIYUN & MEIYIN (sub_inkuton_meiyun) — les Enfants d'Encre
    Technique reservee (Tosen Shen), liee a son arme Enketsu, le Sang d'Encre (objet lames_ailees) : les deux
    creatures ailees de l'arme sont ses enfants. UN SEUL SORT A DEUX MODES (retours du joueur, 25/11/2026) : le clic
    molette, Enketsu en main, passe de Meiyun a Meiyin (un clic court ; tenu, il reste le ping d'escouade).
    - Meiyun, la noire (creature [2] de l'arme) : grande zone de destruction devant lui ; les ennemis sont aspires vers
      le centre et subissent des degats reguliers (CombatDamage, jutsu_id). Celui qui arrive au centre, Meiyun lui
      claque des dents dessus : ses jutsus sont SCELLES quelques secondes (jamais le corps-a-corps, le taijutsu, le
      kenjutsu ni les techniques physiques des classes ; aucun etourdissement).
    - Meiyin, la blanche (creature [1]) : zone de protection devant lui ; ses allies y sont soignes regulierement
      (ARK_AddHP, jamais un allie a terre), Tosen aussi mais moins ; les ennemis sont tenus dehors (repousses en
      continu, plus fort pres du centre, avec un coup de pinceau).
    Une seule manifestation a la fois ; relancer pendant qu'elle est sortie la rappelle. Tant qu'un enfant est sorti,
    Enketsu n'a plus qu'une lame : ses coups font moitie moins de degats (interne.lame_seule, sv_lames_ailees.lua).
    L'enfant quitte l'arme, vole au-dessus de la zone, se gorge d'encre et eclot (interne.eclosion s) : la zone agit de
    l'eclosion a la fin (duree s), puis il revient sur l'arme (rendu : subjutsu/cl_inkuton_enfants.lua).
    `sub_inkuton_meiyin` (l'ancienne 2e touche) lance le meme sort, dans le mode choisi.
    Allies (fiche de Tosen) : son escouade ; et, pendant un convoi, les joueurs de son village presents avec lui
    autour du chariot. Tous les autres sont des ennemis (mannequins d'entrainement compris : degats seulement).
]]
ARK_INKUTON_ENFANTS = ARK_INKUTON_ENFANTS or {}
local E = ARK_INKUTON_ENFANTS
E.JID = "sub_inkuton_meiyun"                 -- le sort (config, recharge, panel d'equilibrage)
E.ALIAS = "sub_inkuton_meiyin"               -- l'ancienne touche de Meiyin : meme sort
E.JIDS = { yun = E.JID, yin = E.ALIAS }      -- (compatibilite : les deux cles du sort)
E.CREATURE = { yun = 2, yin = 1 }            -- index des creatures d'Enketsu (1 = blanche, 2 = noire)
E.NUM = { yun = 0, yin = 1 }
E.MODE = { [0] = "yun", [1] = "yin" }
E.Actives = E.Actives or {}                  -- [lanceur] = manifestation en cours (serveur)

-- valeurs du panel propres a un mode : `rayon_yun` devient `rayon` pour Meiyun
local PAR_MODE = { "rayon", "distance" }

--- Config du sort pour un mode (panel d'equilibrage applique) + ses valeurs internes.
function E.Config(mode)
    local jid = E.JID
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[jid]
    local base = entry and entry.levels and entry.levels[1]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(jid, 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[jid]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, jid, 1)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    for _, k in ipairs(PAR_MODE) do
        if cfg[k .. "_" .. mode] ~= nil then cfg[k] = cfg[k .. "_" .. mode] end
    end
    return cfg
end

--- Le mode choisi (« yun » ou « yin »), lisible des deux cotes.
function E.ModeDe(ply)
    return E.MODE[IsValid(ply) and ply:GetNWInt("ArkEnfants_Mode", 0) or 0] or "yun"
end

--- Techniques que le sceau de Meiyun laisse passer : corps-a-corps (taijutsu, kenjutsu) et techniques physiques
--- des classes (ruee, charge... : « physiques, pas du ninjutsu », sv_combat_menu.lua).
function E.Physique(cle)
    if not isstring(cle) then return false end
    if TAIJUTSU_TREE and TAIJUTSU_TREE[cle] then return true end
    if ARK_TAIJUTSU_HANDLER and ARK_TAIJUTSU_HANDLER[cle] then return true end
    if KENJUTSU_TREE and KENJUTSU_TREE[cle] then return true end
    if KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE[cle] then return true end
    if BUKIJUTSU_TREE and BUKIJUTSU_TREE[cle] then return true end    -- armes de jet (Bukijutsu)
    return cle:sub(1, 4) == "tai_" or cle:sub(1, 11) == "combattant_"
end

if CLIENT then
    include("subjutsu/cl_inkuton_enfants.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_inkuton_enfants.lua")

util.AddNetworkString("ArkEnfants_Debut")   -- un enfant sort (PVS de la zone + lanceur)
util.AddNetworkString("ArkEnfants_Fin")     -- il revient sur l'arme
util.AddNetworkString("ArkEnfants_Ev")      -- un tick, un claquement (sceau), un soin, une repulsion (rendu)
util.AddNetworkString("ArkEnfants_Mode")    -- client -> serveur : clic molette, changer d'enfant

hook.Add("InitPostEntity", "ArkEnfants_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[E.JID]
    for k, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.sub(k, 1, 4) == "son_" then util.PrecacheSound(v) end
    end
end)

local function Num(v, d) return tonumber(v) or d end

-- config lue au plus une fois par seconde par mode
local cache, cacheT = {}, {}
local function Cfg(mode)
    local now = CurTime()
    if not cache[mode] or now >= (cacheT[mode] or 0) then
        cache[mode] = E.Config(mode) or cache[mode]
        cacheT[mode] = now + 1
    end
    return cache[mode]
end

--- Le lanceur possede le sort (l'une ou l'autre cle ; jamais par une copie du Sharingan).
local function PossedeCle(ply, jid)
    local eq = ARK_EQUILIBREUR_NIVEAU and ARK_EQUILIBREUR_NIVEAU(ply, jid)
    if eq then return eq >= 1 end
    local d = ply.Ark_CharacterData
    local subs = d and d.ark_sub_jutsu
    return subs ~= nil and (tonumber(subs[jid]) or 0) >= 1
end
local function Possede(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return PossedeCle(ply, E.JID) or PossedeCle(ply, E.ALIAS)
end
E.Possede = Possede

--- Il porte Enketsu (en main, ou comme arme principale : les creatures volent alors autour de lui).
local function ArmeOK(ply)
    local LA = ARK_LAMES_AILEES
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == ((LA and LA.CLASSE) or "ark_swep_lames_ailees") then return true end
    return ply:GetNWString("ArkMainItem", "") == ((LA and LA.OBJET) or "lames_ailees")
end
E.ArmeOK = ArmeOK

-- ── le mode (clic molette) ─────────────────────────────────────────────────────────────────────────────
--- Passe a l'autre enfant (le prochain lancer). Rend le nouveau mode, ou nil si refuse.
function E.Basculer(ply)
    if not IsValid(ply) or not ply:Alive() or not Possede(ply) or not ArmeOK(ply) then return end
    local n = 1 - ply:GetNWInt("ArkEnfants_Mode", 0)
    ply:SetNWInt("ArkEnfants_Mode", n)
    return E.MODE[n]
end

-- le client ne fait que demander ; tout se verifie ici (possession, arme, cadence)
net.Receive("ArkEnfants_Mode", function(_, ply)
    if not IsValid(ply) then return end
    local now = CurTime()
    if (ply.ArkEnfantsModeT or 0) > now then return end
    ply.ArkEnfantsModeT = now + 0.2
    E.Basculer(ply)
end)

-- le client montre l'indicateur de mode seulement a qui porte le sort et Enketsu (relu chaque seconde)
timer.Create("ArkEnfants_Porteurs", 1, 0, function()
    for _, p in ipairs(player.GetHumans()) do
        local v = Possede(p) and ArmeOK(p) or false
        if p.ArkEnfantsPorteur ~= v then
            p.ArkEnfantsPorteur = v
            p:SetNWBool("ArkEnfants_Porteur", v)
        end
    end
end)

-- ── allies ─────────────────────────────────────────────────────────────────────────────────────────────
local function MemeEscouade(a, b)
    local find = _G.ARK_FindPlayerSquad
    if not find then return false end
    local sa = find(a)
    return sa ~= nil and sa == find(b)
end

-- le village pour lequel `p` compte autour du chariot du convoi en cours, ou nil
local function VillageConvoi(p)
    local C = ARK_CONVOI
    local P = C and C.Partie
    if not P or not P.presents then return nil end
    for v, l in pairs(P.presents) do
        for _, x in ipairs(l) do if x == p then return v end end
    end
end

--- `p` est-il un allie de `lanceur` (fiche : son escouade ; son camp present avec lui dans son convoi) ?
function E.Allie(lanceur, p)
    if not IsValid(p) or not p:IsPlayer() then return false end
    if p == lanceur then return true end
    if MemeEscouade(lanceur, p) then return true end
    local v = VillageConvoi(lanceur)
    return v ~= nil and v == VillageConvoi(p)
end

local function Intouchable(p)
    if not p:IsPlayer() then return false end
    return (ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(p)) or (ARK_EstModeStaff ~= nil and ARK_EstModeStaff(p))
end

local function EnZoneSure(p)
    local F = ARK_FRONTIER
    return F ~= nil and F.IsInAnySafeZone ~= nil and F.IsInAnySafeZone(p:GetPos()) == true
end

local function Vivant(e)
    if e:IsPlayer() then return e:Alive() and not (ARK_IsKO and ARK_IsKO(e)) end
    return e.ArkMannequinCible == true
end

-- ── le sceau de Meiyun : les jutsus seulement ──────────────────────────────────────────────────────────
--- Scelle les jutsus de `e` pendant `duree` s (pas d'etourdissement, rien sur le corps-a-corps).
function E.Sceller(e, lanceur, duree)
    if not IsValid(e) or not e:IsPlayer() or duree <= 0 then return false end
    if ARK_IsCCImmune and ARK_IsCCImmune(e) then return false end
    local fin = CurTime() + duree
    e.ArkEnfantsSceau = fin
    e:SetNWFloat("ArkEnfants_Sceau", fin)
    return true
end

local function Desceller(ply)
    if not IsValid(ply) then return end
    ply.ArkEnfantsSceau = nil
    if ply:GetNWFloat("ArkEnfants_Sceau", 0) ~= 0 then ply:SetNWFloat("ArkEnfants_Sceau", 0) end
end

-- la porte unique des techniques (sv_combat_menu.lua, DeclencherTechnique) : un jutsu scelle est refuse
hook.Add("CanPlayerUseJutsu", "ArkEnfants_Sceau", function(ply, cle)
    local fin = ply.ArkEnfantsSceau
    if not fin then return end
    local now = CurTime()
    if now >= fin then ply.ArkEnfantsSceau = nil return end
    if E.Physique(cle) then return end
    if ARK_SendNotification and (ply.ArkEnfantsSceauAvis or 0) < now then
        ply.ArkEnfantsSceauAvis = now + 1
        ARK_SendNotification(ply, "Jutsu", string.format("Meiyun a scellé vos jutsus (%.1f s).", fin - now), "error", 2)
    end
    return false
end)

-- ── reseau ─────────────────────────────────────────────────────────────────────────────────────────────
local function Destinataires(m)
    local rf = RecipientFilter()
    rf:AddPVS(m.centre)
    rf:AddPVS(m.centre + Vector(0, 0, m.hauteur))
    if IsValid(m.lanceur) then rf:AddPVS(m.lanceur:GetPos()) rf:AddPlayer(m.lanceur) end
    return rf
end

-- types d'evenement : 0 = tick de degats (tache), 1 = claquement de machoire (sceau de f s), 2 = soin (petale),
-- 3 = repulsion (coup de pinceau)
local function Evenement(m, kind, cible, f)
    net.Start("ArkEnfants_Ev")
    net.WriteEntity(m.lanceur)
    net.WriteUInt(kind, 3)
    net.WriteEntity(cible)
    net.WriteFloat(f or 0)
    net.Send(Destinataires(m))
end

function E.Terminer(ply)
    local m = E.Actives[ply]
    if not m then return end
    E.Actives[ply] = nil
    net.Start("ArkEnfants_Fin")
    net.WriteEntity(ply)
    net.WriteFloat(CurTime())
    net.Send(Destinataires(m))
end

--- Multiplicateur des coups d'Enketsu : un enfant sorti emporte une lame (sv_lames_ailees.lua, LA.Frapper).
function E.MultLame(ply)
    local m = E.Actives[ply]
    if not m then return 1 end
    return math.Clamp(Num(m.cfg.lame_seule, 0.5), 0, 1)
end

-- ── les deux zones ─────────────────────────────────────────────────────────────────────────────────────
local function Horizontal(a, b)
    local d = Vector(a.x - b.x, a.y - b.y, 0)
    return d, d:Length()
end

-- Meiyun : aspiration, a CHAQUE tick du serveur (toutes les 0,05 s avant : un HG sortait en marchant). Sur un joueur
-- SetVelocity est ADDITIF : on ajoute une part (`part`) de ce qui manque vers la vitesse d'aspiration voulue. Pres du
-- centre la vitesse voulue retombe (sinon il traverse le centre et repart de l'autre cote).
local function Attirer(m, e, force, part)
    local d, dist = Horizontal(m.centre, e:GetPos())
    if dist < 20 or dist > m.rayon + 20 then return end
    d:Mul(1 / dist)
    -- (retombee sous 90 u : a 160, deux fuyards qui luttaient restaient a 83 et 97 u du centre, banc 28/11)
    local voulu = force * (0.75 + 0.25 * math.Clamp(dist / m.rayon, 0, 1)) * math.min(1, dist / 90)
    local v = e:GetVelocity()
    local vc = v.x * d.x + v.y * d.y
    if vc >= voulu then return end
    local add = d * ((voulu - vc) * part)
    if ARK_ApplyKnockback then ARK_ApplyKnockback(e, add, m.lanceur) else e:SetVelocity(add) end
end

-- direction horizontale du centre vers `e` (depuis le lanceur s'il est pile au centre)
local function Dehors(m, e)
    local d, dist = Horizontal(e:GetPos(), m.centre)
    if dist < 1 then
        d = IsValid(m.lanceur) and Horizontal(e:GetPos(), m.lanceur:GetPos()) or Vector(1, 0, 0)
        if d:LengthSqr() < 1 then d = Vector(1, 0, 0) end
        d:Normalize()
        return d, dist
    end
    d:Mul(1 / dist)
    return d, dist
end

-- Meiyin : la zone tient les ennemis dehors, a chaque tick (le coup de pinceau seul, toutes les 0,45 s, laissait
-- atteindre le centre : retour du joueur). Vitesse voulue vers l'exterieur, plus forte pres du centre.
local function Tenir(m, e, force, part)
    local d, dist = Dehors(m, e)
    if dist > m.rayon then return end
    local voulu = force * (0.5 + 0.5 * (1 - dist / m.rayon))
    local v = e:GetVelocity()
    local vo = v.x * d.x + v.y * d.y
    if vo >= voulu then return end
    local add = d * ((voulu - vo) * part)
    if ARK_ApplyKnockback then ARK_ApplyKnockback(e, add, m.lanceur) else e:SetVelocity(add) end
end

-- Meiyin : un coup de pinceau qui le decolle du sol et le renvoie au bord (le sol et sa marche mangent sinon l'elan ;
-- banc : un ennemi qui fonce sur un allie restait colle a lui malgre chaque poussee)
local function Repousser(m, e, force)
    local d, dist = Dehors(m, e)
    if dist > m.rayon then return false end
    local f = math.Clamp((m.rayon - dist) * 1.8 + 300, 320, force)
    if e:OnGround() then e:SetGroundEntity(NULL) end
    if ARK_ApplyKnockbackDir then return ARK_ApplyKnockbackDir(e, d, f, 150, m.lanceur) end
    e:SetVelocity(d * f + Vector(0, 0, 150))
    return true
end

local function Dans(m, e)
    local _, dist = Horizontal(e:GetPos(), m.centre)
    return dist <= m.rayon and math.abs(e:GetPos().z - m.centre.z) < 260, dist
end

local function Soigner(m, e, soin)
    -- seulement s'il lui manque des PV (pas de petale sur un allie deja plein)
    local hp = ARK_GetHP and ARK_GetHP(e)
    local mx = tonumber(e.Ark_MaxHP) or e:GetNWInt("Ark_MaxHP", 0)
    if not hp or mx <= 0 or hp < mx then
        ARK_AddHP(e, soin, m.lanceur)
        Evenement(m, 2, e)
    end
end

local function Tick(m)
    local cfg = m.cfg
    local L = m.lanceur
    local deg = math.max(0, Num(cfg.degats_tick, 25))
    local soin = math.max(0, Num(cfg.soin_tick, 35))
    for _, e in ipairs(ARK_CiblesCombat and ARK_CiblesCombat() or player.GetAll()) do
        if IsValid(e) and e ~= L and Vivant(e) and not Intouchable(e) and Dans(m, e) then
            local allie = E.Allie(L, e)
            if m.mode == "yun" and not allie and deg > 0 and CombatDamage and CombatDamage.ApplyJutsu then
                local ok, r = pcall(CombatDamage.ApplyJutsu, CombatDamage, L, e, deg, nil, { jutsu_id = E.JID })
                if not ok then ErrorNoHalt("[Enfants] " .. tostring(r) .. "\n")
                elseif (tonumber(r) or 0) > 0 then Evenement(m, 0, e) end
            elseif m.mode == "yin" and allie and e:IsPlayer() and soin > 0 and ARK_AddHP then
                Soigner(m, e, soin)
            end
        end
    end
    -- Meiyin soigne aussi Tosen, moins que ses allies (retour du joueur)
    local sl = math.max(0, Num(cfg.soin_lanceur, 20))
    if m.mode == "yin" and sl > 0 and ARK_AddHP and IsValid(L) and Vivant(L) and Dans(m, L) then Soigner(m, L, sl) end
end

-- les ennemis a portee (escouade, zone sure, immunites : relus toutes les 0,2 s, pas a chaque tick)
local function Cibles(m, now)
    if now < (m.ciblesT or 0) then return m.cibles end
    m.ciblesT = now + 0.2
    local L, l = m.lanceur, {}
    for _, e in ipairs(player.GetAll()) do
        if e ~= L and e:Alive() and not Intouchable(e) then
            local _, dist = Horizontal(e:GetPos(), m.centre)
            if dist <= m.rayon + 160 and math.abs(e:GetPos().z - m.centre.z) < 300 and not E.Allie(L, e)
                and not (ARK_AlliesProteges and ARK_AlliesProteges(L, e))
                and not EnZoneSure(e) and not (ARK_IsKnockbackImmune and ARK_IsKnockbackImmune(e)) then
                l[#l + 1] = e
            end
        end
    end
    m.cibles = l
    return l
end

local function Mouvements(m, now)
    local cfg = m.cfg
    local L = m.lanceur
    local force = m.mode == "yun" and math.max(0, Num(cfg.attraction, 480)) or math.max(300, Num(cfg.repulsion, 700))
    local part = math.Clamp(Num(cfg.prise, 0.3), 0.05, 1)
    local rSceau = Num(cfg.sceau_rayon, 95)
    local dSceau = math.max(0, Num(cfg.sceau_duree, 2.5))
    for _, e in ipairs(Cibles(m, now)) do
        if IsValid(e) and e:Alive() then
            local _, dist = Horizontal(e:GetPos(), m.centre)
            local dz = math.abs(e:GetPos().z - m.centre.z)
            if dist <= m.rayon + 20 and dz < 260 then
                if m.mode == "yun" then
                    Attirer(m, e, force, part)
                    -- arrive au centre : Meiyun claque des dents, ses jutsus sont scelles (puis un temps de repit)
                    if dist < rSceau and (m.claque[e] or 0) < now and dSceau > 0 then
                        m.claque[e] = now + dSceau + math.max(0, Num(cfg.sceau_rearme, 2))
                        if E.Sceller(e, L, dSceau) then Evenement(m, 1, e, dSceau) end
                    end
                elseif dist <= m.rayon then
                    Tenir(m, e, force, part)
                    if (m.pousse[e] or 0) < now and dist < m.rayon * 0.8 then
                        if Repousser(m, e, force) then
                            m.pousse[e] = now + 0.45
                            Evenement(m, 3, e)
                        end
                    end
                end
            end
        end
    end
end

hook.Add("Think", "ArkEnfants_Zones", function()
    if not next(E.Actives) then return end
    local now = CurTime()
    for ply, m in pairs(E.Actives) do
        if not IsValid(ply) or not ply:Alive() or not ArmeOK(ply) or now >= m.fin then
            E.Terminer(ply)
        elseif now >= m.eclo then
            Mouvements(m, now)
            if now >= m.prochainTick then
                m.prochainTick = now + math.max(0.1, Num(m.cfg.tick, 0.5))
                Tick(m)
            end
        end
    end
end)

-- ── lancement ──────────────────────────────────────────────────────────────────────────────────────────
local function PasUnCorps(e)
    return not (e:IsPlayer() or e:IsNPC() or e:IsWeapon() or e:GetClass() == "prop_ragdoll")
end
-- le sol : monde, modeles, clips de joueur, et la SURFACE DE L'EAU (en mode combat on marche sur l'eau : une trace
-- qui la traverse posait la zone au fond du lac)
local SOL = bit.bor(MASK_PLAYERSOLID, MASK_WATER)
-- ce qui arrete la zone : un vrai mur. Trois traits fins a trois hauteurs, on garde le plus long : une lanterne, un
-- poteau ou une caisse devant Tosen ne la ramenent plus a ses pieds (banc 28/11, Kiri : un modele a 70 u posait la
-- zone sous lui, l'enfant planait au-dessus de sa tete, hors de sa vue : « le monstre n'apparait pas »)
local HAUTEURS = { 40, 110, 180 }

--- Le point vise : ou la trace des yeux touche (sol, mur, corps), a `distance` au plus a l'horizontale. Rien touche
--- (il vise le ciel ou au-dela de la portee) : nil, la zone part a la portee pleine.
--- 04/12/2026 (joueurs : « le sort se pose toujours loin devant moi ; colle a quelqu'un, il part derriere lui et pas
--- a mes pieds ou je vise ») : avant, la zone tombait TOUJOURS a `distance` devant lui, quoi qu'il vise.
local function DistanceVisee(ply, distance)
    local oeil, visee = ply:EyePos(), ply:GetAimVector()
    -- longueur de trace telle que son bout soit a `distance` a l'horizontale (visee quasi verticale : bornee)
    local longueur = distance / math.max(visee:Length2D(), 0.1)
    local tr = util.TraceLine({ start = oeil, endpos = oeil + visee * longueur, mask = MASK_PLAYERSOLID,
        filter = function(e) return e ~= ply and not e:IsWeapon() end })
    if not tr.Hit or tr.StartSolid then return nil end
    local ecart = tr.HitPos - ply:GetPos()
    return math.min(ecart:Length2D(), distance)
end
E.DistanceVisee = DistanceVisee

--- Le centre de la zone : la ou il vise (a `distance` au plus), arrete par les murs, pose au sol.
local function Centre(ply, distance)
    local a = ply:EyeAngles()
    a.p, a.r = 0, 0
    local fwd = a:Forward()
    local base = ply:GetPos()
    distance = DistanceVisee(ply, distance) or distance
    local libre = 0
    for _, h in ipairs(HAUTEURS) do
        local d = base + Vector(0, 0, h)
        local tr = util.TraceLine({ start = d, endpos = d + fwd * distance, filter = PasUnCorps, mask = MASK_PLAYERSOLID })
        local l = tr.Hit and math.max(0, tr.Fraction * distance - 24) or distance
        if l > libre then libre = l end
        if libre >= distance then break end
    end
    -- le sol a cet endroit, le plus proche de son niveau : d'abord sous lui (un toit ou un pont plus haut n'est pas
    -- le sol), sinon le terrain qui monte (pente, marches), sinon plus bas (il est au bord d'un a-pic)
    local p = base + fwd * libre
    local bas = util.TraceLine({ start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 700), filter = PasUnCorps, mask = SOL })
    local okBas = bas.Hit and not bas.StartSolid
    if okBas and bas.HitPos.z > base.z - 80 then return bas.HitPos, fwd end
    local haut = util.TraceLine({ start = p + Vector(0, 0, 260), endpos = p + Vector(0, 0, 60), filter = PasUnCorps, mask = SOL })
    if haut.Hit and not haut.StartSolid then return haut.HitPos, fwd end
    if okBas then return bas.HitPos, fwd end
    return base, fwd
end
E.Centre = Centre

function E.Lancer(ply)
    if not IsValid(ply) or not ply:Alive() or not Possede(ply) then return end
    -- relancer pendant qu'un enfant est sorti le rappelle (quel que soit le mode choisi depuis)
    if E.Actives[ply] then E.Terminer(ply) return end
    if not ArmeOK(ply) then return end
    local mode = E.ModeDe(ply)
    local cfg = Cfg(mode)
    if not cfg then return end
    if ARK_IsOnCooldown(ply, E.JID) or ARK_IsOnCooldown(ply, E.ALIAS) then return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 150)) then return end
    local cd = Num(cfg.cooldown, 75)
    ARK_SetJutsuCooldown(ply, E.JID, cd)
    ARK_SetJutsuCooldown(ply, E.ALIAS, cd)
    -- le geste : il pousse les deux mains vers l'avant et lache son enfant (accelere : retour du joueur)
    if ARK_ANIM and ARK_ANIM.Play then
        ARK_ANIM:Play(ply, cfg.geste or "ark_futon_barrier", false, Num(cfg.geste_vitesse, 1))
    end

    local centre, fwd = Centre(ply, Num(cfg.distance, 300))
    local now = CurTime()
    local eclo = math.max(0.3, Num(cfg.eclosion, 1.7))
    local duree = math.max(1, Num(cfg.duree, 10))
    local m = { lanceur = ply, mode = mode, centre = centre, fwd = fwd, rayon = math.Clamp(Num(cfg.rayon, 400), 80, 1000),
          hauteur = math.Clamp(Num(cfg["hauteur_" .. mode], 220), 60, 1000),
          t0 = now, eclo = now + eclo, fin = now + eclo + duree, cfg = cfg, prochainTick = now + eclo,
          claque = {}, pousse = {} }
    E.Actives[ply] = m
    net.Start("ArkEnfants_Debut")
    net.WriteEntity(ply)
    net.WriteUInt(E.NUM[mode], 1)
    net.WriteVector(centre)
    net.WriteFloat(math.atan2(fwd.y, fwd.x))
    net.WriteUInt(math.floor(m.rayon), 10)
    net.WriteFloat(now)
    net.WriteFloat(eclo)
    net.WriteFloat(duree)
    net.WriteUInt(math.floor(m.hauteur), 10)
    net.WriteFloat(Num(cfg["echelle_" .. mode], 24))
    net.Send(Destinataires(m))
end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[E.JID] = function(ply) E.Lancer(ply) end
ARK_JUTSU_HANDLER[E.ALIAS] = function(ply) E.Lancer(ply) end

hook.Add("PlayerDeath", "ArkEnfants_Mort", function(ply) E.Terminer(ply) Desceller(ply) end)
hook.Add("PlayerSpawn", "ArkEnfants_Naissance", function(ply) Desceller(ply) end)
hook.Add("PlayerDisconnected", "ArkEnfants_Depart", function(ply) E.Terminer(ply) end)

