-- oink.industries
-- lua source: addons/ark_maladie/lua/ark_maladie/cl_maladie_gaz.lua
-- ───────────────────────────────────────────────────────────────
-- LE GAZ A L'ECRAN.
--
--  On ne remplit pas 300 m de particules : le gaz se joue AUTOUR DE LA CAMERA. Un
--  petit nombre de bouffees en anneau, dans la zone, a budget fixe, plus le nuage
--  du point de pose pour qui le voit de loin. Tout passe par ARK_PARTICULES (budget
--  client, fin garantie) et aucun hook de dessin n'existe : un seul timer lent, cree
--  a la premiere bonbonne et retire a la derniere. Sans evenement, ce fichier ne
--  coute rien.
--
--  Le voile d'ecran est un effet ARK_FX. AUCUNE cvar : brouillard, bloom, details et
--  rendu natif de la carte n'ont pas a bouger.
-- ───────────────────────────────────────────────────────────────

ARK_MALADIE = ARK_MALADIE or {}
local T = ARK_MALADIE
local Cfg = T.Config

local TIMER_GAZ = "ArkMaladie_Gaz"
local registre = {}
local voile              -- vague dont le voile est affiche, nil si aucun
local posBouffee = Vector()
local OPTS_BOUFFEE = { traine = Cfg.gaz.traine_bouffee }
local OPTS_NUAGE   = { traine = Cfg.gaz.nuage_traine }

local function CouperVoile()
    if not voile then return end
    voile = nil
    if ARK_FX and ARK_FX.CouperLocal then ARK_FX.CouperLocal(Cfg.gaz.fx_teinte) end
end

-- ARK_FX fait REPARTIR un effet relance : le rejouer a chaque passage ferait
-- clignoter l'ecran. Une seule pose par sejour, jusqu'a la fin de la bonbonne ;
-- la vague suivante seule la renouvelle.
local function PoserVoile(vague, fin)
    if voile == vague then return end
    voile = vague
    if ARK_FX and ARK_FX.JouerLocal then
        ARK_FX.JouerLocal(Cfg.gaz.fx_teinte, vague.teinte, math.max(1, fin - CurTime()))
    end
end

local function Bouffees(cx, cy, cz, zx, zy, zz, rayon, h)
    local g = Cfg.gaz
    local depart = math.random() * math.pi * 2
    local pas = math.pi * 2 / g.bouffees
    for i = 1, g.bouffees do
        local a = depart + i * pas
        local r = math.Rand(g.anneau_min, g.anneau_max)
        local x, y = cx + math.cos(a) * r, cy + math.sin(a) * r
        local z = cz - g.hauteur
        if T.DansCylindre(x, y, z, zx, zy, zz, rayon, h) then
            posBouffee.x, posBouffee.y, posBouffee.z = x, y, z
            ARK_PARTICULES.PoserLocal(g.systeme, posBouffee, angle_zero, g.duree_bouffee, OPTS_BOUFFEE)
        end
    end
end

function T.GazPasse()
    local lp = LocalPlayer()
    if not IsValid(lp) or not T.Actif() or not ARK_PARTICULES then CouperVoile() return end

    local g = Cfg.gaz
    local cam = lp:EyePos()
    local cx, cy, cz = cam.x, cam.y, cam.z
    local now = CurTime()
    local loin2 = g.nuage_distance * g.nuage_distance

    local meilleure, ent0, zx, zy, zz
    for ent in pairs(registre) do
        if IsValid(ent) then
            local v = Cfg.diffusion.vagues[ent:GetVague()]
            if v then
                local pos = ent:GetPos()
                local x, y, z = pos.x, pos.y, pos.z
                local dx, dy, dz = cx - x, cy - y, cz - z
                if dx * dx + dy * dy + dz * dz <= loin2 and now >= (ent.ArkProchainNuage or 0) then
                    ent.ArkProchainNuage = now + g.nuage_cadence
                    ARK_PARTICULES.PoserLocal(g.systeme, pos, angle_zero, g.nuage_duree, OPTS_NUAGE)
                end
                if T.DansCylindre(cx, cy, cz, x, y, z, ent:GetRayon(), ent:GetDemiHauteur())
                    and (not meilleure or v.teinte > meilleure.teinte) then
                    meilleure, ent0, zx, zy, zz = v, ent, x, y, z
                end
            end
        else
            registre[ent] = nil
        end
    end

    -- Plusieurs bonbonnes partagent le meme budget : une seule zone joue l'anneau.
    if not meilleure then CouperVoile() return end
    Bouffees(cx, cy, cz, zx, zy, zz, ent0:GetRayon(), ent0:GetDemiHauteur())

    local mort = not lp:Alive() or (ARK_EstModeStaff and ARK_EstModeStaff(lp))
    if mort then CouperVoile() else PoserVoile(meilleure, ent0:GetFin()) end
end

function T.GazAjouter(ent)
    registre[ent] = true
    if not timer.Exists(TIMER_GAZ) then
        timer.Create(TIMER_GAZ, Cfg.gaz.cadence, 0, T.GazPasse)
    end
end

function T.GazRetirer(ent)
    registre[ent] = nil
    if not next(registre) then
        timer.Remove(TIMER_GAZ)
        CouperVoile()
    end
end

