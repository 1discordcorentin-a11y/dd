-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/pc/cl_ecran.lua



















KvnHacker = KvnHacker or {}
KvnHacker.PC = KvnHacker.PC or {}
local PC = KvnHacker.PC
local E = PC.Ecran or {}
PC.Ecran = E



local VERT_DEF, VERT_DOUX_DEF, FOND_DEF = Color(70, 235, 140), Color(40, 150, 92), Color(4, 10, 7)
local function couleurs()
    local T = KvnHacker.Theme
    return (T and T.Vert) or VERT_DEF, (T and T.VertDoux) or VERT_DOUX_DEF, (T and T.Fond) or FOND_DEF
end


local HEX = "0123456789abcdef"
local ASCII = "abcdefghijklmnopqrstuvwxyz0123456789.:-_/+=#"
local function hex2(n) local a, b = math.floor(n / 16) + 1, n % 16 + 1 return HEX:sub(a, a) .. HEX:sub(b, b) end

local ETATS = {
    "kvn-shell 2.4  session {id}",
    "synchronisation du tampon .......... ok",
    "canal {c}  signal {s} %",
    "flux {c} ouvert  {n} paquets",
    "mémoire {s} %  charge {p}",
    "horloge {h}  dérive 0,{c} ms",
    "relais {c} en écoute",
    "tampon {id}  vidé",
    "intégrité .......................... ok",
    "file d'attente {n}  reste {c}",
}

local function remplir(modele)
    return (modele:gsub("{(%a+)}", function(k)
        if k == "id" then return "0x" .. hex2(math.random(0, 255)) .. hex2(math.random(0, 255))
        elseif k == "c" then return tostring(math.random(2, 64))
        elseif k == "s" then return tostring(math.random(38, 97))
        elseif k == "n" then return string.format("%d %03d", math.random(1, 9), math.random(0, 999))
        elseif k == "p" then return string.format("%d,%02d", math.random(0, 3), math.random(0, 99))
        elseif k == "h" then return os.date("%H:%M:%S")
        end
        return k
    end))
end

