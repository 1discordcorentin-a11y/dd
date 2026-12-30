-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_sons_pas.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Pas que le moteur ne sait pas jouer (21/12/2026, axe « sons » du chantier Rendu visuel).
-- Les pas par matiere (herbe, terre, bois, neige...) sont des FICHIERS qui remplacent ceux du jeu de base
-- (article Workshop 8, sound/player/footsteps/) : aucun Lua. Ce fichier ne couvre que deux cas :
--   1. GLACE : la matiere `ice` n'a aucun son de pas dans le jeu de base (le lac gele = 24,6 % des sols de la map,
--      muet). Le moteur ne rappelle meme pas PlayerFootstep pour une matiere sans son : on compte donc nous-memes la
--      distance parcourue (un pas tous les STEP_DIST unites) et on lit la matiere sous le pied a ce moment-la.
--   2. MARCHE SUR L'EAU (ark_marcheau) : le pas de l'objet invisible sur lequel on marche est remplace par `slosh1-4`
--      (volume / 2), comme chez Solve. Le serveur pose le drapeau reseau `ark_marcheau` (sv, walk_on_water_main.lua).
--
-- Les ~30 hooks PlayerFootstep d'Arkaia COUPENT les pas (invisibilite, golems, ombre...) en renvoyant true.
--   - Eau : on redefinit GM:PlayerFootstep (appelee seulement si AUCUN hook n'a coupe), jamais un hook de plus.
--   - Glace : on interroge nous-memes hook.Run("PlayerFootstep", ...) avec un son vide : si un hook coupe, on se tait.
-- `ark_sons_pas 0` : coupe tout (retour a l'ancien comportement), sans redemarrer.
local cvActif = CreateConVar("ark_sons_pas", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
    "1 = pas de glace et de marche sur l'eau, 0 = coupe", 0, 1)

local STEP_DIST = 64          -- unites parcourues entre deux pas sur la glace
local VITESSE_MIN = 40        -- en dessous, on ne marche pas
local ICE_N, SLOSH_N = 4, 4   -- ice1-4.wav, slosh1-4.wav (sound/player/footsteps/)

local ice_pos = {}            -- distance cumulee par joueur (table a cles faibles)
setmetatable(ice_pos, { __mode = "k" })
local ice_pied = {}
setmetatable(ice_pied, { __mode = "k" })

-- ── GLACE ──────────────────────────────────────────────────────────────────────────────────────────────────────
local function PasGlace(ply)
    if not cvActif:GetBool() then return end
    if not ply:OnGround() or ply:WaterLevel() > 0 or ply:Crouching() then
        ice_pos[ply] = nil
        return
    end
    local v = ply:GetVelocity()
    local vit = math.sqrt(v.x * v.x + v.y * v.y)
    if vit < VITESSE_MIN then return end
    local d = (ice_pos[ply] or 0) + vit * FrameTime()
    if d < STEP_DIST then
        ice_pos[ply] = d
        return
    end
    ice_pos[ply] = 0
    local pos = ply:GetPos()
    -- une seule trace par pas, vers le sol ; matiere `ice` seulement
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 8), endpos = pos - Vector(0, 0, 16), mask = MASK_PLAYERSOLID, filter = ply })
    if not tr.Hit or util.GetSurfacePropName(tr.SurfaceProps) ~= "ice" then return end
    ice_pied[ply] = not ice_pied[ply]
    -- les hooks qui coupent les pas ont le dernier mot (invisibles, golems...) ; son vide = c'est nous qui jouons
    if hook.Run("PlayerFootstep", ply, pos, ice_pied[ply] and 1 or 0, "", 1, nil) then return end
    ply:EmitSound("player/footsteps/ice" .. math.random(1, ICE_N) .. ".wav", 75, 100, ply:KeyDown(IN_SPEED) and 0.8 or 0.5, CHAN_BODY)
end

hook.Add("PlayerTick", "ARK_SonsPas_Glace", function(ply)
    if CLIENT and not IsFirstTimePredicted() then return end
    PasGlace(ply)
end)

-- Pas de menage au depart : ice_pos et ice_pied sont a cles faibles, et le
-- hook de depart ne recoit qu'une copie du joueur (verif_organisation).

-- ── MARCHE SUR L'EAU ───────────────────────────────────────────────────────────────────────────────────────────
local function Brancher()
    if not GAMEMODE or GAMEMODE.ArkSonsPasBranche then return end
    GAMEMODE.ArkSonsPasBranche = true
    local ancien = GAMEMODE.PlayerFootstep

    function GAMEMODE:PlayerFootstep(ply, pos, foot, snd, volume, filter)
        -- salle du demon et illusions : pas dans l'eau, plus forts, cercles (sh_ark_monde_interieur.lua)
        if ARK_MI and ARK_MI.Pas and ARK_MI.Pas(ply, pos, foot) then return true end
        if cvActif:GetBool() and IsValid(ply) and ply:GetNWBool("ark_marcheau", false) and ply:WaterLevel() == 0 then
            local p = ply:GetPos()
            local tr = util.TraceLine({ start = p + Vector(0, 0, 5), endpos = p - Vector(0, 0, 5), mask = MASK_WATER })
            if tr.Hit then
                ply:EmitSound("player/footsteps/slosh" .. math.random(1, SLOSH_N) .. ".wav", 75, 100, (volume or 1) / 2, CHAN_BODY)
                return true
            end
        end
        if ancien then return ancien(self, ply, pos, foot, snd, volume, filter) end
    end
end

hook.Add("Initialize", "ARK_SonsPas_Brancher", Brancher)
if GAMEMODE then Brancher() end -- rechargement a chaud

