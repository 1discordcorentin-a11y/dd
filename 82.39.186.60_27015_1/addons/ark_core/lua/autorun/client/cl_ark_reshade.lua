-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_reshade.lua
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

-- ReShade-like post-processing (rendu client natif GMod).
-- Cible : look DOUX / RÊVEUR anime (réf preset "KONOHA") :
--   gros bloom (glow) + lumineux + LÉGÈREMENT désaturé (pastel) + soft.
--   (Le preset Technicolor2 désature à 0.823 -> on ne SUR-sature JAMAIS.)
--   ColorGrading + Technicolor2 -> DrawColorModify
--   Pirate_Bloom                -> DrawBloom
--   Unsharp (soft, ~0)          -> DrawSharpen
-- OFF PAR DÉFAUT (désactivé pour tous — rendu jugé trop violent, 11/07/26).
-- Activation opt-in console : `ark_reshade 1`. Réglable EN LIVE via convars
-- (voir ark_reshade_help). Respecte le mode potato (bloom coupé si perf++).
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

-- ── Convars (archivées -> persistent). Défauts = look doux/rêveur ──
-- Défaut OFF (désactivé pour tous). Opt-in via `ark_reshade 1`.
local cvOn       = CreateClientConVar("ark_reshade",          "0",     true, false, "Filtre visuel Arkaia. 1 = on, 0 = off.", 0, 1)
local cvBright   = CreateClientConVar("ark_rs_bright",        "-0.02", true, false, "Luminosite (-0.1 sombre .. 0.1 clair).", -0.1, 0.1)
local cvContrast = CreateClientConVar("ark_rs_contrast",      "1.15",  true, false, "Contraste (0.8 doux .. 1.2 punch).", 0.8, 1.2)
local cvSat      = CreateClientConVar("ark_rs_sat",           "0.92",  true, false, "Saturation (0 gris .. 1 neutre .. 2 vif). <1 = pastel.", 0, 2)
local cvBlue     = CreateClientConVar("ark_rs_blue",          "1.00",  true, false, "Teinte froide/bleue (0.9 chaud .. 1.1 froid).", 0.85, 1.15)
local cvBloom    = CreateClientConVar("ark_rs_bloom",         "0.0",   true, false, "Force du bloom/glow (0 = aucun .. 3 = intense).", 0, 3)
local cvBloomDk  = CreateClientConVar("ark_rs_bloomdark",     "0.72",  true, false, "Seuil bloom (bas = tout glow/flashbang, haut = zones vives seulement).", 0, 1)
local cvSharpen  = CreateClientConVar("ark_rs_sharpen",       "0.18",  true, false, "Nettete (0 = doux/reveur .. 1 = tres net).", 0, 1)
-- Nom du preset actif (interne) : lu par le menu contextuel pour surligner le choix.
local cvPreset   = CreateClientConVar("ark_rs_preset",        "",      true, false, "Preset filtre actif (interne, menu contextuel).")

-- NOTE : PAS de toggle mat_specular ici. Changer mat_specular en cours de partie
-- force un reload complet des materiaux et fait CRASH certains clients. Le rendu
-- "mat/realiste" passe donc uniquement par le grade (contraste + desaturation).

local BLOOM_SIZE   = 9
local BLOOM_PASSES = 4

-- Table réutilisée (pas d'alloc par frame)
local colTab = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 1, ["$pp_colour_mulg"] = 1, ["$pp_colour_mulb"] = 1,
}

-- Mode potato cache : la lecture DISQUE par frame est remplacee par un
-- rafraichissement 5s (+ lecture au chargement). Toggle quasi instantane
-- via ArkPotato si le module est present.
local _potato = file.Read("ark_potato_mode.txt", "DATA") == "enabled"
timer.Create("ARK_ReShade_PotatoPoll", 5, 0, function()
    _potato = file.Read("ark_potato_mode.txt", "DATA") == "enabled"
end)

local function IsPotato()
    if ArkPotato and ArkPotato.IsEnabled then return ArkPotato.IsEnabled() end
    return _potato
end

hook.Add("RenderScreenspaceEffects", "ARK_ReShade_KONOHA", function()
    if not cvOn:GetBool() then return end
    if not IsValid(LocalPlayer()) then return end

    -- ── Color grade (doux, pastel) ──
    colTab["$pp_colour_brightness"] = cvBright:GetFloat()
    colTab["$pp_colour_contrast"]   = cvContrast:GetFloat()
    colTab["$pp_colour_colour"]     = cvSat:GetFloat()
    colTab["$pp_colour_mulr"]       = 1.0
    colTab["$pp_colour_mulg"]       = 1.0
    colTab["$pp_colour_mulb"]       = cvBlue:GetFloat()   -- chouia de bleu froid = look reveur
    DrawColorModify(colTab)

    -- ── Sharpen (coupé par défaut : le look reveur est DOUX) ──
    local sharp = cvSharpen:GetFloat()
    if sharp > 0 then DrawSharpen(sharp, 1.0) end

    -- ── Bloom = coeur du rendu reveur (coûteux -> coupé en potato) ──
    local bloom = cvBloom:GetFloat()
    if bloom > 0 and not IsPotato() then
        DrawBloom(
            cvBloomDk:GetFloat(),   -- seuil
            bloom,                  -- force
            BLOOM_SIZE, BLOOM_SIZE,
            BLOOM_PASSES,
            1, 1, 1, 1
        )
    end
end)

