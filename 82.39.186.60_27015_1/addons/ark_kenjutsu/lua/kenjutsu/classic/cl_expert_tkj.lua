-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_tkj.lua
-- ═══════════════════════════════════════════════════════════════
--  ENCHAINEMENT AERIEN — les effets, chez chaque client
-- ═══════════════════════════════════════════════════════════════
--
-- Le serveur (sv_expert_tkj.lua) envoie un evenement par moment de la
-- figure ; ici, les trainees de foudre qui suivent le lanceur, les marques
-- au sol pendant la montee, le contact de chaque coupe, l'impact final et
-- les sons. Rien ne vit sans fin : chaque effet porte son echeance, chaque
-- son sa duree, et l'arret de la figure coupe ce qui reste.
--
-- Aucune camera n'est remplacee : une secousse d'ecran a l'impact, rien de
-- plus.

if not CLIENT then return end
local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert
X.TKJ = X.TKJ or {}
if X.TKJ.Visuel and X.TKJ.Visuel.Clear then X.TKJ.Visuel.Clear() end
local F = { Traces = {}, Sols = {}, Sons = {} }
X.TKJ.Visuel = F

local NET = "arkaia_ken_expert_tkj"
local ARRET, CHARGE, ELAN, PASSE, COUPE, SOMMET, PLONGEE, IMPACT = 0, 1, 2, 3, 4, 5, 6, 7

local PORTEE = 2500 * 2500
local MAX_TRACES = 48          -- trainees suivies en meme temps, tous lanceurs
local MAX_SONS = 32
local VIE_TRAINEE = 6          -- une trainee posee reste, puis s'eteint
local VIE_SUIVIE = 3           -- une trainee qui suit le lanceur, au plus
local FIN_IMPACT = .4          -- a l'impact, les trainees s'effacent en 0,4 s
local FONDU = .25              -- la trainee dessinee palit sur ses 0,25 s
local MARQUES_PAS = .32        -- deux marques au sol toutes les 0,32 s
local RELACHE = .045           -- un son s'eteint en fondu, pas d'un coup

-- Les systemes se nomment comme au serveur et doivent figurer parmi les
-- assets publies (sh_expert.lua) : un nom absent n'est pas joue.
local PUBLIES = {}
for _, nom in pairs(X.Particule) do PUBLIES[nom] = true end
local function Publie(nom) return PUBLIES[nom] and nom or nil end
local SYS = {
    trainee = X.Particule.Arkaia_TKJ_MC_Raiton_Large_v2,
    elan = X.Particule.ark_hfix5_h_jump_child_5,
    sol = X.Particule.ark_hfix5_h_ground,
    offre = X.Particule.ark_hfix5_h_offer,
    debris = X.Particule.ark_hfix5_h_debris,
    eclat = Publie("arkaia_raiton_punch_first_hit"),
    crevasse = Publie("arkaia_raiton_kirin_bigimpact_floor"),
    marque = Publie("arkaia_kenexpert_mc_trail_raiton_add"),
    contact = Publie("arkaia_17_hitpack_4"),
}
for _, pcf in ipairs({ "arkaia_kenexpert_tkj_mc_raiton_large_v2.pcf", "arkaia_kenexpert_multiclonage.pcf" }) do
    if not (ArkParticles_LoadedPCFs and ArkParticles_LoadedPCFs[pcf]) and file.Exists("particles/" .. pcf, "GAME") then
        game.AddParticles("particles/" .. pcf)
    end
end
for _, nom in pairs(SYS) do PrecacheParticleSystem(nom) end

-- LES MARQUES INVISIBLES (21/11/2026). Elan, sol, offrande et debris viennent
-- du pcf v5 de la Percee du Faucon, dont les copies `arkaia_ken_classic/
-- dependencies/` n'ont jamais ete publiees : rien ne s'affichait et la console
-- criait « unimplemented sprite renderer ». Meme choix que la Percee
-- (cl_native_tech_vfx.lua) : le v6 repare s'il est publie, sinon un effet
-- COMPLET du meme pack, que `ark_ken_tkj_effets 0` remet (retour en arriere).
local PACK = {
    elan = { "h_jump_child_5", "arkaia_classic_ark_tombeau_jump_v1" },
    sol = { "h_ground", "arkaia_classic_ark_tombeau_ground_v1" },
    offre = { "h_offer", "arkaia_classic_ark_t_offer_v2" },
    debris = { "h_debris", "arkaia_classic_ark_tombeau_debris_v1" },
}
F.Pack = PACK
local effets
--- Le systeme d'une marque : v6 publie, sinon un effet complet, sinon le v5.
function F.Marque(cle)
    effets = effets or GetConVar("ark_ken_tkj_effets")
    -- Charge le v5, le v6 s'il existe, et les pcf des replis.
    local N = K.NativeTechVFX
    if N and N.Preload then N.Preload() end
    if N and N.v6 then
        if not effets or effets:GetBool() then return "arkaia_classic_ark_hfix6_" .. PACK[cle][1] end
        N.ChargerRepli()
    end
    return PACK[cle][2]
