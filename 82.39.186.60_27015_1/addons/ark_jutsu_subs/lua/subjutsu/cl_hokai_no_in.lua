-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_hokai_no_in.lua
-- ═══════════════════════════════════════════════════════════════
--  FUINJUTSU : HOKAI NO IN — client (sub_hokai_no_in)
-- ═══════════════════════════════════════════════════════════════
--
-- Reseau -> rendu (cl_hokai_fx.lua) et interface :
--  · le lanceur voit sa jauge de charge (paliers 3 / 6 / 10 / 14 / 15 s) et
--    la vie restante du sceau ;
--  · la cible voit qu'elle porte la marque et a quel palier elle en est :
--    c'est son contre-jeu (fuir hors de portee, faire bouger ou controler le
--    lanceur) ;
--  · a la detonation : image d'impact pour le lanceur, la cible et les tres
--    proches ; plan de camera du lanceur aux paliers les plus hauts.
-- Le serveur n'envoie que les changements (valeur, pente, heure) : la charge
-- se recalcule ici a chaque image. Echeance locale : un sceau sans nouvelles
-- disparait a son expiration, meme si le message de fin s'est perdu.
--
-- ark_jutsu_subs se charge avant ark_ui : RNDX et polices par leur nom,
-- couleurs de la charte, zero allocation dans le dessin.

if not CLIENT then return end

local H = ARK_HOKAI
local F = ARK_HOKAI_FX
local RNDX = include("rndx.lua")
local JID = "sub_hokai_no_in"

local sceaux = {}            -- [lanceur] = etat
local actif = false

-- config du panel relue au plus une fois par seconde (H.Config rend une table neuve)
local cfgCache, cfgFin = nil, 0
local function Cfg()
    local now = CurTime()
    if not cfgCache or now >= cfgFin then cfgCache, cfgFin = H.Config(1), now + 1 end
    return cfgCache
end

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

-- ── charge courante (0..max), recalculee depuis le dernier envoi ────────────
local function Charge(e, now, max)
    return math.Clamp(e.charge + e.pente * (now - e.envoi), 0, max)
end

-- ── hooks actifs seulement quand il y a quelque chose a dessiner ────────────
local Desactiver
local function Think()
    local now = CurTime()
    local cfg = Cfg()
    local max = cfg and tonumber(cfg.charge_max) or 15
    for l, e in pairs(sceaux) do
        if now > e.expire + 1 or not IsValid(e.cible) then
            F.Retirer(e.fx)
            sceaux[l] = nil
        else
            e.fx.charge = Charge(e, now, max) / max
            e.fx.canal = e.canal
        end
    end
    F.Maj()
    if not next(sceaux) and not F.Actif() then Desactiver() end
end

local function Tension()
    local lp = LocalPlayer()
    local t = 0
    for l, e in pairs(sceaux) do
        if (l == lp or e.cible == lp) and e.canal then t = math.max(t, e.fx.charge) end
    end
    return math.Clamp((t - 0.3) / 0.7, 0, 1) * 0.75
end

local function Activer()
    if actif then return end
    actif = true
    hook.Add("Think", "ArkHokai_Maj", Think)
    hook.Add("PostDrawOpaqueRenderables", "ArkHokai_Opaque", function(depth, sky, ciel3d)
        if depth or ciel3d or (sky and render.GetRenderTarget()) then return end
        F.DessinerOpaque()
    end)
    hook.Add("PostDrawTranslucentRenderables", "ArkHokai_Trans", function(depth, sky)
        if depth or sky then return end
        F.DessinerTranslucide()
    end)
    hook.Add("RenderScreenspaceEffects", "ArkHokai_Ecran", function() F.Ecran(Tension()) end)
end
Desactiver = function()
    actif = false
    hook.Remove("Think", "ArkHokai_Maj")
    hook.Remove("PostDrawOpaqueRenderables", "ArkHokai_Opaque")
    hook.Remove("PostDrawTranslucentRenderables", "ArkHokai_Trans")
    hook.Remove("RenderScreenspaceEffects", "ArkHokai_Ecran")
