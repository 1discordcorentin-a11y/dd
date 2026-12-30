-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/ark_ermite/techniques/snakestrike.lua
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

local E = ARK_ERMITE
local C = "snakestrike"
local PCF = "arkaia_ermite_snakestrike"

local FX = { muzzle = PCF .. "_muzzle", touche = PCF .. "_touche", touche_finale = PCF .. "_touche_finale" }

local S = { apparition = "snakestrike_appear.wav", final = "coup_final.wav" }
local COUPS = { "coup_1.wav", "coup_2.wav", "coup_3.wav", "coup_4.wav", "coup_5.wav" }
local MODELES = {
    l = "models/slayn/arkaia/arkaia_ermite_01/snakestrike/bras_l.mdl",
    r = "models/slayn/arkaia/arkaia_ermite_01/snakestrike/bras_r.mdl",
}
local NW_T0 = "ArkErm_SnakeT0"
-- CIBLE VERROUILLEE AU LANCER (report du 02/11/2026) : la cible etait cherchee 0,5 s apres
-- l'appui, dans un cone de 12 degres, et la frappe partait la ou elle ETAIT : un joueur rapide
-- sortait du cone, et en l'air le visuel (qui suit la camera image par image) frappait ce que le
-- serveur n'avait pas retenu. La cible est prise a l'appui, suivie jusqu'a la frappe, et le
-- client vise la meme (NW2, une fois par lancer).
local NW_CIBLE = "ArkErm_SnakeCible"
local PORTEE = 788          -- longueur des serpents tendus (EXTENSION[26]) : ce que l'on voit
local VITESSE = 1.2
local DUREE = 1.5333 / VITESSE

local MAINTIEN, IMG_PIC = 0.15, 30

local DUREE_BRAS = DUREE

local EXTENSION = { [18] = 124, [19] = 236, [20] = 331, [21] = 432, [22] = 532, [23] = 624, [24] = 702, [25] = 759, [26] = 788 }
local function InstantPointe(dist)
    local prec_i, prec_l = 17, 0
    for i = 18, 26 do
        local l = EXTENSION[i]
        if l >= dist then return (prec_i + (dist - prec_l) / math.max(1, l - prec_l)) / (30 * VITESSE) end
        prec_i, prec_l = i, l
    end
    return 26 / (30 * VITESSE)
end

local SERPENTS = true
local MODELE_SERPENT = "models/slayn/arkaia/arkaia_ermite_01/multiplesnake/serpents.mdl"
if SERVER then
    AddCSLuaFile("ark_ermite/donnees/snakestrike_bras_l.lua")
    AddCSLuaFile("ark_ermite/donnees/snakestrike_bras_r.lua")
    AddCSLuaFile("ark_ermite/donnees/multiplesnake_serpents.lua")
else
    include("ark_ermite/donnees/snakestrike_bras_l.lua")
    include("ark_ermite/donnees/snakestrike_bras_r.lua")
    include("ark_ermite/donnees/multiplesnake_serpents.lua")
end

