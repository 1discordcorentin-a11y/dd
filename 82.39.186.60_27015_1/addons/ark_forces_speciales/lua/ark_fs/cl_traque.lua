-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/cl_traque.lua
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

-- FORCES SPÉCIALES : la traque, côté agent. Les pas reçus du serveur (sv_traque.lua) sont posés sur le sol une fois
-- par envoi (une trace vers le bas chacun, normale du sol comprise) et cuits dans UN maillage : chaque image ne fait
-- que le dessiner. Une teinte par marcheur ; les pas frais en clair, les vieux s'effacent. Texture : l'empreinte des
-- catalyseurs (item 9), pied droit, orteils en haut — le gauche est son miroir.
--
-- 18/11 (Slayn) : ANALYSER une empreinte (touche, P par défaut) : on vise un pas, un zoom s'ouvre sur lui et dit à
-- qui il est (le serveur ne le dit que pour ce pas-là). MODE DALTONIEN (bouton de la tablette, ou ark_fs_daltonien) :
-- huit couleurs qu'on distingue avec chaque forme de daltonisme, une LETTRE par marcheur sur son pas le plus frais,
-- et un écran moins délavé.

local P = ARK_FS

local MAT = CreateMaterial("ArkFS_Empreinte", "UnlitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_catalyseurs/empreinte",
    ["$translucent"] = 1,
    ["$vertexcolor"] = 1,
    ["$vertexalpha"] = 1,
    ["$nocull"]      = 1,
})

local TAILLE  = 7.5   -- demi-côté du quad (u) : la texture carrée porte un pied de ~14 u
local ECART   = 4.5   -- u : pied gauche / pied droit de part et d'autre du trajet

-- 97 teintes fixes, saturées, lisibles sur la terre comme sur la pierre
local TEINTES = {}
for i = 0, 96 do
    local c = HSVToColor((i * 137.5) % 360, 0.55, 1)
    TEINTES[i] = { c.r, c.g, c.b }
end
-- mode daltonien : la palette d'Okabe et Ito (distinguable en protanopie, deutéranopie et tritanopie), plus le blanc
local DALTONIEN = {
    { 230, 159, 0 }, { 86, 180, 233 }, { 0, 158, 115 }, { 240, 228, 66 },
    { 0, 114, 178 }, { 213, 94, 0 }, { 204, 121, 167 }, { 255, 255, 255 },
}
local cvDalto = CreateClientConVar("ark_fs_traque_daltonien", "0", true, false, "Traque : couleurs et lettres pour daltoniens")
function P.TraqueDaltonien() return cvDalto:GetBool() end
local function couleur(teinte)
    if cvDalto:GetBool() then return DALTONIEN[teinte % 8 + 1] end
    return TEINTES[teinte] or TEINTES[0]
end
local function lettre(teinte) return string.char(65 + teinte % 26) end

local maillage, fin, debut = nil, 0, 0
local PAS_RECUS, HISTO = {}, 1   -- les pas du dernier envoi, posés au sol (analyse, lettres, recuisson)
local trace = { mask = MASK_SOLID_BRUSHONLY }
local traceRes = {}
trace.output = traceRes

local function detruire()
    if maillage then maillage:Destroy() maillage = nil end
end

local function cuire()
    detruire()
    local n = #PAS_RECUS
    if n == 0 then return end
    local m = Mesh()
    mesh.Begin(m, MATERIAL_QUADS, n)
    for k = 1, n do
        local e = PAS_RECUS[k]
        local pos, nrm = e.pos, e.nrm
        local a = math.rad(e.yaw)
        local avant = Vector(math.cos(a), math.sin(a), 0)
        avant = (avant - nrm * avant:Dot(nrm)):GetNormalized()
        local droite = avant:Cross(nrm)
        local c = pos + nrm * 0.6 + droite * (e.droit and ECART or -ECART)
        local av, dr = avant * TAILLE, droite * TAILLE
        local t = couleur(e.teinte)
        local alpha = math.Clamp(235 * (1 - e.age / HISTO) ^ 0.8, 28, 235)
        -- u suit la droite (miroir pour le pied gauche), v part des orteils
        local u0, u1 = 0, 1
        if not e.droit then u0, u1 = 1, 0 end
        local coins = { { c + av - dr, u0, 0 }, { c + av + dr, u1, 0 }, { c - av + dr, u1, 1 }, { c - av - dr, u0, 1 } }
        for _, v in ipairs(coins) do
            mesh.Position(v[1])
            mesh.TexCoord(0, v[2], v[3])
            mesh.Color(t[1], t[2], t[3], alpha)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
    maillage = m
