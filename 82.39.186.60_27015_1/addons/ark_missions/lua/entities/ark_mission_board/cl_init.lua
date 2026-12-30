-- oink.industries
-- lua source: addons/ark_missions/lua/entities/ark_mission_board/cl_init.lua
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

include("shared.lua")

-- Le tableau se voit de près (Slayn, 12/12 : « on dirait que c'est un props
-- tout simple ») : une étiquette « Tableau des missions · [E] Consulter »
-- au-dessus, et un léger éclat d'or qui respire sur le modèle.
--
-- Coût : un second dessin du modèle, à moins de PORTEE_ECLAT seulement ; ni
-- halo.Add (flou plein écran) ni lumière dynamique. Le voile additif est celui
-- de l'ermite du singe (cl_ermite_singe.lua), dosé par la couleur avec un
-- éclairage fixé.

local PORTEE_ECLAT = 800                -- u : au-delà, rien de plus que le modèle
local PORTEE_ECLAT2 = PORTEE_ECLAT * PORTEE_ECLAT
local FONDU = 250                       -- u : l'éclat s'efface sur les derniers
local OR_R, OR_G, OR_B = 0.91, 0.66, 0.28   -- l'or de la charte (232, 168, 72)

local MAT_ECLAT = CreateMaterial("ArkMissionBoard_Eclat", "VertexLitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite", ["$additive"] = "1", ["$model"] = "1",
})

local sin, sqrt, Clamp = math.sin, math.sqrt, math.Clamp

function ENT:Draw(flags)
    self:DrawModel(flags)

    local d2 = EyePos():DistToSqr(self:GetPos())
    if d2 > PORTEE_ECLAT2 then return end
    local fondu = Clamp((PORTEE_ECLAT - sqrt(d2)) / FONDU, 0, 1)
    -- respire doucement : un cycle toutes les ~3 s
    local v = (0.10 + 0.14 * (0.5 + 0.5 * sin(CurTime() * 2.1))) * fondu
    if v <= 0.005 then return end

    render.SuppressEngineLighting(true)
    render.ResetModelLighting(1, 1, 1)
    render.MaterialOverride(MAT_ECLAT)
    render.SetColorModulation(OR_R * v, OR_G * v, OR_B * v)
    self:DrawModel()
    render.MaterialOverride(nil)
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
end

-- La passe translucide (si le modèle en a une) ne redessine que le modèle :
-- sinon l'éclat s'ajouterait deux fois.
function ENT:DrawTranslucent(flags)
    self:DrawModel(flags)
end

-- ── L'étiquette ─────────────────────────────────────────────────────────────
--  InitPostEntity ne part qu'une fois, à l'entrée en jeu ; un fichier d'entité
--  peut arriver après. On tente les deux : RegisterEntityClass remplace une
--  couche de même nom, le double appel est sans danger.
local function Inscrire()
    if not ARK_LABEL3D then return end
    ARK_LABEL3D.RegisterEntityClass("ark_mission_board", 120, 600, function(ent, tOut)
        tOut.titre = "Tableau des missions"
        tOut.sous = "Missions du village"
        tOut.touche = "E"
        tOut.verbe = "Consulter"
        return true
    end)
end

hook.Add("InitPostEntity", "ARK_MissionBoard_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