local sons = { S.apparition, S.final }
for _, s in ipairs(COUPS) do sons[#sons + 1] = s end

local function DirectionBras(ply)
    local a = ply:EyeAngles()
    return Angle(math.Clamp(a.p, -80, 80), a.y, 0):Forward()
end

local VISEE_CONE = math.cos(math.rad(12))
local VERROU_CONE = math.cos(math.rad(20))
local Z_TORSE = Vector(0, 0, 10)
local function CibleVisee(ply, portee, cone, filtre)
    local src, dir = ply:GetShootPos(), DirectionBras(ply)
    local best, bd = nil, cone or VISEE_CONE
    for _, e in ipairs(ents.FindInSphere(src, portee)) do
        if e ~= ply and IsValid(e) and ((e:IsPlayer() and e:Alive()) or ((e:IsNPC() or e:IsNextBot()) and e:Health() > 0))
           and (not filtre or filtre(e)) then
            local v = e:WorldSpaceCenter() + Z_TORSE - src
            local l = v:Length()
            if l > 1 then
                local d = v:Dot(dir) / l
                if d > bd then best, bd = e, d end
            end
        end
    end
    return best
end

-- les serpents epargnent l'escouade du lanceur (verrou et frappe)
local function Allie(ply, e)
    local find = ARK_FindPlayerSquad
    if not find or not e:IsPlayer() then return false end
    local a, b = find(e), find(ply)
    return a and b and a == b or false
end

-- verrou : ni un invisible (mode staff compris), ni un joueur a terre, ni un allie
local function Verrouillable(ply, e)
    if not e:IsPlayer() then return true end
    if e:GetNWBool("Ark_KO", false) then return false end
    if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(e) then return false end
    return not Allie(ply, e)
end

-- la cible verrouillee est-elle encore atteignable depuis `depart` ?
local function Suivable(e, depart, portee)
    if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then return false end
    local centre = e:WorldSpaceCenter() + Z_TORSE
    if centre:DistToSqr(depart) > portee * portee then return false end
    return not util.TraceLine({ start = depart, endpos = centre, mask = MASK_SOLID_BRUSHONLY }).Hit
end

E.Definir(C, {
    nom = "Bras serpentins",
    pcf = PCF,
    systemes = { FX.muzzle, FX.touche, FX.touche_finale },
    sons = sons,
    modeles = { MODELES.l, MODELES.r, MODELE_SERPENT },
    gel = true,
    duree_max = 3,
    commun = {

        t_envol = 0.208 / VITESSE, t_gravite = 1.133 / VITESSE,
        envol_vz = 200 * 0.525, envol_freinage = 150 * 0.525,
        t_son = 0.588 / VITESSE, t_touche = 0.602 / VITESSE, t_muzzle = 0.609 / VITESSE,
        t_libre = 1.154 / VITESSE,
        muzzle_avant = 120 * 0.525, muzzle_haut = 110 * 0.525,
        muzzle_boucle = 0.1, localisateur_vitesse = 2000 * 0.525,
        -- portee = longueur visible des serpents (735 avant) ; tube de frappe elargi a la
        -- largeur du faisceau (26 + 16 avant), hauteur d'un corps entier
        portee = PORTEE, rayon = 45,
        rayon_cible = 24, tolerance_z = 40,
        verrou_marge = 60,
        degats = 130, etourdissement = 0.5,
        recul = 0, haut = 0,
    },

    niveaux = {

        [1] = { chakra = 35, recharge = 25, degats = 100 },
        [2] = { chakra = 38, recharge = 23, degats = 110 },
        [3] = { chakra = 40, recharge = 22, degats = 120 },
        [4] = { chakra = 42, recharge = 20, degats = 130 },
        [5] = { chakra = 45, recharge = 18, degats = 140 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local enLAir = not ply:IsOnGround()
        ctx:Anim(enLAir and "arkaia_m_ni_def_ninjutsu_aerial_snakestrike" or "arkaia_m_ni_def_ninjutsu_snakestrike", false, VITESSE)
        ctx:Verrouiller(DUREE_BRAS)

        ply:SetNW2Float(NW_T0, CurTime())
        local filtre = function(e) return Verrouillable(ply, e) end
        ctx.filtre = filtre
        ctx.cible = CibleVisee(ply, cfg.portee + cfg.verrou_marge, VERROU_CONE, filtre)
        ply:SetNW2Entity(NW_CIBLE, ctx.cible or NULL)

        ctx:Apres(cfg.t_envol, function(c)
            local t0 = CurTime()
            c.vitesse = Vector(0, 0, cfg.envol_vz)
            c:Repeter(0.02, function(cc)
                if not cc.vitesse then return end
                cc.vitesse = Vector(0, 0, math.max(0, cfg.envol_vz - cfg.envol_freinage * (CurTime() - t0)))
            end)
        end)
        ctx:Apres(cfg.t_gravite, function(c) c.vitesse = nil end)

        ctx:Apres(cfg.t_son, function(c) c:Son(S.apparition) end)

        ctx:Apres(cfg.t_touche, function(c)
            local a = ply:EyeAngles()
            local depart = ply:GetShootPos() + Angle(0, a.y, 0):Right() * 8 - Vector(0, 0, 12)

            -- la cible verrouillee a l'appui, suivie la ou elle est MAINTENANT ; sinon ce qui est vise
            local cibleV = c.cible
            if not Suivable(cibleV, depart, cfg.portee + cfg.verrou_marge) then
                cibleV = CibleVisee(ply, cfg.portee + cfg.rayon + 40, nil, c.filtre)
                ply:SetNW2Entity(NW_CIBLE, cibleV or NULL)
            end
            local dir = cibleV and (cibleV:WorldSpaceCenter() + Z_TORSE - depart):GetNormalized() or DirectionBras(ply)
            for _, e in ipairs(c:Cibles(depart, cfg.portee + cfg.rayon + 40, function(e) return not Allie(ply, e) end)) do
                local centre = e:WorldSpaceCenter()
                local k = math.Clamp((centre - depart):Dot(dir), 0, cfg.portee)
                local proche = depart + dir * k

                local d = centre - proche
                local dz = math.max(0, math.abs(d.z) - cfg.tolerance_z)
                local dh = math.sqrt(d.x * d.x + d.y * d.y)
                -- la cible suivie est touchee d'office : le bras va jusqu'a elle
                if e == cibleV or math.sqrt(dh * dh + dz * dz) <= cfg.rayon + cfg.rayon_cible then
                    local delai = math.max(0, InstantPointe(k) - cfg.t_touche)
                    c:Apres(delai, function(c2)
                        if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then return end
                        if c2:Toucher(e, { degats = cfg.degats, cle = "bras", recul = cfg.recul, haut = cfg.haut, depuis = depart, reaction = "Spin",
                                           stun = cfg.etourdissement }) then
                            local mort = (e:IsPlayer() and not e:Alive()) or (not e:IsPlayer() and e:Health() <= 0)
                            local pt = proche + (centre - proche) * 0.5
                            c2:Fx(mort and FX.touche_finale or FX.touche, { pos = pt, ang = (-dir):Angle(), duree = 1.2, libre = true })
                            c2:Son(mort and S.final or COUPS[math.random(#COUPS)], e)
                        end
                    end)
                end
            end
            if E.DebugActif and E.DebugActif() then c:Journal("frappe depart=%s dir=%s portee %.0f", tostring(depart), tostring(dir), cfg.portee) end
        end)

        local yaw0, pos0
        for i = 0, 2 do
            ctx:Apres(cfg.t_muzzle + i * cfg.muzzle_boucle, function(c)
                if i == 0 then yaw0 = ply:EyeAngles().y pos0 = ply:GetPos() end
                local f = Angle(0, yaw0, 0):Forward()
                c:Fx(FX.muzzle, { pos = pos0 + f * (cfg.muzzle_avant + i * cfg.muzzle_boucle * cfg.localisateur_vitesse)
                                  + Vector(0, 0, cfg.muzzle_haut), ang = Angle(0, yaw0 + 90, 0), duree = 1.0, libre = true })
            end)
        end

        -- t_libre : le lanceur est degele ET la technique se detache (13/11/2026). Les frappes
        -- sont deja parties (au plus tard ~0,72 s), le retrait des bras finit seul ; une autre
        -- technique serpent peut partir.
        ctx:Apres(cfg.t_libre, function(c)
            c:Geler(false)
            c:Detacher()
        end)
        ctx:Apres(DUREE_BRAS, function(c) c:Fin("fin", true) end)
    end,

    Nettoyer = function(ctx)
        ctx.vitesse = nil
        if IsValid(ctx.ply) then ctx.ply:SetNW2Entity(NW_CIBLE, NULL) end
        if IsValid(ctx.ply) and ctx.ply:GetNW2Float(NW_T0, 0) > 0 and CurTime() - ctx.ply:GetNW2Float(NW_T0, 0) < DUREE_BRAS - 0.05 then
            ctx.ply:SetNW2Float(NW_T0, 0)
        end
    end,
})

if SERVER then return end

local COTES = { "l", "r" }
local memoVisee = setmetatable({}, { __mode = "k" })
local function CibleViseeImage(ply, portee)
    local m = memoVisee[ply]
    local fn = FrameNumber()
    if m and m.f == fn and m.p == portee then return m.c end
    local c = CibleVisee(ply, portee)
    if m then m.f, m.p, m.c = fn, portee, c else memoVisee[ply] = { f = fn, p = portee, c = c } end
    return c
end

local function PointVise(ply, portee, cibleSeule)
    -- la cible que le serveur a verrouillee d'abord : les serpents vont la ou ils frappent
    local verrou = ply:GetNW2Entity(NW_CIBLE)
    if IsValid(verrou) and not verrou:IsDormant() then return verrou:WorldSpaceCenter() + Z_TORSE end
    local cible = CibleViseeImage(ply, portee + 66)
    if IsValid(cible) then return cible:WorldSpaceCenter() + Z_TORSE end
    local src = ply:GetShootPos()
    local tr = util.TraceLine({ start = src, endpos = src + DirectionBras(ply) * portee, filter = ply, mask = MASK_SHOT })
    if cibleSeule then return tr.Hit and tr.HitPos or nil end
    return tr.HitPos
end

local DONNEES = E.SNAKESTRIKE_BRAS
local OS_COUDE = { l = "ValveBiped.Bip01_L_Forearm", r = "ValveBiped.Bip01_R_Forearm" }
local OS_EPAULE = { l = "ValveBiped.Bip01_L_UpperArm", r = "ValveBiped.Bip01_R_UpperArm" }
local cache = {}
local actifs = {}
E._SnakeStrikeActifs = actifs

local function Images(cote)

    local droit = SERPENTS and E._MSnake and E._MSnake.Donnees and E._MSnake.Donnees()
    local cle = SERPENTS and (droit and "serpent_droit" or "serpent") or cote
    if cache[cle] then return cache[cle] end
    local d
    if SERPENTS then
        d = E.MULTIPLESNAKE and E.MULTIPLESNAKE.serpents
    else
        d = DONNEES and DONNEES[cote]
    end
    if not d then return nil end

    local out = { os = d.os, ips = d.ips, vitesse = SERPENTS and VITESSE or d.vitesse, img = {}, droit = droit and true or nil }
    out.tetes = {}
    for j, n in ipairs(d.os) do if string.find(n, "^R_bone") then out.tetes[#out.tetes + 1] = j end end
    for i, ligne in ipairs(droit and {} or d.images) do
        if ligne == "" then
            out.img[i] = false
        else
            local t = {}
            for bloc in string.gmatch(ligne, "[^;]+") do
                local n = {}
                for v in string.gmatch(bloc, "%S+") do n[#n + 1] = tonumber(v) end
                t[#t + 1] = { Vector(n[1], n[2], n[3]), Angle(n[4], n[5], n[6]), n[7] }
            end
            out.img[i] = t
        end
    end
    if droit then for i, t in ipairs(droit.droit) do out.img[i] = t end end

    local imain, lmax = nil, 0
    out.mince = {}
    for j, n in ipairs(out.os) do
        if n == (SERPENTS and "R_bone" or string.upper(cote) .. "_bone") then imain = j end
        if not SERPENTS and (string.find(n, "_joint") or string.find(n, "_bone%d")) then out.mince[j] = true end
    end
    out.longueur = {}
    for i, im in ipairs(out.img) do
        if im and imain and im[imain][1]:Length() > lmax then lmax = im[imain][1]:Length() out.pointe = im[imain][1] end
        out.longueur[i] = (im and imain) and im[imain][1]:Length() or 0
    end
    cache[cle] = out
    return out
end
local EPAISSEUR = 0.45
local FAISCEAU_X, FAISCEAU_Z, FAISCEAU_EP, FAISCEAU_LAT, FAISCEAU_VERT = 0.15, 0.08, 0.45, 0.3, 0.4

local RETRACT_IMG, RETRACT_DUREE = 33, 0.2

local function ImageBras(data, dt)
    local ips = data.ips * data.vitesse
    local f = dt * ips
    if f <= IMG_PIC then return f, 0 end
    local t1 = IMG_PIC / ips + MAINTIEN
    if dt <= t1 then return IMG_PIC, 0 end
    local t2 = t1 + (RETRACT_IMG - IMG_PIC) / ips
    if dt <= t2 then return IMG_PIC + (dt - t1) * ips, 0 end
    local k = (dt - t2) / RETRACT_DUREE
    if k >= 1 then return nil end
    return RETRACT_IMG, k
end

local function ArkErmMasqueActif(ply) local m = ply.ArkErmBrasMasques return m and (m.l or m.r) end
local function Racine(ply, cote, pointe)

    local ib = ply:LookupBone(OS_COUDE[cote])

    if ib and ArkErmMasqueActif(ply) then ply:SetupBones() end
    local pos = ib and ply:GetBonePosition(ib) or ply:GetShootPos()
    local d = PointVise(ply, PORTEE) - pos
    d:Normalize()
    local r = d:Cross(Vector(0, 0, 1))
    if r:LengthSqr() < 1e-4 then r = Angle(0, ply:EyeAngles().y, 0):Right() end
    r:Normalize()

    local z = -r
    if SERPENTS then z = r end
    local x = (-d):Cross(z)
    local m = Matrix()
    m:SetForward(x)
    m:SetRight(d)
    m:SetUp(z)
    m:SetTranslation(pos)

    return m, pos, d
end

local function ConstruireOs(ent)
    local st = ent.ArkSnake
    if not st then return end
    st.pret = false
    if not st.racine then return end
    local data = st.data
    local f, kr = ImageBras(data, CurTime() - st.t0)
    if not f then return end
    local i0 = math.floor(f)
    local a, b = data.img[i0 + 1], data.img[i0 + 2]
    if not a then return end
    if not b then b = a end
    local k = f - i0
    local racine = st.racine
    local ey = st.echY or 1
    local su = 1
    if kr > 0 then

        local e = kr * kr
        ey = ey * math.max(0.01, 1 - e)
        su = Lerp(e, 1, 0.3)
    end

    if ey < 1 or su < 1 or SERPENTS then
        racine = racine * Matrix()

        racine:Scale(Vector(su * (SERPENTS and FAISCEAU_VERT or 1), ey, su * (SERPENTS and FAISCEAU_LAT or 1)))
    end
    st.pret = true
    for j, nomOs in ipairs(data.os) do
        local bi = st.idx[j]
        if bi then
            local pa, pb = a[j], b[j]
            local s = Lerp(k, pa[3], pb[3])
            local m = Matrix()
            local tr = LerpVector(k, pa[1], pb[1])
            if SERPENTS then tr.x = tr.x * FAISCEAU_X tr.z = tr.z * FAISCEAU_Z end
            m:SetTranslation(tr)
            m:SetAngles(LerpAngle(k, pa[2], pb[2]))
            s = math.max(s, 0.0001)
            local e = data.mince[j] and EPAISSEUR or (SERPENTS and FAISCEAU_EP or 1)

            if s < 0.999 or s > 1.001 or e < 1 then m:Scale(Vector(s * e, s * e, SERPENTS and s * e or s)) end
            ent:SetBoneMatrix(bi, racine * m)
        end
    end
end

local MOTIFS = { l = { "L_Forearm", "L_Hand", "L_Finger", "L_Ulna", "L_Wrist" },
                 r = { "R_Forearm", "R_Hand", "R_Finger", "R_Ulna", "R_Wrist" } }
local function OsMasques(ply, cote)
    ply.ArkErmOsMasques = ply.ArkErmOsMasques or {}
    if ply.ArkErmOsMasques[cote] and ply.ArkErmOsMasques[cote].mdl == ply:GetModel() then return ply.ArkErmOsMasques[cote] end
    local l = { mdl = ply:GetModel() }
    for b = 0, ply:GetBoneCount() - 1 do
        local n = ply:GetBoneName(b) or ""
        for _, m in ipairs(MOTIFS[cote]) do
            if string.find(n, m, 1, true) then l[#l + 1] = b break end
        end
    end
    ply.ArkErmOsMasques[cote] = l
    return l
end
local ECH0, ECH1 = Vector(0, 0, 0), Vector(1, 1, 1)

local CLAV = { l = "ValveBiped.Bip01_L_Forearm", r = "ValveBiped.Bip01_R_Forearm" }
local MZ = Matrix()
-- OS NON CALCULES (17/12/2026). Lire un os (points du Byakugan) ou tirer un rayon (cercle de la voix) sur un joueur
-- que le moteur n'a pas dessine, derriere un mur par exemple, relance un calcul partiel : les seuls os des zones de
-- frappe. Sur les autres, SetBoneMatrix affiche « Bone is unwriteable », meme sous pcall. GetBoneMatrix, lui, n'y
-- rend rien, sans erreur, et le moteur pose le meme masque pour la lecture et l'ecriture avant ce rappel. On n'ecrit
-- donc que les os lisibles ; les autres le seront au calcul complet, quand le joueur est dessine.
local function Ecrire(ply, b, m)
    if ply:GetBoneMatrix(b) then ply:SetBoneMatrix(b, m) end
end
-- Hors du rendu 3D (noms au-dessus des tetes, ESP du staff), le squelette est laisse tel quel (05/11/2026).
local RENDU3D = false
if CLIENT then
    hook.Add("PreDrawOpaqueRenderables", "ArkErmSerpent_Rendu3D", function() RENDU3D = true end)
    hook.Add("PostDrawTranslucentRenderables", "ArkErmSerpent_Rendu3D", function() RENDU3D = false end)
end
local function Effondrer(ply)
    if not RENDU3D then return end
    local m = ply.ArkErmBrasMasques
    if not m or not (m.l or m.r) then return end
    for cote, oui in pairs(m) do
        if oui then
            local ic = ply:LookupBone(CLAV[cote])
            local mc = ic and ply:GetBoneMatrix(ic)
            if mc then
                MZ:Identity()
                MZ:Scale(ECH0)
                MZ:SetTranslation(mc:GetTranslation())
                for _, b in ipairs(OsMasques(ply, cote)) do
                    Ecrire(ply, b, MZ)
                end
            end
        end
    end
end
local function MasquerBras(ply, cote, masque)
    if not IsValid(ply) then return end
    if masque and not ply.ArkErmCbBras then ply.ArkErmCbBras = ply:AddCallback("BuildBonePositions", Effondrer) end
    ply.ArkErmBrasMasques = ply.ArkErmBrasMasques or {}
    if (ply.ArkErmBrasMasques[cote] or false) == masque then return end
    ply.ArkErmBrasMasques[cote] = masque
    -- l'echelle d'avant est remise a la fin (un bras ampute par le medical reste cache)
    ply.ArkErmEchAvant = ply.ArkErmEchAvant or {}
    for _, b in ipairs(OsMasques(ply, cote)) do
        if masque then
            ply.ArkErmEchAvant[b] = ply.ArkErmEchAvant[b] or ply:GetManipulateBoneScale(b)
            ply:ManipulateBoneScale(b, ECH0)
        else
            ply:ManipulateBoneScale(b, ply.ArkErmEchAvant[b] or ECH1)
            ply.ArkErmEchAvant[b] = nil
        end
    end
end

local function Liberer(ply)
    local a = actifs[ply]
    MasquerBras(ply, "l", false)
    MasquerBras(ply, "r", false)
    if not a then return end
    for _, cote in ipairs(COTES) do if IsValid(a[cote]) then a[cote]:Remove() end end
    actifs[ply] = nil
end

local function Creer(ply, t0)
    Liberer(ply)
    local a = { t0 = t0 }
    for _, cote in ipairs(COTES) do
        local data = Images(cote)
        if data then
            local ent = ClientsideModel(SERPENTS and MODELE_SERPENT or MODELES[cote], RENDERGROUP_OPAQUE)
            if IsValid(ent) then
                ent:SetNoDraw(true)
                ent:SetRenderBounds(Vector(-900, -900, -900), Vector(900, 900, 900))
                local idx = {}
                for j, n in ipairs(data.os) do local bi = ent:LookupBone(n) if bi and bi >= 0 then idx[j] = bi end end
                local bg = ent:FindBodygroupByName("contour")
                ent.ArkSnake = { data = data, t0 = t0, idx = idx, cote = cote, bg_contour = (bg and bg >= 0) and bg or nil }
                ent:AddCallback("BuildBonePositions", ConstruireOs)

                ent.RenderOverride = function(self)
                    self:SetupBones()
                    if self.ArkSnake and self.ArkSnake.pret then self:DrawModel() end
                end
                a[cote] = ent
            end
        end
    end
    actifs[ply] = a
end

-- Lanceurs a suivre : signales par le changement de la NW2 (instantane) et par un balayage a 5 Hz
-- (joueur entre dans le PVS en plein geste). Hors geste, le Think sort tout de suite.
local candidats, prochainScan = {}, 0
hook.Add("EntityNetworkedVarChanged", "ArkErm_SnakeStrike", function(ent, nom, _, val)
    if nom == NW_T0 and (tonumber(val) or 0) > 0 and IsValid(ent) and ent:IsPlayer() then candidats[ent] = true end
end)

hook.Add("Think", "ArkErm_SnakeStrike", function()
    local t = CurTime()
    if t >= prochainScan then
        prochainScan = t + 0.2
        for _, p in player.Iterator() do             -- meme ordre, sans copie de la liste 5 fois par seconde
            local t0 = p:GetNW2Float(NW_T0, 0)
            if t0 > 0 and t - t0 < DUREE_BRAS then candidats[p] = true end
        end
    end
    if next(candidats) == nil and next(actifs) == nil then return end
    for ply in pairs(candidats) do
        if not IsValid(ply) then candidats[ply] = nil else
        local t0 = ply:GetNW2Float(NW_T0, 0)
        local vivant = t0 > 0 and t - t0 < DUREE_BRAS and t >= t0 and ply:Alive() and not ply:IsDormant()
        local a = actifs[ply]
        if vivant and (not a or a.t0 ~= t0) then Creer(ply, t0) a = actifs[ply]
        elseif not vivant and a then Liberer(ply) a = nil end
        if not vivant then candidats[ply] = nil end
        if a then
            for _, cote in ipairs(COTES) do
                local ent = a[cote]
                if IsValid(ent) then
                    local st = ent.ArkSnake
                    local f, kr = ImageBras(st.data, t - t0)
                    local i0 = f and math.floor(f) or -1
                    local visible = f ~= nil and st.data.img[i0 + 1] and true or false

                    if visible and SERPENTS and st.data.longueur and (st.data.longueur[i0 + 1] or 0) < 40 then visible = false end

                    if kr and kr > 0 then
                        st.racine_fige = st.racine_fige or st.racine or Racine(ply, cote, st.data.pointe)
                        st.racine = st.racine_fige
                        if 1 - kr * kr < 0.4 then visible = false end
                    else
                        st.racine_fige = nil
                        st.racine, st.ligne_o, st.ligne_d = Racine(ply, cote, st.data.pointe)
                    end
                    ent:SetPos(st.racine:GetTranslation())
                    ent:SetNoDraw(not visible)
                    MasquerBras(ply, cote, visible)

                    local cible = PointVise(ply, PORTEE, true)
                    local lp = st.data.pointe and st.data.pointe:Length() or 0
                    if not (kr and kr > 0) then st.echY = (cible and lp > 1) and math.Clamp((cible - st.racine:GetTranslation()):Length() / lp, 0.15, 1) or 1 end

                    if st.bg_contour then ent:SetBodygroup(st.bg_contour, 1) end
                end
            end
        end
        end
    end
    for ply in pairs(actifs) do if not IsValid(ply) then Liberer(ply) end end
end)

