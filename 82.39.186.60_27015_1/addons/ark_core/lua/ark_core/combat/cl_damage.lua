-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/combat/cl_damage.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

surface.CreateFont("ARK_DamageFont", {
    font = "STREAKERFREAKERPERSONALUSEONLY",
    size = 60,
    weight = 700,
    antialias = true
})

local activeNumbers = {}
local OUTLINE_COL = Color(0, 0, 0, 255)

local DAMAGE_LABEL_SPECIAL = {
    dash_dodge       = { text = "DODGE!",    color = Color(120, 255, 200) },
    sharingan_dodge  = { text = "DODGE !",   color = Color(120, 255, 200) },
    izuno_dodge      = { text = "DODGE !",   color = Color(255, 160, 60) },
    komyoton_dodge   = { text = "DODGE !",   color = Color(255, 230, 70) },
    suiken_dodge     = { text = "DODGE !",   color = Color(100, 230, 80) },
    singe_dodge      = { text = "DODGE !",   color = Color(255, 196, 70) },
    counter_dodge    = { text = "COUNTER !", color = Color(255, 230, 70) },
    defenseur_armor  = { text = "ARMOR !",   color = Color(255, 140, 0) },
    taupe_invuln     = { text = "RATE !",    color = Color(255, 140, 0) },
    spell_invuln     = { text = "INVULNERABLE", color = Color(255, 255, 255) },
    substitution     = { text = "Substitution !", color = Color(210, 230, 255) },
    kami_cocon       = { text = "COCON KAMI", color = Color(255, 255, 255) },
    heal             = { text = nil,          color = Color(90, 255, 120) },
}

-- 20/12 : des coups rapprochés sur une même cible font UN total qui monte, au lieu de dizaines de chiffres empilés
-- devant le combat. Les esquives, armures et invulnérables restent un par un. ark_degats_groupes 0 : comme avant.
local cvGroupe = CreateClientConVar("ark_degats_groupes", "1", true, false, "Chiffres de dégâts regroupés par cible", 0, 1)
local ECART_MAX = 0.7        -- s entre deux coups pour s'ajouter au même total
local DUREE_MAX = 3          -- s : au-delà, un nouveau total commence

-- Le message donne le centre de la cible, pas la cible : c'est le joueur le plus proche de ce point.
local function CibleA(pos)
    local mieux, d2 = nil, 48 * 48
    for _, p in player.Iterator() do
        local d = p:WorldSpaceCenter():DistToSqr(pos)
        if d < d2 then mieux, d2 = p, d end
    end
    return mieux
end

-- 26/12 (report : « les dégâts de la double entaille sont comptés comme des dégâts jutsu ») : le premier coup du total lui
-- donnait sa couleur, et tout ce qui suivait s'y ajoutait. Un total par couleur : les jutsus d'un côté, l'arme et le corps
-- de l'autre. Le second se pose sous le premier, sinon les deux chiffres se superposent.
local ECART_LIGNES = 52      -- px entre les deux totaux d'une même cible
local function LigneLibre(classe, cible, pos)
    for i = #activeNumbers, 1, -1 do
        local n = activeNumbers[i]
        if n.classe and n.classe ~= classe and n.classe ~= "soin" and n.cible == cible
            and (cible or n.pos:DistToSqr(pos) < 48 * 48) then
            return n.ligne > 0 and 0 or ECART_LIGNES
        end
    end
    return 0
end

local function Ajouter(dmg, classe, cible, pos, now)
    for i = #activeNumbers, 1, -1 do
        local n = activeNumbers[i]
        if n.classe == classe and n.cible == cible and now - n.startTime <= ECART_MAX and now - n.ne <= DUREE_MAX
            and (cible or n.pos:DistToSqr(pos) < 48 * 48) then
            n.total = n.total + dmg
            n.label = (classe == "soin" and "+" or "") .. n.total
            n.startTime = now      -- le fondu repart, la montée continue
            n.pos = pos
            return true
        end
    end
    return false
end

