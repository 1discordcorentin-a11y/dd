-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/client/fix_liens_digicodes.lua
-- =====================================================================
--  Sunset EasyRP — Digicodes : les liens digicode/porte ne reflechissent plus
--
--  SUNSET PERF 21/12/2026 : capture client du 21/12 a 21h32 (114 joueurs) : les entites
--  invisibles qui relient un digicode a sa porte (bkeypads_fading_door_link, 66 pres du
--  joueur) coutent 0,31 ms par image, le plus gros Think d'entite du jeu. Elles heritent
--  du Think de base_gmodentity (texte affiche quand on regarde l'objet), qui n'a aucun
--  sens pour elles : ni modele, ni collision, on ne peut pas les regarder.
--  Ici : leur Think chez le joueur s'endort. Rien d'autre ne change (le lien, la porte et
--  le digicode ne passent pas par lui).
--
--  Fait d'ici et pas dans gms_bkeypads : recharger un fichier de cet addon en jeu efface
--  les liens digicode-porte. Nouveau fichier : arrive au prochain redemarrage.
-- =====================================================================

local CLASSES = { "bkeypads_fading_door_link", "bkeypads_map_link" }

local function dormir(self)
    self:SetNextClientThink(CurTime() + 3600)
    return true
end

local function poser()
    for _, sClasse in ipairs(CLASSES) do
        local tClasse = scripted_ents.GetStored(sClasse)
        -- une version de l'addon qui aurait son propre Think garde le sien
        if tClasse and (tClasse.t.Think == nil or tClasse.t.SunsetEndormi) then
            tClasse.t.Think = dormir
            tClasse.t.SunsetEndormi = true
            for _, ent in ipairs(ents.FindByClass(sClasse)) do ent.Think = dormir end
        end
    end
end

hook.Add("InitPostEntity", "SunsetLiensDigicodes", poser)
if GAMEMODE then poser() end -- lua refresh en jeu

