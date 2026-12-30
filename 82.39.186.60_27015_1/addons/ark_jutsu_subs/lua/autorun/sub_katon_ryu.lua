-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_katon_ryu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  KATON : DRAGON DE FEU (sub_katon_ryu)
--  Le lanceur, s'il maitrise le Katon, fait jaillir du sol derriere lui un
--  immense dragon de feu : il monte, se courbe au-dessus du lanceur et fond sur
--  la cible devant lui (ce que vise l'oeil, sinon le joueur le plus dans l'axe,
--  visible) ; sans cible, il file droit devant. A l'impact : degats et
--  etourdissement sur la cible, puis un tourbillon de feu s'ouvre a ses pieds :
--  il attire vers le centre et brule (brulure repartie sur 6 secondes).
--  Fichiers : entities/ent_ark_katon_ryu (le dragon), entities/
--  ent_ark_katon_tourbillon (le tourbillon), subjutsu/cl_katon_ryu.lua (le corps
--  pose sur le chemin de la tete). Valeurs : config (panel d'equilibrage) ;
--  choregraphie et sons dans `interne`.
-- ============================================================================

ARK_KATON_RYU = ARK_KATON_RYU or {}
local R = ARK_KATON_RYU
local JID = "sub_katon_ryu"
R.JID = JID
R.MODELE = "models/slayn/arkaia/arkaia_katon_ryu/arkaia_katon_ryu.mdl"
-- identifiant de la brulure : il commence par katon_ (son et flammes sur la victime, gemmes Katon)
R.BRULURE = "katon_ryu_tourbillon"
R.LONGUEUR = 2250          -- longueur du dragon pose (u) : le corps met LONGUEUR / ENGLOUTIT s a entrer dans l'impact
R.ENGLOUTIT = 1700         -- u/s

--- Config du niveau (panel d'equilibrage applique), avec les valeurs internes (choregraphie, sons).
function R.Config(level)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    local base = entry and entry.levels and entry.levels[level or 1]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level or 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, level or 1)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

if CLIENT then
    include("subjutsu/cl_katon_ryu.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_katon_ryu.lua")

util.PrecacheModel(R.MODELE)
hook.Add("InitPostEntity", "ArkKatonRyu_Precache", function()
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    for _, v in pairs(entry and entry.interne or {}) do
        if isstring(v) and string.find(v, "%.wav$") then util.PrecacheSound(v) end
    end
end)

local function Num(v, d) return tonumber(v) or d end

local function Notifier(ply, msg)
    if ARK_SendNotification then ARK_SendNotification(ply, "Katon", msg, "error") end
end

--- true : maitrise le Katon ; false : non ; nil : natures pas encore chargees (jamais une preuve de triche)
local function MaitriseKaton(ply)
    local d = ply.Ark_CharacterData
    local natures = d and d.ark_natures
    if type(natures) ~= "table" or not next(natures) or ply.Ark_IsLoadingCharacter then return nil end
    if natures.Katon then return true end
    for _, v in pairs(natures) do if v == "Katon" then return true end end
    return false
end

--- Une cible possible : vivante, ni invisible ni hors de vue (Hyuga).
local function Visible(p)
    return p:Alive() and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(p))
        and not (ARK_HyugaHorsDeVue and ARK_HyugaHorsDeVue(p))
end