end

-- Sons : chemin, volume, niveau, duree de repli.
local SONS = {
    charge = { X.Son.tkj_charge, .65, 85, .30 },
    launch = { X.Son.tkj_launch, .8, 85, .27 },
    pass_1 = { X.Son.tkj_pass_1, .85, 85, .36 },
    pass_2 = { X.Son.tkj_pass_2, .85, 85, .36 },
    hit_1 = { X.Son.tkj_hit_1, .7, 85, .22 },
    hit_2 = { X.Son.tkj_hit_2, .7, 85, .22 },
    hit_3 = { X.Son.tkj_hit_3, .7, 85, .22 },
    summit = { X.Son.tkj_summit, .75, 85, .28 },
    dive = { X.Son.tkj_dive, .78, 85, 1.2 },
    impact = { X.Son.tkj_impact, .9, 90, 1.25 },
    tail = { X.Son.tkj_tail, .65, 85, 2.5 },
}
for _, r in pairs(SONS) do
    util.PrecacheSound(r[1])
    local d = SoundDuration and SoundDuration(r[1])
    if d and d > 0 and d <= 8 then r[4] = d end
end
local PASSES = { "pass_1", "pass_2" }
local COUPES = { "hit_1", "hit_2", "hit_3" }
-- Ceux qui finissent leur vie apres une fin normale de la figure.
local APRES_FIN = { impact = true, tail = true }

