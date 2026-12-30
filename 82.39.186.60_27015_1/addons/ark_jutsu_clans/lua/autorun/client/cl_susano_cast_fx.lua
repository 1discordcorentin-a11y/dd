-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_susano_cast_fx.lua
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

--
-- Flou d'invocation du Susano, pour le lanceur seul.
-- Le serveur envoie une durée, l'écran part flou et se rétablit.

if not CLIENT then return end

local MAT_BLUR = Material("pp/blurscreen")

-- Force au départ. Le flou retombe en carré : très net au premier instant,
-- puis il lâche vite, sinon on a l'impression d'un écran cassé.
local BLUR_MAX    = 7
local BLUR_PASSES = 3

local blurStart, blurDur = 0, 0

local function DrawCastBlur()
    local elapsed = CurTime() - blurStart
    if elapsed >= blurDur then
        hook.Remove("RenderScreenspaceEffects", "ARK_Susano_CastBlur")
        return
    end

    local t = 1 - (elapsed / blurDur)
    local amount = BLUR_MAX * t * t

    -- Pas d'allocation dans le chemin de rendu (OPTIMISATION.md §2) :
    -- matériau hoisté, aucune table ni couleur créée ici.
    render.UpdateScreenEffectTexture()
    MAT_BLUR:SetTexture("$basetexture", render.GetScreenEffectTexture())

    for i = 1, BLUR_PASSES do
        MAT_BLUR:SetFloat("$blur", (i / BLUR_PASSES) * amount)
        MAT_BLUR:Recompute()
        render.SetMaterial(MAT_BLUR)
        render.DrawScreenQuad()
    end
end

net.Receive("ARK_Susano_CastBlur", function()
    local dur = net.ReadFloat()
    if not dur or dur <= 0 then return end

    blurStart = CurTime()
    blurDur   = dur

    -- Le hook n'existe QUE pendant l'effet : rien ne tourne par frame en jeu
    -- normal. Re-poser le même nom pendant qu'il tourne le remplace, donc une
    -- seconde invocation relance proprement au lieu d'empiler.
    hook.Add("RenderScreenspaceEffects", "ARK_Susano_CastBlur", DrawCastBlur)
end)

