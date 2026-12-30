-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/sorts/a.lua
-- a.lua (02/12/2026) : Bukijutsu rang A « Chaos des mille lames » (TenTen).
-- V5 (02/12, Toshi sur la V4 : « fait en sorte que les armes aille plus loin et apres monte plus Haut et les écrase plus violament
-- prend exemple sur les Rang A ») : copie V4 _travail\sauvegardes\A_V4_20261202\. PLUS LOIN : zone jamais a moins de 900 u
-- (V4 : 420), portee 3 000 u (1 700), vol en courbe 0,8-1,1 s (0,55-0,77) ; PLUS HAUT : anneau a 2 500 u (1 250), montee en 0,95 s,
-- grondement et a-coup de vue vers le haut ; PLUS VIOLENT : plongee qui accelere (t^3) en 0,22-0,26 s (~10 000 u/s), victimes
-- rabattues a la vitesse maximale du moteur (3 500 u/s), impact au niveau des rangs A des natures (dome / onde jusqu'a 2 300 u,
-- ondes au sol jusqu'a 2 200 u, cratere 1,1 R, fissures 2 R, poussiere soufflee en anneau jusqu'a 1 900 u, 60 eclats, secousse
-- 40 / 3 800 u, flash, bloom, aberration plus forts). Tout le reste de la V4 est garde.
-- V4 (01/12, Toshi sur la V3 : « Normalement les armes apparaissent derriere l'utilisateur et foncent en cercle sur les ennemis,
-- les soulevent tres haut et les eclatent au sol. ») ; copies : V1 _travail\sauvegardes\A_V1_20261201\, V2 ...\A_V2_20261201\,
-- V3 ...\A_V3_20261201\ (V3 : parchemin devant, vague droite, montee a 560-880 u).
-- Une GROSSE technique de rang A (echelle des natures : zone de 1 040 u, ~4 s, post-process de rang A), sans cinematique :
--   1. apparition DERRIERE TenTen : le parchemin geant s'ouvre derriere elle et 350 armes du jeu (machettes d06_10nag01,
--      faucilles d06_10kam01, naginatas 1tennagi, fuma 1tenskn1, boules d06_10teq01, kunai d06_10kni01, shuriken d06_10skn01)
--      surgissent par vagues rapides en un grand eventail de 3 rangees dans son dos, chacune dans un pof de fumee avec un eclat,
--      toutes pointe vers l'avant ; chacune reliee a ses doigts par un FIL DE CHAKRA (trait 2efb_skt04 + tirets d06_10wir02) ;
--      geste « Weapon Control » 2tenspl1_atk 18-56 (haut du corps) ;
--   2. EN CERCLE : d'un geste (1tenspl1_cut) toutes partent ensemble et foncent sur la zone visee en courbes qui l'encerclent
--      de tous les cotes, puis tournent en anneau qui se referme sur les ennemis (rayon 520 -> 260 u) : contact ;
--   3. TRES HAUT : elle tire les fils (2tenspl1_atk 66-96) : l'anneau monte en tournant et emporte les victimes a ~1 150 u
--      (borne au plafond : trace vers le haut depuis la zone), avec des traits de vitesse vers le haut ;
--   4. ECLATES AU SOL : elle abat tout (2tenspl1_atk 100-140) : armes et victimes plongent d'un coup, impact de rang A (dome /
--      onde de choc, cratere, fissures, colonne de poussiere, gerbe d06_10wtr01, eclats, secousse, flash, bloom, aberration).
--      Tout s'efface : rien ne reste au sol.
-- Armes v3 (materiaux materials/ark_bukijutsu/v3, table ORIENT) : pointe devant ou a plat dans le plan du vol, y compris dans
-- les courbes et l'orbite (direction = vitesse). Rendu : un IMesh par type (cam.PushModelMatrix), repli ClientsideModel.
-- Regles : pas d'auto-lock (zone = point sous le viseur au moment du geste, borne a PORTEE), AOE, jamais le lanceur, rien au
-- sol a la fin, DMG_GENERIC, pas de charge, sans entrave (gestes en haut du corps). Plafond par cible et par lancer : 90 (convar).
local B = ARK_BUKIJUTSU
local A = { duree = 7.9, retard = 0, recharge = 8 }
B.SORTS.a = A
A.Actif = function() return B.CVAR_A:GetBool() end
local sin, cos, floor, max, min, pi, abs, sqrt = math.sin, math.cos, math.floor, math.max, math.min, math.pi, math.abs, math.sqrt
local Clamp = math.Clamp
local Z = Vector(0, 0, 1)
local FPS = 30
-- deroule (s apres T0)
local T_PAPIER, D_PAPIER = 0.06, 0.35     -- le parchemin s'ouvre derriere elle
local T_APP0 = 0.08                       -- les armes surgissent derriere elle (3 rangees, du centre vers les bords)
local T_FERME = 1.2                       -- le parchemin se referme
local T_ENVOL = 1.25                      -- toutes partent (geste 1tenspl1_cut a 1,08 s)
local T_CONTACT = T_ENVOL + 1.15          -- l'anneau s'est referme sur les ennemis (V5 : vol plus long, zone plus loin)
local OMEGA = 2.6                         -- rad/s : rotation de l'anneau
local T_LEVE = 2.72                       -- elle tire les fils (geste a 2,57 s) : l'anneau monte
local D_LEVE = 0.95
local T_PLONGE = 3.86                     -- elle abat tout (geste a 3,22 s) : tout plonge
local T_IMPACT = 4.12
local R_ZONE = 560
local PORTEE = 3000
local D_MIN = 900                         -- V5 : centre jamais a moins de 900 u du lanceur (V4 : 420)
local H_MAX = 2500                        -- V5 : hauteur de l'anneau en haut (V4 : 1 250), bornee par le plafond
-- 12/12/2026 (Slayn : « fait en sorte qu'elle soit mieux touchable vers la ou on vise exactement [...] on a du mal a rediriger vers
-- la ou elles vont tomber ») : pendant le vol des armes (envol -> contact), la zone suit le viseur du lanceur (lu par le serveur),
-- au plus a V_SUIVI u/s ; figee au contact (les victimes sont prises dans l'anneau)
local V_SUIVI = 1600
local LISSE_CLIENT = 20                   -- le client rejoint la derniere zone recue (1/s, exponentiel)
A.V_SUIVI = V_SUIVI
local N = 350
local XF_DEROULE, XF_CUT, XF_TIRE, XF_ABAT = 38 / FPS, 18 / FPS, 30 / FPS, 40 / FPS
A.R_ZONE, A.PORTEE, A.T_IMPACT, A.T_ENVOL, A.T_LEVE = R_ZONE, PORTEE, T_IMPACT, T_ENVOL, T_LEVE

-- orientation des armes (repere MDL) : centre du maillage ; mode « pointe » : axe `pointe` dans le sens du vol, normale du plat
-- (`plan`) sur le cote (lame verticale) ou vers le haut ; mode « plat » : tourne a plat dans le plan du vol (normale `plan` vers
-- le haut, un peu penchee), `tourne` deg/s ; mode « roule » : roule autour de l'axe lateral.
local ORIENT = {
    ["models/ark_bukijutsu/a_naginata.mdl"] = { mode = "pointe", pointe = "x", plan = "y", normale = "cote", centre = Vector(6.2, 0, 12.8) },
    ["models/ark_bukijutsu/a_kama.mdl"] = { mode = "plat", plan = "y", centre = Vector(14.6, 0, -8.9), tourne = 1300, penche = 12 },
    ["models/ark_bukijutsu/c_naginata.mdl"] = { mode = "pointe", pointe = "z", plan = "x", normale = "cote", centre = Vector(0, -1.3, 18.5) },
    ["models/ark_bukijutsu/c_fuma.mdl"] = { mode = "plat", plan = "z", centre = Vector(0, 0, 0), tourne = 1700, penche = 10 },
    ["models/ark_bukijutsu/a_boule.mdl"] = { mode = "roule", centre = Vector(0, 0, 0), roule = 800 },
    ["models/ark_bukijutsu/a_kunai.mdl"] = { mode = "pointe", pointe = "x", plan = "z", normale = "haut", centre = Vector(0.2, 0, 0) },
    ["models/ark_bukijutsu/a_shuriken.mdl"] = { mode = "plat", plan = "z", centre = Vector(0, 0, 0), tourne = 2200, penche = 14 },
    -- memes regles proposees pour les armes du D, du C et du B (copie de travail : pas branchees sur ces rangs)
    ["models/ark_bukijutsu/c_kama.mdl"] = { mode = "plat", plan = "z", centre = Vector(-13.8, -9.0, 0), tourne = 1500, penche = 12 },
    ["models/ark_bukijutsu/c_shuriken.mdl"] = { mode = "plat", plan = "z", centre = Vector(0, 0, 0), tourne = 2200, penche = 14 },
    ["models/ark_bukijutsu/c_boule.mdl"] = { mode = "roule", centre = Vector(0, 0, 0), roule = 700 },
    ["models/ark_bukijutsu/kunai.mdl"] = { mode = "pointe", pointe = "x", plan = "z", normale = "haut", centre = Vector(0.2, 0, 0) },
    ["models/ark_bukijutsu/b_boule.mdl"] = { mode = "roule", centre = Vector(0, 0, 0), roule = 500 },
}
A.ORIENT = ORIENT
-- armes de la technique : part des 350 ; fil : true = chaque arme, 2 = une sur deux
local TYPES = {
    { mdl = "models/ark_bukijutsu/a_naginata.mdl", nom = "machette", ech = 1.7, part = 0.17, fil = true },
    { mdl = "models/ark_bukijutsu/a_kama.mdl", nom = "faucille", ech = 1.7, part = 0.15, fil = true },
    { mdl = "models/ark_bukijutsu/c_naginata.mdl", nom = "naginata", ech = 1.35, part = 0.09, fil = true },
    { mdl = "models/ark_bukijutsu/c_fuma.mdl", nom = "fuma", ech = 1.6, part = 0.09, fil = true },
    { mdl = "models/ark_bukijutsu/a_boule.mdl", nom = "boule", ech = 1.7, part = 0.10, fil = true },
    { mdl = "models/ark_bukijutsu/a_kunai.mdl", nom = "kunai", ech = 1.45, part = 0.24, fil = 2 },
    { mdl = "models/ark_bukijutsu/a_shuriken.mdl", nom = "shuriken", ech = 1.6, part = 0.16, fil = 2 },
}
A.TYPES = TYPES
local TYPE_DE = {}
do
    local acc, j = 0, 1
    for k, ty in ipairs(TYPES) do
        acc = acc + ty.part
        while j <= N and (j - 0.5) / N <= acc do TYPE_DE[j] = k j = j + 1 end
    end
    while j <= N do TYPE_DE[j] = #TYPES j = j + 1 end
    -- melange deterministe (les types alternent le long du papier)
    local m = {}
    for i = 1, N do m[i] = TYPE_DE[i] end
    for i = N, 2, -1 do
        local x = math.sin(i * 91.7) * 43758.5453
        local j2 = floor((x - floor(x)) * i) + 1
        m[i], m[j2] = m[j2], m[i]
    end
    TYPE_DE = m
end

-- base monde d'une arme : axes locaux X, Y, Z du MDL -> vecteurs monde, d'apres son mode de vol et sa direction F
local function Base(def, F, age, rot0)
    local U = Z - F * F:Dot(Z)
    if U:LengthSqr() < 0.02 then U = Vector(0, 1, 0) - F * F.y end
    U:Normalize()
    local S = U:Cross(F)                                                  -- cote (U x F)
    local X, Y, Zl
    if def.mode == "pointe" then
        local Nw = def.normale == "haut" and U or S
        if def.pointe == "x" then
            X = F
            if def.plan == "y" then Y = Nw Zl = X:Cross(Y) else Zl = Nw Y = Zl:Cross(X) end
        else                                                              -- pointe = z
            Zl = F
            if def.plan == "x" then X = Nw Y = Zl:Cross(X) else Y = Nw X = Y:Cross(Zl) end
        end
    elseif def.mode == "plat" then
        local pe = math.rad(def.penche or 0)
        local Nw = U * cos(pe) + S * sin(pe)                                -- normale du plat, un peu penchee
        local Fp = F - Nw * F:Dot(Nw)
        Fp:Normalize()
        local th = math.rad(rot0 + (def.tourne or 0) * age)
        local W = Nw:Cross(Fp)
        local P1 = Fp * cos(th) + W * sin(th)
        if def.plan == "z" then Zl = Nw X = P1 Y = Zl:Cross(X)
        else Y = Nw X = P1 Zl = X:Cross(Y) end                          -- plan = y (faucille du rang A)
    else                                                                  -- roule
        local th = math.rad(rot0 + (def.roule or 0) * age)
        X = F * cos(th) + U * sin(th)
        Y = S
        Zl = X:Cross(Y)
    end
    return X, Y, Zl
end
-- matrice de dessin (centre du maillage au point pos) ; ech = echelle
local function MatriceArme(mdl, pos, F, age, rot0, ech)
    local def = ORIENT[mdl]
    local X, Y, Zl = Base(def, F, age, rot0)
    local c = def.centre
    local m = Matrix()
    m:SetForward(X)
    m:SetRight(-Y)
    m:SetUp(Zl)
    m:SetTranslation(pos - (X * c.x + Y * c.y + Zl * c.z) * ech)
    m:Scale(Vector(ech, ech, ech))
    return m
end
A.Base, A.MatriceArme = Base, MatriceArme

local RANGS = { 190, 285, 380 }
-- rayon de l'anneau : 520 u a l'arrivee, se referme a 260 u avant la montee
local function RayonAnneau(t)
    local u = Clamp((t - T_ENVOL - 0.85) / (T_LEVE - T_ENVOL - 0.85), 0, 1)
    return R_ZONE * (1.0 - 0.5 * u * u * (3 - 2 * u))
end
if SERVER then
    local function Sol(p, h)
        local tr = util.TraceLine({ start = p + Z * (h or 60), endpos = p - Z * 1200, mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or nil
    end
    -- centre de la zone : point sous le viseur (trace du regard, bornee a PORTEE) ramene au sol ; jamais une cible choisie par le code
    local function PointVise(p)
        local o, f = p:EyePos(), p:GetAimVector()
        local tr = util.TraceLine({ start = o, endpos = o + f * PORTEE, filter = p, mask = MASK_SHOT })
        local P = tr.HitPos
        local fh = Vector(f.x, f.y, 0)
        if fh:LengthSqr() < 1e-4 then fh = Angle(0, p:EyeAngles().y, 0):Forward() end
        fh:Normalize()
        local h = Vector(P.x - p:GetPos().x, P.y - p:GetPos().y, 0)
        if h:Length() < D_MIN then P = p:GetPos() + fh * D_MIN + Z * 40 end
        return Sol(P, 60) or Sol(P, 400) or Vector(P.x, P.y, p:GetPos().z)
    end

    -- sons (s apres T0) : { instant, fichier, hauteur, volume } ; jamais le meme son a la meme hauteur
    local SONS = {
        { 0.00, "s_dokubomb.wav", 92, 0.75 }, { 0.04, "s_makimono_open2.wav", 96, 0.6 }, { 0.08, "s_pl_se_turn.wav", 102, 0.5 },
        { 0.12, "s_reppu.wav", 100, 0.5 }, { 0.16, "s_pl_se_shuriken.wav", 104, 0.45 }, { 0.30, "s_kunai_swing.wav", 98, 0.4 },
        { 0.42, "s_pl_se_karamatsu.wav", 96, 0.5 }, { 0.58, "s_pl_se_shuriken.wav", 112, 0.4 }, { 0.75, "s_pl_se_karamatsu.wav", 106, 0.45 },
        { T_ENVOL - 0.02, "s_pl_se_wing.wav", 100, 0.7 }, { T_ENVOL, "s_pl_se_gatsuga_fire.wav", 98, 0.6 },
        { T_ENVOL + 0.05, "s_sword_swing.wav", 104, 0.55 }, { T_ENVOL + 0.1, "s_pl_se_swing_revs_01.wav", 100, 0.5 },
        { T_ENVOL + 0.35, "s_pl_se_homing.wav", 104, 0.5 },
        { T_LEVE - 0.12, "s_pl_se_chain.wav", 104, 0.5 }, { T_LEVE, "s_pl_se_homing.wav", 92, 0.6 },
        { T_LEVE + 0.05, "s_pl_se_kamatari1.wav", 100, 0.55 }, { T_LEVE + 0.12, "s_reppu.wav", 112, 0.55 },
        { T_LEVE + 0.5, "s_pl_se_wing.wav", 112, 0.5 },
        { T_PLONGE - 0.1, "s_pl_se_chain.wav", 92, 0.45 }, { T_PLONGE, "s_pl_se_senko.wav", 100, 0.6 },
        { T_PLONGE + 0.04, "s_pl_se_karamatsu.wav", 88, 0.6 }, { T_PLONGE + 0.1, "s_sword_swing.wav", 92, 0.5 },
    }
    function A.Preparer(e, p)
        local T0 = e:GetT0() - CurTime()
        B.Anim(p, B.SEQ_A3.deroule, XF_DEROULE, 0.1, 0.18, 0, 0, 1)        -- haut du corps : sans entrave
        local G = { { 1.08, B.SEQ_A_CUT, XF_CUT, 0.08, 0.12 }, { T_LEVE - 0.15, B.SEQ_A3.tire, XF_TIRE, 0.1, 0.12 }, { T_IMPACT - 0.9, B.SEQ_A3.abat, XF_ABAT, 0.1, 0.3 } }
        for _, gs in ipairs(G) do
            timer.Simple(T0 + gs[1], function() if IsValid(p) and IsValid(e) and p:Alive() then B.Anim(p, gs[2], gs[3], gs[4], gs[5], 0, 0, 1) end end)
        end
        for _, s in ipairs(SONS) do
            timer.Simple(T0 + s[1], function() if IsValid(e) and IsValid(p) then B.Son(p, s[2], 80, s[3], s[4]) end end)
        end
        e.DegCible, e.Air = {}, {}
    end

    -- gene : contact x 0,3 jusqu'a la montee ; ecrasement x 0,1 pendant 1,2 s puis x 0,5 jusqu'a 1,9 s ; onde x 0,5 pendant 0,6 s
    -- (le hook n'existe que pendant qu'une victime est genee)
    local fin_gene = 0
    local function Gene(p, mv)
        local now = CurTime()
        if now > fin_gene then hook.Remove("SetupMove", "ArkBukijutsu_GeneA") return end
        local g = p.ArkBukijutsuGeneA
        if g and g.fin > now then
            local m = mv:GetMaxClientSpeed() * (now < g.lourd and g.k1 or g.k2)
            mv:SetMaxClientSpeed(m)
            mv:SetMaxSpeed(m)
        end
    end
    local function Gener(ent, g)
        ent.ArkBukijutsuGeneA = g
        fin_gene = max(fin_gene, g.fin)
        hook.Add("SetupMove", "ArkBukijutsu_GeneA", Gene)
    end

    local function Degats(e, p, ent, dg)
        local deja = e.DegCible[ent] or 0
        dg = min(dg, max(0, B.Val(e, "damage_max", B.CVAR_A_DEGMAX) - deja))
        if dg > 0 then
            e.DegCible[ent] = deja + dg
            B.Blesser(e, p, ent, dg)                                        -- porte du combat (sh_ark_bukijutsu.lua)
        end
        return dg
    end
    local function Vivant(x) return IsValid(x) and (x:IsPlayer() and x:Alive() or x:IsNPC() or B.Invocation(x)) end   -- 18/12 : + invocations
    local function DansZone(Pl, ent, r, dz)
        local q = ent:GetPos()
        return Vector(q.x - Pl.P.x, q.y - Pl.P.y, 0):Length() <= (r or R_ZONE) and abs(q.z - Pl.P.z) <= (dz or 220)
    end
    local function Reagir(ent, sq, xf, fin, fout)
        if not B.CVAR_A_REAC:GetBool() then return end
        B.Anim(ent, sq, xf, fin or 0.05, fout or 0.12, 0, 0, 0)
    end
    local function Cote(ent, src)
        local v = src - ent:GetPos()
        v.z = 0
        local yaw = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
        local rel = math.AngleDifference(math.deg(math.atan2(v.y, v.x)), yaw)
        return abs(rel) <= 50 and "face" or abs(rel) >= 130 and "dos" or rel > 0 and "gauche" or "droite"
    end

    -- 1. contact : l'anneau s'est referme ; tout ce qui est dans la zone est touche une fois et retenu jusqu'a la montee
    local function Contact(e, p, ent, Pl)
        local inv = B.Invocation(ent)                                    -- 18/12 (Audit) : invocation = degats seulement
        local dg = Degats(e, p, ent, B.Val(e, "damage", B.CVAR_A_DEG))
        if inv then return end
        local sq = B.SEQ_VICTIME[Cote(ent, Pl.P + (ent:GetPos() - Pl.P) * 2)]
        Reagir(ent, sq, B.ANIMS[sq].duree, 0.04, 0.15)
        local now = CurTime()
        Gener(ent, { lourd = now + (T_LEVE - T_CONTACT) + 0.1, fin = now + (T_LEVE - T_CONTACT) + 0.1, k1 = 0.3, k2 = 1 })
    end
    -- 2. montee : emportee tres haut avec l'anneau (1cmnimp0s puis 1cmnfal0 tenue) ; la hauteur est tenue par A.Penser
    local function Emporter(e, p, ent, Pl)
        -- 18/12 (Audit) : une cible que rien ne peut pousser (ARK_IsKnockbackImmune : Susano, golem, forme colossale, immunite
        -- absolue) reste au sol : ni montee ni geste de montee ; ses degats restent ceux de la porte du combat. Une invocation :
        -- degats seulement.
        local monte = not B.Invocation(ent) and not (ARK_IsKnockbackImmune and ARK_IsKnockbackImmune(ent))
        if monte then e.Air[ent] = true end
        local dg = Degats(e, p, ent, B.Val(e, "damage_air", B.CVAR_A_AIR))
        if not monte then return end
        Reagir(ent, B.SEQ_VICTIME_A.leve, B.ANIMS[B.SEQ_VICTIME_A.leve].duree, 0.05, 0.08)
        local id = (ent.ArkBkAId or 0) + 1
        ent.ArkBkAId = id
        timer.Simple(0.32, function()
            if IsValid(ent) and ent.ArkBkAId == id and B.CVAR_A_REAC:GetBool() then B.Anim(ent, B.SEQ_VICTIME_A.chute, 9 / FPS, 0.08, 0.1, 8 / FPS, 1.6, 0) end
        end)
    end
    -- 3. impact : plaquee au sol (1cmnsdg0) puis relevee (1cmndxn0) ; autour de la zone : renversee par l'onde (1cmndwn0)
    local function Plaquer(e, p, ent, Pl, onde)
        local inv = B.Invocation(ent)                                    -- 18/12 (Audit) : invocation = degats seulement
        local dg = Degats(e, p, ent, onde and B.Val(e, "damage_wave", B.CVAR_A_ONDE) or B.Val(e, "damage_final", B.CVAR_A_FINAL))
        if inv then return end
        local now = CurTime()
        e.Air[ent] = nil
        Reagir(ent, onde and B.SEQ_VICTIME_B.onde or B.SEQ_VICTIME_B.ecrase, 1.25)
        local id = (ent.ArkBkAId or 0) + 1
        ent.ArkBkAId = id
        timer.Simple(onde and 1.0 or 1.2, function()
            if not IsValid(ent) or ent.ArkBkAId ~= id or (ent:IsPlayer() and not ent:Alive()) then return end
            Reagir(ent, B.SEQ_VICTIME_B.releve, B.ANIMS[B.SEQ_VICTIME_B.releve].duree, 0.12, 0.25)
        end)
        if onde then
            local d = ent:GetPos() - Pl.P
            d.z = 0
            if d:LengthSqr() < 1 then d = Pl.fv * 1 end
            d:Normalize()
            B.Pousser(ent, d * 320 + Z * 200, p)                            -- 18/12 : ARK_ApplyKnockback, refusee = sautee
            Gener(ent, { lourd = now + 0.6, fin = now + 0.6, k1 = 0.5, k2 = 1 })
        else
            Gener(ent, { lourd = now + 1.2, fin = now + 1.9, k1 = 0.1, k2 = 0.5 })
        end
    end

    -- hauteur de l'anneau au-dessus de la zone P (bornee par le plafond)
    local function Hauteur(P)
        local tr = util.TraceLine({ start = P + Z * 40, endpos = P + Z * (H_MAX + 200), mask = MASK_SOLID_BRUSHONLY })
        local H = tr.Hit and max(300, (tr.HitPos.z - P.z) - 160) or H_MAX
        return min(H, H_MAX)
    end
    -- zone P posee : direction depuis le lanceur, distance
    local function Poser(Pl, P)
        local fv = Vector(P.x - Pl.O.x, P.y - Pl.O.y, 0)
        if fv:LengthSqr() < 1 then fv = Pl.f * 1 end
        fv:Normalize()
        Pl.P, Pl.fv = P, fv
        Pl.L = Vector(P.x - Pl.O.x, P.y - Pl.O.y, 0):Length()
    end
    local function Envoyer(e, p)
        local P = PointVise(p)
        local Pl = e.Pl
        Poser(Pl, P)
        Pl.H = Hauteur(P)
        local H = Pl.H
        Pl.tv, Pl.te, Pl.Penv = CurTime(), CurTime(), P
        net.Start("ArkBukijutsu_A_Pluie")
        net.WriteEntity(e)
        net.WriteFloat(CurTime())
        net.WriteVector(P)
        net.WriteFloat(H)
        B.Diffuser(e, P)                                                     -- 12/12 : a qui voit la zone (avant : tout le serveur)
        local L = {                                                          -- sons poses sur la zone (l'anneau se referme)
            { T_CONTACT - T_ENVOL - 0.06, "s_pl_se_karamatsu.wav", 92, 0.6 }, { T_CONTACT - T_ENVOL, "s_kunai_hitwall.wav", 96, 0.5 },
            { T_CONTACT - T_ENVOL + 0.06, "s_pl_se_hit_kunai_00.wav", 100, 0.45 }, { T_CONTACT - T_ENVOL + 0.12, "s_pl_se_hit_kunai_01.wav", 108, 0.45 },
            { T_CONTACT - T_ENVOL + 0.2, "s_pl_se_swing_revs_00.wav", 96, 0.5 },
        }
        for _, s in ipairs(L) do timer.Simple(s[1], function() if IsValid(e) and e.Pl and e.Pl.P then B.SonA(e.Pl.P, s[2], 90, s[3], s[4]) end end) end
    end
    -- 12/12 : zone envoyee aux joueurs qui la voient, avec la hauteur de l'anneau (15 fois par seconde au plus, ou `force`)
    local function EnvoyerZone(e, Pl, now, force)
        if Pl.Penv == Pl.P or (not force and now - (Pl.te or 0) < 1 / 15) then return end
        Pl.te, Pl.Penv = now, Pl.P
        Pl.H = Hauteur(Pl.P)
        net.Start("ArkBukijutsu_A_Vise")
        net.WriteEntity(e)
        net.WriteVector(Pl.P)
        net.WriteFloat(Pl.H)
        B.Diffuser(e, Pl.P)
    end
    -- 12/12 : pendant le vol des armes, la zone va vers le point sous le viseur, au plus a V_SUIVI u/s a plat, posee au sol
    local function SuivreVisee(e, p, Pl, now)
        local dt = Clamp(now - (Pl.tv or now), 0, 0.1)
        Pl.tv = now
        if dt <= 0 then return end
        local C = PointVise(p)
        local P = Pl.P
        local dx, dy = C.x - P.x, C.y - P.y
        local d = sqrt(dx * dx + dy * dy)
        if d < 1 then return end
        local k = min(1, V_SUIVI * dt / d)
        local N = Vector(P.x + dx * k, P.y + dy * k, P.z + (C.z - P.z) * k)
        if k < 1 then
            local s = Sol(N, 60) or Sol(N, 400)
            if s then N.z = s.z end
        end
        Poser(Pl, N)
        EnvoyerZone(e, Pl, now, false)
    end
    A.SuivreVisee, A.EnvoyerZone = SuivreVisee, EnvoyerZone
    local function Impact(e, p)
        local Pl = e.Pl
        Pl.fini = true
        local P = Pl.P
        util.ScreenShake(P, 40, 30, 1.8, 3800)                              -- V5 : niveau des rangs A des natures
        util.ScreenShake(P, 12, 9, 3.0, 6000)
        for _, pl in ipairs(player.GetAll()) do                              -- a-coup de la vue (proche du centre)
            local d = pl:GetPos():Distance(P)
            if d < 3800 then
                local k = 1 - d / 3800
                pl:ViewPunch(Angle(12 * k, (math.random() - 0.5) * 6 * k, 4 * k))
            end
        end
        local S = {
            { 0, "s_boss_hit_heavy1.wav", 96, 0.95 }, { 0, "s_boss_strikeground.wav", 100, 0.85 }, { 0.01, "s_pl_se_yatai2.wav", 90, 0.85 },
            { 0.02, "s_boss_ironballhitl.wav", 94, 0.7 }, { 0.04, "s_boss_rockcrackdeep_00.wav", 92, 0.75 },
            { 0.07, "s_pl_se_break_rock_01.wav", 100, 0.6 }, { 0.10, "s_pl_se_groundhit2.wav", 86, 0.6 }, { 0.16, "s_dokubomb.wav", 80, 0.55 },
            { 0.22, "s_kunai_hitwall.wav", 88, 0.45 }, { 0.34, "s_pl_se_hit_kunai_00.wav", 96, 0.4 }, { 0.55, "s_pl_se_chain.wav", 84, 0.4 },
        }
        for _, s in ipairs(S) do timer.Simple(s[1], function() B.SonA(P, s[2], 100, s[3], s[4]) end) end
        if ARK_POSTFX and ARK_POSTFX.Declencher then
            pcall(ARK_POSTFX.Declencher, "atterrissage_geant", P, 3000, p, { force = 1 })
        end
        for _, ent in ipairs(ents.FindInSphere(P, R_ZONE * 1.6 + 300)) do
            if B.PeutToucher(p, ent) and Vivant(ent) then                    -- 18/12 : porte des cibles (sh_ark_bukijutsu.lua)
                if e.Air[ent] or DansZone(Pl, ent, R_ZONE, 300) then Plaquer(e, p, ent, Pl, false)
                elseif DansZone(Pl, ent, R_ZONE * 1.6, 300) then Plaquer(e, p, ent, Pl, true) end
            end
        end
    end

    function A.Penser(e, t)
        local p = e:GetLanceur()
        if not e.Pl then
            local f = e:GetCap():Forward()
            e.Pl = { O = e:GetDepart(), f = f, r = Vector(f.y, -f.x, 0), graine = e:GetGraine() or 1 }
        end
        local Pl = e.Pl
        if Pl.mort or Pl.fini then return end
        if t >= T_ENVOL and not Pl.P then
            if IsValid(p) and p:Alive() then Envoyer(e, p) else Pl.mort = true end
            return
        end
        if not Pl.P then return end
        -- 12/12 : pendant le vol des armes, la zone suit le viseur ; au contact elle est figee (derniere zone envoyee a tous)
        if t < T_CONTACT and IsValid(p) and p:Alive() then SuivreVisee(e, p, Pl, CurTime()) end
        -- 1. l'anneau se referme : contact
        if t >= T_CONTACT and not Pl.contact then
            EnvoyerZone(e, Pl, CurTime(), true)
            Pl.contact = true
            for _, ent in ipairs(ents.FindInSphere(Pl.P, R_ZONE + 200)) do
                if B.PeutToucher(p, ent) and Vivant(ent) and DansZone(Pl, ent, R_ZONE * 1.05, 260) then Contact(e, p, ent, Pl) end
            end
        end
        -- 2. montee : tout ce qui est dans la zone est emporte, puis tenu en l'air a la hauteur de l'anneau (vitesse posee a chaque tick)
        if t >= T_LEVE and not Pl.leve then
            Pl.leve = true
            util.ScreenShake(Pl.P, 7, 18, D_LEVE + 0.3, 3500)                 -- V5 : grondement pendant la montee
            for _, pl in ipairs(player.GetAll()) do
                local d = pl:GetPos():Distance(Pl.P)
                if d < 3500 and pl ~= p then pl:ViewPunch(Angle(-6 * (1 - d / 3500), 0, 0)) end
            end
            for _, ent in ipairs(ents.FindInSphere(Pl.P, R_ZONE + 200)) do
                if B.PeutToucher(p, ent) and Vivant(ent) and DansZone(Pl, ent, R_ZONE * 1.05, 260) then Emporter(e, p, ent, Pl) end
            end
        end
        if t >= T_LEVE and t < T_PLONGE - 0.3 then
            local u = Clamp((t - T_LEVE) / D_LEVE, 0, 1)
            local hz = (Pl.H - 150) * (1 - (1 - u) ^ 2.2)
            for ent in pairs(e.Air) do
                if Vivant(ent) then
                    local q, v = ent:GetPos(), ent:GetVelocity()
                    local vz = Clamp((Pl.P.z + hz - q.z) * 7, -900, 3500)
                    local d = Vector(q.x - Pl.P.x, q.y - Pl.P.y, 0)
                    local rr = d:Length()
                    local vh = Vector(0, 0, 0)
                    if rr > 1 then
                        local n = d / rr
                        vh = Vector(-n.y, n.x, 0) * 160                     -- elle tourne avec l'anneau
                        if rr > R_ZONE * 0.42 then vh = vh - n * min(320, (rr - R_ZONE * 0.42) * 3) end
                    end
                    -- 18/12 : ARK_ApplyKnockback ; refusee (immunite prise en l'air, refus) : la cible est lachee
                    if not B.Pousser(ent, Vector(vh.x - v.x, vh.y - v.y, vz - v.z), p) then e.Air[ent] = nil end
                end
            end
        end
        if t >= T_PLONGE - 0.3 and not Pl.rabat then                        -- V5 : rabattues a la vitesse max du moteur (3 500 u/s)
            Pl.rabat = true
            for ent in pairs(e.Air) do if Vivant(ent) and not B.Pousser(ent, -ent:GetVelocity() - Z * 3500, p) then e.Air[ent] = nil end end
        end
        if t >= T_IMPACT then Impact(e, p) end
    end
    return
end

-- ======================================================================================== CLIENT
-- 10/12/2026, OPTIMISE : meme image que la V5 validee (preuve : outils\optim_kit\equivalence_kit.lua). Les 350 armes et leurs fils sont calcules
-- en nombres dans des tableaux reutilises d'un lancer a l'autre ; matrices, maillages et matieres sont prets des l'entree en jeu ; rien n'est
-- calcule ni dessine hors du champ de la camera ; plusieurs lanceurs ou tres loin : moins de detail (NIVEAUX). Ancienne version : _travail_v.
local DS = B.DES
if jit and jit.off then jit.off(true, true) end
local Vu, VuNuage, Axes, Emettre, Coins, Sprite, Fumee, Disque, Couronne, Pof, H_ = DS.Vu, DS.VuNuage, DS.Axes, DS.Emettre, DS.Coins, DS.Sprite, DS.Fumee, DS.Disque, DS.Couronne, DS.Pof, DS.H
local M_FIL = Material("ark_bukijutsu/fx/bk_a3_fil")
local M_PAPIER = Material("ark_bukijutsu/fx/bk_a3_papier")
local M_PAPIER_DOS = Material("ark_bukijutsu/fx/bk_a3_papier_dos")
local M_DOME = Material("ark_bukijutsu/fx/bk_a3_dome")
local M_TR = Material("ark_bukijutsu/fx/bk_trainee")
local M_FUMEE = Material("ark_bukijutsu/fx/bk_b_fumee")
local M_FUMEE2 = Material("ark_bukijutsu/fx/bk_b_fumee2")
local M_ANNEAU = Material("ark_bukijutsu/fx/bk_b_anneau")
local M_FISSURES = Material("ark_bukijutsu/fx/bk_b_fissures")
local M_CRATERE = Material("ark_bukijutsu/fx/bk_b_cratere")
local M_ROC = Material("ark_bukijutsu/fx/bk_b_roc")
local M_ECLAIR = Material("ark_bukijutsu/fx/bk_b_eclair")
local M_ERUPTION = Material("ark_bukijutsu/fx/bk_a_eruption")
local M_ECLAT = Material("ark_bukijutsu/fx/bk_a_eclat")
local M_REFR = CreateMaterial("ark_bk_a3_refr", "Refract", { ["$normalmap"] = "effects/strider_bulge_normal", ["$refractamount"] = "0.08",
    ["$refracttint"] = "[1 1 1]", ["$nocull"] = "1", ["$bluramount"] = "0", ["$forcerefract"] = "1" })
local MAT_FB = CreateMaterial("ark_bk_a3_fb", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = "1",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1" })
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local M_Debut, M_Fin, SetMat, Pousse, Retire, Trait = mesh.Begin, mesh.End, render.SetMaterial, cam.PushModelMatrix, cam.PopModelMatrix, render.DrawBeam
local QUADS = MATERIAL_QUADS
local V1, V2 = Vector(0, 0, 0), Vector(0, 0, 0)
local IMPACTS = {}                                                        -- { t0, pos, k, d, fort } : secousse du banc et post-process
A.STATS = A.STATS or { n = 0, somme = 0, max = 0, armes = 0, fils = 0, maillage = "?" }

-- post-process de rang A a l'impact (joueurs proches) : eclair, bloom, aberration chromatique, coup de contraste ; hook pose pendant un sort seulement
local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local function Eclair()
    local now = CurTime()
    local fl, bl, ab, co = 0, 0, 0, 0
    for i = #IMPACTS, 1, -1 do
        local I = IMPACTS[i]
        local a = now - I.t0
        if a > 4 then
            table.remove(IMPACTS, i)
        elseif a >= 0 and I.fort and a < 0.9 then
            local d = Clamp(1 - EyePos():Distance(I.pos) / 3800, 0, 1) * (ARK_VUE and ARK_VUE.Facteur(I.lanceur, I.pos) or 1)
            if a < 0.22 then fl = max(fl, 150 * (1 - a / 0.22) * d) end
            bl = max(bl, (1 - a / 0.9) ^ 1.5 * d)
            if a < 0.55 then ab = max(ab, (a < 0.06 and a / 0.06 or (1 - (a - 0.06) / 0.49) ^ 1.5) * d) end
            if a < 0.7 then co = max(co, (1 - a / 0.7) * d) end
        end
    end
    if #IMPACTS == 0 then hook.Remove("RenderScreenspaceEffects", "ArkBukijutsu_A_Eclair") return end
    if co > 0.01 then
        CM["$pp_colour_addr"], CM["$pp_colour_addg"], CM["$pp_colour_brightness"], CM["$pp_colour_contrast"], CM["$pp_colour_colour"] = 0.02 * co, 0.015 * co, 0.02 * co, 1 + 0.22 * co, 1 - 0.25 * co
        DrawColorModify(CM)
    end
    if bl > 0.01 then DrawBloom(0.68, 1.6 * bl, 10, 10, 2, 1, 1, 0.94, 0.82) end
    if ab > 0.01 then
        local W, Hh = ScrW(), ScrH()
        local s = 0.016 * ab
        render.UpdateScreenEffectTexture()
        cam.Start2D()
        for c = 1, 3, 2 do
            local sc = s * (c == 1 and 2.0 or 0.8)
            render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
            surface.SetDrawColor(c == 1 and 0 or 255, 255, c == 3 and 0 or 255, 255)
            surface.DrawRect(0, 0, W, Hh)
            render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
            surface.SetMaterial(MAT_FB)
            surface.SetDrawColor(c == 1 and 255 or 0, 0, c == 3 and 255 or 0, 255)
            surface.DrawTexturedRect(-W * sc * 0.5, -Hh * sc * 0.5, W * (1 + sc), Hh * (1 + sc))
        end
        render.OverrideBlend(false)
        cam.End2D()
    end
    if fl > 1 then
        cam.Start2D()
        surface.SetDrawColor(255, 248, 232, fl)
        surface.DrawRect(0, 0, ScrW(), ScrH())
        cam.End2D()
    end
end

net.Receive("ArkBukijutsu_A_Pluie", function()
    local e = net.ReadEntity()
    local tv0, P, H = net.ReadFloat(), net.ReadVector(), net.ReadFloat()
    -- 15/12/2026 : client en retard : entite sans sa classe scriptee, donc sans GetT0.
    if not IsValid(e) or not e.GetT0 then return end
    e.PV = { tv0 = tv0, P = P, H = H }
    A.DERNIER = { P = P, H = H, T0 = e:GetT0() }                          -- V5 : hauteur de l'anneau pour les cameras du banc
    local T0 = e:GetT0()
    local I = { { t0 = T0 + T_CONTACT, pos = P, k = 0.3, d = 0.6 }, { t0 = T0 + T_LEVE + 0.05, pos = P, k = 0.2, d = 0.7 },
                { t0 = T0 + T_IMPACT, pos = P, k = 1, d = 1.8, fort = true } }
    local auteur = e.GetLanceur and e:GetLanceur() or nil      -- vue dégagée en bataille
    for _, x in ipairs(I) do x.lanceur = auteur IMPACTS[#IMPACTS + 1] = x end
    e.PV.imp = I
    hook.Add("RenderScreenspaceEffects", "ArkBukijutsu_A_Eclair", Eclair)
end)
net.Receive("ArkBukijutsu_A_Vise", function()                             -- 12/12 : zone suivie par le serveur pendant le vol
    local e = net.ReadEntity()
    local P, H = net.ReadVector(), net.ReadFloat()
    if not IsValid(e) or not e.PV or not e.GetT0 then return end
    e.PV.Pc, e.PV.Hc = P, H
    for _, x in ipairs(e.PV.imp or {}) do x.pos = P end
    if A.DERNIER and A.DERNIER.T0 == e:GetT0() then A.DERNIER.P, A.DERNIER.H = P, H end
end)
-- la zone dessinee rejoint la derniere zone recue (lissage exponentiel) ; rend vrai si elle a bouge (les vols sont alors revises)
local function SuivreZone(Pl, PV, now)
    local C = PV and PV.Pc
    if not C or not Pl.P then return false end
    local dt = Clamp(now - (PV.tl or now), 0, 0.1)
    PV.tl = now
    local P, H, Hc = Pl.P, Pl.H or H_MAX, PV.Hc or H_MAX
    local dx, dy, dz = C.x - P.x, C.y - P.y, C.z - P.z
    if dx * dx + dy * dy + dz * dz <= 1 and abs(Hc - H) <= 1 then
        if P == C and H == Hc then return false end
        Pl.P, Pl.H = C, Hc
        return true
    end
    local k = 1 - math.exp(-dt * LISSE_CLIENT)
    Pl.P = Vector(P.x + dx * k, P.y + dy * k, P.z + dz * k)
    Pl.H = H + (Hc - H) * k
    return true
end
A.SuivreZone = SuivreZone

-- V5 : hauteur moyenne de l'anneau au-dessus de la zone a l'instant t (s apres T0) ; sert aux cameras du banc
function A.HauteurAnneau(t, H)
    H = H or H_MAX
    if t < T_LEVE then return 120 end
    if t < T_PLONGE then return 120 + (H * 0.93 - 120) * (1 - (1 - Clamp((t - T_LEVE) / D_LEVE, 0, 1)) ^ 2.2) end
    local y = Clamp((t - T_PLONGE) / 0.24, 0, 1)
    return H * 0.93 * (1 - y * y * y)
end
-- secousse de la camera du banc (les joueurs ont util.ScreenShake + ViewPunch)
function A.Secousse(o)
    local now = CurTime()
    local dp, da = Vector(0, 0, 0), Angle(0, 0, 0)
    for _, I in ipairs(IMPACTS) do
        local a = now - I.t0
        if a >= 0 and a < I.d then
            local k = (1 - a / I.d) ^ 2 * Clamp(1 - o:Distance(I.pos) / 3800, 0, 1) * 30 * I.k
            dp = dp + Vector(sin(a * 83), cos(a * 71), sin(a * 97 + 1)) * k * 0.5
            da = da + Angle(sin(a * 67) * k * 0.22, cos(a * 59) * k * 0.18, sin(a * 79) * k * 0.3)
        end
    end
    return dp, da
end

-- SCEAU (02/12, Toshi : « normalement c'est un sceau qui s'active ») : passe additive sur le papier d'un parchemin (sous-materiaux
-- choisis, les autres invisibles) : les traits de l'ecriture s'allument en bleu chakra, une bande claire court le long de
-- l'ecriture ; un eclat au centre quand il s'allume. k = 0..1 (allumage / extinction). Utilisee par le D, le C, le B et le A.
local SCEAUX = {}
local M_INVIS = Material("ark_bukijutsu/fx/bk_invisible")
local function MatSceau(nom)
    local m = SCEAUX[nom]
    if m then return m end
    m = CreateMaterial("ark_bk_sceau_" .. nom, "UnlitGeneric", { ["$basetexture"] = "ark_bukijutsu/fx/bk_sceau_" .. nom, ["$additive"] = "1",
        ["$model"] = nom == "a" and "0" or "1", ["$vertexcolor"] = nom == "a" and "1" or "0", ["$nocull"] = "1", ["$detail"] = "ark_bukijutsu/fx/bk_sceau_bande", ["$detailscale"] = "1",
        ["$detailblendmode"] = "0" })
    SCEAUX[nom] = m
    return m
end
A.MatSceau = MatSceau
-- allumage : monte en 0,12 s a partir de t1, s'eteint en 0,3 s a partir de t2
function A.SceauK(t, t1, t2)
    if t < t1 then return 0 end
    if t < t1 + 0.12 then return (t - t1) / 0.12 end
    if t < t2 then return 1 end
    return max(0, 1 - (t - t2) / 0.3)
end
local MT_BANDE = Matrix()
local function Bande(mat, t)                                                  -- la bande claire court le long de l'ecriture
    MT_BANDE:SetUnpacked(1, 0, 0, 0, 0, 1, 0, -((t * 0.9) % 1), 0, 0, 1, 0, 0, 0, 0, 1)
    mat:SetMatrix("$detailtexturetransform", MT_BANDE)
end
function A.Sceau(m, idx, nom, k, t, age, transf)                              -- (DS.Camera deja lue par le rang qui appelle)
    if k <= 0.01 or not IsValid(m) then return end
    local mat = MatSceau(nom)
    Bande(mat, t)
    if transf then mat:SetMatrix("$basetexturetransform", transf) end
    local n = m.ArkNbMat
    if not n then n = #(m:GetMaterials() or {}) m.ArkNbMat = n end
    for i = 0, n - 1 do render.MaterialOverrideByIndex(i, idx[i] and mat or M_INVIS) end
    local p = 0.75 + 0.25 * sin(t * 9)
    render.SetColorModulation(0.42 * k * p, 0.72 * k * p, 1.0 * k * p)
    m:DrawModel()
    render.SetColorModulation(1, 1, 1)
    render.MaterialOverrideByIndex()
    if age and age >= 0 and age < 0.2 then                                     -- eclat au centre quand le sceau s'allume
        local c = m:WorldSpaceCenter()
        local al = 230 * (1 - age / 0.2)
        Sprite(c.x, c.y, c.z, 10 + 60 * age, 0, 0, 0, 1, 1, al * 0.6, al * 0.85, al, 255)
        Emettre(M_ECLAT)
    end
end
-- eclairage des armes v3 : lumiere douce fixe (haut clair) + une lumiere directionnelle pour le reflet du metal
-- bka7 : ambiante 0,5-0,95 + directionnelle 1,5 = armes blanches (surexposees) ; maintenant ~1 au plus fort, comme le jeu
local LUM = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.62, 0.62, 0.66), dir = Vector(0.35, -0.3, -0.89):GetNormalized() } }
local SANS = {}
local function Lumiere(oui)
    if oui then
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.36, 0.37, 0.42)
        render.SetModelLighting(BOX_TOP, 0.56, 0.57, 0.6)
        render.SetModelLighting(BOX_FRONT, 0.44, 0.45, 0.5)
        render.SetModelLighting(BOX_BACK, 0.4, 0.41, 0.47)
        render.SetModelLighting(BOX_BOTTOM, 0.26, 0.27, 0.33)
        render.SetLocalModelLights(LUM)
    else
        render.SetLocalModelLights(SANS)
        render.SuppressEngineLighting(false)
    end
end
A.Lumiere = Lumiere

-- maillages des armes (un IMesh par sous-maillage, materiau v3 ; contour cel du modele garde) ; repli : ClientsideModel
local MESHES = {}
local function MaillagesType(mdl)
    if MESHES[mdl] ~= nil then return MESHES[mdl] end
    local ok, data = pcall(util.GetModelMeshes, mdl, 0, 0)
    if not ok or not data or #data == 0 then MESHES[mdl] = false return false end
    -- v3 : le contour cel du modele (coque de 0,15 u) est remplace par une coque plus epaisse (0,45 u) tiree du maillage meme :
    -- sommets pousses le long de la normale, faces retournees, materiau de contour du modele (texture du jeu x 0,35)
    local L = {}
    local matContour
    local c, r2 = ORIENT[mdl] and ORIENT[mdl].centre or Vector(0, 0, 0), 0
    for _, g in ipairs(data) do
        if g.material and string.find(g.material, "contour", 1, true) then matContour = Material(g.material) end
    end
    for _, g in ipairs(data) do
        local nom = g.material or ""
        if g.triangles and #g.triangles > 0 and not string.find(nom, "contour", 1, true) then
            local m = Mesh()
            m:BuildFromTriangles(g.triangles)
            for _, v in ipairs(g.triangles) do r2 = max(r2, (v.pos - c):LengthSqr()) end
            local mat = Material("ark_bukijutsu/v3/" .. string.GetFileFromFilename(nom))
            if mat:IsError() then mat = Material(nom) end
            L[#L + 1] = { mesh = m, mat = mat, nom = nom }
            if matContour and not matContour:IsError() then
                local T2 = {}
                local tr = g.triangles
                for i = 1, #tr - 2, 3 do
                    for _, j in ipairs({ i, i + 2, i + 1 }) do
                        local v = tr[j]
                        local n = v.normal or Vector(0, 0, 1)
                        T2[#T2 + 1] = { pos = v.pos + n * 0.45, normal = -n, u = v.u, v = v.v }
                    end
                end
                local mc = Mesh()
                mc:BuildFromTriangles(T2)
                L[#L + 1] = { mesh = mc, mat = matContour, contour = true, nom = "contour" }
            end
        end
    end
    L.rayon = sqrt(r2) + 0.5
    MESHES[mdl] = #L > 0 and L or false
    return MESHES[mdl]
end
A.MaillagesType = MaillagesType
local REPLI = {}
local function ModeleRepli(mdl, v3)
    local cle = mdl .. (v3 == false and "#ancien" or "")
    local a = REPLI[cle]
    if IsValid(a) then return a end
    a = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(a) then return end
    a:SetNoDraw(true)
    if v3 ~= false then
        for i, nom in ipairs(a:GetMaterials()) do
            if not string.find(nom, "contour", 1, true) then
                local v = "ark_bukijutsu/v3/" .. string.GetFileFromFilename(nom)
                if not Material(v):IsError() then a:SetSubMaterial(i - 1, v) end
            end
        end
    end
    REPLI[cle] = a
    return a
end
A.ModeleRepli = ModeleRepli
-- dessine n matrices d'un type (contours : les nc premieres seulement ont leur contour, nil = toutes) ; force_modele : ClientsideModel (vitrine du banc)
local function DessinerType(mdl, L, force_modele, v3, n, proche)
    n = n or #L
    if n == 0 then return 0 end
    local ms = not force_modele and MaillagesType(mdl)
    if ms then
        for _, s in ipairs(ms) do
            SetMat(s.mat)
            local im = s.mesh
            for k = 1, n do
                if not (s.contour and proche and not proche[k]) then
                    Pousse(L[k])
                    im:Draw()
                    Retire()
                end
            end
        end
        A.STATS.maillage = "IMesh"
        return n
    end
    local a = ModeleRepli(mdl, v3)
    if not IsValid(a) then return 0 end
    for k = 1, n do
        local m = L[k]
        a:SetModelScale(m:GetScale().x, 0)
        a:SetPos(m:GetTranslation())
        a:SetAngles(m:GetAngles())
        a:SetupBones()
        a:DrawModel()
    end
    if not force_modele then A.STATS.maillage = "ClientsideModel" end
    return n
end
A.DessinerType = DessinerType

-- ------------------------------------------------------------------------------------------------ detail
-- 0 = image de la V5 (un seul lanceur, jamais touche) ; 1 = deux lanceurs, ou camera a plus de 7 000 u ; 2 = trois et plus, ou plus de 11 000 u.
-- Retire : contour cel plus tot (il fait 0,8 u), morceaux des fils lointains (la courbe se tend), un fil sur deux loin de la camera.
-- niveau 0 : seulement ce qui fait moins d'un tiers de pixel sur un ecran de 2 560 (contour au-dela de 3 200 u, fils en 4 morceaux au-dela de 3 500 u)
local NIVEAUX = {
    [0] = { contour = 3200 ^ 2, ns = 4, dl = 3500 ^ 2, sur = 1 },
    { contour = 2200 ^ 2, ns = 4, dl = 1800 ^ 2, sur = 1 },
    { contour = 1500 ^ 2, ns = 4, dl = 1200 ^ 2, sur = 2 },
}
local ACTIFS = {}                                                          -- lancers en cours : [e] = instant du dernier dessin
local function Niveau(e, cx, cy, cz, Pl)
    local now, n = CurTime(), 0
    ACTIFS[e] = now
    for x, t in pairs(ACTIFS) do if now - t > 0.5 or not IsValid(x) then ACTIFS[x] = nil else n = n + 1 end end
    local qx, qy, qz = Pl.O.x, Pl.O.y, Pl.O.z
    if Pl.P then qx, qy, qz = (qx + Pl.P.x) * 0.5, (qy + Pl.P.y) * 0.5, (qz + Pl.P.z) * 0.5 end
    local d = sqrt((qx - cx) ^ 2 + (qy - cy) ^ 2 + (qz - cz) ^ 2)
    return (n >= 3 or d > 11000) and 2 or (n >= 2 or d > 7000) and 1 or 0
end
A.Niveau = Niveau

-- ------------------------------------------------------------------------------------------------ les 350 armes en nombres
local CLES = { "rot0", "ph", "Qx", "Qy", "Qz", "ts", "phi", "dv", "ho", "tl", "hh", "rf", "tc", "d3", "gx", "gy", "vu",
    "ax", "ay", "az", "bx", "by", "bz", "cx", "cy", "cz", "dx", "dy", "dz", "px", "py", "pz" }
local RESERVE = {}
local function Vierge() local D = {} for _, c in ipairs(CLES) do D[c] = {} end return D end
local function NouveauD()
    local D = table.remove(RESERVE) or Vierge()
    D.n, D.vise = 0, false
    return D
end
local FIL = {}                                                             -- fil : toutes, ou une sur trois (kunai, shuriken) ; main : 1 droite, 2 gauche
for i = 1, N do local f = TYPES[TYPE_DE[i]].fil FIL[i] = (f == true or (f == 2 and i % 3 == 0)) and ((i % 2 == 0) and 1 or 2) or 0 end
local R84 = math.rad(84)
local function Preparer(D, Pl, jusqu)
    local g = Pl.graine
    local O, f, r = Pl.O, Pl.f, Pl.r
    local fx, fy, fz, rx, ry = f.x, f.y, f.z, r.x, r.y
    local Cx, Cy, Cz = O.x - fx * 100, O.y - fy * 100, O.z - fz * 100 + 215
    local function h(i, k) return H_(i + 401 * k, g) end
    for i = D.n + 1, jusqu do
        local rang = (i % 3) + 1
        local th = (h(i, 1) * 2 - 1) * R84                                 -- angle depuis la verticale (eventail)
        local R = RANGS[rang] + (h(i, 2) - 0.5) * 40
        local a, b, c = sin(th) * R, cos(th) * R * 0.8, rang * 28 + 30 * h(i, 3)
        D.Qx[i], D.Qy[i], D.Qz[i] = Cx + rx * a - fx * c, Cy + ry * a - fy * c, Cz + b - fz * c
        D.rot0[i], D.ph[i] = h(i, 6) * 360, h(i, 7) * 6.28
        D.ts[i] = T_APP0 + (rang - 1) * 0.2 + abs(th) / R84 * 0.36 + 0.05 * h(i, 4)
        D.phi[i], D.dv[i], D.ho[i] = h(i, 5) * 2 * pi, 0.8 + 0.3 * h(i, 8), 30 + 200 * h(i, 9)
        D.tl[i], D.hh[i], D.rf[i] = T_LEVE + 0.06 * h(i, 10), 0.84 + 0.18 * h(i, 11), 0.34 + 0.14 * h(i, 12)
        D.tc[i], D.d3[i] = T_PLONGE + 0.04 * h(i, 13), 0.22 + 0.04 * h(i, 14)
        local ag, rg = h(i, 15) * 2 * pi, R_ZONE * 0.9 * sqrt(h(i, 16))
        D.gx[i], D.gy[i] = cos(ag) * rg, sin(ag) * rg
    end
    D.n = jusqu
end
local PX, PY, PZ, PH = 0, 0, 0, H_MAX                                      -- zone visee du lancer dessine
local function PosAnneau(D, i, t)
    local tl = D.tl[i]
    local a = D.phi[i] + OMEGA * (t - T_ENVOL)
    if t <= tl then
        local R = t <= T_LEVE and RayonAnneau(t) or R_ZONE * 0.5
        return PX + cos(a) * R, PY + sin(a) * R, PZ + D.ho[i], 4
    end
    local u = (t - tl) / D_LEVE
    if u > 1 then u = 1 end
    local w = 1 - (1 - u) ^ 2.2
    local R, ho = R_ZONE * 0.5 * (1 - w) + R_ZONE * D.rf[i] * w, D.ho[i]
    return PX + cos(a) * R, PY + sin(a) * R, PZ + ho + (D.hh[i] * PH - ho) * w, u < 1 and 5 or 6
end
-- au geste : depart, 2 points de controle et arrivee du vol en courbe, point haut de la plongee (constants ensuite)
local function Viser(D, Pl)
    local f = Pl.f
    local fx, fy, fz = f.x, f.y, f.z
    for i = 1, N do
        local ph, dv = D.ph[i], D.dv[i]
        local qx, qy, qz = D.Qx[i] + sin(T_ENVOL * 2.1 + ph) * 5, D.Qy[i] + cos(T_ENVOL * 1.7 + ph) * 5, D.Qz[i] + sin(T_ENVOL * 2.6 + ph * 1.3) * 5
        local x3, y3, z3 = PosAnneau(D, i, T_ENVOL + dv)
        local a = D.phi[i] + OMEGA * dv
        D.ax[i], D.ay[i], D.az[i] = qx, qy, qz
        D.bx[i], D.by[i], D.bz[i] = qx + fx * 520, qy + fy * 520, qz + fz * 520 + 220
        D.cx[i], D.cy[i], D.cz[i] = x3 + sin(a) * (R_ZONE * 1.1), y3 - cos(a) * (R_ZONE * 1.1), z3 + 70
        D.dx[i], D.dy[i], D.dz[i] = x3, y3, z3
        D.px[i], D.py[i], D.pz[i] = PosAnneau(D, i, D.tc[i])
    end
    D.vise = true
end
-- position a l'instant t (s apres T0) ; phase : 1 surgit, 2 eventail, 3 vol en courbe, 4 anneau, 5 montee, 6 en haut, 7 plongee ; nil : absente
local F0x, F0y, F0z = 1, 0, 0
local function Pos(D, i, t)
    if not D.vise or t < T_ENVOL then
        local x, ph = (t - D.ts[i]) / 0.14, D.ph[i]
        if x < 0 then return end
        local k = 0
        if x < 1 then k = 45 * (1 - x) ^ 2 end
        return D.Qx[i] - F0x * k + sin(t * 2.1 + ph) * 5, D.Qy[i] - F0y * k + cos(t * 1.7 + ph) * 5, D.Qz[i] - F0z * k + sin(t * 2.6 + ph * 1.3) * 5, x < 1 and 1 or 2
    end
    if t < D.ts[i] then return end
    local y, dv = t - T_ENVOL, D.dv[i]
    if y < dv then
        local x = (y / dv) ^ 1.08
        local w = 1 - x
        local a, b, c, d = w * w * w, 3 * w * w * x, 3 * w * x * x, x * x * x
        return D.ax[i] * a + D.bx[i] * b + D.cx[i] * c + D.dx[i] * d, D.ay[i] * a + D.by[i] * b + D.cy[i] * c + D.dy[i] * d, D.az[i] * a + D.bz[i] * b + D.cz[i] * c + D.dz[i] * d, 3
    end
    local tc = D.tc[i]
    if t < tc then return PosAnneau(D, i, t) end
    y = (t - tc) / D.d3[i]
    if y >= 1 then return end
    y = y * y * y                                                           -- V5 : accelere jusqu'au sol (t^3)
    local px, py, pz = D.px[i], D.py[i], D.pz[i]
    return px + (PX + D.gx[i] - px) * y, py + (PY + D.gy[i] - py) * y, pz + (PZ + 4 - pz) * y, 7
end

-- matrices de dessin (une par arme, reutilisees) et listes par type
local MX = {}
local PARTYPE, NPT, PROCHE = {}, {}, {}
for k = 1, #TYPES do PARTYPE[k], NPT[k], PROCHE[k] = {}, 0, {} end
local DEF = {}
for k, ty in ipairs(TYPES) do
    local o = ORIENT[ty.mdl]
    local pe = math.rad(o.penche or 0)
    DEF[k] = { mode = o.mode == "plat" and (o.plan == "z" and 4 or 5) or o.mode == "roule" and 6 or o.pointe == "z" and 3 or o.plan == "y" and 1 or 2,
        cx = o.centre.x, cy = o.centre.y, cz = o.centre.z, ech = ty.ech, cp = cos(pe), sp = sin(pe), tourne = o.tourne or o.roule or 0, haut = o.normale == "haut" }
    assert(DEF[k].mode ~= 2 or (o.plan == "z" and DEF[k].haut), "orientation " .. ty.mdl)
    assert((DEF[k].mode ~= 1 and DEF[k].mode ~= 3) or not DEF[k].haut, "orientation " .. ty.mdl)
end
local SY = DS.SIGNE_Y
local function Matrice(m, d, px, py, pz, Fx, Fy, Fz, age, rot0)              -- meme calcul que Base + MatriceArme
    local ux, uy, uz = -Fx * Fz, -Fy * Fz, 1 - Fz * Fz
    local l = ux * ux + uy * uy + uz * uz
    if l < 0.02 then ux, uy, uz = -Fx * Fy, 1 - Fy * Fy, -Fz * Fy l = ux * ux + uy * uy + uz * uz end
    l = 1 / sqrt(l)
    ux, uy, uz = ux * l, uy * l, uz * l
    local sx, sy, sz = uy * Fz - uz * Fy, uz * Fx - ux * Fz, ux * Fy - uy * Fx
    local mode = d.mode
    local Xx, Xy, Xz, Yx, Yy, Yz, Zx, Zy, Zz
    if mode == 1 then
        Xx, Xy, Xz, Yx, Yy, Yz = Fx, Fy, Fz, sx, sy, sz
        Zx, Zy, Zz = Xy * Yz - Xz * Yy, Xz * Yx - Xx * Yz, Xx * Yy - Xy * Yx
    elseif mode == 2 then
        Xx, Xy, Xz, Zx, Zy, Zz = Fx, Fy, Fz, ux, uy, uz
        Yx, Yy, Yz = Zy * Xz - Zz * Xy, Zz * Xx - Zx * Xz, Zx * Xy - Zy * Xx
    elseif mode == 3 then
        Zx, Zy, Zz, Xx, Xy, Xz = Fx, Fy, Fz, sx, sy, sz
        Yx, Yy, Yz = Zy * Xz - Zz * Xy, Zz * Xx - Zx * Xz, Zx * Xy - Zy * Xx
    else
        local th = math.rad(rot0 + d.tourne * age)
        local ct, st = cos(th), sin(th)
        if mode == 6 then
            Xx, Xy, Xz, Yx, Yy, Yz = Fx * ct + ux * st, Fy * ct + uy * st, Fz * ct + uz * st, sx, sy, sz
            Zx, Zy, Zz = Xy * Yz - Xz * Yy, Xz * Yx - Xx * Yz, Xx * Yy - Xy * Yx
        else
            local cp, sp = d.cp, d.sp
            local nx, ny, nz = ux * cp + sx * sp, uy * cp + sy * sp, uz * cp + sz * sp      -- normale du plat, un peu penchee
            local k = Fx * nx + Fy * ny + Fz * nz
            local qx, qy, qz = Fx - nx * k, Fy - ny * k, Fz - nz * k
            k = 1 / sqrt(qx * qx + qy * qy + qz * qz)
            qx, qy, qz = qx * k, qy * k, qz * k
            Xx, Xy, Xz = qx * ct + (ny * qz - nz * qy) * st, qy * ct + (nz * qx - nx * qz) * st, qz * ct + (nx * qy - ny * qx) * st
            if mode == 4 then
                Zx, Zy, Zz = nx, ny, nz
                Yx, Yy, Yz = Zy * Xz - Zz * Xy, Zz * Xx - Zx * Xz, Zx * Xy - Zy * Xx
            else
                Yx, Yy, Yz = nx, ny, nz
                Zx, Zy, Zz = Xy * Yz - Xz * Yy, Xz * Yx - Xx * Yz, Xx * Yy - Xy * Yx
            end
        end
    end
    local e, a, b, c = d.ech, d.cx, d.cy, d.cz
    local f = e * SY
    m:SetUnpacked(Xx * e, Yx * f, Zx * e, px - (Xx * a + Yx * b + Zx * c) * e, Xy * e, Yy * f, Zy * e, py - (Xy * a + Yy * b + Zy * c) * e,
        Xz * e, Yz * f, Zz * e, pz - (Xz * a + Yz * b + Zz * c) * e, 0, 0, 0, 1)
end

-- listes de l'image (nombres a la suite)
local TRAI, FL, POFS, ECL = {}, {}, {}, {}
-- fils de chakra : rubans face camera (un seul mesh.Begin), courbe main -> arme, mous a la sortie, tendus ensuite
local NSF = 7
local SEG = {}
for i = 1, 245 * NSF * 16 do SEG[i] = 0 end
local function Fils(n, cx, cy, cz, t, niv)
    local ns = 0
    for j = 1, n do
        local q = j * 8 - 8
        local ax, ay, az, bx, by, bz, mou, al = FL[q + 1], FL[q + 2], FL[q + 3], FL[q + 4], FL[q + 5], FL[q + 6], FL[q + 7], FL[q + 8]
        local dx, dy, dz = bx - ax, by - ay, bz - az
        local Lg = sqrt(dx * dx + dy * dy + dz * dz)
        local mx, my, mz = ax + dx * 0.5, ay + dy * 0.5, az + dz * 0.5
        local loin = (mx - cx) ^ 2 + (my - cy) ^ 2 + (mz - cz) ^ 2 > niv.dl
        if not (niv.sur > 1 and j % niv.sur == 0 and loin) and Vu(mx, my, mz, Lg * (0.5 + 0.13 * mou) + 4) then
            local lx, ly = dy, -dx
            local l = lx * lx + ly * ly
            if l < 1e-3 then lx, ly = 1, 0 else l = 1 / sqrt(l) lx, ly = lx * l, ly * l end
            local k = Lg * 0.07 * mou * sin(t * 6 + j)
            mx, my, mz = mx + lx * k, my + ly * k, mz - Lg * 0.10 * mou
            local px, py, pz = ax, ay, az
            local S = loin and niv.ns or NSF
            for s = 1, S do
                local x = s / S
                local w = 1 - x
                local a, b, c = w * w, 2 * w * x, x * x
                local x1, y1, z1 = ax * a + mx * b + bx * c, ay * a + my * b + by * c, az * a + mz * b + bz * c
                local ux, uy, uz = (px + x1) * 0.5, (py + y1) * 0.5, (pz + z1) * 0.5
                if Vu(ux, uy, uz, Lg / S * 0.75 + 3) then
                    local ex, ey, ez = cx - ux, cy - uy, cz - uz
                    local vx, vy, vz = x1 - px, y1 - py, z1 - pz
                    local sx, sy, sz = vy * ez - vz * ey, vz * ex - vx * ez, vx * ey - vy * ex
                    l = sx * sx + sy * sy + sz * sz
                    if l < 1e-6 then sx, sy, sz = 0, 0, 1.5 else l = 1.5 / sqrt(l) sx, sy, sz = sx * l, sy * l, sz * l end
                    local kc = (sqrt(ex * ex + ey * ey + ez * ez) - 40) / 160          -- bka9 : pres de la camera, les fils s'effacent
                    if kc > 0 then
                        if kc > 1 then kc = 1 end
                        local i = ns * 16
                        ns = ns + 1
                        SEG[i + 1], SEG[i + 2], SEG[i + 3], SEG[i + 4], SEG[i + 5], SEG[i + 6] = px, py, pz, x1, y1, z1
                        SEG[i + 7], SEG[i + 8], SEG[i + 9], SEG[i + 10], SEG[i + 11] = sx, sy, sz, (s - 1) / S * Lg / 60 - t * 1.6, x * Lg / 60 - t * 1.6
                        SEG[i + 12], SEG[i + 13] = al * (s == 1 and 0.6 or 1) * kc, al * kc
                    end
                end
                px, py, pz = x1, y1, z1
            end
        end
    end
    if ns == 0 then return end
    SetMat(M_FIL)
    local d = 0
    while d < ns do
        local lot = min(ns - d, 2000)
        M_Debut(QUADS, lot)
        for i = d * 16, (d + lot - 1) * 16, 16 do
            local ax, ay, az, bx, by, bz, sx, sy, sz, u0, u1, a0, a1 = SEG[i + 1], SEG[i + 2], SEG[i + 3], SEG[i + 4], SEG[i + 5], SEG[i + 6], SEG[i + 7], SEG[i + 8], SEG[i + 9],
                SEG[i + 10], SEG[i + 11], SEG[i + 12], SEG[i + 13]
            PO(ax + sx, ay + sy, az + sz) TC(0, u0, 0) CO(150, 205, 255, a0) AV()
            PO(bx + sx, by + sy, bz + sz) TC(0, u1, 0) CO(150, 205, 255, a1) AV()
            PO(bx - sx, by - sy, bz - sz) TC(0, u1, 1) CO(150, 205, 255, a1) AV()
            PO(ax - sx, ay - sy, az - sz) TC(0, u0, 1) CO(150, 205, 255, a0) AV()
        end
        M_Fin()
        d = d + lot
    end
end

-- position des mains du corps affiche
local function Main(corps, n1, n2)
    local b = corps:LookupBone(n1) or corps:LookupBone(n2)
    local m = b and corps:GetBoneMatrix(b)
    if not m then return end
    local _, _, _, x, _, _, _, y, _, _, _, z = m:Unpack()
    return x, y, z
end

-- parchemin geant DERRIERE elle : ruban de papier (kanji, dos vert) qui s'ouvre de part et d'autre, puis se referme
local NSg = 14
local RUB = {}
local function Ruban(mat, o, fx, fy, hh, r, g, b, dos)
    SetMat(mat)
    M_Debut(QUADS, NSg)
    local ox, oy = fx * o, fy * o
    for s = 0, NSg - 1 do
        local i = s * 4
        local x0, y0, z0, u0, x1, y1, z1, u1 = RUB[i + 1], RUB[i + 2], RUB[i + 3], RUB[i + 4], RUB[i + 5], RUB[i + 6], RUB[i + 7], RUB[i + 8]
        x0, y0, x1, y1 = x0 + ox, y0 + oy, x1 + ox, y1 + oy
        if dos then
            PO(x0, y0, z0 - hh) TC(0, u0, 1) CO(r, g, b, 255) AV()
            PO(x1, y1, z1 - hh) TC(0, u1, 1) CO(r, g, b, 255) AV()
            PO(x1, y1, z1 + hh) TC(0, u1, 0) CO(r, g, b, 255) AV()
            PO(x0, y0, z0 + hh) TC(0, u0, 0) CO(r, g, b, 255) AV()
        else
            PO(x0, y0, z0 + hh) TC(0, u0, 0) CO(r, g, b, 255) AV()
            PO(x1, y1, z1 + hh) TC(0, u1, 0) CO(r, g, b, 255) AV()
            PO(x1, y1, z1 - hh) TC(0, u1, 1) CO(r, g, b, 255) AV()
            PO(x0, y0, z0 - hh) TC(0, u0, 1) CO(r, g, b, 255) AV()
        end
    end
    M_Fin()
end
local function Parchemin(Pl, t)
    if t < T_PAPIER then return end
    local ouv
    if t < T_PAPIER + D_PAPIER then ouv = 1 - (1 - (t - T_PAPIER) / D_PAPIER) ^ 2.4
    elseif t < T_FERME then ouv = 1
    elseif t < T_FERME + 0.22 then ouv = 1 - (t - T_FERME) / 0.22
    else return end
    local f, r, O = Pl.f, Pl.r, Pl.O
    local fx, fy, rx, ry = f.x, f.y, r.x, r.y
    local Cx, Cy, Cz = O.x - fx * 150, O.y - fy * 150, O.z + 590              -- au-dessus de l'eventail (bka12)
    if not Vu(Cx, Cy, Cz, 275) then return end
    local Lh, hh = 230 * ouv, 34
    for s = 0, NSg do
        local x = -Lh + 2 * Lh * s / NSg
        local k, i = 30 * (1 - (x / 230) ^ 2), s * 4
        RUB[i + 1], RUB[i + 2], RUB[i + 3], RUB[i + 4] = Cx + rx * x - fx * k, Cy + ry * x - fy * k, Cz, (x + 230) / 460 * 2
    end
    Ruban(M_PAPIER, 0.4, fx, fy, hh, 255, 255, 255)
    Ruban(M_PAPIER_DOS, -0.4, fx, fy, hh, 235, 235, 235, true)
    local ks = A.SceauK(t, T_APP0 + 0.06, T_FERME)                            -- 02/12 : le sceau s'active (lueur + bande qui court)
    if ks > 0.01 then
        local mat = MatSceau("a")
        Bande(mat, t)
        local pk = (0.75 + 0.25 * sin(t * 9)) * ks * 255
        Ruban(mat, 0.8, fx, fy, hh, pk * 0.42, pk * 0.72, pk)
    end
    for s = 0, NSg, NSg do                                                     -- rouleaux aux deux bouts
        local x, y, z = RUB[s * 4 + 1], RUB[s * 4 + 2], RUB[s * 4 + 3]
        local dx, dy = Axes(x, y, z)
        dx, dy = dx * 9, dy * 9
        Coins(x - dx, y - dy, z + hh + 6, x + dx, y + dy, z + hh + 6, x + dx, y + dy, z - hh - 6, x - dx, y - dy, z - hh - 6, 0, 0, 0.06, 1, 200, 200, 200, 255)
    end
    Emettre(M_PAPIER_DOS)
end

-- dome de l'onde de choc : demi-ellipsoide (coque additive claire, puis meme coque en distorsion) ; cosinus prets
local NAD, NVD = 32, 6
local DCA, DSA, DCE, DSE = {}, {}, {}, {}
for k = 0, NAD do DCA[k], DSA[k] = cos(k / NAD * 2 * pi), sin(k / NAD * 2 * pi) end
for j = 0, NVD do DCE[j], DSE[j] = cos(j / NVD * pi / 2), sin(j / NVD * pi / 2) end
local function Dome(x, y, z, R, Hh, a, r, g, b)
    M_Debut(QUADS, NAD * NVD)
    for j = 0, NVD - 1 do
        local r0, r1, z0, z1, v0, v1 = DCE[j] * R, DCE[j + 1] * R, z + DSE[j] * Hh, z + DSE[j + 1] * Hh, 1 - j / NVD, 1 - (j + 1) / NVD
        for k = 0, NAD - 1 do
            local c0, s0, c1, s1, u0, u1 = DCA[k], DSA[k], DCA[k + 1], DSA[k + 1], k / NAD, (k + 1) / NAD
            PO(x + c0 * r0, y + s0 * r0, z0) TC(0, u0, v0) CO(r, g, b, a) AV()
            PO(x + c1 * r0, y + s1 * r0, z0) TC(0, u1, v0) CO(r, g, b, a) AV()
            PO(x + c1 * r1, y + s1 * r1, z1) TC(0, u1, v1) CO(r, g, b, a) AV()
            PO(x + c0 * r1, y + s0 * r1, z1) TC(0, u0, v1) CO(r, g, b, a) AV()
        end
    end
    M_Fin()
end

local BLANC = Color(255, 255, 255, 150)
local COUL = Color(255, 255, 255, 120)
local NUA = {}
-- armes, trainees, fils, pofs et eclats
local function Armes(e, Pl, D, t, cx, cy, cz, lan, niv)
    local O, f = Pl.O, Pl.f
    F0x, F0y, F0z = f.x, f.y, f.z
    if D.n < N then Preparer(D, Pl, t > T_APP0 - 0.03 and N or min(N, D.n + 90)) end
    if t < T_APP0 then return 0, 0 end
    if t > 4.75 then return 0, 0 end                                          -- dernier eclat : T_PLONGE + 0,04 + 0,26 + 0,5 s
    -- tout ce groupe peut-il toucher le champ ? eventail, mains, trajet du vol, anneau et zone
    local ox, oy, oz = O.x, O.y, O.z
    local corps = B.CorpsVisible and B.CorpsVisible(lan) or lan
    if not IsValid(corps) then corps = lan end
    local hx, hy, hz = Main(corps, "ValveBiped.Bip01_R_Finger1", "ValveBiped.Bip01_R_Hand")
    if not hx then local p = lan:GetPos() hx, hy, hz = p.x, p.y, p.z + 50 end
    local gx, gy, gz = Main(corps, "ValveBiped.Bip01_L_Finger1", "ValveBiped.Bip01_L_Hand")
    if not gx then gx, gy, gz = hx, hy, hz end
    local nn = 2
    NUA[1], NUA[2], NUA[3], NUA[4], NUA[5], NUA[6], NUA[7], NUA[8] = hx, hy, hz, 90, gx, gy, gz, 90
    if t < T_ENVOL + 1.1 then NUA[9], NUA[10], NUA[11], NUA[12] = ox - F0x * 160, oy - F0y * 160, oz + 290, 620 nn = 3 end
    if D.vise then
        local zh = t < T_LEVE - 0.02 and 230 or max(230, PH * 1.02)
        local i = nn * 4
        NUA[i + 1], NUA[i + 2], NUA[i + 3], NUA[i + 4] = PX, PY, PZ, R_ZONE + 160
        NUA[i + 5], NUA[i + 6], NUA[i + 7], NUA[i + 8] = PX, PY, PZ + zh, R_ZONE + 160
        nn = nn + 2
        if t < T_ENVOL + 1.1 then                                              -- vol en courbe : points de controle (une courbe reste dans leur enveloppe)
            NUA[i + 9], NUA[i + 10], NUA[i + 11], NUA[i + 12] = ox + F0x * 360, oy + F0y * 360, oz + 510, 620
            NUA[i + 13], NUA[i + 14], NUA[i + 15], NUA[i + 16] = PX, PY, PZ + 190, R_ZONE * 1.1 + R_ZONE + 200
            nn = nn + 2
        end
    end
    if not VuNuage(NUA, nn) then return 0, 0 end
    local nT, nF, nP, nE, nA = 0, 0, 0, 0, 0
    for k = 1, #TYPES do NPT[k] = 0 end
    local ph2, av = t * 0.25, t - T_ENVOL
    local fade = 1
    if t > T_IMPACT - 0.05 then fade = max(0, 1 - (t - T_IMPACT + 0.05) / 0.25) end
    local lc = niv.contour
    for i = 1, N do
        local x, y, z, ph = Pos(D, i, t)
        if x then
            nA = nA + 1
            local ts = D.ts[i]
            local k = TYPE_DE[i]
            local d = DEF[k]
            local vu = Vu(x, y, z, d.rayon)
            local tr = ph == 3 or ph == 5 or ph == 7
            if tr and not vu then vu = Vu(x, y, z, ph == 7 and 226 or 156) and 1 end
            if vu then
                local Fx, Fy, Fz
                if ph <= 2 then Fx, Fy, Fz = F0x, F0y, F0z
                elseif ph == 6 then Fx, Fy, Fz = PX + D.gx[i] - x, PY + D.gy[i] - y, PZ - z
                else
                    local x2, y2, z2 = Pos(D, i, t + 0.016)
                    if x2 then Fx, Fy, Fz = x2 - x, y2 - y, z2 - z else Fx, Fy, Fz = 0, 0, -1 end
                end
                local l = Fx * Fx + Fy * Fy + Fz * Fz
                if l < 1e-4 then Fx, Fy, Fz = F0x, F0y, F0z l = Fx * Fx + Fy * Fy + Fz * Fz end
                l = 1 / sqrt(l)
                Fx, Fy, Fz = Fx * l, Fy * l, Fz * l
                if vu == true then
                    local m = MX[i]
                    if not m then m = Matrix() MX[i] = m end
                    Matrice(m, d, x, y, z, Fx, Fy, Fz, ph <= 2 and ph2 or av, D.rot0[i])
                    local n = NPT[k] + 1
                    NPT[k] = n
                    PARTYPE[k][n] = m
                    PROCHE[k][n] = (x - cx) ^ 2 + (y - cy) ^ 2 + (z - cz) ^ 2 < lc
                end
                if tr then
                    local q, lo = nT * 6, ph == 7 and 220 or 150
                    nT = nT + 1
                    TRAI[q + 1], TRAI[q + 2], TRAI[q + 3], TRAI[q + 4], TRAI[q + 5], TRAI[q + 6] = x - Fx * 10, y - Fy * 10, z - Fz * 10, x - Fx * lo, y - Fy * lo, z - Fz * lo
                end
            end
            if t - ts < 0.3 then nP = nP + 1 POFS[nP] = i end
            local fi = FIL[i]
            if fi > 0 then
                local al = 175 * min(1, (t - ts) / 0.1) * fade
                if al > 4 then
                    local q = nF * 8
                    nF = nF + 1
                    if fi == 1 then FL[q + 1], FL[q + 2], FL[q + 3] = hx, hy, hz else FL[q + 1], FL[q + 2], FL[q + 3] = gx, gy, gz end
                    FL[q + 4], FL[q + 5], FL[q + 6], FL[q + 7], FL[q + 8] = x, y, z, ph <= 2 and 1 or (ph == 3 and 0.3 or 0.05), al
                end
            end
        elseif D.vise and t > T_PLONGE then
            local a4 = t - D.tc[i] - D.d3[i]                                   -- eclat + poussiere quand l'arme s'ecrase
            if a4 >= 0 and a4 < 0.5 then nE = nE + 1 ECL[nE] = i end
        end
    end
    local des = false
    for k = 1, #TYPES do if NPT[k] > 0 then des = true end end
    if des then
        Lumiere(true)
        local tout = lc == math.huge
        for k, ty in ipairs(TYPES) do DessinerType(ty.mdl, PARTYPE[k], nil, nil, NPT[k], not tout and PROCHE[k] or nil) end
        Lumiere(false)
    end
    if nT > 0 then
        SetMat(M_TR)
        for q = 0, nT * 6 - 6, 6 do
            V1:SetUnpacked(TRAI[q + 1], TRAI[q + 2], TRAI[q + 3])
            V2:SetUnpacked(TRAI[q + 4], TRAI[q + 5], TRAI[q + 6])
            Trait(V1, V2, 5, 0, 1, BLANC)
        end
    end
    Fils(nF, cx, cy, cz, t, niv)
    local g = Pl.graine
    for k = 1, nP do                                                           -- chaque arme surgit d'un pof avec un eclat
        local i = POFS[k]
        local a0, x, y, z = t - D.ts[i], D.Qx[i], D.Qy[i], D.Qz[i]
        if i % 2 == 0 then Pof(x, y, z, a0, 16, g + i) end
        if a0 < 0.1 then
            local al = 170 * (1 - a0 / 0.1)
            Sprite(x, y, z, 10 + 40 * a0, H_(i + 860, g) * 6, 0, 0, 1, 1, al, al, al * 0.95, 255)
            Emettre(M_ECLAT)
        end
    end
    for k = 1, nE do
        local i = ECL[k]
        local a4, x, y, z = t - D.tc[i] - D.d3[i], PX + D.gx[i], PY + D.gy[i], PZ + 4
        if a4 < 0.1 then
            local al = 150 * (1 - a4 / 0.1)
            Sprite(x, y, z + 10, 16 + 50 * a4, H_(i + 850, g) * 6, 0, 0, 1, 1, al, al * 0.94, al * 0.82, 255)
            Emettre(M_ECLAT)
        end
        if i % 3 == 0 then
            Fumee(x, y, z + 16 + 30 * a4, a4 / 0.5, 24 + 30 * a4, H_(i + 900, g) * 6, true, 214, 198, 170, 200)
            Emettre(M_FUMEE2)
        end
    end
    return nA, nF
end

local function Zone(Pl, t, g, cx, cy, cz)
    local H = PH
    -- 3. l'anneau se referme : poussiere qui tourne au sol, onde au contact
    local ac = t - (T_CONTACT - 0.25)
    if ac >= 0 and ac < (T_LEVE - T_CONTACT) + 0.9 then
        local ra, tour = RayonAnneau(min(t, T_LEVE)), OMEGA * (t - T_ENVOL)
        if Vu(PX, PY, PZ + 40, ra * 1.2 + 130) then
            for j = 1, 26 do
                local x = (ac - 0.03 * (j % 6)) / 1.0
                if x >= 0 and x < 1 then
                    local a0 = j / 26 * 2 * pi + tour
                    local rr = ra * (1.05 + 0.15 * H_(j + 70, g))
                    Fumee(PX + cos(a0) * rr, PY + sin(a0) * rr, PZ + 16 + 40 * x, x, 40 + 40 * x, H_(j + 80, g) * 6, true, 214, 200, 174, 180)
                end
            end
            Emettre(M_FUMEE2)
        end
        if ac > 0.25 and ac < 0.7 then
            local x = (ac - 0.25) / 0.45
            local r = R_ZONE * (0.6 + 0.6 * (1 - (1 - x) ^ 2))
            Couronne(M_ANNEAU, PX, PY, PZ + 3, r, 0, r - 40, 0, 48, 0, 1, 235, 225, 205, 200 * (1 - x))
        end
    end
    -- 4. montee tres haut : traits de vitesse vers le haut, tourbillon de poussiere qui monte
    local al_ = t - T_LEVE
    if al_ >= 0 and al_ < D_LEVE + 0.5 then
        NUA[1], NUA[2], NUA[3], NUA[4], NUA[5], NUA[6], NUA[7], NUA[8] = PX, PY, PZ, 520, PX, PY, PZ + H, 520
        if VuNuage(NUA, 2) then
            local u = Clamp(al_ / D_LEVE, 0, 1)
            local hz = H * 0.9 * (1 - (1 - u) ^ 2.2)
            local fade = al_ < D_LEVE and 1 or max(0, 1 - (al_ - D_LEVE) / 0.5)
            SetMat(M_TR)
            COUL.a = 120 * fade
            local tour = OMEGA * (t - T_ENVOL) * 0.5
            for j = 1, 30 do
                local a0 = j / 30 * 2 * pi + tour
                local rr = R_ZONE * (0.3 + 0.25 * H_(j + 130, g))
                local x, y = PX + cos(a0) * rr, PY + sin(a0) * rr
                local bas = max(0, hz - 600 - 700 * H_(j + 131, g))           -- V5 : traits plus longs (montee a 2 500 u)
                V1:SetUnpacked(x, y, PZ + hz - 20)
                V2:SetUnpacked(x, y, PZ + bas)
                Trait(V1, V2, 4 + 4 * H_(j + 132, g), 0, 1, COUL)
            end
            for j = 1, 18 do
                local x = (al_ - 0.02 * (j % 4)) / 1.2
                if x >= 0 and x < 1 then
                    local a0 = j / 18 * 2 * pi + x * 3
                    local rr = R_ZONE * (0.3 + 0.35 * H_(j + 90, g)) * (1 - 0.3 * x)
                    Fumee(PX + cos(a0) * rr, PY + sin(a0) * rr, PZ + 30 + H * 0.75 * x * (0.5 + 0.5 * H_(j + 95, g)), x, 55 + 45 * x, H_(j + 99, g) * 6, false, 226, 216, 196, 190)
                end
            end
            Emettre(M_FUMEE)
        end
    end
    -- 5. impact de rang A
    local af = t - T_IMPACT
    if af < 0 or af >= 3.7 then return end
    local Tz = PZ + 2
    NUA[1], NUA[2], NUA[3], NUA[4], NUA[5], NUA[6], NUA[7], NUA[8] = PX, PY, Tz, 2560, PX, PY, Tz + 1000, 1500
    if not VuNuage(NUA, 2) then return end
    local ouv = min(1, af / 0.06)
    local fond = af < 2.0 and 1 or max(0, 1 - (af - 2.0) / 1.0)
    if fond > 0 then
        Disque(PX, PY, Tz + 0.5, R_ZONE * 2.0 * (0.7 + 0.3 * ouv), H_(3, g) * 6, 240 * fond, 70, 55, 45)
        Emettre(M_FISSURES)
        Disque(PX, PY, Tz + 1, R_ZONE * 1.1 * (0.6 + 0.4 * ouv), H_(5, g) * 6, 255 * fond, 118, 106, 96)
        Emettre(M_CRATERE)
    end
    if af < 0.7 then                                                          -- dome : coque claire + distorsion jusqu'a 2 300 u (V5)
        local x = af / 0.7
        local R = 150 + 2150 * (1 - (1 - x) ^ 2.2)
        if Vu(PX, PY, Tz + R * 0.2, R * 1.03) then
            SetMat(M_DOME)
            Dome(PX, PY, Tz, R, R * 0.5, 170 * (1 - x) ^ 1.2, 255, 236, 205)  -- bka7 : 235 blanc pur (ecran blanc de pres)
            render.UpdateRefractTexture()
            M_REFR:SetFloat("$refractamount", 0.15 * (1 - x))
            SetMat(M_REFR)
            Dome(PX, PY, Tz, R * 0.98, R * 0.48, 255, 255, 255, 255)
        end
    end
    if af < 0.5 then
        local x = af / 0.5
        local r = R_ZONE * 0.3 + R_ZONE * 2.9 * (1 - (1 - x) ^ 2.6)
        Couronne(M_ANNEAU, PX, PY, Tz + 2, r, 0, r - 90 - 120 * x, 0, 48, 0, 1, 255, 255, 255, 255 * (1 - x) ^ 1.1)
    end
    if af > 0.06 and af < 1.2 then
        local x = (af - 0.06) / 1.14
        local r = R_ZONE * 0.5 + R_ZONE * 3.4 * (1 - (1 - x) ^ 2)
        Couronne(M_ANNEAU, PX, PY, Tz + 3, r, 0, r - 30, 0, 48, 0, 1, 230, 220, 200, 170 * (1 - x))
    end
    if af < 0.6 then
        local x = af / 0.6
        local r = R_ZONE * (0.55 + 0.45 * x)
        Couronne(M_ERUPTION, PX, PY, Tz, r * 1.18, R_ZONE * 1.2 * min(1, x * 3), r, 0, 16, H_(7, g) * 6, nil, 212, 192, 160, 240 * (1 - x) ^ 1.3)
        r = R_ZONE * (0.25 + 0.25 * x)
        Couronne(M_ERUPTION, PX, PY, Tz, r * 1.18, R_ZONE * 1.7 * min(1, x * 3), r, 0, 12, H_(8, g) * 6, nil, 226, 210, 182, 220 * (1 - x) ^ 1.3)
    end
    if af < 1.8 then
        for k = 1, 60 do
            local vz = 600 + 700 * H_(k + 47, g)
            local vie = (2 * vz / 1400) * 0.95
            local dz = 10 + vz * af - 700 * af * af
            if af < vie and dz > 2 then
                local ang = (k + H_(k + 41, g)) / 60 * 2 * pi
                local r = R_ZONE * 0.6 * H_(k + 49, g) + (300 + 600 * H_(k + 43, g)) * af
                Sprite(PX + cos(ang) * r, PY + sin(ang) * r, Tz + dz, 11 + 20 * H_(k + 53, g), af * (6 + 8 * H_(k + 59, g)), 0, 0, 1, 1, 150, 138, 122, 255 * min(1, (vie - af) / 0.2))
            end
        end
        Emettre(M_ROC)
    end
    -- colonne de poussiere (jusqu'a ~1 000 u) et jupe de poussiere qui s'etale
    if af < 1.75 then
        for k = 1, 22 do
            local x = (af - 0.03 * (k % 5)) / 1.6
            if x >= 0 and x < 1 then
                local ang = k / 22 * 2 * pi + H_(k + 120, g)
                local rr = R_ZONE * 0.4 * H_(k + 121, g)
                local hz = 50 + 680 * (1 - (1 - x) ^ 2) * (0.25 + 0.75 * (k / 22))
                Fumee(PX + cos(ang) * rr, PY + sin(ang) * rr, Tz + hz, x, 100 + 110 * x, H_(k + 122, g) * 6, true, 212, 196, 168, 225 * (1 - x) ^ 0.6)
            end
        end
        for k = 1, 40 do                                                    -- jupe : deux couronnes decalees (bka7 : perles separees)
            local x = (af - 0.02 * (k % 3)) / 1.6
            if x >= 0 and x < 1 then
                local ang = (k + H_(k + 30, g) * 0.9) / 40 * 2 * pi
                local r = R_ZONE * ((k % 2 == 0 and 0.3 or 0.5) + 1.2 * (1 - (1 - x) ^ 2.2) * (0.75 + 0.4 * H_(k + 40, g)))
                Fumee(PX + cos(ang) * r, PY + sin(ang) * r, Tz + 30 + 50 * x, x, 85 + 90 * x, H_(k + 60, g) * 6, true, 214, 198, 170, 215 * (1 - x) ^ 0.5)
            end
        end
        for k = 1, 48 do                                                    -- V5 : poussiere soufflee en anneau, au ras du sol
            local x = (af - 0.01 * (k % 4)) / 1.3
            if x >= 0 and x < 1 then
                local ang = (k + H_(k + 140, g) * 0.8) / 48 * 2 * pi
                local r = R_ZONE * (0.6 + 2.8 * (1 - (1 - x) ^ 2.6)) * (0.9 + 0.2 * H_(k + 141, g))
                Fumee(PX + cos(ang) * r, PY + sin(ang) * r, Tz + 25 + 40 * x, x, 120 + 110 * x, H_(k + 142, g) * 6, true, 216, 200, 172, 210 * (1 - x) ^ 0.7)
            end
        end
        Emettre(M_FUMEE2)
    end
    if af < 0.18 then
        local x = af / 0.18
        local al = 170 * (1 - x)
        Sprite(PX, PY, Tz + 90, R_ZONE * (0.7 + 0.6 * x), 0.3, 0, 0, 1, 1, al, al * 0.95, al * 0.85, 255)
        Emettre(M_ECLAIR)
    end
end

function A.Dessiner(e, t, cam)
    local t_deb = SysTime()
    local lan = e:GetLanceur()
    if not IsValid(lan) then return end
    local Pl = e.Pl
    if not Pl then
        local f = e:GetCap():Forward()
        Pl = { O = e:GetDepart(), f = f, r = Vector(f.y, -f.x, 0), graine = e:GetGraine() or 1 }
        e.Pl = Pl
    end
    local D = e.DA
    if not D then D = NouveauD() e.DA = D end
    local g = Pl.graine
    local cx, cy, cz = DS.Camera(cam)
    if e.PV and not Pl.P then Pl.P, Pl.H = e.PV.P, e.PV.H end
    if SuivreZone(Pl, e.PV, CurTime()) then D.vise = false end              -- 12/12 : zone suivie : vols recalcules vers elle
    if Pl.P then
        local P = Pl.P
        PX, PY, PZ, PH = P.x, P.y, P.z, Pl.H or H_MAX
        if not D.vise then
            if D.n < N then Preparer(D, Pl, N) end
            Viser(D, Pl)
        end
    end
    -- 1. apparition derriere elle : fumee d'invocation en eventail, parchemin, un pof et un eclat par arme
    if t >= 0 and t < 1.4 then
        local O, f, r = Pl.O, Pl.f, Pl.r
        local fx, fy, fz, rx, ry = f.x, f.y, f.z, r.x, r.y
        local bx, by, bz = O.x - fx * 100, O.y - fy * 100, O.z - fz * 100 + 215
        if t < 0.5 then Pof(bx, by, bz + 40, t, 110, g + 3) end
        if Vu(bx - fx * 100, by - fy * 100, bz + 100, 520) then
            for j = 1, 15 do
                local x = (t - 0.03 * (j % 5)) / 1.15
                if x >= 0 and x < 1 then
                    local th = math.rad(((j - 1) / 14 * 2 - 1) * 84)
                    local R = 300 + 60 * H_(j + 11, g)
                    local a, b, c = sin(th) * R, cos(th) * R * 0.8, 80 + 40 * H_(j + 21, g)
                    Fumee(bx + rx * a - fx * c, by + ry * a - fy * c, bz + b - fz * c, x, 40 + 26 * x, H_(j + 40, g) * 6, false, 238, 236, 246, 220)
                end
            end
            Emettre(M_FUMEE)
        end
    end
    Parchemin(Pl, t)
    local nA, nF = Armes(e, Pl, D, t, cx, cy, cz, lan, NIVEAUX[A.Niveau(e, cx, cy, cz, Pl)])
    if Pl.P then Zone(Pl, t, g, cx, cy, cz) end
    local dt = (SysTime() - t_deb) * 1000
    local S = A.STATS
    S.n, S.somme, S.max = S.n + 1, S.somme + dt, max(S.max, dt)
    S.armes, S.fils = max(S.armes, nA), max(S.fils, nF)
end

function A.Retirer(e)
    ACTIFS[e] = nil
    if e.DA then if #RESERVE < 3 then RESERVE[#RESERVE + 1] = e.DA end e.DA = nil end
end

-- preparation a l'entree en jeu : un maillage, 70 matrices ou un tableau par image
for k, ty in ipairs(TYPES) do DEF[k].rayon = 120 end
for k, ty in ipairs(TYPES) do
    DS.Etape(function() local L = MaillagesType(ty.mdl) if L then DEF[k].rayon = L.rayon * ty.ech + 1 end end)
end
for k = 1, 5 do DS.Etape(function() for i = (k - 1) * 70 + 1, k * 70 do MX[i] = MX[i] or Matrix() end end) end
for k = 1, 2 do DS.Etape(function() local D = Vierge() for _, c in ipairs(CLES) do for i = 1, N do D[c][i] = 0 end end RESERVE[#RESERVE + 1] = D end) end
DS.Etape(function() for i = 1, 2100 do TRAI[i], FL[i] = 0, 0 end for i = 1, N do POFS[i], ECL[i] = 0, 0 end end)
DS.Etape(function() for _, x in ipairs({ "a", "scr", "c2", "skt03" }) do MatSceau(x) end end)
DS.Sons({ "s_dokubomb.wav", "s_makimono_open2.wav", "s_pl_se_turn.wav", "s_reppu.wav", "s_pl_se_shuriken.wav", "s_kunai_swing.wav", "s_pl_se_karamatsu.wav", "s_pl_se_wing.wav",
    "s_pl_se_gatsuga_fire.wav", "s_sword_swing.wav", "s_pl_se_swing_revs_01.wav", "s_pl_se_homing.wav", "s_pl_se_chain.wav", "s_pl_se_kamatari1.wav", "s_pl_se_senko.wav",
    "s_kunai_hitwall.wav", "s_pl_se_hit_kunai_00.wav", "s_pl_se_hit_kunai_01.wav", "s_pl_se_swing_revs_00.wav", "s_boss_hit_heavy1.wav", "s_boss_strikeground.wav", "s_pl_se_yatai2.wav",
    "s_boss_ironballhitl.wav", "s_boss_rockcrackdeep_00.wav", "s_pl_se_break_rock_01.wav", "s_pl_se_groundhit2.wav" })