end

cvars.AddChangeCallback("ark_fs_traque_daltonien", function() if CurTime() < fin then cuire() end end, "ArkFS_Traque")

net.Receive("ArkFS_Traque", function()
    if not net.ReadBool() then fin = 0 return end
    local nouvelleFin = net.ReadFloat()
    if fin < CurTime() then debut = CurTime() end
    fin = nouvelleFin
    HISTO = math.max(1, net.ReadFloat())
    local o = net.ReadVector()
    local n = net.ReadUInt(10)
    local pas = {}
    for k = 1, n do
        local x, y, z = o.x + net.ReadInt(14), o.y + net.ReadInt(14), o.z + net.ReadInt(11)
        local yaw, age, teinte, droit = net.ReadUInt(8) / 255 * 360, net.ReadUInt(8), net.ReadUInt(7), net.ReadBool()
        local pos = Vector(x, y, z)
        trace.start = pos + Vector(0, 0, 14)
        trace.endpos = pos - Vector(0, 0, 40)
        util.TraceLine(trace)
        local nrm = Vector(0, 0, 1)
        if traceRes.Hit and traceRes.HitNormal.z > 0.5 then
            pos = traceRes.HitPos
            nrm = traceRes.HitNormal
        end
        pas[k] = { pos = pos, nrm = nrm, yaw = yaw, age = age, teinte = teinte, droit = droit, brut = Vector(x, y, z) }
    end
    PAS_RECUS = pas
    cuire()
end)

local function force()
    local t = CurTime()
    if t > fin then return math.max(0, 1 - (t - fin) / 0.8) end
    return math.min(1, (t - debut) / 0.5)
end

-- coût nul hors traque
hook.Add("PostDrawTranslucentRenderables", "ArkFS_Traque", function(profondeur, ciel)
    if not maillage or profondeur or ciel then return end
    local k = force()
    if k <= 0 then detruire() PAS_RECUS = {} return end
    MAT:SetFloat("$alpha", k)
    render.SetMaterial(MAT)
    maillage:Draw()
end)

-- ════════════════════════════════════════════════════════════════════════
-- Analyser une empreinte
-- ════════════════════════════════════════════════════════════════════════
local ANALYSE        -- { etat = "attente" | "lu" | "rien", t0, ... } : le zoom affiché
local ANALYSE_DUREE = 8

local function notifier(txt)
    if ARK_SendNotification then ARK_SendNotification("Traque", txt, "info", 4) else chat.AddText(txt) end
end

function P.AnalyserEmpreinte()
    local lp = LocalPlayer()
    if not IsValid(lp) or not P.EstMembre(lp) or CurTime() > fin or #PAS_RECUS == 0 then return end
    local oeil = lp:EyePos()
    local tr = util.TraceLine({ start = oeil, endpos = oeil + lp:GetAimVector() * 420, filter = lp, mask = MASK_SOLID_BRUSHONLY })
    if not tr.Hit then notifier("Vise une empreinte au sol.") return end
    local meilleur, choix = 36 * 36, nil
    for _, e in ipairs(PAS_RECUS) do
        local d = e.pos:DistToSqr(tr.HitPos)
        if d < meilleur then meilleur, choix = d, e end
    end
    if not choix then notifier("Aucune empreinte à cet endroit.") return end
    ANALYSE = { etat = "attente", t0 = CurTime(), pos = choix.pos, yaw = choix.yaw, teinte = choix.teinte }
    net.Start("ArkFS_Analyse")
    net.WriteVector(choix.brut)
    net.WriteUInt(choix.teinte, 7)
    net.SendToServer()
    surface.PlaySound("buttons/lightswitch2.wav")
end
concommand.Add("ark_fs_analyser", function() P.AnalyserEmpreinte() end)

net.Receive("ArkFS_Analyse", function()
    if not ANALYSE then return end
    if not net.ReadBool() then
        ANALYSE.etat, ANALYSE.t1 = "rien", CurTime()
        return
    end
    ANALYSE.nom, ANALYSE.village, ANALYSE.age, ANALYSE.allure = net.ReadString(), net.ReadString(), net.ReadUInt(8), net.ReadString()
    local pos, yaw = net.ReadVector(), net.ReadFloat()
    net.ReadBool()
    ANALYSE.teinte = net.ReadUInt(7)
    -- le pas exact, posé au sol comme les autres
    trace.start = pos + Vector(0, 0, 14)
    trace.endpos = pos - Vector(0, 0, 40)
    util.TraceLine(trace)
    if traceRes.Hit then pos = traceRes.HitPos end
    ANALYSE.pos, ANALYSE.yaw = pos, yaw
    ANALYSE.etat, ANALYSE.t1 = "lu", CurTime()
end)

