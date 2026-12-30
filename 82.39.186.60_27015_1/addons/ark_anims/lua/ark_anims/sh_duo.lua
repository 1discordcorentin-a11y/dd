-- oink.industries
-- lua source: addons/ark_anims/lua/ark_anims/sh_duo.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── ANIMATIONS EN DUO, PARTIE COMMUNE ────────────────────────────────────────
--
--  Un joueur propose, l'autre accepte, les deux glissent à la bonne distance et jouent chacun leur moitié.
--
--  TOUT EST FONCTION DE L'HEURE. Le serveur calcule une fois la séance (positions de départ, d'arrivée, d'écartement,
--  heures de chaque étape) et l'envoie entière. Position, cap du corps, phase et avancement se lisent ensuite de
--  CurTime() des deux côtés : les deux moitiés restent calées chez tout le monde, un joueur qui arrive en route tombe
--  au bon endroit, et une séance dont la fin se perdrait s'éteint d'elle-même.
--
--  LE DÉPLACEMENT passe par un écouteur `Move`, posé seulement tant qu'une séance existe et identique chez le serveur
--  et chez le joueur. Aucun état du moteur n'est changé (ni gel, ni type de mouvement, ni collision) : quand l'écouteur
--  se tait, le joueur marche, il n'y a rien à rendre.
--
--  sv_duo.lua décide, cl_duo.lua montre, sh_duo_catalogue.lua décrit les animations.

ARK_DUO = ARK_DUO or {}
local D = ARK_DUO

local cat = include("ark_anims/sh_duo_catalogue.lua")
D.Packs, D.Liste = cat.packs, cat.duos
D.PackDe = {}
for _, p in ipairs(D.Packs) do D.PackDe[p.cle] = p end

D.PORTEE         = 120    -- u : distance pour proposer
D.PORTEE_ACCORD  = 170    -- u : distance au moment d'accepter
D.CONE           = 0.6    -- cosinus : la personne visée est devant
D.HAUTEUR        = 48     -- u : écart de hauteur toléré
D.ATTENTE        = 15     -- s : durée d'une demande
D.BOUCLE_MAX     = 120    -- s : une boucle s'arrête seule
D.ECART_TAILLES  = 1.6
D.SORTIE         = 0.3    -- s : fin d'un duo sans animation de sortie

-- cap de A et de B par rapport à l'axe qui va de A vers B
D.SENS = {
    face     = { 0, 180 },
    dos      = { 180, 0 },
    cote     = { 90, 90 },
    derriere = { 0, 0 },
}

-- ── raisons de refus ──────────────────────────────────────────────────────
-- [1] dite à celui qui est en cause, [2] dite à l'autre. Une ligne courte (notification).
D.RAISONS = {
    non       = { "Tu ne peux pas maintenant.",            "Cette personne ne peut pas." },
    combat    = { "Pas en plein combat.",                  "Cette personne est en combat." },
    garde     = { "Baisse d'abord ta garde.",              "Cette personne est en garde." },
    technique = { "Termine d'abord ta technique.",         "Cette personne lance une technique." },
    porte     = { "Pas pendant un portage.",               "Pas pendant un portage." },
    assis     = { "Lève-toi d'abord.",                     "Cette personne est assise." },
    accroupi  = { "Relève-toi d'abord.",                   "Cette personne est accroupie." },
    eau       = { "Pas dans l'eau.",                       "Cette personne est dans l'eau." },
    air       = { "Pose d'abord les pieds au sol.",        "Cette personne n'est pas au sol." },
    forme     = { "Impossible dans cette forme.",          "Impossible avec cette forme." },
    occupe    = { "Tu es déjà en duo.",                    "Cette personne est déjà en duo." },
    personne  = { "Place-toi face à quelqu'un.",           "Place-toi face à quelqu'un." },
    loin      = { "Vous êtes trop loin.",                  "Vous êtes trop loin." },
    place     = { "Pas assez de place ici.",               "Pas assez de place ici." },
    sol       = { "Le sol n'est pas plat ici.",            "Le sol n'est pas plat ici." },
    tailles   = { "Vos tailles sont trop différentes.",    "Vos tailles sont trop différentes." },
    indispo   = { "Animation indisponible.",               "Animation indisponible." },
    vip       = { "Animation réservée aux VIP.",           "Animation réservée aux VIP." },
    refus     = { "Cette personne refuse les duos.",       "Cette personne refuse les duos." },
    attente   = { "Une demande est déjà en cours.",        "Cette personne a déjà une demande." },
    cadence   = { "Attends un peu avant de redemander.",   "Attends un peu avant de redemander." },
}