net.Receive("ARK_ShowDamageNumber", function()
    local dmg = net.ReadFloat()
    local dmgType = net.ReadString()
    local pos = net.ReadVector()
    local isNarutoRun = net.ReadBool()
    local isCrit = net.ReadBool()
    -- Absents des envois isoles (esquives, armure...) : ils se lisent faux.
    local direct = net.ReadBool()
    local surSoi = net.ReadBool()

    local spec = DAMAGE_LABEL_SPECIAL[dmgType]
    dmg = math.floor(dmg)

    local classe, cible
    if cvGroupe:GetBool() and dmg > 0 and (dmgType == "heal" or not spec) then
        classe = dmgType == "heal" and "soin" or dmgType == "jutsu" and "jutsu" or "degat"   -- un total par cible et par couleur
        cible = CibleA(pos)
    end

    -- Recap blanc de fin de combo au-dessus de la cible (cl_degats_recap.lua) : mes degats sur autrui seulement.
    if dmg > 0 and not spec and not surSoi and ARK_DEGATS_RECAP then
        ARK_DEGATS_RECAP.Coup(dmg, pos)
    end

    -- Marqueur de touche au reticule : un vrai coup porte a quelqu'un d'autre.
    if direct and not surSoi and not spec and dmg > 0 and ARK_RESSENTI then
        ARK_RESSENTI.Touche(isCrit)
    end

    -- Tout ce qui est immuable est precompute ICI : position monde, label,
    -- couleur (COPIE, jamais la reference du preset). Le HUDPaint (par nombre
    -- par frame, en plein combat) n'alloue plus rien.
    pos.z = pos.z + 40

    local now = CurTime()
    if classe and Ajouter(dmg, classe, cible, pos, now) then return end

    local label
    if dmgType == "heal" then
        label = "+" .. dmg
    else
        label = (spec and spec.text) or tostring(dmg)
    end

    local col
    if spec then
        col = Color(spec.color.r, spec.color.g, spec.color.b, 255)
    elseif isCrit then
        col = Color(150, 0, 0, 255)
    elseif isNarutoRun then
        col = Color(255, 60, 60, 255)
    elseif dmgType == "jutsu" then
        col = Color(90, 150, 255, 255)
    else
        col = Color(255, 165, 0, 255)
    end

    table.insert(activeNumbers, {
        label = label,
        col = col,
        pos = pos,
        -- Effet flottant : durée fixe, spawn décalé puis convergence +
        -- montée douce, fade sur la fin. Chiffre toujours pleine taille.
        startTime = now,
        ne        = now,
        classe    = classe,
        cible     = cible,
        total     = dmg,
        ligne     = classe and classe ~= "soin" and LigneLibre(classe, cible, pos) or 0,
        lifetime  = 1.4,
        iPosX = nil,
        iPosY = nil,
    })
end)

net.Receive("ARK_EnterCombat", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_InCombat", false) then return end
    ply:SetNWBool("Ark_InCombat", true)
end)
hook.Add("HUDPaint", "ARK_RenderDamageNumbers", function()
    if #activeNumbers == 0 then return end

    local now = CurTime()
    local ft  = FrameTime()

    for i = #activeNumbers, 1, -1 do
        local data = activeNumbers[i]
        local k = (now - data.startTime) / data.lifetime   -- 0 -> 1

        if k >= 1 then
            table.remove(activeNumbers, i)
        else
            local scr = data.pos:ToScreen()

            if scr.visible then
                -- Spawn décalé (petit) puis convergence horizontale
                data.iPosX = data.iPosX or (scr.x + math.random(-45, 45))
                data.iPosX = Lerp(ft * 6, data.iPosX, scr.x)

                -- Montée douce (le chiffre remonte de ~45px sur la durée)
                data.iPosY = data.iPosY or (scr.y + data.ligne + math.random(0, 20))
                local targetY = scr.y + data.ligne - math.min((now - data.ne) / data.lifetime, 1) * 45
                data.iPosY = Lerp(ft * 8, data.iPosY, targetY)

                -- Alpha : plein jusqu'à 65%, fade sur les 35% finaux
                local alpha = 255
                if k > 0.65 then
                    alpha = 255 * (1 - (k - 0.65) / 0.35)
                end

                -- couleur/label precomputes a l'insertion ; seul l'alpha
                -- est mute par frame (couleur possedee par CE nombre)
                data.col.a = alpha
                OUTLINE_COL.a = alpha

                -- Taille pleine et constante (chiffre entièrement lisible)
                draw.SimpleTextOutlined(
                    data.label,
                    "ARK_DamageFont",
                    data.iPosX, data.iPosY,
                    data.col,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
                    1, OUTLINE_COL
                )
            end
        end
    end
end)