--- La cible devant soi : le joueur le plus pres du VISEUR (visible, a portee).
-- 12/12/2026 (Toshi : « ca va pas la ou tu regardes ») : on prenait d'abord ce que coupait la ligne tiree de la TETE
-- (GetEyeTrace) - avec la camera a l'epaule, c'est souvent celui qui est devant soi et pas sous le viseur - puis le
-- plus dans l'axe d'un cone de 60 degres. Maintenant : la ligne du viseur passe a moins de `rayon_visee` u de son corps
-- (segment pieds-tete), ou son centre est a moins de `cone_visee` degres du viseur ; le plus proche du viseur gagne.
local function Cible(ply, portee, cfg)
    portee = math.max(64, Num(portee, 1800))
    cfg = cfg or {}
    local oeil = ply:EyePos()
    local axe = ply:GetAimVector()
    local rayon = Num(cfg.rayon_visee, 110)
    local cosCone = math.cos(math.rad(Num(cfg.cone_visee, 10)))
    local meilleur, mScore = nil, math.huge
    for _, p in ipairs(player.GetAll()) do
        if p ~= ply and Visible(p) then
            local centre = p:WorldSpaceCenter()
            local vers = centre - oeil
            local l = vers:Length()
            if l >= 28 and l <= portee then
                -- ecart du corps a la ligne du viseur (pieds, centre, tete)
                local ecart = math.huge
                for _, q in ipairs({ p:GetPos(), centre, p:EyePos() }) do
                    local long = (q - oeil):Dot(axe)
                    if long > 0 then ecart = math.min(ecart, q:Distance(oeil + axe * long)) end
                end
                local dot = axe:Dot(vers / l)
                if ecart <= rayon or dot >= cosCone then
                    local score = ecart / math.max(rayon, 1) + (1 - dot) * 50
                    if score < mScore then
                        -- tout obstacle bloque le verrouillage (le monde compris)
                        local vu = util.TraceLine({ start = oeil, endpos = centre, filter = { ply, p }, mask = MASK_SHOT_HULL })
                        if not vu.Hit then meilleur, mScore = p, score end
                    end
                end
            end
        end
    end
    return meilleur
end
R.Cible = Cible

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[JID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    local niv = math.Clamp(tonumber(ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID)) or 1, 1, 5)
    local cfg = R.Config(niv)
    if not cfg then return end
    if ARK_IsOnCooldown(ply, JID) then return end
    local katon = MaitriseKaton(ply)
    if katon == nil then Notifier(ply, "Donnees en chargement, reessaie.") return end
    if not katon then Notifier(ply, "Il faut maitriser le Katon.") return end
    if not ARK_TryConsumeChakra(ply, Num(cfg.chakra_cost, 80)) then return end
    ARK_SetJutsuCooldown(ply, JID, Num(cfg.cooldown, 80))

    local cible = Cible(ply, cfg.range, cfg)
    -- 12/12 : sans cible, le dragon fond sur le point vise (au sol, borne a la portee), plus « droit devant »
    local point = (not IsValid(cible) and ARK_PointVise) and ARK_PointVise(ply, Num(cfg.range, 1800)) or nil
    -- le geste : il appelle le dragon du sol
    if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, "ark_katon_domefeu") end

    -- le dragon sort du sol derriere le lanceur, face a sa cible (sinon dans l'axe du regard)
    local vise = IsValid(cible) and (cible:GetPos() - ply:GetPos()) or (point and (point - ply:GetPos())) or ply:GetAimVector()
    vise.z = 0
    if vise:LengthSqr() < 1 then vise = ply:GetForward() vise.z = 0 end
    vise:Normalize()
    local haut = ply:GetPos() + Vector(0, 0, 40)
    local recul = util.TraceLine({ start = haut, endpos = haut - vise * Num(cfg.recul, 270), filter = ply, mask = MASK_SOLID_BRUSHONLY })
    local derriere = recul.Hit and (recul.HitPos + vise * 24) or recul.HitPos
    local sol = util.TraceLine({ start = derriere, endpos = derriere - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
    local e = ents.Create("ent_ark_katon_ryu")
    if not IsValid(e) then return end
    e.Sol = sol.Hit and sol.HitPos or (derriere - Vector(0, 0, 40))
    e.Yaw = vise:Angle().y
    -- fin de la courbe : au-dessus et en avant du lanceur, plafonnee sous un toit eventuel
    local H = Num(cfg.hauteur, 560)
    local voulu = ply:GetPos() + vise * Num(cfg.dresse_avance, 220) + Vector(0, 0, H * 0.72)
    local plafond = util.TraceLine({ start = ply:GetPos() + Vector(0, 0, 60), endpos = voulu, filter = ply, mask = MASK_SOLID_BRUSHONLY })
    e.PointDresse = plafond.Hit and (plafond.HitPos - (voulu - ply:GetPos()):GetNormalized() * 80) or voulu
    e.Config = cfg
    e.JID = JID
    e:SetPos(e.Sol)
    e:SetOwner(ply)
    e:Spawn()
    e.PointVise = point
    if IsValid(cible) then e:SetCible(cible) end
end

