-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/cl_kirin_postfx.lua
-- Raiton S Kirin : post-process de la frappe. PROTOTYPE LOCAL, rien pousse.
-- v22 (11/11/2026, user : « Ajoute du post-process ») : flash blanc bref, voile bleu pale, bloom.
-- v23 (user : « Un post-process encore bien plus puissant » ; sur l'autre technique : « le poste processe es trop timide met un gros
-- efffet sur l ecran du shake des filtre d image […] tu met rien ta peur ») : secousse de l'IMAGE, flash puissant, bloom fort,
-- filtre bleu marque (contraste + saturation) ~1 s, nettete. ADAPTATION ASSUMEE (le jeu a un ecran blanc plein cadre ; GMod n'a pas
-- ce rendu -> refait ici).
-- Fichier propre a la technique : un seul hook nomme, actif seulement pendant la frappe. ARK_POSTFX n'est PAS touche.
-- Appel : ARK_RAITON_KIRIN_PFX(pos) depuis l'entite ark_raiton_kirin, a l'instant du contact.

local T_TENU = 0.05       -- flash blanc plein tenu (v23a : 0,10 = ecran blanc pendant le pic de l'explosion)
local T_FLASH = 0.26      -- puis descente
local T_FILTRE = 1.1      -- filtre bleu fort (contraste, saturation, nettete)
local T_VOILE = 2.4       -- voile bleu residuel
local T_BLOOM = 2.0       -- lueur
local T_SECOUSSE = 1.0    -- secousse de l'image (la camera du banc ignore util.ScreenShake ; celle-ci se voit partout)
local A_SECOUSSE = 0.022  -- amplitude en fraction de largeur d'ecran au debut
local PORTEE = 3000       -- au-dela, rien. 06/12 (Slayn : l'ecran ne doit changer que dans la zone) : 9000 -> 3000 = orage (2600) + marge ; le lanceur (portee 2000) est dedans

local debut, lieu
local part = 1      -- vue dégagée en bataille : part gardée de l'effet

function ARK_RAITON_KIRIN_PFX(pos)
    -- 18/12 : un seul etat pour toute la map. Un 2e Kirin tombe hors de portee pendant l'effet d'un Kirin proche ne le remplace
    -- plus (avant : le joueur proche du 1er perdait flash, filtre et bloom). Un Kirin a portee remplace toujours, comme avant.
    local t = CurTime()
    if debut and lieu and pos and t - debut <= math.max(T_VOILE, T_BLOOM) then
        local o, p2 = EyePos(), PORTEE * PORTEE
        if o:DistToSqr(pos) > p2 and o:DistToSqr(lieu) <= p2 then return end
    end
    debut, lieu = t, pos
    part = ARK_VUE and ARK_VUE.Facteur(nil, pos) or 1
end

local cm = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
local copie

local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

hook.Add("RenderScreenspaceEffects", "ArkRaitonKirinPfx", function()
    if not debut then return end
    local t = CurTime() - debut
    if t < 0 or t > math.max(T_VOILE, T_BLOOM) then
        if t > 0 then debut = nil end
        return
    end
    if lieu and EyePos():DistToSqr(lieu) > PORTEE * PORTEE then return end
    local w, h = ScrW(), ScrH()
    -- 1. secousse de l'image : copie de l'ecran redessinee decalee et un peu agrandie (pas de bord noir) ; sinusoides lentes
    -- (11 et 14 Hz, jamais d'aller-retour a chaque image), amplitude qui decroit
    local s = math.max(0, 1 - t / T_SECOUSSE) * part
    if s > 0 then
        copie = copie or CreateMaterial("ArkRaitonKirinCopie", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = 1 })
        render.UpdateScreenEffectTexture()
        copie:SetTexture("$basetexture", render.GetScreenEffectTexture())
        local a = A_SECOUSSE * s * s * w
        local dx = math.sin(t * 69.1) * a + math.sin(t * 31.4 + 1.3) * a * 0.4
        local dy = math.cos(t * 88.0 + 0.7) * a * 0.8
        local m = A_SECOUSSE * w * 1.5
        render.SetMaterial(copie)
        render.DrawScreenQuadEx(dx - m, dy - m * h / w, w + 2 * m, h + 2 * m * h / w)
    end
    -- 2. flash blanc puissant : tres bref plein, puis descente lisse
    local f = t < 0.02 and (t / 0.02) or (t < T_TENU and 1 or math.max(0, 1 - (t - T_TENU) / (T_FLASH - T_TENU)))
    f = Lisse(f) * part
    -- 3. filtre bleu marque ~1 s, puis voile qui s'eteint
    local fi = (1 - Lisse(t / T_FILTRE)) * part
    local v = math.max(0, 1 - t / T_VOILE)
    v = v * v * part
    cm["$pp_colour_addr"] = 0.85 * f
    cm["$pp_colour_addg"] = 0.90 * f + 0.04 * fi + 0.03 * v
    cm["$pp_colour_addb"] = 0.95 * f + 0.16 * fi + 0.08 * v
    cm["$pp_colour_mulb"] = 0.9 * fi
    cm["$pp_colour_mulg"] = 0.25 * fi
    cm["$pp_colour_brightness"] = 0.4 * f - 0.08 * fi
    cm["$pp_colour_contrast"] = 1 + 0.6 * fi + 0.15 * v
    cm["$pp_colour_colour"] = 1 + 0.7 * fi
    DrawColorModify(cm)
    if fi > 0.05 then DrawSharpen(1.4 * fi, 1.2) end
    -- 4. bloom fort
    local b = math.max(0, 1 - t / T_BLOOM) * part
    if b > 0 then DrawBloom(0.8, 0.6 * b, 5, 5, 1, 1, 0.55, 0.8, 1.0) end      -- v24 (« trop gros et flou ») : bloom serre et leger (v23 : 0,66 / 1,8 / 14 px = halo flou geant)
end)