local function ligneDonnees()
    local adr = hex2(math.random(0, 255)) .. hex2(math.random(0, 255)) .. hex2(math.random(0, 255)) .. "0"
    local oct, asc = {}, {}
    for i = 1, 8 do
        oct[i] = hex2(math.random(0, 255))
        local k = math.random(1, #ASCII)
        asc[i] = ASCII:sub(k, k)
    end
    return adr .. "  " .. table.concat(oct, " ") .. "  " .. table.concat(asc)
end

local function ligneBarre()
    local n = math.random(4, 20)
    return "[" .. string.rep("#", n) .. string.rep(".", 20 - n) .. "] " .. math.floor(n / 20 * 100) .. " %"
end


local LIGNES_MAX = 40
local lignes = {}
local enCours
local prochaine = 0

local function ajouter(t, faible)
    lignes[#lignes + 1] = { t, faible }
    if #lignes > LIGNES_MAX then table.remove(lignes, 1) end
end

local function avancer(maintenant)
    if enCours then
        enCours.n = enCours.n + math.random(1, 3)
        if enCours.n >= utf8.len(enCours.texte) then
            ajouter(enCours.texte, false)
            enCours = nil
            prochaine = maintenant + 0.25
        end
        return
    end
    if maintenant < prochaine then return end
    local r = math.random()
    if r < 0.18 then
        enCours = { texte = "> " .. remplir(ETATS[math.random(#ETATS)]), n = 0 }
    elseif r < 0.30 then
        ajouter(ligneBarre(), false)
        prochaine = maintenant + 0.3
    else

        for _ = 1, math.random(1, 3) do ajouter(ligneDonnees(), true) end
        prochaine = maintenant + math.Rand(0.09, 0.35)
    end
end

for _ = 1, 24 do ajouter(math.random() < 0.7 and ligneDonnees() or remplir(ETATS[math.random(#ETATS)]), true) end


local polices = {}
local function estFixe(nom)
    surface.SetFont(nom)
    local a = surface.GetTextSize("iiiiiiii")
    local b = surface.GetTextSize("MMMMMMMM")
    return a > 0 and math.abs(a - b) <= 1
end


local function police(px)
    px = math.max(8, math.floor(px + 0.5))
    if polices[px] then return polices[px] end
    local nom
    for _, famille in ipairs({ "Share-TechMono", "Lucida Console", "Courier New" }) do
        nom = "KvnHackerPC.Mono." .. famille .. "." .. px
        surface.CreateFont(nom, { font = famille, size = px, weight = 400, antialias = true, extended = true })
        if estFixe(nom) then break end
    end
    polices[px] = nom
    return nom
end




local function balayer(x, y, w, h, couleur)
    local hb = h * 0.1
    local by = y + ((RealTime() / 4) % 1.2 - 0.1) * h - hb
    for i = 0, 7 do
        local y0 = math.max(y, by + hb * i / 8)
        local y1 = math.min(y + h, by + hb * (i + 1) / 8)
        if y1 > y0 then
            couleur((i + 1) / 8)
            surface.DrawRect(x, y0, w, y1 - y0)
        end
    end
end



E.hRepos = nil
local function nombreLignes()
    local h = E.hRepos or ScrH() * 0.37
    return math.Clamp(math.Round(h / 16.7), 16, 26)
end




function E.PeindreTerminal(x, y, w, h, alpha)
    alpha = alpha or 1
    local T = KvnHacker.Theme
    local avecTheme = T and T.Mono and T.Couleur and T.Vert and T.Fond
    local nl = nombreLignes()
    local lh = h / (nl + 0.5)
    local taille = lh * 0.78
    local marge = w * 0.03
    local cy = y + h - lh * 1.25
    local curseur = (RealTime() % 1) < 0.55
    local tex = "> "
    if enCours then

        local fin = utf8.offset(enCours.texte, enCours.n + 1)
        tex = enCours.texte:sub(1, (fin or #enCours.texte + 1) - 1)
    end
    if avecTheme then
        local A, F = T.A, T.FondCourant
        T.A, T.FondCourant = 1, T.Fond
        T.Couleur(T.Fond, 255 * alpha)
        surface.DrawRect(x, y, w, h)
        T.Mono(tex, x + marge, cy, taille, T.Vert, 255 * alpha, 0)
        if curseur then
            T.Couleur(T.Vert, 220 * alpha)
            surface.DrawRect(x + marge + T.MonoLargeur(tex, taille) + 1, cy + lh * 0.1, lh * 0.45, lh * 0.72)
        end
        for i = #lignes, math.max(1, #lignes - nl + 2), -1 do
            cy = cy - lh
            local l = lignes[i]
            local fondu = cy < y + lh * 3 and math.Clamp((cy - y) / (lh * 3), 0.15, 1) or 1
            T.Mono(l[1], x + marge, cy, taille, T.Vert, (l[2] and T.A2 or T.A1) * alpha * fondu, 0)
        end
        balayer(x, y, w, h, function(k) T.Couleur(T.Vert, 7 * k * alpha) end)
        T.A, T.FondCourant = A, F
        return
    end
    local vert, doux, fond = couleurs()
    surface.SetDrawColor(fond.r, fond.g, fond.b, 255 * alpha)
    surface.DrawRect(x, y, w, h)
    local f = police(taille)
    surface.SetFont(f)
    surface.SetTextColor(vert.r, vert.g, vert.b, 255 * alpha)
    surface.SetTextPos(x + marge, cy)
    surface.DrawText(tex)
    if curseur then
        local tw = surface.GetTextSize(tex)
        surface.SetDrawColor(vert.r, vert.g, vert.b, 220 * alpha)
        surface.DrawRect(x + marge + tw + 1, cy + lh * 0.12, lh * 0.45, lh * 0.72)
    end
    for i = #lignes, math.max(1, #lignes - nl + 2), -1 do
        cy = cy - lh
        local l = lignes[i]
        local c = l[2] and doux or vert
        surface.SetTextColor(c.r, c.g, c.b, 255 * alpha * (cy < y + lh * 3 and math.Clamp((cy - y) / (lh * 3), 0.15, 1) or 1))
        surface.SetTextPos(x + marge, cy)
        surface.DrawText(l[1])
    end
    balayer(x, y, w, h, function(k) surface.SetDrawColor(vert.r, vert.g, vert.b, 7 * k * alpha) end)
end



local DRAPEAUX_TEX = 2 + 4 + 8 + 16
local AUTOMIPMAP = 2

local cibles = {}
local function cible(nom, w, h)
    local c = cibles[nom]
    if c and c.w == w and c.h == h then return c end
    local id = "kvn_hacker_pc_" .. nom .. "_" .. w .. "x" .. h
    local rt = GetRenderTargetEx(id, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX_TEX, AUTOMIPMAP, IMAGE_FORMAT_RGBA8888)

    local mat = CreateMaterial(id, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$nofog"] = 1 })
    mat:SetTexture("$basetexture", rt)
    c = { rt = rt, mat = mat, w = w, h = h }
    cibles[nom] = c
    return c
end


function PC.RectFinal()
    local sw, sh = ScrW(), ScrH()
    local h = math.Round(0.75 * sh)
    local w = math.Round(h * 1.6)
    if w > 0.9 * sw then
        w = math.Round(0.9 * sw)
        h = math.Round(w / 1.6)
    end
    return math.floor((sw - w) / 2), math.floor((sh - h) / 2), w, h
end



local function peindreDans(c, f)
    render.PushRenderTarget(c.rt)
    cam.Start2D()
        render.Clear(0, 0, 0, 255)
        local ok, err = pcall(f, c.w, c.h)
        if not ok then
            render.SetScissorRect(0, 0, 0, 0, false)
            ErrorNoHalt("[Kaven Hacker PC] écran : " .. tostring(err) .. "\n")
        end
    cam.End2D()
    render.PopRenderTarget()
end



local function tailleRepos()
    local h = math.Clamp(math.Round((E.hRepos or ScrH() * 0.37) / 32) * 32, 160, 640)
    return math.Round(h * 1.6), h
end

local derniereRepos, derniereAutres = 0, 0
local fixePeinte = false
E.vuMoi, E.vuAutres = 0, 0
E.zoom = 0
E.peindreZoom = false


local erreurSignalee = false
local function peindreInterface(x, y, w, h, a)
    local UI = KvnHacker.UI
    if not (UI and isfunction(UI.Peindre)) then return false end
    local ok, err = pcall(UI.Peindre, x, y, w, h, a)
    if not ok then

        render.SetScissorRect(0, 0, 0, 0, false)
        if not erreurSignalee then
            erreurSignalee = true
            ErrorNoHalt("[Kaven Hacker PC] KvnHacker.UI.Peindre : " .. tostring(err) .. "\n")
        end
    end
    return ok
end
E.PeindreInterface = peindreInterface

hook.Add("PreRender", "KvnHackerPC_Ecran", function()
    local t = RealTime()
    local actif = t - E.vuMoi < 0.25 or t - E.vuAutres < 0.25
    if not actif then return end
    avancer(t)

    if t - E.vuMoi < 0.25 and E.zoom <= 0 and t - derniereRepos >= 1 / 30 then
        derniereRepos = t
        local w, h = tailleRepos()
        peindreDans(cible("repos", w, h), function(cw, ch) E.PeindreTerminal(0, 0, cw, ch, 1) end)
    end

    if E.peindreZoom then
        E.peindreZoom = false
        local _, _, w, h = PC.RectFinal()
        local a = E.alphaInterface or 0
        peindreDans(cible("zoom", w, h), function(cw, ch)
            if a < 1 then E.PeindreTerminal(0, 0, cw, ch, 1) end
            if a > 0 then peindreInterface(0, 0, cw, ch, a) end
        end)
    end

    if t - E.vuAutres < 0.25 and t - derniereAutres >= 1 / 8 then
        derniereAutres = t
        peindreDans(cible("autres", 320, 200), function(cw, ch) E.PeindreTerminal(0, 0, cw, ch, 1) end)
    end
end)


function E.Materiel(quoi)
    if quoi == "zoom" then
        local _, _, w, h = PC.RectFinal()
        return cible("zoom", w, h).mat
    elseif quoi == "autres" then
        return cible("autres", 320, 200).mat
    elseif quoi == "fixe" then
        local c = cible("fixe", 160, 100)
        if not fixePeinte then
            fixePeinte = true
            peindreDans(c, function(cw, ch) E.PeindreTerminal(0, 0, cw, ch, 1) end)
        end
        return c.mat
    end
    local w, h = tailleRepos()
    return cible("repos", w, h).mat
end

hook.Add("OnScreenSizeChanged", "KvnHackerPC_Ecran", function()

    fixePeinte = false
end)