--- Ce qui empêche un duo ET l'arrête s'il a commencé (KO, contrôle...). Rend un code de D.RAISONS, ou nil.
-- `depart` : on vérifie un duo qui va commencer. Le mode combat ne bloque pas : accepter en sort les deux (sv_duo.lua,
-- Accepter). Slayn, 10/12 : « Si elle accepte, retirer automatiquement du mode combat ». Un combat récent ne bloque plus
-- non plus : un coup reçu ou donné pendant le duo l'arrête toujours (ARK_Duo_Coup), sans effacer l'état de combat.
function D.Rompt(p, depart)
    if not p:Alive() or p:GetNWBool("Ark_KO", false) or p:GetNWBool("IsStunned", false)
        or p:GetNWBool("Ark_Cuffed", false) then return "non" end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(p, "move") then return "non" end
    if ARK_HakkeTient and ARK_HakkeTient(p) then return "non" end
    if p:GetNWFloat("ArkMed_Sommeil", 0) > CurTime() then return "non" end
    local P = ARK_POSSESSION
    if P and ((P.IsBody and P.IsBody(p)) or (P.BodyOf and IsValid(P.BodyOf(p)))) then return "non" end
    if not depart and p:GetNWBool("InCombatMode", false) then return "garde" end
    if p.Ark_IsCasting or p:GetNWBool("IsMudrasActive", false) then return "technique" end
    if (p.IsCarried and p:IsCarried()) or (p.IsCarrying and p:IsCarrying()) then return "porte" end
    if p:InVehicle() or p:GetNWBool("SitAnyG_", false) then return "assis" end
    if ARK_EstInsaisissable and ARK_EstInsaisissable(p) then return "forme" end
    if p:GetMoveType() ~= MOVETYPE_WALK then return "non" end
end

local sousPieds = Vector()
--- Ce qui empêche un duo de commencer. Rend un code de D.RAISONS, ou nil.
function D.Empeche(p)
    local code = D.Rompt(p, true)
    if code then return code end
    if D.parJoueur[p] then return "occupe" end
    if p:WaterLevel() >= 2 then return "eau" end
    if not p:OnGround() then return "air" end
    if p:Crouching() then return "accroupi" end
    -- marche sur l'eau : le socle invisible suit chaque joueur, on ne s'y place pas à deux
    sousPieds:Set(p:GetPos())
    sousPieds.z = sousPieds.z - 12
    if bit.band(util.PointContents(sousPieds), CONTENTS_WATER) ~= 0 then return "eau" end
end

-- ── catalogue ─────────────────────────────────────────────────────────────
-- séquences déjà cherchées, par modèle. Une absence se revérifie (le modèle d'un joueur qui vient d'entrer peut ne pas
-- être prêt), une présence est définitive.
local seqs = {}
function D.Seq(ent, nom)
    local mdl = ent:GetModel() or ""
    local m = seqs[mdl]
    if not m then m = {} seqs[mdl] = m end
    local v = m[nom]
    if v and v > 0 then return v end
    if v and -v > CurTime() then return nil end
    local id = ent:LookupSequence(nom)
    if id and id > 0 then
        m[nom] = id
        return id
    end
    m[nom] = -(CurTime() + 5)
    return nil
end

local PHASES = { "anim", "debut", "boucle", "fin" }
D.PHASES = PHASES

--- Le duo avec son issue k (tirée par le serveur) ; lui-même s'il n'en a qu'une.
function D.Issue(d, k)
    local l = d.issues
    if not l then return d end
    local v = l[k] or l[1]
    if not v.nom then
        for c, x in pairs(d) do
            if v[c] == nil and c ~= "issues" then v[c] = x end
        end
    end
    return v
end

--- Le modèle de `ent` porte-t-il toutes les séquences du rôle ("a" ou "b"), toutes issues comprises ?
function D.Porte(ent, d, role)
    for k = 1, d.issues and #d.issues or 1 do
        local v = D.Issue(d, k)
        for i = 1, #PHASES do
            local ph = v[PHASES[i]]
            if ph and not D.Seq(ent, ph[role]) then return false end
        end
    end
    return true
end

--- Animation proposable à ce joueur : en service, présente sur son modèle, permise par son pack.
function D.Proposable(ply, i)
    local d = D.Liste[i]
    if not d or d.retire then return false end
    return D.Porte(ply, d, "a") and D.Porte(ply, d, "b")
end

function D.Permis(ply, i)
    local d = D.Liste[i]
    local pack = d and D.PackDe[d.pack]
    if not pack then return false end
    if not pack.vip then return true end
    return ARK_EMOTE ~= nil and ARK_EMOTE:CanUseEmote(ply, pack)
end

