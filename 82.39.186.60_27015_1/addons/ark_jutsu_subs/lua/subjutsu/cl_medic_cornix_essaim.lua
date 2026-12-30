-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_medic_cornix_essaim.lua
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

--[[ CORNIX, L'ESSAIM GUERISSEUR : le rendu (logique : autorun/sub_medic_cornix_essaim.lua).
Refonte du 19/12. Slayn : « Les oiseaux, ils tournent comme ça […] C'est pas du tout naturel » ; « des oiseaux qui
tournent en boucle comme des robots en haut au lieu de faire quelque chose de propre […] un petit peu réaliste ». Le
cercle fixe est remplace par un vrai vol d'essaim, simule corbeau par corbeau :
  - JAILLISSEMENT : une bouffee de plumes noires masque le lanceur un instant, les corbeaux sortent un a un de son dos ;
    les surnumeraires filent au loin.
  - ESSAIM : chaque corbeau a sa trajectoire (separation, alignement, cohesion, derive propre d'axe tire au hasard),
    tenu en laisse souple au-dessus du lanceur, chacun a son etage sur 5-6 m d'epaisseur, qui monte et redescend
    lentement. Il bat 3 a 5 fois des ailes, plane 1 a 2 s, a son tempo ; il bat toujours pour monter, plane toujours en
    descente, se couche dans les virages. Toutes les 3 a 5 s, un ou deux corbeaux partent en grand passage a 15-25 m
    puis reviennent. Une ombre floue sous chaque corbeau ; une plume tombe de temps en temps.
  - RASE-MOTTES : une fois par lancer, 4 a 6 corbeaux plongent ensemble, frolent le lanceur a 2-3 m, puis remontent.
  - AU SOL : de temps en temps un corbeau se pose a quelques metres, guette ou picore, puis repart.
  - POSE : le corbeau choisi quitte l'essaim, arrive par le haut et l'arriere, freine ailes ouvertes (Land) et se pose
    sur l'epaule, puis guette (Idle01) ou picore (Eat_A). Lueur douce et quelques plumes a l'atterrissage.
  - SOIN : une plume ou deux tombent du corbeau pose, et 2-3 points de lumiere chaude, translucides, entrent dans le
    corps ; un frisson d'ailes de temps en temps.
  - ENVOL (gros coup) : il decolle (Takeoff), voltige au-dessus du porteur, puis se repose.
  - DEPART (porteur gueri ou trop loin) : il decolle et rejoint l'essaim.
  - FIN : tout l'essaim s'egaille vers le haut et le large, en fondu.
La simulation tourne dans Think (une fois par image, dt = temps du jeu) ; le dessin ne fait que dessiner (les reflets
d'eau rappellent le dessin plusieurs fois par image). Les corbeaux poses suivent l'os de l'epaule au moment du dessin.
LOD : `lod_n` corbeaux dessines au-dela de `lod_proche` (ni ombres), ni vol au-dela de `lod_loin` ; rien derriere la
camera. Par image : aucun Vector/Angle/Color/table cree (positions et vitesses en nombres, vecteurs de travail), os des
epaules en cache, echelle posee une fois par modele.
Corbeau : contenu de base du jeu (HL2), deja precharge (ark_fpsboost/cl_precharge_combat.lua). Sons propres a Cornix
(sound/slayn/arkaia/arkaia_cornix/, Workshop) ; tant qu'ils ne sont pas installes, repli sur les sons du jeu de base.
]]
local C = ARK_CORNIX
if not C then return end

local sin, cos, atan2, sqrt, deg, max, min, pi, floor = math.sin, math.cos, math.atan2, math.sqrt, math.deg, math.max, math.min, math.pi, math.floor
local random = math.random
local TOUR = 2 * pi
local Num = C.Num

C.etats = C.etats or {}        -- [lanceur] = etat du rendu

local function Doux(x)
    x = x < 0 and 0 or x > 1 and 1 or x
    return x * x * (3 - 2 * x)
end

local function Rand(a, b) return a + (b - a) * random() end

-- ── sons propres ────────────────────────────────────────────────────────────────────────────────────────────────

C.sonsOk = C.sonsOk or {}      -- [chemin] = installe ? (lu une fois)

--- Le son propre de Cornix (chemin ou liste) s'il est installe, sinon le repli du jeu de base (peut etre nil).
local function Son(propre, repli)
    local p = istable(propre) and propre[1] or propre
    if isstring(p) and p ~= "" then
        local ok = C.sonsOk[p]
        if ok == nil then
            ok = file.Exists("sound/" .. p, "GAME") and true or false
            C.sonsOk[p] = ok
        end
        if ok then return propre end
    end
    return repli
end

-- ── les modeles : un par geste ──────────────────────────────────────────────────────────────────────────────────

C.modeles = C.modeles or {}
-- sequences de models/crow.mdl (lues dans le modele le 18/12 ; Land et Takeoff ne bouclent pas)
local SEQUENCES = {
    vol = { "Fly01" }, plane = { "Soar", "Fly01" }, pose = { "Idle01" }, picore = { "Eat_A", "Idle01" },
    atterrit = { "Land", "Land_b", "Soar" }, decolle = { "Takeoff", "Fly01" },
}

-- le corbeau SOIGNEUR (Slayn, 19/12 : « on voit que c'est un soigneur [...] avec des ailes un peu plus vertes ») : la
-- texture du corbeau du jeu repeinte (remiges emeraude, pointes claires auto-eclairees), livree par l'article 5. Tant
-- qu'elle manque chez le joueur, le corbeau du jeu reste noir (jamais la matiere d'erreur).
local function Matiere(cfg)
    local m = cfg.matiere
    if not isstring(m) then return end
    if C.matiereOk == nil then
        local ok, mt = pcall(Material, m)
        C.matiereOk = (ok and mt and not mt:IsError()) and true or false
    end
    return C.matiereOk and m or nil
end

local function Modele(geste, cfg)
    local b = C.modeles[geste]
    if IsValid(b) then return b end
    if C.modeles[geste] == false then return end
    b = ClientsideModel(isstring(cfg.modele) and cfg.modele or "models/crow.mdl", RENDERGROUP_OPAQUE)
    if not IsValid(b) then C.modeles[geste] = false return end
    b:SetNoDraw(true)
    b:DrawShadow(false)
    b:SetMoveType(MOVETYPE_NONE)
    local mt = Matiere(cfg)
    if mt then b:SetMaterial(mt) end
    local seq
    for _, n in ipairs(SEQUENCES[geste] or SEQUENCES.pose) do
        local s = b:LookupSequence(n)
        if s and s >= 0 then seq = s break end
    end
    if not seq and geste == "pose" then seq = b:SelectWeightedSequence(ACT_IDLE) end
    if not seq or seq < 0 then seq = 0 end
    b:ResetSequence(seq)
    b:SetPlaybackRate(0)
    C.modeles[geste] = b
    return b
end

local POS, ANG = Vector(), Angle()
--- Pose le corbeau en (x, y, z), tourne vers la direction (vx, vy, vz), couche de `roulis` degres, et le dessine.
local function Dessiner(b, x, y, z, vx, vy, vz, roulis, taille, cycle)
    if not b then return end
    POS:SetUnpacked(x, y, z)
    local tangage = deg(atan2(-vz, max(sqrt(vx * vx + vy * vy), 0.001)))
    if tangage > 35 then tangage = 35 elseif tangage < -35 then tangage = -35 end
    ANG:SetUnpacked(tangage, deg(atan2(vy, vx)), roulis or 0)
    b:SetPos(POS)
    b:SetAngles(ANG)
    b:SetRenderOrigin(POS)
    b:SetRenderAngles(ANG)
    if b.ArkCornixTaille ~= taille then
        b:SetModelScale(taille, 0)
        b.ArkCornixTaille = taille
    end
    b:SetCycle(cycle % 1)
    b:InvalidateBoneCache()
    b:SetupBones()
    b:DrawModel()
end

-- ── plumes, bouffee, lueur, ombres ──────────────────────────────────────────────────────────────────────────────

-- tache douce du jeu de base A CANAL ALPHA (particle_glow_04, DXT5), en melange translucide : lueur d'atterrissage,
-- points de lumiere du soin, bouffee noire et ombres au sol, chacun teinte par sa couleur. Jamais additif (pas de neon) ;
-- jamais light_glow02, sans alpha : en translucide il dessine un carre noir.
local MAT_DOUX = CreateMaterial("ark_cornix_doux", "UnlitGeneric", {
    ["$basetexture"] = "particle/particle_glow_04", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
-- sprite de plume (article 5) teinte par la couleur de chaque plume, translucide : ni additif ni lueur. Absent chez
-- le joueur : la tache douce. Jamais un carre uni (supervision 19/12 : « un quad vert a bords nets » pres du lanceur).
local PLUME_DESSIN = "slayn/arkaia/arkaia_cornix/plume"
local matPlume
local function MatPlume()
    if matPlume == nil then
        local ok, m = pcall(Material, PLUME_DESSIN)
        matPlume = (ok and m and not m:IsError()) and m or false
    end
    return matPlume or MAT_DOUX
end
local emetteur

local function Emetteur(pos)
    if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(pos, false) end
    if emetteur then emetteur:SetPos(pos) end
    return emetteur
end

local function Plumes(pos, n, etendue, blanc, monte)
    local em = Emetteur(pos)
    if not em then return end
    local mat = MatPlume()
    for i = 1, n do
        local p = em:Add(mat, pos + VectorRand() * etendue)
        if p then
            local v = VectorRand() * 40
            v.z = (monte or 0) + Rand(-30, 10)
            p:SetVelocity(v)
            p:SetGravity(Vector(0, 0, -45))
            p:SetAirResistance(90)
            p:SetDieTime(Rand(2.2, 3.6))
            p:SetStartAlpha(235)
            p:SetEndAlpha(0)
            -- la forme vient du sprite (plume effilee) : pas d'etirement, qui la changeait en trait de pluie
            p:SetStartSize(Rand(1.7, 2.5))
            p:SetEndSize(1.6)
            p:SetRoll(Rand(0, 360))
            p:SetRollDelta(Rand(-4, 4))
            -- une part de plumes emeraude, comme les remiges du soigneur (le reste noir)
            if random() < (blanc or 0) then p:SetColor(58, 138, 98) else p:SetColor(14, 14, 18) end
        end
    end
end

--- Bouffee de plumes noires : elle masque le lanceur 0,2-0,3 s au jaillissement (on croit qu'il se defait en corbeaux).
local function Bouffee(pos, n)
    local em = Emetteur(pos)
    if not em then return end
    for i = 1, n do
        local p = em:Add(MAT_DOUX, pos + VectorRand() * 16)
        if p then
            local v = VectorRand() * 110
            v.z = v.z * 0.4 + 25
            p:SetVelocity(v)
            p:SetAirResistance(180)
            p:SetDieTime(Rand(0.28, 0.42))
            p:SetStartAlpha(220)
            p:SetEndAlpha(0)
            p:SetStartSize(Rand(16, 24))
            p:SetEndSize(Rand(40, 56))
            p:SetRoll(Rand(0, 360))
            p:SetColor(8, 8, 12)
        end
    end
end

-- ombres au sol : une tache sombre floue sous chaque corbeau en vol (couleur et vecteurs de travail, jamais neufs)
local OMBRE_COL, V_OMBRE, HAUT = Color(0, 0, 0, 0), Vector(), Vector(0, 0, 1)
local function Ombre(o, sol, taille, fondu)
    local hh = o.z - sol
    -- pres du sol du lanceur seulement (pente, marches, pont : une ombre plus basse que 40 u flotterait ou s'enfoncerait)
    if hh < 40 or hh > 760 then return end
    -- assez marquee pour se lire sur l'herbe en 960x540 (banc du 19/12 : a 20-60 d'alpha, aucune ne se voyait)
    local a = 150 * (1 - hh / 900) * fondu
    if a < 8 then return end
    OMBRE_COL.a = a
    V_OMBRE:SetUnpacked(o.x, o.y, sol + 1.5)
    local w = (40 + hh * 0.06) * taille
    render.DrawQuadEasy(V_OMBRE, HAUT, w, w * 0.6, OMBRE_COL, o.cap)
end

-- points de lumiere chaude du soin : reserve fixe creee une fois (aucune table par soin)
local MOTES = {}
for i = 1, 32 do MOTES[i] = { fin = 0, t0 = 0, d = 1, x = 0, y = 0, z = 0, ph = 0, r = 6 } end
local MOTE_COL, V_MOTE = Color(160, 226, 188, 0), Vector()   -- jade pale (corbeau soigneur, 19/12)

local function Mote(e, x, y, z, t)
    for i = 1, #MOTES do
        local m = MOTES[i]
        if t >= m.fin then
            m.e, m.x, m.y, m.z = e, x + Rand(-5, 5), y + Rand(-5, 5), z + Rand(4, 12)
            m.t0, m.d = t + Rand(0, 0.25), Rand(0.7, 1.0)
            m.fin, m.ph, m.r = m.t0 + m.d, Rand(0, TOUR), Rand(4.5, 7.5)
            return
        end
    end
end

--- Les points de lumiere descendent du corbeau pose et entrent dans le corps (en accelerant), puis s'eteignent.
local function DessinerMotes(t, lp)
    local mat = false
    for i = 1, #MOTES do
        local m = MOTES[i]
        if t < m.fin and t >= m.t0 then
            local e = m.e
            if IsValid(e) and not e:IsDormant() and not (e == lp and not e:ShouldDrawLocalPlayer()) then
                local o = e:GetPos()
                local u = (t - m.t0) / m.d
                local k = u * u
                local x = m.x + (o.x - m.x) * k + 3 * sin(9 * u + m.ph)
                local y = m.y + (o.y - m.y) * k + 3 * cos(8 * u + m.ph)
                local z = m.z + (o.z + 44 - m.z) * k
                MOTE_COL.a = 85 * Doux(u / 0.2) * (1 - Doux((u - 0.7) / 0.3))
                V_MOTE:SetUnpacked(x, y, z)
                if not mat then render.SetMaterial(MAT_DOUX) mat = true end
                render.DrawSprite(V_MOTE, m.r, m.r, MOTE_COL)
            else
                m.fin = 0
            end
        end
    end
end

-- ── epaules ─────────────────────────────────────────────────────────────────────────────────────────────────────

local OS_EPAULE = {
    [1] = { "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_L_UpperArm" },
    [-1] = { "ValveBiped.Bip01_R_Clavicle", "ValveBiped.Bip01_R_UpperArm" },
}

--- Id d'un os, mis en cache sur l'entite pour son modele (false = absent).
local function OsId(e, nom)
    local mdl = e:GetModel()
    local c = e.ArkCornixOs
    if not c or c.mdl ~= mdl then
        c = { mdl = mdl }
        e.ArkCornixOs = c
    end
    local id = c[nom]
    -- absent : revu toutes les 2 s seulement (un modele encore en chargement ne doit pas figer le repli pour toujours)
    if id == nil or (id == false and CurTime() >= (c.revoir or 0)) then
        id = e:LookupBone(nom) or false
        c[nom] = id
        if not id then c.revoir = CurTime() + 2 end
    end
    return id or nil
end

--- Ou se pose le corbeau de e (cote 1 = gauche, -1 = droite), et vers ou il regarde. Ecrit dans `out` (un vecteur neuf si
--- absent : seulement a la reception d'un message, jamais par image).
local function Epaule(e, cote, out)
    out = out or Vector()
    local noms = OS_EPAULE[cote] or OS_EPAULE[-1]
    local ia, ib = OsId(e, noms[1]), OsId(e, noms[2])
    local a = ia and e:GetBonePosition(ia)
    local b = ib and e:GetBonePosition(ib)
    local y = e:GetAngles().y
    if a and b then
        -- sur le haut de l'epaule : au-dessus de l'articulation du bras, un peu vers l'exterieur et l'arriere. Pas entre la
        -- clavicule et le bras (banc du 19/12 : a 5 u du cou et 4 u au-dessus, le corbeau de 1,3 couvrait la tete)
        local ox, oy = b.x - a.x, b.y - a.y
        local l = sqrt(ox * ox + oy * oy)
        if l > 0.1 then ox, oy = ox / l, oy / l else ox, oy = 0, 0 end
        local r = y * pi / 180
        out:SetUnpacked(b.x + ox * 2 - cos(r) * 2, b.y + oy * 2 - sin(r) * 2, b.z + 3)
    else
        -- Angle(0, y, 0):Right() = (sin y, -cos y, 0)
        local o, r, k = e:GetPos(), y * pi / 180, -11 * cote
        out:SetUnpacked(o.x + sin(r) * k, o.y - cos(r) * k, o.z + 57)
    end
    return out, y
end

-- ── sons ────────────────────────────────────────────────────────────────────────────────────────────────────────
-- Chaque son de l'essaim est un CSoundPatch garde dans S.sons et coupe en fondu a heure fixe : aucun ne survit a
-- l'essaim (fin, mort, changement de perso, deconnexion, EntityRemoved, etat expire). Correctif du 19/12 :
-- npc/crow/flap2.wav BOUCLE SANS FIN (repere smpl du wav, lu dans hl2_sound_misc) ; joue par sound.Play, qu'on ne peut
-- pas arreter, il battait des ailes pour toujours apres chaque lancer. Cris rares : un corbeau crie toutes les 4 a 10 s,
-- un second lui repond parfois, jamais plus de 2 cris a la fois (scripts/verif_cornix_sons.py).
local CRI_MIN, CRI_MAX, CRIS_MAX = 4, 10, 2
local FONDU_ENTREE, FONDU_SORTIE = 0.12, 0.3

--- Joue `nom` (ou un nom pris au hasard dans une liste, autre que `sauf`) sur `ent`, `duree` s au plus. Rend l'entree.
local function Jouer(S, ent, nom, niveau, ton, vol, duree, cri, sauf)
    if istable(nom) then
        local n = #nom
        if n == 0 then return end
        local k = math.random(n)
        if nom[k] == sauf and n > 1 then k = k % n + 1 end
        nom = nom[k]
    end
    if not S or not isstring(nom) or nom == "" or not IsValid(ent) or ent:IsDormant() then return end
    local p = CreateSound(ent, nom)
    if not p then return end
    p:SetSoundLevel(niveau or 75)
    p:PlayEx(0, ton or 100)
    p:ChangeVolume(vol or 1, FONDU_ENTREE)
    local t = CurTime()
    local s = { p = p, ent = ent, nom = nom, cri = cri, coupe = t + max(duree - FONDU_SORTIE, 0), fin = t + duree }
    S.sons[#S.sons + 1] = s
    return s
end

--- Coupe les sons de S (tous, ou seulement ceux portes par `seulEnt`) : en fondu de `fondu` s, ou net si fondu = 0.
local function Taire(S, fondu, seulEnt)
    local sons = S and S.sons
    if not sons then return end
    local t = CurTime()
    for i = #sons, 1, -1 do
        local s = sons[i]
        if not seulEnt or s.ent == seulEnt then
            if fondu and fondu > 0 then
                if not s.coupee then
                    s.p:FadeOut(fondu)
                    s.coupee = true
                end
                s.fin = min(s.fin, t + fondu)
            else
                s.p:Stop()
                table.remove(sons, i)
            end
        end
    end
end

--- Fondu puis arret a l'heure prevue, oubli des sons finis. Rend le nombre de cris qu'on entend encore.
local function Entretenir(S, t)
    local sons, cris = S.sons, 0
    for i = #sons, 1, -1 do
        local s = sons[i]
        if t >= s.fin then
            s.p:Stop()
            table.remove(sons, i)
        elseif not s.p:IsPlaying() then
            table.remove(sons, i)
        else
            if not s.coupee and t >= s.coupe then
                s.p:FadeOut(FONDU_SORTIE)
                s.coupee = true
            end
            if s.cri and not s.coupee then cris = cris + 1 end
        end
    end
    return cris
end

--- De temps en temps, un corbeau de l'essaim crie ; parfois un second lui repond.
local function Cris(ply, S, t, cris)
    if S.dispersion or t > S.fin or not IsValid(ply) or ply:IsDormant() then return end
    local cfg = S.cfg
    local noms = Son(cfg.son_cris, cfg.son_croasse)
    if S.reponse and t >= S.reponse then
        S.reponse = nil
        if cris < CRIS_MAX then Jouer(S, ply, noms, 70, math.random(90, 106), 0.38, 2.3, true, S.dernierCri) end
        return
    end
    if t < S.prochainCri then return end
    S.prochainCri = t + math.Rand(CRI_MIN, CRI_MAX)
    if cris >= CRIS_MAX then return end
    local lp, loin = LocalPlayer(), Num(cfg.lod_loin, 2400)
    if IsValid(lp) and lp:GetPos():DistToSqr(ply:GetPos()) > loin * loin then return end
    local s = Jouer(S, ply, noms, 72, math.random(94, 108), 0.5, 2.3, true)
    S.dernierCri = s and s.nom
    if math.random() < 0.3 then S.reponse = t + math.Rand(0.5, 1.1) end
end

--- L'essaim a-t-il fini (dispersion jouee, ou fin depassee sans message de fin) ?
local function Fini(S, t)
    if S.dispersion then return t >= S.dispersion + max(Num(S.cfg.t_dispersion, 2), 0.1) end
    return t > S.fin + 3
end

--- Plus aucun son, plus d'etat.
local function Fermer(ply, S)
    Taire(S, 0)
    if C.etats[ply] == S then C.etats[ply] = nil end
end


-- ── l'essaim ────────────────────────────────────────────────────────────────────────────────────────────────────

local VIT_MIN, VIT_MAX = 170, 320            -- u/s en essaim (40 u = 1 m : un corbeau vole a ~6-8 m/s)
local R_SEP, R_VOIS = 70, 260                -- separation, voisinage (u)
local R_SEP2, R_VOIS2 = R_SEP * R_SEP, R_VOIS * R_VOIS
local T_DECOLLE = 0.45                       -- duree jouee de Takeoff (s)
local SOL_MAX = 2                            -- corbeaux poses au sol en meme temps, au plus
local PLAFOND = 480                          -- l'essaim reste sous 12 m au-dessus du sol du lanceur (u)

-- vecteurs de travail : un par site, jamais partages entre deux effets
local V_EPAULE, V_LUEUR, V_PLUME = Vector(), Vector(), Vector()
local LUEUR_COL = Color(214, 236, 208, 0)

--- Un corbeau : positions et vitesses en nombres (aucun vecteur par image). Cree seulement a la reception d'un message.
--- Tous ses champs existent des la naissance (la table ne grandit plus ensuite).
local function Oiseau(S, x, y, z, vx, vy, vz, role, quand)
    local k = #S.oiseaux + 1
    local a = Rand(0, TOUR)
    local o = { k = k, x = x, y = y, z = z, vx = vx, vy = vy, vz = vz, role = role, naissance = quand,
        bat = true, attente = false, tb = quand + Rand(0.6, 1.4), cyc = random(), roulis = 0, cap = deg(atan2(vy, vx)),
        g = k * 1.73 + (S.graine or 0) * 0.37, h = Rand(-110, 130), fb = Rand(2.0, 2.6), decolle = -10,
        dc = cos(a), ds = sin(a), amp = Rand(110, 170), vp = Rand(205, 285),
        sortie = 0, sx = 0, sy = 0, sz = 0,
        etat = false, ta = 0, da = 1, ax = 0, ay = 0, az = 0, bx = 0, by = 0, bz = 0,
        gx = 0, gy = 0, gz = 0, repart = 0, rp = false, rt = 0, rd1 = 1, rd2 = 1, passe = false }
    S.oiseaux[k] = o
    return o
end

--- Cap et roulis (il se couche dans le virage) d'apres sa vitesse.
local function Cap(o, dt)
    local cap = deg(atan2(o.vy, o.vx))
    local dc = (cap - o.cap + 540) % 360 - 180
    o.cap = cap
    local cible = -dc / dt * 0.22
    if cible > 50 then cible = 50 elseif cible < -50 then cible = -50 end
    o.roulis = o.roulis + (cible - o.roulis) * min(dt * 5, 1)
end

--- Battements : 3 a 5 coups d'ailes puis 1 a 2 s de vol plane, chacun a son tempo ; il bat toujours pour monter ou
--- reprendre de la vitesse, plane toujours en descente. Le vol plane attend la fin du coup d'aile en cours.
local function Ailes(o, dt, t, vz, s, vmin)
    if t >= o.tb or (not o.bat and (vz > 70 or s < vmin + 3)) then
        local bat
        if vz > 45 or s < vmin + 10 then bat = true
        elseif vz < -35 then bat = false
        else bat = not o.bat end
        if bat then
            if not o.bat then o.bat, o.cyc = true, 0 end
            o.attente = false
            o.tb = t + random(3, 5) / o.fb
        else
            if o.bat then o.attente = true end
            o.tb = t + Rand(1.0, 2.0) + (1 - o.cyc % 1) / o.fb
        end
    end
    local c0 = o.cyc
    o.cyc = c0 + dt * (o.bat and o.fb or 0.25)
    if o.attente and floor(o.cyc) > floor(c0) then
        o.bat, o.attente, o.cyc = false, false, 0
    end
end

--- Vitesse bornee, deplacement, cap, roulis, battements ou vol plane.
local function Allure(o, dt, t, vmin, vmax)
    local vx, vy, vz = o.vx, o.vy, o.vz
    local lim = 0.6 * sqrt(vx * vx + vy * vy) + 40
    if vz > lim then vz = lim elseif vz < -lim then vz = -lim end
    local s = sqrt(vx * vx + vy * vy + vz * vz)
    if s < 1 then vx, vy, vz, s = vmin, 0, 0, vmin end
    local k = s < vmin and vmin / s or s > vmax and vmax / s or 1
    vx, vy, vz = vx * k, vy * k, vz * k
    o.vx, o.vy, o.vz = vx, vy, vz
    o.x, o.y, o.z = o.x + vx * dt, o.y + vy * dt, o.z + vz * dt
    Cap(o, dt)
    Ailes(o, dt, t, vz, s * k, vmin)
end

--- Courbe de Bezier cubique a (u de 0 a 1, duree d) : position et vitesse du corbeau, en nombres.
local function Courbe(o, u, ax, ay, az, bx, by, bz, cx, cy, cz, px, py, pz, d)
    local w = 1 - u
    local b0, b1, b2, b3 = w * w * w, 3 * w * w * u, 3 * w * u * u, u * u * u
    o.x = ax * b0 + bx * b1 + cx * b2 + px * b3
    o.y = ay * b0 + by * b1 + cy * b2 + py * b3
    o.z = az * b0 + bz * b1 + cz * b2 + pz * b3
    local d0, d1, d2 = 3 * w * w / d, 6 * w * u / d, 3 * u * u / d
    o.vx = (bx - ax) * d0 + (cx - bx) * d1 + (px - cx) * d2
    o.vy = (by - ay) * d0 + (cy - by) * d1 + (py - cy) * d2
    o.vz = (bz - az) * d0 + (cz - bz) * d1 + (pz - cz) * d2
end

--- Le corbeau quitte sa trajectoire pour se poser : courbe depuis ou il est, en gardant son elan.
local function Approche(o, t, da)
    o.role, o.etat, o.ta, o.da = "porte", "approche", t, da
    o.ax, o.ay, o.az = o.x, o.y, o.z
    local k = da * 0.35
    o.bx, o.by, o.bz = o.x + o.vx * k, o.y + o.vy * k, o.z + max(o.vz, 0) * k + 40
end

--- Rend le corbeau a l'essaim : il decolle, vers le haut et l'arriere (epaule) ou l'avant (sol).
local function Rendre(o, t, sens)
    o.role, o.etat, o.porteur, o.st, o.reserve, o.tApproche = "essaim", false, nil, nil, nil, nil
    o.decolle, o.sortie = t, 0
    local r, k = o.cap * pi / 180, (sens or -1) * 120
    o.vx, o.vy, o.vz = cos(r) * k + Rand(-40, 40), sin(r) * k + Rand(-40, 40), 230
    o.bat, o.attente, o.cyc, o.tb = true, false, 0, t + Rand(1.0, 1.8)
end

--- Il se pose au sol pres du lanceur : courbe vers le point, puis il guette ou picore jusqu'a `repart`.
local function AuSol(o, t, x, y, z)
    o.role, o.etat, o.reserve = "sol", "approche", true
    o.gx, o.gy, o.gz = x, y, z
    local dx, dy, dz = x - o.x, y - o.y, z - o.z
    o.da, o.ta = min(max(sqrt(dx * dx + dy * dy + dz * dz) / 300, 1.3), 2.4), t
    o.ax, o.ay, o.az = o.x, o.y, o.z
    local k = o.da * 0.35
    o.bx, o.by, o.bz = o.x + o.vx * k, o.y + o.vy * k, o.z + max(o.vz, 0) * k + 30
    o.repart = 0
end

--- Un corbeau libre de l'essaim (ni reserve, ni en sortie, sorti depuis 2 s), pris au hasard ; nil s'il n'y en a pas.
local function Libre(O, n, t)
    local k = random(n)
    for _ = 1, n do
        local o = O[k]
        if o.role == "essaim" and not o.reserve and t >= o.naissance + 2 and t >= o.sortie then return o end
        k = k % n + 1
    end
end

local TRACE_SOL = { mask = MASK_SOLID_BRUSHONLY }
--- Un point de sol libre a quelques metres du lanceur, a vue de lui (seulement a l'evenement : 2 traces).
local function PointDeSol(ply, S)
    local c = S.centre
    local a, d = Rand(0, TOUR), Rand(150, 330)
    local x, y = c.x + cos(a) * d, c.y + sin(a) * d
    TRACE_SOL.start, TRACE_SOL.endpos = Vector(x, y, S.sol + 120), Vector(x, y, S.sol - 160)
    local tr = util.TraceLine(TRACE_SOL)
    if not tr.Hit or tr.StartSolid or tr.HitNormal.z < 0.8 then return end
    local z = tr.HitPos.z
    TRACE_SOL.start, TRACE_SOL.endpos = Vector(c.x, c.y, S.sol + 40), Vector(x, y, z + 12)
    tr = util.TraceLine(TRACE_SOL)
    if tr.Hit then return end
    return x, y, z
end

--- Rase-mottes : 4 a 6 corbeaux de l'essaim plongent ensemble, frolent le lanceur a 2,5-4 m, puis remontent de l'autre
--- cote en eventail. Deux courbes par corbeau (plongee jusqu'au passage, remontee), raccordees sans cassure de vitesse ;
--- chacun part 50 a 150 ms apres le precedent, a son point le plus bas, et donne ses coups d'ailes a ses moments a lui.
local function Rase(ply, S, t)
    local c, O = S.centre, S.oiseaux
    local a = Rand(0, TOUR)
    local ux, uy = cos(a), sin(a)
    local sx, sy = -uy, ux
    local nb, premier = random(4, 6), nil
    for i = 1, nb do
        -- le plus en arriere sur l'axe du passage : ils viennent tous du meme cote
        local o, mieux = nil, -math.huge
        for j = 1, #O do
            local q = O[j]
            if q.role == "essaim" and not q.reserve and t >= q.naissance + 1.5 and t >= q.sortie then
                local sc = -((q.x - c.x) * ux + (q.y - c.y) * uy)
                if sc > mieux then o, mieux = q, sc end
            end
        end
        if not o then break end
        local lat = (i - (nb + 1) / 2) * 36 + Rand(-10, 10)
        local mx, my, mz = c.x + sx * lat, c.y + sy * lat, S.sol + Rand(100, 160)
        -- eventail : chacun sa direction, a +-15 degres
        local ea = a + ((i - 1) / max(nb - 1, 1) - 0.5) * 0.52 + Rand(-0.07, 0.07)
        local vx, vy = cos(ea), sin(ea)
        -- depart decale : il file droit jusqu'a son heure, la courbe part de la ou il sera
        local retard = (i - 1) * Rand(0.05, 0.15)
        local x0, y0, z0 = o.x + o.vx * retard, o.y + o.vy * retard, o.z + o.vz * retard
        local dx, dy, dz = mx - x0, my - y0, mz - z0
        local d1 = min(max(sqrt(dx * dx + dy * dy + dz * dz) / 480, 1.0), 1.8)
        local d2, L = Rand(1.2, 1.45), Rand(170, 230)
        local p = o.rp or {}
        o.rp = p
        local k = 0.35 * d1
        p[1], p[2], p[3] = x0, y0, z0
        p[4], p[5], p[6] = x0 + o.vx * k, y0 + o.vy * k, z0 + o.vz * k
        p[7], p[8], p[9] = mx - vx * L, my - vy * L, mz + 15
        p[10], p[11], p[12] = mx, my, mz
        local r = d2 / d1
        p[13], p[14], p[15] = mx + vx * L * r, my + vy * L * r, mz - 15 * r
        local ex, ey, ez = mx + vx * Rand(620, 800), my + vy * Rand(620, 800), mz + Rand(230, 330)
        p[16], p[17], p[18] = ex - vx * 130, ey - vy * 130, ez - 70
        p[19], p[20], p[21] = ex, ey, ez
        -- ses coups d'ailes : 1 ou 2 dans la plongee, a un moment a lui ; la remontee commence apres un temps a lui
        p[22] = Rand(0.15, 0.55)
        p[23] = random(1, 2) / o.fb / d1
        p[24] = Rand(0, 0.3)
        o.role, o.rt, o.rd1, o.rd2, o.passe = "rase", t + retard, d1, d2, false
        o.bat, o.attente = false, false
        premier = premier or d1
    end
    -- le froissement d'ailes arrive avec eux
    if premier then S.sonRase = t + max(premier - 0.55, 0) end
end

--- Une image de simulation (dans Think, une fois par image) : centre, poses, essaim, sorties, sol, rase-mottes, fuite.
local function Simuler(ply, S, t)
    local dt = t - (S.tSim or t)
    S.tSim = t
    if dt <= 0 then return end
    if dt > 0.05 then dt = 0.05 end
    local cfg = S.cfg
    local c = S.centre
    local vivant = IsValid(ply) and not ply:IsDormant()
    if vivant then
        local k, o = min(dt * 3, 1), ply:GetPos()
        c.x, c.y, c.z = c.x + (o.x - c.x) * k, c.y + (o.y - c.y) * k, c.z + (o.z - c.z) * k
        if ply:IsOnGround() then S.sol = S.sol + (o.z - S.sol) * min(dt * 4, 1) end
    end
    local O = S.oiseaux
    local n = #O
    -- les corbeaux attendus par un porteur quittent l'essaim a leur heure ; ceux qui arrivent se posent
    for i = 1, n do
        local o = O[i]
        if o.tApproche and o.role == "essaim" and t >= o.tApproche then
            o.tApproche = nil
            local da, e, st = 1.1, o.porteur, o.st
            if IsValid(e) then
                local p = e:GetPos()
                local dx, dy, dz = p.x - o.x, p.y - o.y, p.z + 60 - o.z
                da = sqrt(dx * dx + dy * dy + dz * dz) / 330
            end
            if st and st.pose then da = max(da, st.pose - t) end
            Approche(o, t, min(max(da, 0.9), 2.0))
        elseif o.role == "porte" then
            local e, st = o.porteur, o.st
            if not IsValid(e) or not st then
                Rendre(o, t)
            elseif o.etat == "approche" and t >= o.ta + o.da then
                o.etat = "pose"
                st.lueur = t
                if not e:IsDormant() then
                    Plumes(Epaule(e, st.cote), 5, 3, 0.3, 12)
                    Jouer(S, e, Son(cfg.son_pose, "npc/crow/hop2.wav"), 62, random(95, 108), 0.35, 0.7)
                end
            elseif o.etat == "envol" and t >= st.envol then
                Approche(o, t, 0.8)
            end
        end
    end
    -- trop loin pour etre vu : l'essaim ne vole plus (les poses restent)
    if S.vole == false then return end
    local R = Num(cfg.couronne_rayon, 240)
    local r0 = R * 0.45   -- nuage serre au-dessus du groupe (19/12 : a 0,6 l'essaim s'etalait sur toute l'image)
    local g = S.graine
    -- l'ancre derive lentement au-dessus du lanceur, sur un axe tire au hasard a chaque lancer
    local wx, wy = 80 * sin(0.21 * t + g), 60 * cos(0.17 * t + g * 1.3)
    local ax = c.x + wx * S.axc - wy * S.axs
    local ay = c.y + wx * S.axs + wy * S.axc
    local az = c.z + Num(cfg.couronne_haut, 280) + 35 * sin(0.29 * t + g * 0.7)
    local libres, auSol = 0, 0
    for i = 1, n do
        local o = O[i]
        local role = o.role
        if t < o.naissance or role == "porte" or role == "mort" then
            -- pas encore sorti, pose, ou parti
        elseif role == "essaim" then
            local fx, fy, fz = 0, 0, 0
            local enSortie = t < o.sortie
            local cx, cy, cz, mx, my, mz, nv = 0, 0, 0, 0, 0, 0, 0
            for j = 1, n do
                local q = O[j]
                if j ~= i and q.role == "essaim" and t >= q.naissance and t >= q.sortie then
                    local dx, dy, dz = o.x - q.x, o.y - q.y, o.z - q.z
                    local d2 = dx * dx + dy * dy + dz * dz
                    if d2 < R_VOIS2 then
                        nv = nv + 1
                        cx, cy, cz = cx + q.x, cy + q.y, cz + q.z
                        mx, my, mz = mx + q.vx, my + q.vy, mz + q.vz
                        if d2 < R_SEP2 then
                            -- separation : de plus en plus forte en s'approchant
                            local d = sqrt(max(d2, 1))
                            local k = 260 * (R_SEP / d - 1) / d
                            fx, fy, fz = fx + dx * k, fy + dy * k, fz + dz * k * 0.5
                        end
                    end
                end
            end
            if enSortie then
                -- grand passage : il file vers son point, a 15-25 m, sans laisse ni essaim
                local dx, dy, dz = o.sx - o.x, o.sy - o.y, o.sz - o.z
                local d = sqrt(dx * dx + dy * dy + dz * dz) + 1
                fx = fx + (dx / d * 340 - o.vx) * 1.6
                fy = fy + (dy / d * 340 - o.vy) * 1.6
                fz = fz + (dz / d * 340 - o.vz) * 1.2
                if d < 120 then o.sortie = t end
            else
                if nv > 0 then
                    -- cohesion et alignement sur les voisins (faibles en hauteur : chacun garde son etage)
                    fx = fx + (cx / nv - o.x) * 1.0 + (mx / nv - o.vx) * 1.1
                    fy = fy + (cy / nv - o.y) * 1.0 + (my / nv - o.vy) * 1.1
                    fz = fz + (cz / nv - o.z) * 0.15 + (mz / nv - o.vz) * 0.5
                end
                -- laisse souple : au-dela de r0, il revient vers l'ancre
                local lx, ly = ax - o.x, ay - o.y
                local dh = sqrt(lx * lx + ly * ly)
                if dh > r0 then
                    local k = (dh - r0) / dh * 3.2
                    fx, fy = fx + lx * k, fy + ly * k
                end
                -- son etage, sur 5-6 m d'epaisseur, qui monte et redescend lentement ; ressort mou et amorti : il monte
                -- en battant des ailes, redescend en planant
                local cible = az + o.h + 60 * sin(0.35 * t + o.g * 1.9)
                fz = fz + (cible - o.z) * 0.8 - o.vz * 1.3
                libres = libres + 1
            end
            -- sa derive propre, d'axe et d'ampleur a lui (jamais deux corbeaux sur la meme courbe)
            local h = o.g
            local s1, s2 = sin(0.63 * t + h), cos(0.57 * t + h * 1.7)
            fx = fx + o.amp * (s1 * o.dc - s2 * o.ds)
            fy = fy + o.amp * (s1 * o.ds + s2 * o.dc)
            fz = fz + 70 * sin(0.91 * t + h * 2.3)
            -- sa vitesse de croisiere a lui : sans elle, l'alignement ralentit tout l'essaim jusqu'au minimum, et tous
            -- battent des ailes ensemble (banc hors jeu du 19/12)
            local sp = sqrt(o.vx * o.vx + o.vy * o.vy + o.vz * o.vz) + 0.01
            local kv = (o.vp - sp) / sp * 1.6
            fx, fy = fx + o.vx * kv, fy + o.vy * kv
            -- jamais au ras du sol, jamais plus haut que 12 m : au-dessus, l'essaim se defaisait en points isoles dans le
            -- ciel (banc du 19/12)
            if o.z < S.sol + 140 then fz = fz + (S.sol + 140 - o.z) * 5 end
            if o.z > S.sol + PLAFOND then fz = fz - (o.z - S.sol - PLAFOND) * 4 - max(o.vz, 0) * 1.5 end
            o.vx, o.vy, o.vz = o.vx + fx * dt, o.vy + fy * dt, o.vz + fz * dt
            Allure(o, dt, t, VIT_MIN, enSortie and 360 or VIT_MAX)
        elseif role == "rase" then
            local p, u = o.rp, t - o.rt
            if u < 0 then
                -- pas encore son heure : il file droit
                o.x, o.y, o.z = o.x + o.vx * dt, o.y + o.vy * dt, o.z + o.vz * dt
            elseif u < o.rd1 then
                local u1 = u / o.rd1
                Courbe(o, u1, p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10], p[11], p[12], o.rd1)
                local bat = u1 >= p[22] and u1 < p[22] + p[23]
                if bat and not o.bat then o.cyc = 0 end
                o.bat = bat
            elseif u < o.rd1 + o.rd2 then
                local u2 = (u - o.rd1) / o.rd2
                Courbe(o, u2, p[10], p[11], p[12], p[13], p[14], p[15], p[16], p[17], p[18], p[19], p[20], p[21], o.rd2)
                if not o.passe then
                    -- au passage, une plume tombe
                    o.passe, o.bat = true, false
                    V_PLUME:SetUnpacked(o.x, o.y, o.z)
                    Plumes(V_PLUME, 1, 2, 0.1, 0)
                end
                -- il se remet a battre des ailes pour remonter, a son moment
                if not o.bat and u2 >= p[24] then o.bat, o.cyc = true, 0 end
            else
                o.role, o.tb = "essaim", t + Rand(0.6, 1.2)
            end
            Cap(o, dt)
            o.cyc = o.cyc + dt * (o.bat and o.fb * 1.35 or 0.25)
        elseif role == "sol" then
            if o.etat == "approche" then
                local u = (t - o.ta) / o.da
                if u >= 1 then
                    o.etat, o.repart = "pose", t + Rand(2.5, 5)
                    o.x, o.y, o.z, o.vz = o.gx, o.gy, o.gz, 0
                else
                    local dx, dy = o.gx - o.ax, o.gy - o.ay
                    local dh = sqrt(dx * dx + dy * dy) + 1
                    Courbe(o, u, o.ax, o.ay, o.az, o.bx, o.by, o.bz, o.gx - dx / dh * 45, o.gy - dy / dh * 45, o.gz + 110,
                        o.gx, o.gy, o.gz, o.da)
                    Cap(o, dt)
                    o.cyc = o.cyc + dt * o.fb
                end
            else
                local dx, dy = o.x - c.x, o.y - c.y
                if t >= o.repart or S.dispersion or dx * dx + dy * dy > 700 * 700 then
                    Rendre(o, t, 1)
                else
                    auSol = auSol + 1
                end
            end
        elseif role == "loin" then
            if t >= o.mort then
                o.role = "mort"
            else
                o.vx = o.vx + 70 * sin(0.8 * t + o.g) * dt
                o.vy = o.vy + 70 * cos(0.7 * t + o.g) * dt
                o.vz = o.vz + (30 - o.vz) * min(dt * 2, 1)
                Allure(o, dt, t, 260, 380)
            end
        elseif role == "fuite" then
            o.vx, o.vy, o.vz = o.vx + o.fx * dt, o.vy + o.fy * dt, o.vz + 150 * dt
            Allure(o, dt, t, 260, 520)
        end
    end
    if S.dispersion or not vivant then return end
    -- toutes les 4,5 a 7 s, un ou deux corbeaux partent en passage a 10-14 m, puis reviennent
    if t >= S.prochaineSortie then
        S.prochaineSortie = t + Rand(4.5, 7)
        for _ = 1, random(1, 2) do
            local o = Libre(O, n, t)
            if o and libres > 6 then
                local a, d = Rand(0, TOUR), Rand(400, 560)
                o.sx, o.sy, o.sz = c.x + cos(a) * d, c.y + sin(a) * d, min(az + Rand(-80, 120), S.sol + PLAFOND - 40)
                o.sortie = t + Rand(2.2, 3.2)
                libres = libres - 1
            end
        end
    end
    -- de temps en temps, un corbeau se pose au sol a quelques metres, guette ou picore, puis repart
    if t >= S.prochainSol then
        S.prochainSol = t + Rand(4, 7)
        local o = auSol < SOL_MAX and Libre(O, n, t)
        if o then
            local x, y, z = PointDeSol(ply, S)
            if x then AuSol(o, t, x, y, z) end
        end
    end
    -- une fois par lancer, le rase-mottes ; son froissement d'ailes arrive avec eux
    if S.rase and t >= S.rase then
        S.rase = nil
        Rase(ply, S, t)
    end
    if S.sonRase and t >= S.sonRase then
        S.sonRase = nil
        Jouer(S, ply, Son(cfg.son_rase, cfg.son_jaillir), 78, 100, 0.85, 1.8)
    end
    -- une plume tombe de l'essaim de temps en temps
    if n > 0 and t >= (S.prochainePlume or 0) then
        S.prochainePlume = t + Rand(1.4, 3.0)
        local o = O[random(n)]
        if o.role == "essaim" and t >= o.naissance then
            V_PLUME:SetUnpacked(o.x, o.y, o.z)
            Plumes(V_PLUME, 1, 2, 0.15, 0)
        end
    end
end

-- ── reception ───────────────────────────────────────────────────────────────────────────────────────────────────

net.Receive(C.NET, function()
    local phase = net.ReadUInt(C.BITS)
    local ply = net.ReadEntity()
    if phase == C.DEBUT then
        local t0, duree, lvl = net.ReadFloat(), net.ReadFloat(), net.ReadUInt(4)
        if not IsValid(ply) then return end
        local cfg = C.Config(lvl) or {}
        if C.etats[ply] then Fermer(ply, C.etats[ply]) end
        local now = CurTime()
        local axe = Rand(0, TOUR)
        local S = { t0 = t0, fin = t0 + duree, cfg = cfg, porteurs = {}, oiseaux = {}, centre = ply:GetPos(), sons = {},
            prochainCri = t0 + math.Rand(CRI_MIN, CRI_MAX), graine = ply:EntIndex(), prochainePlume = now + 2,
            sol = ply:GetPos().z, axc = cos(axe), axs = sin(axe), rase = now + Rand(2.6, 3.0),
            prochaineSortie = now + Rand(5, 7), prochainSol = now + Rand(5.5, 7.5) }
        C.etats[ply] = S
        -- la gerbe : une bouffee de plumes noires masque le lanceur, un corbeau toutes les 22 ms jaillit de son dos vers
        -- l'arriere et le haut ; les surnumeraires filent au loin
        local o, f = ply:GetPos(), ply:GetForward()
        local dx, dy, dz = o.x - f.x * 14, o.y - f.y * 14, o.z + 52
        local nC = max(math.floor(Num(cfg.couronne_n, 16)), 1)
        local nT = max(math.floor(Num(cfg.montee_n, 30)), nC)
        local arriere = atan2(-f.y, -f.x)
        for k = 1, nT do
            local a, v = arriere + Rand(-1.2, 1.2), Rand(200, 300)
            local ob = Oiseau(S, dx + Rand(-8, 8), dy + Rand(-8, 8), dz + Rand(-6, 6), cos(a) * v, sin(a) * v, Rand(170, 250),
                k <= nC and "essaim" or "loin", now + k * 0.022)
            if k > nC then
                local b = Rand(0, TOUR)
                ob.vx, ob.vy, ob.mort = cos(b) * 300, sin(b) * 300, now + Rand(7, 8.5)
            end
        end
        local gerbe = Vector(dx, dy, dz)
        Plumes(gerbe, 60, 20, 0.04, 70)
        Bouffee(gerbe, 8)
        Jouer(S, ply, Son(cfg.son_gerbe, cfg.son_jaillir), 80, 100, 0.95, 1.6)
        Jouer(S, ply, Son(cfg.son_cris, cfg.son_croasse), 76, 96, 0.7, 2.3, true)
    elseif phase == C.POSE then
        local e, quand = net.ReadEntity(), net.ReadFloat()
        local S = C.etats[ply]
        if not S or not IsValid(e) then return end
        local cote = e == ply and -1 or (e:EntIndex() % 2 == 0 and 1 or -1)
        local ancien = S.porteurs[e]
        local st = { pose = quand, envol = 0, cote = cote, flap = 0, sonSoin = 0 }
        S.porteurs[e] = st
        local now = CurTime()
        local o = ancien and ancien.oiseau
        if o and o.porteur == e then
            o.st = st   -- deja le sien : il reste
        else
            -- le corbeau de l'essaim le plus proche descend ; essaim vide : un corbeau arrive de haut
            local p = e:GetPos()
            local meilleur = math.huge
            o = nil
            for _, q in ipairs(S.oiseaux) do
                if q.role == "essaim" and not q.reserve and now >= q.sortie then
                    local qx, qy, qz = q.x - p.x, q.y - p.y, q.z - p.z
                    local d2 = qx * qx + qy * qy + qz * qz
                    if d2 < meilleur then o, meilleur = q, d2 end
                end
            end
            if not o then
                o = Oiseau(S, p.x + Rand(-220, 220), p.y + Rand(-220, 220), p.z + Num(S.cfg.couronne_haut, 280) + 80, 0, 0, -60,
                    "essaim", now)
            end
            o.reserve, o.porteur, o.st = true, e, st
            -- il vole d'abord un peu avec l'essaim, puis s'en detache
            o.tApproche = max(now, o.naissance + 0.7)
        end
        st.oiseau = o
    elseif phase == C.ENVOL then
        local e, jusqua = net.ReadEntity(), net.ReadFloat()
        local S = C.etats[ply]
        local st = S and IsValid(e) and S.porteurs[e]
        if st then
            st.envol = jusqua
            local o, now = st.oiseau, CurTime()
            if o and o.role == "porte" and o.porteur == e then o.etat, o.te, o.decolle = "envol", now, now end
            local p = Epaule(e, st.cote)
            Plumes(p, 8, 4, 0.1, 30)
            Jouer(S, e, Son(S.cfg.son_ailes, S.cfg.son_jaillir), 70, random(96, 106), 0.6, 0.9)
        end
    elseif phase == C.DEPART then
        local e = net.ReadEntity()
        net.ReadString()
        local S = C.etats[ply]
        local st = S and IsValid(e) and S.porteurs[e]
        if st then
            S.porteurs[e] = nil
            local o = st.oiseau
            if o and o.porteur == e then
                if o.role == "porte" then
                    Rendre(o, CurTime())
                    Jouer(S, e, Son(S.cfg.son_ailes, S.cfg.son_jaillir), 66, random(100, 110), 0.4, 0.8)
                else
                    o.reserve, o.porteur, o.st, o.tApproche = nil, nil, nil, nil
                end
            end
        end
    elseif phase == C.SOIN then
        local n = net.ReadUInt(4)
        local S = C.etats[ply]
        local now = CurTime()
        for _ = 1, n do
            local e = net.ReadEntity()
            local st = S and IsValid(e) and S.porteurs[e]
            local o = st and st.oiseau
            if o and o.role == "porte" and o.porteur == e and o.etat == "pose" and not e:IsDormant() then
                -- une plume ou deux tombent du corbeau pose, 2-3 points de lumiere chaude entrent dans le corps,
                -- un frisson d'ailes de temps en temps : le soin se sent sans onde ni neon
                if random() < 0.3 then st.flap = now + 0.3 end
                V_PLUME:SetUnpacked(o.x, o.y, o.z + 4)
                Plumes(V_PLUME, random() < 0.6 and 1 or 2, 2, 0.5, 4)
                for _ = 1, random(2, 3) do Mote(e, o.x, o.y, o.z, now) end
                if now >= st.sonSoin then
                    st.sonSoin = now + 3
                    Jouer(S, e, Son(S.cfg.son_soin), 60, random(97, 103), 0.32, 0.9)
                end
            end
        end
    elseif phase == C.FIN then
        net.ReadString()
        local S = C.etats[ply]
        if not S then return end
        local now = CurTime()
        S.dispersion = now
        S.reponse, S.rase, S.sonRase = nil, nil, nil
        -- tout l'essaim s'egaille vers le haut et le large ; les corbeaux poses (epaule, sol) decollent
        local c = S.centre
        for _, o in ipairs(S.oiseaux) do
            if now < o.naissance or o.role == "mort" then
                o.role = "mort"
            elseif o.role ~= "loin" then
                local a = atan2(o.y - c.y, o.x - c.x) + Rand(-0.5, 0.5)
                o.fx, o.fy = cos(a) * 170, sin(a) * 170
                if o.role == "porte" or o.role == "sol" then
                    o.decolle = now
                    o.vx, o.vy, o.vz = cos(a) * 120, sin(a) * 120, 240
                    V_PLUME:SetUnpacked(o.x, o.y, o.z)
                    Plumes(V_PLUME, 4, 3, 0.2, 20)
                end
                o.role, o.etat, o.reserve, o.porteur, o.st, o.tApproche = "fuite", false, nil, nil, nil, nil
                o.bat, o.attente, o.tb = true, false, now + Rand(1.2, 2)
            end
        end
        -- les cris se taisent ; l'envol de tout l'essaim, fini avant la fin de la dispersion
        Taire(S, 0.25)
        Jouer(S, ply, Son(S.cfg.son_dispersion, S.cfg.son_jaillir), 80, 100, 0.9, min(2.0, max(Num(S.cfg.t_dispersion, 2), 0.1)))
    end
end)

-- ── rendu ───────────────────────────────────────────────────────────────────────────────────────────────────────

local function DessinerEtat(ply, S, t, vue, devant)
    local cfg = S.cfg
    local taille = Num(cfg.corbeau_taille, 1)
    local c = S.centre
    local d = vue:Distance(c)
    local enVol = d <= Num(cfg.lod_loin, 2400)
    S.vole = enVol
    local avant = (c.x - vue.x) * devant.x + (c.y - vue.y) * devant.y + (c.z - vue.z) * devant.z
    -- tout l'essaim loin derriere la camera (sorties comprises) ; sinon chaque corbeau est trie seul
    local derriere = avant < -(Num(cfg.couronne_rayon, 240) + 1100)
    local proche = d <= Num(cfg.lod_proche, 1000)
    local nVol = proche and math.huge or max(math.floor(Num(cfg.lod_n, 6)), 1)
    local vol, plane, pose, picore = Modele("vol", cfg), Modele("plane", cfg), Modele("pose", cfg), Modele("picore", cfg)
    local atterrit, decolle = Modele("atterrit", cfg), Modele("decolle", cfg)

    -- la dispersion s'efface en fondu (seconde moitie)
    local fondu = 1
    if S.dispersion then
        local disp = max(Num(cfg.t_dispersion, 2), 0.1)
        fondu = 1 - Doux((t - S.dispersion - disp * 0.4) / (disp * 0.6))
        render.SetBlend(fondu)
    end

    -- l'essaim en vol, au sol, en rase-mottes (et les surnumeraires, de pres seulement)
    local O = S.oiseaux
    if enVol and not derriere then
        local n = 0
        for i = 1, #O do
            local o = O[i]
            local role = o.role
            if t >= o.naissance and role ~= "porte" and role ~= "mort" and (role ~= "loin" or proche) and (role == "loin" or n < nVol)
                and (o.x - vue.x) * devant.x + (o.y - vue.y) * devant.y + (o.z - vue.z) * devant.z > -120 then
                if role ~= "loin" then n = n + 1 else
                    -- les surnumeraires s'effacent AU LOIN seulement (16 a 26 m de la vue, quelques pixels) : de pres,
                    -- un corbeau a demi transparent se lisait bleu ciel (supervision 19/12)
                    local ex, ey, ez = o.x - vue.x, o.y - vue.y, o.z - vue.z
                    local dl = sqrt(ex * ex + ey * ey + ez * ez)
                    render.SetBlend(fondu * (1 - Doux((dl - 1600) / 1000)) * (1 - Doux(t - o.mort + 1)))
                end
                if role == "sol" then
                    if o.etat == "pose" then
                        -- au sol : il guette, ou picore par moments
                        local mange = sin(0.5 * t + o.g) > 0.1
                        Dessiner(mange and picore or pose, o.x, o.y, o.z, o.vx, o.vy, 0, 0, taille, t * (mange and 0.6 or 0.35) + o.g)
                    else
                        local u = (t - o.ta) / o.da
                        if u < 0.68 then
                            Dessiner(u < 0.35 and vol or plane, o.x, o.y, o.z, o.vx, o.vy, o.vz, o.roulis, taille, o.cyc)
                        else
                            Dessiner(atterrit, o.x, o.y, o.z, o.vx, o.vy, 0, 0, taille, min((u - 0.68) / 0.32, 1) * 0.98)
                        end
                    end
                else
                    local u = (t - o.decolle) / T_DECOLLE
                    if u >= 0 and u < 1 then
                        Dessiner(decolle, o.x, o.y, o.z, o.vx, o.vy, o.vz, o.roulis, taille, u * 0.98)
                    elseif o.bat then
                        Dessiner(vol, o.x, o.y, o.z, o.vx, o.vy, o.vz, o.roulis, taille, o.cyc)
                    else
                        Dessiner(plane, o.x, o.y, o.z, o.vx, o.vy, o.vz, o.roulis, taille, o.cyc)
                    end
                end
                if role == "loin" then render.SetBlend(fondu) end
            end
        end
    end
    -- leurs ombres au sol, de pres seulement
    if enVol and proche then
        render.SetMaterial(MAT_DOUX)
        local sol = S.sol
        for i = 1, #O do
            local o = O[i]
            local role = o.role
            if t >= o.naissance and (role == "essaim" or role == "rase" or role == "fuite" or (role == "sol" and o.etat ~= "pose")) then
                local dx, dy = o.x - c.x, o.y - c.y
                if dx * dx + dy * dy < 700 * 700 then Ombre(o, sol, taille, fondu) end
            end
        end
    end

    -- les corbeaux des porteurs (poses : dessines a toute distance de rendu)
    local lp = LocalPlayer()
    for e, st in pairs(S.porteurs) do
        local o = st.oiseau
        if o and o.role == "porte" and o.porteur == e and IsValid(e) and not e:IsDormant() and e:Alive()
            and not (e == lp and not e:ShouldDrawLocalPlayer()) then
            local p, y = Epaule(e, st.cote, V_EPAULE)
            local ry = y * pi / 180
            local fx, fy = cos(ry), sin(ry)
            if o.etat == "pose" then
                local tourne = ry + st.cote * 0.35
                local vx, vy = cos(tourne), sin(tourne)
                o.x, o.y, o.z, o.vx, o.vy, o.vz, o.cap = p.x, p.y, p.z, vx, vy, 0, y
                if t < st.flap then
                    Dessiner(vol, p.x, p.y, p.z, vx, vy, 0, 0, taille, t * 2.8)
                else
                    -- il guette (Idle01), ou picore par moments (Eat_A)
                    local mange = sin(0.45 * t + o.g) > 0.45
                    Dessiner(mange and picore or pose, p.x, p.y, p.z, vx, vy, 0, 0, taille, t * (mange and 0.6 or 0.35) + o.g)
                end
                -- lueur douce a l'atterrissage, puis plus rien
                local age = t - (st.lueur or -10)
                if age < 0.9 then
                    local cs = cfg.couleur_soin
                    if istable(cs) then LUEUR_COL.r, LUEUR_COL.g, LUEUR_COL.b = cs[1] or 214, cs[2] or 236, cs[3] or 208 end
                    LUEUR_COL.a = 70 * Doux(age / 0.12) * (1 - Doux(age / 0.9)) * fondu
                    V_LUEUR:SetUnpacked(p.x, p.y, p.z + 3)
                    local r = 22 + 20 * Doux(age / 0.9)
                    render.SetMaterial(MAT_DOUX)
                    render.DrawSprite(V_LUEUR, r, r, LUEUR_COL)
                end
            elseif enVol and o.etat == "approche" then
                -- courbe : d'ou il etait (avec son elan) -> au-dessus et en arriere de l'epaule -> l'epaule
                local u = (t - o.ta) / o.da
                if u > 1 then u = 1 elseif u < 0 then u = 0 end
                Courbe(o, u, o.ax, o.ay, o.az, o.bx, o.by, o.bz, p.x - fx * 55, p.y - fy * 55, p.z + 120, p.x, p.y, p.z, o.da)
                if u < 0.68 then
                    Dessiner(u < 0.35 and vol or plane, o.x, o.y, o.z, o.vx, o.vy, o.vz, 0, taille, t * o.fb)
                else
                    -- il freine ailes ouvertes, le corps redresse, et se pose
                    Dessiner(atterrit, o.x, o.y, o.z, o.vx, o.vy, 0, 0, taille, (u - 0.68) / 0.32 * 0.98)
                end
            elseif enVol and o.etat == "envol" then
                -- il decolle de l'epaule et voltige au-dessus du porteur
                local te = t - o.te
                local k = Doux(te / 0.5)
                local g = o.g
                local hx = -fx * 20 + 40 * sin(1.9 * t + g) + 15 * sin(3.7 * t)
                local hy = -fy * 20 + 40 * cos(1.6 * t + g * 1.3) + 15 * cos(3.1 * t)
                local hz = 70 + 14 * sin(2.3 * t + g)
                local x, yy, z = p.x + hx * k, p.y + hy * k, p.z + hz * k
                local vx = 76 * cos(1.9 * t + g) + 55.5 * cos(3.7 * t)
                local vy = -64 * sin(1.6 * t + g * 1.3) - 46.5 * sin(3.1 * t)
                local vz = 32 * cos(2.3 * t + g) + (te < 0.5 and 140 * (1 - te / 0.5) or 0)
                o.x, o.y, o.z, o.vx, o.vy, o.vz = x, yy, z, vx, vy, vz
                local u = te / T_DECOLLE
                if u < 1 then
                    Dessiner(decolle, x, yy, z, vx, vy, vz, 0, taille, u * 0.98)
                else
                    Dessiner(vol, x, yy, z, vx, vy, vz, 0, taille, t * 2.4)
                end
            end
        end
    end
    if S.dispersion then render.SetBlend(1) end
end

-- ciel seul = vue normale en ULTRA sans ciel 3D : ne pas s'y arreter (scripts/verif_dessin_ciel.py, f7099d671)
hook.Add("PostDrawOpaqueRenderables", "ArkCornix", function(profondeur, ciel, ciel3d)
    if profondeur or ciel3d or (ciel and render.GetRenderTarget()) or next(C.etats) == nil then return end
    local t = CurTime()
    local vue, devant = EyePos(), EyeVector()
    for ply, S in pairs(C.etats) do
        if Fini(S, t) then
            Fermer(ply, S)
        else
            local ok, err = pcall(DessinerEtat, ply, S, t, vue, devant)
            if not ok then
                render.SetBlend(1)
                Fermer(ply, S)
                ErrorNoHalt("[Cornix] " .. tostring(err) .. "\n")
            end
        end
    end
    DessinerMotes(t, LocalPlayer())
end)

-- simulation et sons, hors du dessin : une fois par image, et ils s'arretent a l'heure meme quand rien n'est dessine
-- (nom du crochet garde : un rechargement remplace l'ancien)
hook.Add("Think", "ArkCornix_Sons", function()
    if next(C.etats) == nil then return end
    local t = CurTime()
    for ply, S in pairs(C.etats) do
        if Fini(S, t) then
            Fermer(ply, S)
        else
            Cris(ply, S, t, Entretenir(S, t))
            local ok, err = pcall(Simuler, ply, S, t)
            if not ok then
                Fermer(ply, S)
                ErrorNoHalt("[Cornix] " .. tostring(err) .. "\n")
            end
        end
    end
end)

-- un joueur qui quitte : plus de rendu orphelin ni de son. Pas a une micro-coupure du client (fullUpdate) : le lanceur est
-- encore la, et sans ce test l'essaim disparaissait pour le reste du lancer (fiche gmod-client-entityremoved-passe-aussi-a-chaque-micro-coupure).
hook.Add("EntityRemoved", "ArkCornix_Retire", function(e, fullUpdate)
    if fullUpdate or next(C.etats) == nil then return end
    local S = C.etats[e]
    if S then Fermer(e, S) end
    -- un porteur qui disparait emporte ses sons (battement de son envol)
    for _, S2 in pairs(C.etats) do Taire(S2, 0, e) end
end)