end

-- ── plan de camera du lanceur a la detonation ───────────────────────────────
local function Cinematique(cible)
    if not ARK_CINE or not ARK_CINE.Play or not IsValid(cible) then return end
    local lp = LocalPlayer()
    if lp:GetPos():DistToSqr(cible:GetPos()) > 1800 * 1800 then return end
    local origine, vise = Vector(), Vector()
    ARK_CINE.Play({
        duration = 1.15, blendIn = 0.12, blendOut = 0.35,
        shot = function(p, t)
            if not IsValid(p) or not IsValid(cible) then return end
            local oeil = p:EyePos()
            local av = p:GetForward()
            local dr = p:GetRight()
            origine:Set(oeil) origine:Sub(av * 46) origine:Add(dr * 44) origine.z = origine.z - 6
            vise:Set(cible:WorldSpaceCenter())
            return origine, (vise - origine):Angle(), 66
        end,
    })
end

-- ── reseau ──────────────────────────────────────────────────────────────────
net.Receive("ArkHokai", function()
    local op = net.ReadUInt(3)
    local lanceur = net.ReadEntity()
    if op == H.OP_POSE then
        local cible = net.ReadEntity()
        local expire = net.ReadFloat()
        if not IsValid(cible) then return end
        local ancien = sceaux[lanceur]
        if ancien then F.Retirer(ancien.fx) end
        sceaux[lanceur] = { fx = F.Poser(cible, lanceur), cible = cible, charge = 0, pente = 0,
                            envoi = CurTime(), canal = false, expire = expire }
        Activer()
    elseif op == H.OP_ETAT then
        local charge, pente, envoi, canal = net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadBool()
        local e = sceaux[lanceur]
        if e then e.charge, e.pente, e.envoi, e.canal = charge, pente, envoi, canal end
    elseif op == H.OP_DETONE then
        local puissance = net.ReadFloat()
        local palier = net.ReadUInt(3)
        local e = sceaux[lanceur]
        if not e then return end
        sceaux[lanceur] = nil
        local lp = LocalPlayer()
        local cfg = Cfg()
        local rayon = cfg and tonumber(cfg.rayon_impact_ecran) or 600
        local proche = IsValid(e.cible) and lp:GetPos():DistToSqr(e.cible:GetPos()) < rayon * rayon
        F.Detoner(e.fx, puissance, lp == lanceur or lp == e.cible or proche)
        if lp == lanceur and cfg and palier >= (tonumber(cfg.cine_palier_min) or 4) then Cinematique(e.cible) end
        Activer()
    elseif op == H.OP_FIN then
        local e = sceaux[lanceur]
        if e then F.Retirer(e.fx) sceaux[lanceur] = nil end
    end
end)

hook.Add("PostCleanupMap", "ArkHokai_Map", function()
    for l, e in pairs(sceaux) do F.Retirer(e.fx) sceaux[l] = nil end
    F.Vider()
end)

-- ── interface ───────────────────────────────────────────────────────────────
local cTexte, cMuet, cDanger, cFond, cJauge, cTrait, cIcone =
    Color(232, 238, 246), Color(146, 160, 181), Color(226, 84, 84), Color(26, 33, 45, 220),
    Color(240, 242, 255), Color(255, 255, 255), Color(255, 255, 255)
-- reperes de la jauge : les seuils des paliers 2 a 5, lus dans la config (panel)
local CLES_PALIERS = { "palier2_temps", "palier3_temps", "palier4_temps", "palier5_temps" }

-- textes refaits seulement quand la valeur affichee change
local txtCharge, cleCharge = "", -1
local function TexteCharge(nom, sec, palier)
    local cle = math.floor(sec * 10) * 8 + palier
    if cle ~= cleCharge or txtCharge == "" then
        cleCharge = cle
        txtCharge = string.format("%s  ·  %.1f s", nom, cle / 10)
    end
    return txtCharge