--- La catégorie « Duo » de la roue : même forme que les autres, une entrée par animation, dans l'ordre du catalogue.
function D.Categorie()
    local emotes = {}
    for i, d in ipairs(D.Liste) do
        local pack = D.PackDe[d.pack]
        d = D.Issue(d, 1)
        emotes[i] = {
            name = d.nom, duo = i, vip = pack and pack.vip or nil,
            anim = d.anim and d.anim.a, start = d.debut and d.debut.a,
            loop = d.boucle and d.boucle.a, ending = d.fin and d.fin.a,
        }
    end
    return { name = "Duo", icon = "⇄", duo = true, emotes = emotes }
end

-- ── viser quelqu'un ───────────────────────────────────────────────────────
function D.Visible(p)
    return p:Alive() and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(p)) and not p:GetNoDraw()
        and not (CLIENT and (p:IsDormant() or (ARK_HakkeCache and ARK_HakkeCache(p, LocalPlayer()))))
end

--- Distance à plat et cosinus avec le regard ; nil si l'écart de hauteur est trop grand.
function D.Ecart(de, vers)
    local a, b = de:GetPos(), vers:GetPos()
    if math.abs(a.z - b.z) > D.HAUTEUR then return nil end
    local dx, dy = b.x - a.x, b.y - a.y
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist < 1 then return dist, 1 end
    local y = math.rad(de:EyeAngles().y)
    return dist, (dx * math.cos(y) + dy * math.sin(y)) / dist
end

local trVue = { mask = MASK_SOLID_BRUSHONLY }
function D.EnVue(a, b)
    trVue.start, trVue.endpos = a:EyePos(), b:EyePos()
    return not util.TraceLine(trVue).Hit
end

--- La personne devant soi, la plus au centre et la plus proche ; nil s'il n'y a personne.
function D.CibleDevant(ply)
    local mieux, note
    for _, p in ipairs(player.GetAll()) do
        if p ~= ply and D.Visible(p) then
            local dist, cosinus = D.Ecart(ply, p)
            if dist and dist <= D.PORTEE and cosinus >= D.CONE then
                local n = cosinus - 0.5 * dist / D.PORTEE
                if (not note or n > note) and D.EnVue(ply, p) then mieux, note = p, n end
            end
        end
    end
    return mieux
end

-- ── tailles et distance ───────────────────────────────────────────────────
function D.Taille(p)
    local t = p:GetModelScale()
    return (t and t > 0) and t or 1
end

--- Distance entre les deux, ou nil si leurs tailles ne vont pas ensemble.
--- Un bras qui monte vers quelqu'un de plus grand porte moins loin devant : avec `allonge`, on se rapproche d'autant.
--- Corps contre corps, la tête du petit arrive au torse du grand : avec `large`, on s'écarte d'autant.
function D.Distance(d, ta, tb)
    local a, b = d.dA * ta, d.dB * tb
    local l = d.allonge
    if not l then return a + b + (d.large or 0) * math.abs(ta - tb) end
    local tendu, fixe, tendu1 = a, b, d.dA
    if l.b then tendu, fixe, tendu1 = a + b, 0, d.dA + d.dB end
    local long2 = tendu * tendu * (1 + ((l.za - l.zb) / tendu1) ^ 2)
    local reste = long2 - (l.za * ta - l.zb * tb) ^ 2
    if reste < tendu * tendu * 0.25 then return nil end
    return fixe + math.sqrt(reste)
end

function D.TaillesVont(d, ta, tb)
    return math.max(ta, tb) / math.min(ta, tb) <= (d.ecart or D.ECART_TAILLES) + 0.001 and D.Distance(d, ta, tb) ~= nil
end

-- ── le fil du temps ───────────────────────────────────────────────────────
--  Une séance s :
--    id, i, k, d            numéro de séance, numéro au catalogue, issue tirée, entrée du catalogue avec cette issue
--    j = { A, B }           les joueurs ; n = { index de A, index de B }
--    p0, p1, p2             [1] et [2] = { x, y, z } : départ, en place, écartés (p1 et p2 : + hauteurs du trajet)
--    cap = { A, B }         cap du corps en place
--    t0, tg, t1             début du glissement, arrivée, début de l'animation
--    tFin                   début de la sortie (duos à boucle)
--    fin                    heure où tout est rendu
local function Lisse(k)
    if k <= 0 then return 0 end
    if k >= 1 then return 1 end
    return k * k * (3 - 2 * k)
end
D.Lisse = Lisse

--- Phase en cours : nom, temps passé dedans, durée de la phase. "place" avant l'animation, nil une fois finie.
function D.Phase(s, t)
    if t < s.t1 then return "place", t - s.t0, s.t1 - s.t0 end
    local d, x = s.d, t - s.t1
    if d.anim then
        if x < d.anim.duree then return "anim", x, d.anim.duree end
        return nil
    end
    if t < s.tFin then
        local e = d.debut and d.debut.duree or 0
        if x < e then return "debut", x, e end
        return "boucle", x - e, d.boucle.duree
    end
    x = t - s.tFin
    if d.fin and x < d.fin.duree then return "fin", x, d.fin.duree end
    return nil