-- ── Presets rapides (chat / console) ──
-- Valeurs calées sur : preset KONOHA.ini + guide Steam GMod PP (bloom 0.65/2/9)
-- + wiki DrawBloom. Le look "reve" = bloom fort + soft + desature (pastel).
local PRESETS = {
    -- nom       bright  contr  sat   blue  bloom bloomdark sharpen
    realiste  = {-0.020, 1.15,  0.92, 1.00, 0.00, 0.72,     0.18 }, -- ombres marquees + filmique (grade seul)
    reve      = { 0.05,  0.96,  0.90, 1.03, 1.30, 0.72,     0.0  }, -- doux/reveur (cible img 1)
    doux      = { 0.03,  0.98,  0.93, 1.02, 1.00, 0.74,     0.0  },
    anime     = { 0.02,  1.05,  0.98, 1.01, 1.15, 0.74,     0.10 }, -- un poil plus net/contrasté
    vif       = { 0.08,  1.28,  1.05, 1.00, 1.50, 0.78,     0.20 }, -- punchy (style guide Steam)
    neutre    = { 0.00,  1.00,  1.00, 1.00, 0.00, 0.60,     0.0  }, -- désactive l'effet visuel
}

local function ApplyPreset(name)
    local p = PRESETS[name]
    if not p then return false end
    RunConsoleCommand("ark_rs_bright",    tostring(p[1]))
    RunConsoleCommand("ark_rs_contrast",  tostring(p[2]))
    RunConsoleCommand("ark_rs_sat",       tostring(p[3]))
    RunConsoleCommand("ark_rs_blue",      tostring(p[4]))
    RunConsoleCommand("ark_rs_bloom",     tostring(p[5]))
    RunConsoleCommand("ark_rs_bloomdark", tostring(p[6]))
    RunConsoleCommand("ark_rs_sharpen",   tostring(p[7]))
    RunConsoleCommand("ark_rs_preset",    name)
    RunConsoleCommand("ark_reshade",      "1")
    return true
end

concommand.Add("ark_reshade_preset", function(_, _, args)
    local name = string.lower(args[1] or "")
    if ApplyPreset(name) then
        chat.AddText(Color(120, 200, 255), "[Arkaia Filtre] ", color_white, "Preset ", Color(255,255,120), name, color_white, " applique.")
    else
        chat.AddText(Color(255, 150, 0), "[Arkaia Filtre] ", color_white, "Presets : realiste / reve / doux / anime / vif / neutre")
    end
end)

concommand.Add("ark_reshade_toggle", function()
    local now = not cvOn:GetBool()
    RunConsoleCommand("ark_reshade", now and "1" or "0")
    chat.AddText(Color(120, 200, 255), "[Arkaia Filtre] ", color_white, "Rendu ",
        now and Color(0, 255, 0) or Color(255, 100, 0), now and "ACTIVE" or "DESACTIVE", color_white, ".")
end)

concommand.Add("ark_reshade_help", function()
    local L = {
        "───────── Arkaia Filtre (reshade) ─────────",
        "ark_reshade 1/0            : on / off",
        "ark_reshade_preset <nom>   : realiste | reve | doux | anime | vif | neutre",
        "ark_rs_bright   -0.1..0.1  : luminosite",
        "ark_rs_contrast 0.8..1.2   : contraste",
        "ark_rs_sat      0..2       : saturation (<1 = pastel)",
        "ark_rs_blue     0.9..1.1   : teinte froide (bleu)",
        "ark_rs_bloom    0..3       : force du glow",
        "ark_rs_bloomdark 0..1      : seuil du glow",
        "ark_rs_sharpen  0..1       : nettete (0 = doux)",
        "chat /filtre               : bascule on/off",
        "───────────────────────────────────────────",
    }
    for _, line in ipairs(L) do print(line) end
    chat.AddText(Color(120, 200, 255), "[Arkaia Filtre] ", color_white, "Aide affichee dans la console (~).")
end)

hook.Add("OnPlayerChat", "ARK_ReShade_ChatCmd", function(ply, txt)
    if ply ~= LocalPlayer() then return end
    local t = string.lower(string.Trim(txt or ""))
    if t == "/filtre" or t == "!filtre" then
        RunConsoleCommand("ark_reshade_toggle")
        return true
    end
end)

print("[ARK ReShade] Charge (OFF par defaut). `ark_reshade 1` pour activer, `ark_reshade_help` pour les reglages.")

