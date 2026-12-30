-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_aburame/cl_revele.lua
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

-- CLAN ABURAME : cibles revelees par les insectes (client).
-- Silhouette violette qui bat, a travers les murs, pour le lanceur et ses allies (le serveur ne l'envoie qu'a
-- eux). Borne dans le temps ; rien n'est dessine quand personne n'est revele.
local MAT = CreateMaterial("arkaia_aburame_revele", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$additive"] = "1" })
local reveles = {}
local DIST_MAX = 5000 * 5000

net.Receive("ArkAburame_Revele", function()
    local e, duree = net.ReadEntity(), net.ReadFloat()
    if not IsValid(e) then return end
    local now = CurTime()
    local r = reveles[e]
    if r then r.fin = math.max(r.fin, now + duree) else reveles[e] = { t0 = now, fin = now + duree } end
end)

hook.Add("PostDrawTranslucentRenderables", "ArkAburame_Reveles", function(depth, skybox)
    if skybox or depth then return end
    if next(reveles) == nil then return end
    local now, lp = CurTime(), LocalPlayer()
    local eye = EyePos()
    for e, r in pairs(reveles) do
        if not IsValid(e) or now >= r.fin or (e:IsPlayer() and not e:Alive()) then
            reveles[e] = nil
        elseif e ~= lp and not e:IsDormant() and e:GetPos():DistToSqr(eye) < DIST_MAX
            and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(e)) then
            local k = math.min(1, (now - r.t0) / 0.25) * math.min(1, (r.fin - now) / 0.5)
            local pul = (0.32 + 0.16 * math.sin(now * 7)) * k
            cam.IgnoreZ(true)
            render.SuppressEngineLighting(true)
            render.MaterialOverride(MAT)
            render.SetColorModulation(pul * 0.75, pul * 0.4, pul)
            e:DrawModel()
            local tete = e.ARKHead
            if IsValid(tete) and not tete:GetNoDraw() then tete:DrawModel() end
            render.SetColorModulation(1, 1, 1)
            render.MaterialOverride()
            render.SuppressEngineLighting(false)
            cam.IgnoreZ(false)
        end
    end
end)