end

--- Pose s.fin et la fenêtre d'écartement (s.r0, s.r1) ; à rappeler quand tFin change.
function D.Caler(s)
    local d = s.d
    local base, duree
    if d.anim then base, duree = s.t1, d.anim.duree
    else base, duree = s.tFin, d.fin and d.fin.duree or D.SORTIE end
    s.fin = base + duree
    if d.recul then
        s.r0, s.r1 = base + d.recul[1], base + d.recul[2]
    else
        s.r0, s.r1 = base + math.max(0, duree - 0.45), base + duree - 0.05
    end
end

-- De a vers b : b[4] et b[5] sont les hauteurs du trajet à son départ et à son arrivée, pour passer une marche ou une
-- bosse sans y entrer. On s'y élève d'abord, on avance, on se repose ; sur un sol plat, il n'y a rien à faire.
local MONTEE, MONTEE_MAX = 80, 0.12       -- u/s, s
local function Entre(a, b, t0, t1, t)
    if t <= t0 then return a[1], a[2], a[3], 0, 0 end
    if t >= t1 then return b[1], b[2], b[3], 0, 0 end
    local h0, h1 = b[4], b[5]
    local m = math.min(MONTEE_MAX, math.abs(h0 - a[3]) / MONTEE)
    local f = math.min(MONTEE_MAX, math.abs(h1 - b[3]) / MONTEE)
    local duree = t1 - f - t0 - m
    local k = (t - t0 - m) / duree
    local l = Lisse(k)
    local z
    if k < 0 then z = a[3] + (h0 - a[3]) * (t - t0) / m
    elseif k > 1 then z = b[3] + (h1 - b[3]) * (t1 - t) / f
    else z = h0 + (h1 - h0) * l end
    local v = (k > 0 and k < 1) and 6 * k * (1 - k) / duree or 0
    local dx, dy = b[1] - a[1], b[2] - a[2]
    return a[1] + dx * l, a[2] + dy * l, z, dx * v, dy * v
end

--- Position et vitesse à plat du joueur r (1 = A, 2 = B) à l'heure t.
function D.Pos(s, r, t)
    if t < s.tg then return Entre(s.p0[r], s.p1[r], s.t0, s.tg, t) end
    return Entre(s.p1[r], s.p2[r], s.r0, s.r1, t)
end

--- Part du cap imposé au corps (0 = il suit le regard, 1 = il tient sa place).
function D.PoidsCap(s, t)
    if t < s.tg then return Lisse((t - s.t0) / (s.tg - s.t0)) end
    return 1 - Lisse((t - (s.fin - 0.3)) / 0.3)
end

-- ── séances en cours ──────────────────────────────────────────────────────
D.seances   = D.seances or {}      -- [id] = s
D.parJoueur = D.parJoueur or {}    -- [joueur] = s

function D.Role(s, ply)
    return s.j[1] == ply and 1 or 2
end

local vPos, vVit = Vector(), Vector()
local function Deplacer(ply, mv)
    local s = D.parJoueur[ply]
    if not s or s.libre then return end
    local t = CurTime()
    if t >= s.fin then return end
    local r = s.j[1] == ply and 1 or 2
    -- poussé ou déplacé par autre chose : le duo lâche prise, il ne retient personne
    if SERVER and D.Derange(s, r, mv) then return end
    local x, y, z, vx, vy = D.Pos(s, r, t)
    vPos:SetUnpacked(x, y, z)
    vVit:SetUnpacked(vx, vy, 0)
    mv:SetOrigin(vPos)
    mv:SetVelocity(vVit)
    if SERVER then
        local e = s.pose[r]
        e[1], e[2], e[3], e[4], e[5] = x, y, z, vx, vy
    end
    return true
end

function D.Inscrire(s)
    if next(D.seances) == nil then hook.Add("Move", "ARK_Duo_Deplacer", Deplacer) end
    D.seances[s.id] = s
    for r = 1, 2 do
        if IsValid(s.j[r]) then D.parJoueur[s.j[r]] = s end
    end
end

function D.Retirer(s)
    s.libre = true
    if D.seances[s.id] == s then D.seances[s.id] = nil end
    for p, x in pairs(D.parJoueur) do
        if x == s then D.parJoueur[p] = nil end
    end
    if next(D.seances) == nil then hook.Remove("Move", "ARK_Duo_Deplacer") end
end

-- rechargement à chaud : l'écouteur en place garde l'ancienne fonction, on remet la neuve
if next(D.seances) ~= nil then hook.Add("Move", "ARK_Duo_Deplacer", Deplacer) end

