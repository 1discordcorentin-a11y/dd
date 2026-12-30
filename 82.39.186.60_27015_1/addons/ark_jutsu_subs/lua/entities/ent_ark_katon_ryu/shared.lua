-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_katon_ryu/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- Dragon de feu (sub_katon_ryu). L'entite EST LA TETE du dragon (le serveur la deplace, le client fait suivre tout
-- le corps sur le chemin de la tete). Trois temps :
--   SORTIE : il jaillit du sol a la verticale derriere le lanceur et monte tres haut ;
--   DRESSE : il se courbe au-dessus du lanceur et pique vers sa cible (rugissement) ;
--   CHARGE : il fond sur sa cible verrouillee, eclate et ouvre le tourbillon ; son corps s'engouffre dans l'impact.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Dragon de feu"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Ne")            -- debut de la sortie
    self:NetworkVar("Float", 1, "Fin")           -- instant de l'impact (0 : pas encore)
    self:NetworkVar("Float", 2, "Charge")        -- debut de la charge (0 : pas encore)
    self:NetworkVar("Float", 3, "Yaw")           -- direction de la cible au lancement (degres)
    self:NetworkVar("Entity", 0, "Cible")
    self:NetworkVar("Vector", 0, "Sol")          -- point du sol d'ou il sort
    self:NetworkVar("Vector", 1, "Dresse")       -- point au-dessus du lanceur ou il finit de se courber
end

local function Num(v, d) return tonumber(v) or d end
local function Monte(k) k = math.Clamp(k, 0, 1) return 1 - (1 - k) ^ 3 end
local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end

--- Duree avant la charge.
function ENT.Preparation(cfg)
    return Num(cfg.sortie_duree, 0.9) + Num(cfg.dresse_duree, 0.75)
end

--- Pose de la tete avant la charge : age (s) -> position, direction. sol = point du sol, dresse = point final de
--- la courbe (au-dessus et en avant du lanceur), yaw = direction de la cible (degres).
function ENT.Pose(sol, dresse, yaw, age, cfg)
    local ts, td = Num(cfg.sortie_duree, 0.9), Num(cfg.dresse_duree, 0.75)
    local H = Num(cfg.hauteur, 560)
    local avant = Angle(0, yaw, 0):Forward()
    if age < ts then
        local k = Monte(age / ts)
        local p = sol + Vector(0, 0, -120 + (H + 120) * k) - avant * (14 * math.sin(age * 6))
        return p, Vector(0, 0, 1)
    end
    -- courbe de Bezier du sommet A au point B, par le point de controle C (plus haut, un peu en avant)
    local A = sol + Vector(0, 0, H)
    local C = sol + Vector(0, 0, H + Num(cfg.dresse_haut, 260)) + avant * 90
    local u = Lisse((age - ts) / td)
    local p = A * (1 - u) ^ 2 + C * (2 * u * (1 - u)) + dresse * (u * u)
    local d = (C - A) * (2 * (1 - u)) + (dresse - C) * (2 * u)
    return p, d:GetNormalized()
end