-- Constantes de dessin et de travail (jamais recreees a l'image).
local BEAM = Material("sprites/physbeam")
local LARGE = Color(45, 125, 255, 255)
local COEUR = Color(165, 225, 255, 255)
local MONTE = Vector(0, 0, 100)
local DESCEND = Vector(0, 0, 220)
local DIR = Angle(0, 0, 0)
local TRACE_RES = {}
local TRACE = { mask = MASK_SOLID_BRUSHONLY, output = TRACE_RES }

local function Proche(pos)
    local vue = LocalPlayer()
    return IsValid(vue) and vue:EyePos():DistToSqr(pos) < PORTEE
end

local function Centre(e, repli)
    return IsValid(e) and e:WorldSpaceCenter() or repli
end

--- Un systeme pose dans le monde, avec sa fin garantie (ARK_PARTICULES).
-- LA TRAINE NE DEPASSE PAS UNE SECONDE. Par defaut, ce qui reste d'un systeme
-- n'est detruit que 5 s apres sa fin : les eclats de l'impact trainaient au sol
-- bien apres la figure (« les particules ont du mal a s'enlever »).
local TRAINE = { traine = 1 }
local function Poser(nom, pos, ang, duree, cp1)
    if not nom or not ARK_PARTICULES or not ARK_PARTICULES.PoserLocal then return nil end
    local serie, fx = ARK_PARTICULES.PoserLocal(nom, pos, ang or angle_zero, duree, TRAINE)
    if not serie then return nil end
    if cp1 and fx and fx:IsValid() then fx:SetControlPoint(1, cp1) end
    return serie, fx
end

-- ── LES SONS ──────────────────────────────────────────────────────────────

local function Taire(i)
    local r = F.Sons[i]
    if r.patch then r.patch:Stop() end
    table.remove(F.Sons, i)
end

local function Son(cle, e, owner)
    local r = SONS[cle]
    if not r or not r[1] or not IsValid(e) or not Proche(e:GetPos()) then return end
    if #F.Sons >= MAX_SONS then Taire(1) end
    local patch = CreateSound(e, r[1])
    if not patch then return end
    patch:SetSoundLevel(r[3])
    patch:PlayEx(r[2], 100)
    F.Sons[#F.Sons + 1] = { patch = patch, owner = owner, cle = cle, fin = CurTime() + r[4] }
end

local function Relacher(owner, cle)
    for _, r in ipairs(F.Sons) do
        if r.owner == owner and r.cle == cle and not r.relache then
            r.relache = true
            r.patch:ChangeVolume(0, RELACHE)
            r.fin = math.min(r.fin, CurTime() + RELACHE)
        end
    end
end

-- ── LES TRAINEES ──────────────────────────────────────────────────────────

local function Retirer(i)
    local r = F.Traces[i]
    -- UNE TRAINEE RETIREE DISPARAIT TOUT DE SUITE. Couper seulement l'emission
    -- laissait la grosse trainee raiton finir sa vie la ou elle etait, plusieurs
    -- secondes apres l'impact. Le faisceau dessine garde, lui, son fondu.
    if r.fx and r.fx:IsValid() then r.fx:StopEmissionAndDestroyImmediately() end
    if r.serie and ARK_PARTICULES and ARK_PARTICULES.EteindreLocal then ARK_PARTICULES.EteindreLocal(r.serie) end
    table.remove(F.Traces, i)
end

local function Trainee(owner, a, b, vie, suivie)
    if not SYS.trainee or not Proche(a) then return end
    if #F.Traces >= MAX_TRACES then Retirer(1) end
    local serie, fx = Poser(SYS.trainee, a, angle_zero, vie, b)
    F.Traces[#F.Traces + 1] = { owner = owner, a = a, b = b, fin = CurTime() + vie,
        suivie = suivie, serie = serie, fx = fx }
end

--- La trainee qui suivait le lanceur se fige la ou il est.
local function Figer(owner)
    for _, r in ipairs(F.Traces) do
        if r.owner == owner and r.suivie then
            r.suivie = false
            r.b = Centre(owner, r.b)
            r.fin = math.min(r.fin, CurTime() + VIE_SUIVIE)
        end
    end
end

local function OterSuivies(owner)
    for i = #F.Traces, 1, -1 do
        local r = F.Traces[i]
        if r.owner == owner and r.suivie then Retirer(i) end
    end
end

-- ── L'IMPACT ──────────────────────────────────────────────────────────────

local function Impact(pos, normale, touche)
    if not Proche(pos) then return end
    -- Les enfants des marques d'atterrissage viennent du pack de la Percee.
    if K.NativeTechVFX and K.NativeTechVFX.Preload then K.NativeTechVFX.Preload() end
    local ang = normale:Angle()
    ang:RotateAroundAxis(ang:Right(), -90)
    local p = pos + normale * 4
    local cp1 = p + ang:Forward() * 80
    Poser(F.Marque("sol"), p, ang, 1.4, cp1)
    Poser(F.Marque("offre"), p, ang, 1.8, cp1)
    Poser(F.Marque("debris"), p, ang, 1.4, cp1)
    if touche then Poser(SYS.eclat, p, ang, 1.5) end
    Poser(SYS.crevasse, p, ang, 3)
    util.ScreenShake(pos, 5, 20, .35, 700)
end

-- ── LES EVENEMENTS ────────────────────────────────────────────────────────

local function Arret(owner, naturel)
    F.Sols[owner] = nil
    for i = #F.Traces, 1, -1 do
        if F.Traces[i].owner == owner then Retirer(i) end
    end
    for i = #F.Sons, 1, -1 do
        local r = F.Sons[i]
        if r.owner == owner and not (naturel and APRES_FIN[r.cle]) then Taire(i) end
    end
end

net.Receive(NET, function()
    local genre = net.ReadUInt(3)
    local owner, victime = net.ReadEntity(), net.ReadEntity()
    local a = net.ReadVector()
    local b, index, drapeau, duree
    if genre == COUPE or genre == PLONGEE or genre == IMPACT then b = net.ReadVector() end
    if genre == PASSE or genre == COUPE then index = net.ReadUInt(8) end
    if genre == COUPE or genre == IMPACT or genre == ARRET then drapeau = net.ReadBool() end
    if genre == ELAN then duree = net.ReadFloat() end

    if genre == ARRET then Arret(owner, drapeau) return end
    if not IsValid(owner) then return end
    local now = CurTime()
    if genre == CHARGE then
        Poser(F.Marque("elan"), a, angle_zero, .55)
        Son("charge", owner, owner)
    elseif genre == ELAN then
        Poser(F.Marque("elan"), a, angle_zero, .8)
        F.Sols[owner] = { origine = a, prochain = now, fin = now + duree, index = 0 }
        Son("launch", owner, owner)
        Trainee(owner, Centre(owner, a), nil, VIE_SUIVIE, true)
    elseif genre == PASSE then
        Figer(owner)
        Trainee(owner, a, nil, VIE_SUIVIE, true)
        Son(PASSES[(index - 1) % #PASSES + 1], owner, owner)
    elseif genre == COUPE then
        OterSuivies(owner)
        Trainee(owner, a, b, VIE_TRAINEE, false)
        if drapeau then
            if IsValid(victime) and Proche(victime:GetPos()) then Poser(SYS.contact, victime:WorldSpaceCenter(), angle_zero, .35) end
            Son(COUPES[(index - 1) % #COUPES + 1], victime, owner)
        end
    elseif genre == SOMMET then
        F.Sols[owner] = nil
        Trainee(owner, a, nil, VIE_SUIVIE, true)
        Son("summit", owner, owner)
    elseif genre == PLONGEE then
        F.Sols[owner] = nil
        OterSuivies(owner)
        Trainee(owner, a, b, VIE_TRAINEE, false)
        Trainee(owner, b, nil, VIE_SUIVIE, true)
        Son("dive", owner, owner)
    elseif genre == IMPACT then
        Figer(owner)
        for _, r in ipairs(F.Traces) do
            if r.owner == owner then r.fin = math.min(r.fin, now + FIN_IMPACT) end
        end
        Relacher(owner, "dive")
        Son("impact", victime, owner)
        Son("tail", victime, owner)
        Impact(a, b, drapeau)
    end
end)

-- ── CHAQUE IMAGE ──────────────────────────────────────────────────────────

local function Marques(owner, g, now)
    g.prochain = now + MARQUES_PAS
    for _ = 1, 2 do
        g.index = g.index + 1
        DIR.y = (g.index * 137.5) % 360
        local centre = g.origine + DIR:Forward() * (160 + (g.index % 4) * 100)
        TRACE.start = centre + MONTE
        TRACE.endpos = centre - DESCEND
        util.TraceLine(TRACE)
        if TRACE_RES.Hit and not TRACE_RES.StartSolid then
            local pos = TRACE_RES.HitPos + TRACE_RES.HitNormal * 4
            local cote = DIR:Right() * 35
            Poser(SYS.marque, pos - cote, angle_zero, .48, pos + cote)
        end
    end
end

hook.Add("Think", "ArkaiaKenExpertTKJ", function()
    if not next(F.Sols) and #F.Traces == 0 and #F.Sons == 0 then return end
    local now = CurTime()
    for owner, g in pairs(F.Sols) do
        if not IsValid(owner) or not owner:Alive() or now >= g.fin then F.Sols[owner] = nil
        elseif now >= g.prochain and Proche(g.origine) then Marques(owner, g, now) end
    end
    for i = #F.Traces, 1, -1 do
        local r = F.Traces[i]
        if now >= r.fin or not IsValid(r.owner) or not r.owner:Alive() then
            Retirer(i)
        elseif r.fx and r.fx:IsValid() then
            r.fx:SetControlPoint(0, r.a)
            r.fx:SetControlPoint(1, r.suivie and r.owner:WorldSpaceCenter() or r.b)
        end
    end
    for i = #F.Sons, 1, -1 do
        if now >= F.Sons[i].fin then Taire(i) end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "ArkaiaKenExpertTKJ", function(depth, sky)
    if depth or sky then return end
    if #F.Traces == 0 then return end
    local now = CurTime()
    render.SetMaterial(BEAM)
    for _, r in ipairs(F.Traces) do
        if IsValid(r.owner) then
            local fin = r.suivie and r.owner:WorldSpaceCenter() or r.b
            if fin then
                local alpha = math.Clamp((r.fin - now) / FONDU, 0, 1) * 255
                LARGE.a = alpha * .7
                COEUR.a = alpha
                render.DrawBeam(r.a, fin, 260, 0, 1, LARGE)
                render.DrawBeam(r.a, fin, 88, 0, 1, COEUR)
            end
        end
    end
end)

function F.Clear()
    F.Sols = {}
    for i = #F.Traces, 1, -1 do Retirer(i) end
    for i = #F.Sons, 1, -1 do Taire(i) end
end
hook.Add("PostCleanupMap", "ArkaiaKenExpertTKJ", F.Clear)
hook.Add("ShutDown", "ArkaiaKenExpertTKJ", F.Clear)

