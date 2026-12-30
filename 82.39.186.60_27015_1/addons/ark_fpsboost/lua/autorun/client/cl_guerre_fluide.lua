-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_guerre_fluide.lua
-- ───────────────────────────────────────────────────────────────
-- GUERRE FLUIDE (21/11/2026)
--
-- Slayn : « trouve un moyen pour ne pas perdre de fps durant ce genre de full
-- jutsu, c'est la base lors des guerres ». Un regulateur client : il lit le
-- temps d'image lisse et le combat autour du joueur ; sous pression, il active
-- NOS leviers, du plus invisible au plus visible, puis les relache quand le
-- calme revient. De pres, rien ne change : seuls les joueurs lointains sont
-- allegés, et seulement le temps de la pression.
--
-- Aucun reglage moteur du joueur n'est touche (OPTIMISATION.md §9) : les
-- leviers sont des variables que lit notre propre code de rendu, posees et
-- retirees ici, jamais sauvees :
--   ARK_GF_COSM2           decorations des autres (accessoires, sacs) :
--                          distance de coupe, au carre (ARK_CosmeticCulled,
--                          ark_accessories ; jamais les masques ni les armes)
--   ARK_GF_LOD1 / LOD2     corps des personnages : niveaux de detail allégés
--                          plus tot (ark_characters, cl_characters_lod.lua)
-- Chaque levier ne fait que RACCOURCIR une distance, jamais au-dela du
-- reglage du joueur.
--
-- Niveau 1 : moins de 35 FPS lisses avec un combat autour (4 joueurs en mode
--            combat a moins de 3 000 u), ou moins de 30 FPS sans.
-- Niveau 2 : moins de 24 FPS lisses.
-- Retour d'un niveau apres 6 s au-dessus de 45 FPS (pas de va-et-vient).
--
-- Coupe-circuits : ark_guerre_fluide_serveur 0 (serveur, sh_guerre_fluide.lua)
-- et ark_guerre_fluide 0 (client : le joueur garde la main).
-- Etat : ark_guerre_fluide_etat (console).
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

local cvClient = CreateClientConVar("ark_guerre_fluide", "1", true, false,
    "Alleger automatiquement les joueurs lointains quand les FPS chutent en combat (0 = jamais)", 0, 1)

local NIVEAUX = {
    [1] = { cosm = 1100, lod1 = 500, lod2 = 1000 },
    [2] = { cosm = 800,  lod1 = 350, lod2 = 700 },
}
local SEUIL_N2, SEUIL_N1_COMBAT, SEUIL_N1, SEUIL_CALME = 24, 35, 30, 45
local CALME_S, COMBAT_DIST2, COMBAT_MIN = 6, 3000 * 3000, 4

local niveau, calme = 0, nil
local ema = 1 / 60
local combatAutour = 0
local force = nil       -- niveau impose (bancs), nil = automatique

local function Appliquer(n)
    local c = NIVEAUX[n]
    ARK_GF_COSM2 = c and c.cosm * c.cosm or nil
    ARK_GF_LOD1 = c and c.lod1 or nil
    ARK_GF_LOD2 = c and c.lod2 or nil
    ARK_GF_NIVEAU = n
end

-- temps d'image lisse (~1 s) : une lecture et une multiplication par image
local RealFrameTime = RealFrameTime
hook.Add("Think", "ARK_GuerreFluide_Image", function()
    local ft = RealFrameTime()
    if ft > 0 and ft < 1 then ema = ema + (ft - ema) * 0.04 end
end)

-- Un joueur reste sous pression longtemps (2 min cumulees dans la session) sans avoir choisi le mode PERFORMANCE :
-- on le lui SIGNALE une fois par session, sans rien changer (les reglages moteur restent son choix, /fps).
local pression, suggere = 0, false
local function Suggerer()
    if suggere then return end
    if niveau >= 1 then pression = pression + 0.5 end
    if pression < 120 then return end
    suggere = true
    local choix = file.Read("ark_fps_choice.txt", "DATA")
    if choix == "boost" or choix == "ultra" then return end
    chat.AddText(Color(255, 220, 120), "[FPS] ", color_white,
        "Ton PC peine pendant les combats. Le mode PERFORMANCE peut te rendre plusieurs FPS : tape ",
        Color(255, 220, 120), "/fps", color_white, " pour le voir. Rien n'est change sans ton accord.")
end

local function Actif()
    if not cvClient:GetBool() then return false end
    local cv = GetConVar("ark_guerre_fluide_serveur")
    return cv == nil or cv:GetBool()
end

timer.Create("ARK_GuerreFluide", 0.5, 0, function()
    if force ~= nil then return end
    if not Actif() then
        if niveau ~= 0 then niveau, calme = 0, nil Appliquer(0) end
        return
    end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local pos = lp:GetPos()
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        if p:GetNWBool("InCombatMode", false) and not p:IsDormant() and p:GetPos():DistToSqr(pos) < COMBAT_DIST2 then
            n = n + 1
        end
    end
    combatAutour = n
    local fps = 1 / math.max(ema, 1e-3)
    local voulu = 0
    if fps < SEUIL_N2 then voulu = 2
    elseif fps < (n >= COMBAT_MIN and SEUIL_N1_COMBAT or SEUIL_N1) then voulu = 1 end
    if voulu > niveau then
        niveau, calme = voulu, nil
        Appliquer(niveau)
    elseif voulu < niveau and fps > SEUIL_CALME then
        calme = calme or RealTime()
        if RealTime() - calme >= CALME_S then
            niveau, calme = niveau - 1, nil
            Appliquer(niveau)
        end
    else
        calme = nil
    end
    Suggerer()
end)

cvars.AddChangeCallback("ark_guerre_fluide", function(_, _, v)
    if tonumber(v) == 0 then niveau, calme = 0, nil Appliquer(0) end
end, "ARK_GuerreFluide")

concommand.Add("ark_guerre_fluide_etat", function()
    print(string.format("[Guerre fluide] %s | niveau %d | %.0f FPS lisses | %d joueurs en combat a moins de 3 000 u",
        Actif() and "actif" or "coupe", niveau, 1 / math.max(ema, 1e-3), combatAutour))
end)

-- pour les bancs : imposer un niveau (0, 1, 2) ; nil = retour a l'automatique
function ARK_GuerreFluide_Forcer(n)
    force = n
    niveau, calme = n or 0, nil
    Appliquer(niveau)
end