-- ════════════════════════════════════════════════════════════════════════
-- Écran de l'agent qui lit le sol : couleurs éteintes, une veine rouge (moins délavé en mode daltonien)
-- ════════════════════════════════════════════════════════════════════════
local TRAQUE_CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local ecranK = 0
hook.Add("RenderScreenspaceEffects", "ArkFS_Traque", function()
    local actif = CurTime() < fin
    if not actif and ecranK < 0.01 then ecranK = 0 return end
    ecranK = Lerp(FrameTime() * 4, ecranK, actif and 1 or 0)
    local dalto = cvDalto:GetBool()
    TRAQUE_CM["$pp_colour_addr"] = (dalto and 0 or 0.012) * ecranK
    TRAQUE_CM["$pp_colour_brightness"] = -0.03 * ecranK
    TRAQUE_CM["$pp_colour_contrast"] = 1 + 0.06 * ecranK
    TRAQUE_CM["$pp_colour_colour"] = 1 - (dalto and 0.15 or 0.55) * ecranK
    DrawColorModify(TRAQUE_CM)
end)

local function touche(id, defaut)
    local k = Ark_GetKeyForAction and Ark_GetKeyForAction(id) or defaut
    return string.upper(k ~= "" and k or "?")
end

-- lettres du mode daltonien : une par marcheur, sur son pas le plus frais
local plusFrais = {}
local function lettres(s, a)
    for k in pairs(plusFrais) do plusFrais[k] = nil end
    for _, e in ipairs(PAS_RECUS) do
        local f = plusFrais[e.teinte]
        if not f or e.age < f.age then plusFrais[e.teinte] = e end
    end
    local oeil = LocalPlayer():EyePos()
    local n = 0
    for teinte, e in pairs(plusFrais) do
        if n >= 20 then break end
        if e.pos:DistToSqr(oeil) < 1200 * 1200 then
            local sp = (e.pos + Vector(0, 0, 10)):ToScreen()
            if sp.visible then
                n = n + 1
                local c = couleur(teinte)
                draw.RoundedBox(4 * s, sp.x - 11 * s, sp.y - 11 * s, 22 * s, 22 * s, P.Rgba(10, 10, 12, 200 * a))
                draw.SimpleText(lettre(teinte), "ArkUI_BodyB", sp.x, sp.y, P.Rgba(c[1], c[2], c[3], 255 * a),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
end

local function zoom(s)
    local A = ANALYSE
    local t = CurTime() - A.t0
    local depuis = A.t1 and (CurTime() - A.t1) or 0
    if (A.etat ~= "attente" and depuis > ANALYSE_DUREE) or (A.etat == "attente" and t > 3) then ANALYSE = nil return end
    local W, H = ScrW(), ScrH()
    local cote = 300 * s
    local x, y = W - cote - 60 * s, H * 0.5 - cote * 0.62
    local a = math.Clamp(t / 0.25, 0, 1) * math.Clamp((ANALYSE_DUREE - depuis) / 0.4, 0, 1)
    local c = couleur(A.teinte)
    -- le zoom : une caméra au-dessus du pas, orteils vers le haut de l'image
    draw.RoundedBox(10 * s, x - 6 * s, y - 6 * s, cote + 12 * s, cote + 12 * s, P.Rgba(c[1], c[2], c[3], 220 * a))
    render.RenderView({
        origin = A.pos + Vector(0, 0, 46), angles = Angle(89.5, A.yaw, 0),
        x = math.floor(x), y = math.floor(y), w = math.floor(cote), h = math.floor(cote),
        fov = Lerp(math.Clamp(t / 0.5, 0, 1), 75, 30), znear = 2,
        drawviewmodel = false, drawhud = false, dopostprocess = false, drawmonitors = false,
    })
    -- la lecture en cours : une ligne qui balaie le pas
    if A.etat == "attente" then
        local ly = y + cote * ((t * 1.6) % 1)
        surface.SetDrawColor(236, 120, 112, 200 * a)
        surface.DrawRect(x, ly, cote, 2 * s)
    end
    -- la fiche sous le zoom
    local fy = y + cote + 16 * s
    local fh = 104 * s
    draw.RoundedBox(10 * s, x - 6 * s, fy, cote + 12 * s, fh, P.Rgba(14, 15, 19, 235 * a))
    draw.RoundedBox(4 * s, x + 6 * s, fy + 12 * s, 26 * s, 26 * s, P.Rgba(c[1], c[2], c[3], 255 * a))
    draw.SimpleText(lettre(A.teinte), "ArkUI_BodyB", x + 19 * s, fy + 25 * s, P.Rgba(12, 12, 15, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if A.etat == "attente" then
        draw.SimpleText("ANALYSE DE L'EMPREINTE…", "ArkUI_BodyB", x + 42 * s, fy + 25 * s, P.Rgba(244, 240, 232, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    elseif A.etat == "rien" then
        draw.SimpleText("Empreinte trop effacée", "ArkUI_BodyB", x + 42 * s, fy + 25 * s, P.Rgba(244, 240, 232, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Plus rien à lire sur ce pas.", "ArkUI_Tiny", x + 6 * s, fy + 58 * s, P.Rgba(190, 184, 184, 230 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(A.nom ~= "" and A.nom or "Inconnu", "ArkUI_BodyB", x + 42 * s, fy + 25 * s, P.Rgba(244, 240, 232, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Village : " .. (A.village ~= "" and A.village or "aucun"), "ArkUI_Tiny", x + 6 * s, fy + 58 * s,
            P.Rgba(200, 202, 208, 235 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Il y a " .. A.age .. " s · " .. A.allure, "ArkUI_Tiny", x + 6 * s, fy + 82 * s,
            P.Rgba(200, 202, 208, 235 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

hook.Add("HUDPaint", "ArkFS_Traque", function()
    if ANALYSE then zoom(ScrH() / 1080) end
    if ecranK < 0.01 or CurTime() > fin or _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6) : la loupe seule
    local W, H = ScrW(), ScrH()
    local s = H / 1080
    if cvDalto:GetBool() then lettres(s, ecranK) end
    -- au-dessus du bandeau « DANS L'OMBRE » (les deux peuvent se cumuler)
    draw.SimpleText("TRAQUE · " .. math.ceil(fin - CurTime()) .. " s", "ArkUI_BodyB", W / 2, H - 150 * s,
        P.Rgba(236, 120, 112, 210 * ecranK), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local aide = cvDalto:GetBool() and "Une lettre et une couleur par marcheur" or "Une couleur par marcheur · les pas frais sont les plus vifs"
    draw.SimpleText(aide .. " · " .. touche("fs_analyser", "p") .. " : analyser l'empreinte visée", "ArkUI_Tiny", W / 2, H - 122 * s,
        P.Rgba(190, 184, 184, 170 * ecranK), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- (18/11 : « on entend les bruits de pas d'une force spéciale invisible ») les pas des autres joueurs sont joués par
-- chaque client : le serveur seul (sv_fs.lua) ne suffit pas, comme pour les autres invisibilités
hook.Add("PlayerFootstep", "ArkFS_OmbreMuette", function(ply)
    if P.EstDansOmbre(ply) then return true end
end)

-- bascule du mode daltonien (bouton de la tablette, commande ark_fs_daltonien)
function P.BasculerDaltonien()
    local v = cvDalto:GetBool() and 0 or 1
    RunConsoleCommand("ark_fs_traque_daltonien", tostring(v))
    notifier(v == 1 and "Traque : mode daltonien activé (lettres et couleurs adaptées)." or "Traque : couleurs normales.")
end
concommand.Add("ark_fs_daltonien", function() P.BasculerDaltonien() end)

-- la touche d'analyse, dans le menu des touches du serveur (visible des seuls agents)
local function declarerTouche()
    if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
    for _, b in ipairs(ARK_KEYBINDINGS.Binds) do if b.id == "fs_analyser" then return true end end
    table.insert(ARK_KEYBINDINGS.Binds, { id = "fs_analyser", name = "Forces spéciales : analyser une empreinte (traque)",
        default = "p", func = P.AnalyserEmpreinte, visible = function() return P.EstMembre(LocalPlayer()) end })
    hook.Run("ARK_KeybindsChanged")
    return true
end
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
if not declarerTouche() then hook.Add("InitPostEntity", "ArkFS_ToucheAnalyse", function() declarerTouche() end) end

