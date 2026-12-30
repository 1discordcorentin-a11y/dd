-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_volume.lua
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

-- ============================================================================
--  ARK_ACADEMY — le volume des cours, en direct
--
--  `ark_academie_volume` (0 à 100) est archivé par joueur. Le baisser ne doit
--  pas obliger à relancer le cours : dès qu'il change, on pousse la nouvelle
--  valeur dans le lecteur de chaque tableau qui projette une vidéo.
-- ============================================================================

if SERVER then return end

--- Applique le volume courant à tous les lecteurs vivants.
local function Appliquer()
    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    if not (B and B.Volume) then return end

    local v = string.format("%.2f", B.Volume())
    local js = "var _v=document.getElementById('v'); if(_v){_v.volume=" .. v .. ";}"

    for _, e in ipairs(ents.FindByClass("ent_ark_academy_board")) do
        if IsValid(e) and IsValid(e.Web) then
            e.Web:RunJavascript(js)
        end
    end
    -- Le panneau plein écran de l'élève qui n'a pas le tableau en vue.
    local ecran = ARK_ACADEMY.BoardCL and ARK_ACADEMY.BoardCL.EcranHTML
    if IsValid(ecran) then ecran:RunJavascript(js) end
end

cvars.AddChangeCallback("ark_academie_volume", function() Appliquer() end,
    "ARK_Academie_Volume")

--- Une commande courte, pour qui ne veut pas fouiller la console.
concommand.Add("ark_cours_volume", function(_, _, args)
    local n = tonumber(args and args[1])
    if not n then
        local cv = GetConVar("ark_academie_volume")
        chat.AddText(Color(120, 200, 255), "[Cours] ",
            Color(230, 230, 230), "Volume actuel : " .. (cv and cv:GetInt() or 35)
            .. " / 100.  Change-le avec  ark_cours_volume 20")
        return
    end
    RunConsoleCommand("ark_academie_volume", tostring(math.Clamp(n, 0, 100)))
    chat.AddText(Color(120, 200, 255), "[Cours] ",
        Color(230, 230, 230), "Volume des cours reglé sur " .. math.Clamp(n, 0, 100) .. " / 100.")
end)