end
local txtVie, cleVie = "", -1
local function TexteVie(reste)
    local cle = math.ceil(reste)
    if cle ~= cleVie then cleVie = cle txtVie = string.format("%d s", cle) end
    return txtVie
end

local function Jauge(x, y, l, h, k, max, rouge, cfg)
    RNDX.Draw(h / 2, x - 3, y - 3, l + 6, h + 6, cFond)
    if rouge then cJauge.r, cJauge.g, cJauge.b = 226, 84, 84 else cJauge.r, cJauge.g, cJauge.b = 240, 242, 255 end
    if k > 0 then RNDX.Draw(h / 2, x, y, l * k, h, cJauge) end
    for i = 1, #CLES_PALIERS do
        local b = tonumber(cfg[CLES_PALIERS[i]]) or 0
        if b <= 0 or b >= max then continue end
        local px = x + l * b / max
        local plein = k * max >= b
        cTrait.r, cTrait.g, cTrait.b, cTrait.a = plein and 20 or 255, plein and 20 or 255, plein and 20 or 255, 150
        surface.SetDrawColor(cTrait)
        surface.DrawRect(px - 1, y - 2, 2, h + 4)
    end
end

hook.Add("HUDPaint", "ArkHokai_Interface", function()
    if not next(sceaux) then return end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local lp = LocalPlayer()
    local cfg = Cfg()
    if not cfg then return end
    local now = CurTime()
    local max = tonumber(cfg.charge_max) or 15
    local noms = cfg.noms_paliers or {}
    local w, h = ScrW(), ScrH()

    -- lanceur : jauge au-dessus de la barre de combat
    local e = sceaux[lp]
    if e then
        local sec = Charge(e, now, max)
        local palier = H.Palier(cfg, sec)
        local l, jh = S(520), math.max(4, S(11))
        local x, y = w / 2 - l / 2, h - S(258)
        surface.SetMaterial(F.M.lueur)
        cIcone.a = 255
        surface.SetDrawColor(cIcone)
        surface.DrawTexturedRect(x - S(2), y - S(40), S(30), S(30))
        draw.SimpleText("MARQUE DE L'EFFONDREMENT", "ArkUI_Small", x + S(34), y - S(25), cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local cp = palier == 5 and cDanger or (e.pente < 0 and cMuet or cTexte)
        draw.SimpleText(TexteCharge(noms[palier] or "", sec, palier), "ArkUI_Small", x + l, y - S(25), cp, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        Jauge(x, y, l, jh, sec / max, max, e.pente < 0, cfg)
        local reste = math.max(0, e.expire - now)
        local vie = reste / math.max(1, tonumber(cfg.duree_sceau) or 30)
        cTrait.r, cTrait.g, cTrait.b, cTrait.a = 255, 255, 255, 110
        surface.SetDrawColor(cTrait)
        surface.DrawRect(x, y + jh + S(7), l * vie, math.max(1, S(2)))
        draw.SimpleText(TexteVie(reste), "ArkUI_Tiny", x + l, y + jh + S(11), cMuet, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    -- cible : la marque qu'elle porte, en haut de l'ecran
    for l, s in pairs(sceaux) do
        if s.cible == lp and l ~= lp then
            local sec = Charge(s, now, max)
            local palier = H.Palier(cfg, sec)
            local lg, jh = S(300), math.max(3, S(7))
            local x, y = w / 2 - lg / 2, S(118)
            local pulse = s.canal and (0.6 + 0.4 * math.abs(math.sin(now * (4 + palier * 2)))) or 0.8
            surface.SetMaterial(F.M.lueur)
            cIcone.a = 255 * pulse
            surface.SetDrawColor(cIcone)
            surface.DrawTexturedRect(w / 2 - S(22), y - S(62), S(44), S(44))
            local c = palier >= 4 and cDanger or cTexte
            draw.SimpleText("MARQUE DE L'EFFONDREMENT", "ArkUI_Small", w / 2, y - S(12), c, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
            Jauge(x, y, lg, jh, sec / max, max, palier >= 4, cfg)
            break
        end
    end
end)

