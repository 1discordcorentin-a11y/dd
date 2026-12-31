-- oink.industries
-- lua source: addons/lp_poses/lua/lp_poses/cl_poses.lua
--[[-------------------------------------------------------------------------
    lp_poses : client — menu (touche K, !poses, lp_poses), vue à la 3e personne pendant une posture, réglage en jeu
    Réglages du joueur : lp_poses_touche <touche> (ex. « lp_poses_touche k »), lp_poses_camera 0/1
---------------------------------------------------------------------------]]
local P = LPPoses
local cfg = P.Config
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp

local cvTouche = CreateClientConVar("lp_poses_touche", input.GetKeyName(cfg.Touche) or "k", true, false, "Touche du menu des poses")
local cvCamera = CreateClientConVar("lp_poses_camera", cfg.Camera and "1" or "0", true, false, "Vue à la 3e personne pendant une posture")

function P.NomTouche()
    return string.upper(cvTouche:GetString())
end

local function S(v) return floor(v * math.max(0.7, ScrH() / 1080) + 0.5) end
local POL = { [600] = "LP Manrope SemiBold", [700] = "LP Manrope Bold", [800] = "LP Manrope ExtraBold" }
local function polices()
    surface.CreateFont("LPPoses.Titre", { font = POL[800], size = S(22), weight = 800, extended = true })
    surface.CreateFont("LPPoses.Section", { font = POL[700], size = S(13), weight = 700, extended = true })
    surface.CreateFont("LPPoses.Nom", { font = POL[700], size = S(16), weight = 700, extended = true })
    surface.CreateFont("LPPoses.Petit", { font = POL[600], size = S(12), weight = 600, extended = true })
end
polices()
hook.Add("OnScreenSizeChanged", "LPPoses.Polices", polices)

local C = { fond = Color(11, 20, 40, 240), carte = Color(19, 30, 54), carteS = Color(27, 41, 66), actif = Color(198, 163, 94),
    texte = Color(243, 239, 227), gris = Color(155, 164, 185), doux = Color(155, 164, 185) }

local function action(op, i)
    net.Start("LPPoses.Action")
    net.WriteUInt(op, 2)
    net.WriteUInt(i or 0, 6)
    net.SendToServer()
end

---------------------------------------------------------------- menu
local menu
local function fermer() if IsValid(menu) then menu:AlphaTo(0, 0.12, 0, function(_, p) if IsValid(p) then p:Remove() end end) end end

function P.OuvrirMenu()
    if IsValid(menu) then return fermer() end
    local lp = LocalPlayer()
    local liste = cfg.Postures
    local col, tw, th, ec = 3, S(200), S(52), S(8)
    local lignes = math.ceil(#liste / col)
    local W = col * tw + (col - 1) * ec + S(40)
    local H = S(64) + lignes * (th + ec) + S(54)
    menu = vgui.Create("DFrame")
    menu:SetSize(W, H)
    menu:Center()
    menu:SetTitle("")
    menu:ShowCloseButton(false)
    menu:MakePopup()
    menu:SetKeyboardInputEnabled(false)
    menu:SetAlpha(0)
    menu:AlphaTo(255, 0.12)
    menu.Paint = function(self, w, h)
        draw.RoundedBox(S(14), 0, 0, w, h, C.fond)
        draw.SimpleText("Postures", "LPPoses.Titre", S(20), S(18), C.texte)
        draw.SimpleText("Bouger arrête la posture · " .. P.NomTouche() .. " pour fermer", "LPPoses.Petit", w - S(20), S(26), C.gris, TEXT_ALIGN_RIGHT)
    end
    for i, e in ipairs(liste) do
        local b = vgui.Create("DButton", menu)
        b:SetText("")
        b:SetPos(S(20) + ((i - 1) % col) * (tw + ec), S(64) + math.floor((i - 1) / col) * (th + ec))
        b:SetSize(tw, th)
        local dispo = not e.seq or (lp:LookupSequence(e.seq) or -1) >= 0
        b.Paint = function(self, w, h)
            local actif = lp:GetNW2Int("lppose", 0) == i
            draw.RoundedBox(S(10), 0, 0, w, h, actif and dispo and C.actif or (self:IsHovered() and dispo and C.carteS or C.carte))
            draw.SimpleText(e.nom, "LPPoses.Nom", S(14), h / 2, dispo and (actif and C.fond or C.texte) or C.doux, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if not dispo then draw.SimpleText("indisponible", "LPPoses.Petit", w - S(10), S(6), C.doux, TEXT_ALIGN_RIGHT) end
        end
        b.DoClick = function()
            if not dispo then return end
            surface.PlaySound("ui/buttonclick.wav")
            action(1, i)
            fermer()
        end
    end
    local stop = vgui.Create("DButton", menu)
    stop:SetText("")
    stop:SetPos(S(20), H - S(46)) stop:SetSize(W - S(40), S(32))
    stop.Paint = function(self, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, self:IsHovered() and C.carteS or C.carte)
        draw.SimpleText("Arrêter la posture", "LPPoses.Nom", w / 2, h / 2, C.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    stop.DoClick = function() action(3) fermer() end
end
concommand.Add("lp_poses", P.OuvrirMenu)

local function ouvrirDepuisMenuC()
    LPHud.MenuC.Fermer()
    P.OuvrirMenu()
end

hook.Add("LPHud_MenuC", "LPPoses.MenuC", function(items)
    local pos = #items + 1
    for i, it in ipairs(items) do
        if it.label == "Changer de vêtements" then pos = i + 1 break end
    end
    table.insert(items, pos, {
        label = function() return "Postures (" .. P.NomTouche() .. ")" end,
        icone = "user", fn = ouvrirDepuisMenuC,
    })
end)

-- touche du menu : ouvre / ferme (pas pendant la saisie de texte, ni par-dessus un autre menu)
local appuye = false
hook.Add("Think", "LPPoses.Touche", function()
    local k = input.GetKeyCode(cvTouche:GetString())
    if not k or k <= 0 then return end
    local bas = input.IsKeyDown(k)
    if bas and not appuye then
        local libre = not gui.IsGameUIVisible() and not IsValid(vgui.GetKeyboardFocus()) and not LocalPlayer():IsTyping()
        if libre and not (LPTuto and LPTuto.etape) then
            if LPHud and LPHud.MenuC and LPHud.MenuC.EstOuvert() then
                ouvrirDepuisMenuC()
            elseif IsValid(menu) or not vgui.CursorVisible() then
                P.OuvrirMenu()
            end
        end
    end
    appuye = bas
end)

hook.Add("OnPlayerChat", "LPPoses.Commande", function(ply, texte)
    if ply ~= LocalPlayer() then return end
    local t = string.lower(string.Trim(texte or ""))
    if t == "!poses" or t == "/poses" or t == "!emotes" then P.OuvrirMenu() return true end
end)

---------------------------------------------------------------- réglage en jeu (local, sans redémarrer)
-- lp_poses_reglage <n° posture> <D|G> <main|coude|poignet|paume> <avant> <écart> <hauteur>
-- Change la posture chez toi seulement, puis affiche la ligne à recopier dans sh_config.lua.
concommand.Add("lp_poses_reglage", function(_, _, a)
    local p = cfg.Postures[tonumber(a[1] or "")]
    local cote, champ = string.upper(a[2] or ""), string.lower(a[3] or "")
    local x, y, z = tonumber(a[4] or ""), tonumber(a[5] or ""), tonumber(a[6] or "")
    if not p or not p.D or (cote ~= "D" and cote ~= "G") or (champ ~= "main" and champ ~= "coude" and champ ~= "poignet" and champ ~= "paume") or not (x and y and z) then
        print("Usage : lp_poses_reglage <n°> <D|G> <main|coude|poignet|paume> <avant> <écart> <hauteur>")
        for i, q in ipairs(cfg.Postures) do
            if q.D then print(string.format("  %d  %s", i, q.nom)) end
        end
        return
    end
    if cote == "G" and not p.G then p.G = { main = Vector(p.D.main), coude = Vector(p.D.coude) } end
    p[cote][champ] = Vector(x, y, z)
    local function v(t) return string.format("Vector(%g, %g, %g)", t.x, t.y, t.z) end
    local function b(t)
        local r = string.format("{ main = %s, coude = %s", v(t.main), v(t.coude))
        if t.poignet then r = r .. ", poignet = " .. v(t.poignet) end
        if t.paume then r = r .. ", paume = " .. v(t.paume) end
        if t.plate then r = r .. ", plate = true" end
        return r .. " }"
    end
    local ligne = string.format('{ nom = "%s", D = %s', p.nom, b(p.D))
    if p.G then ligne = ligne .. ", G = " .. b(p.G) end
    if p.Jambes then ligne = ligne .. string.format(", Jambes = { ecart = %g }", p.Jambes.ecart) end
    print(ligne .. " },")
end)

---------------------------------------------------------------- vue à la 3e personne pendant une posture
local recul = 0
hook.Add("CalcView", "LPPoses.Camera", function(ply, origine, angles, fov)
    local enPose = P.Posture(ply) ~= nil and cvCamera:GetBool() and not ply:InVehicle()
    recul = Lerp(FrameTime() * 6, recul, enPose and 1 or 0)
    if recul < 0.01 then return end
    local dist = 90 * recul
    local cible = origine - angles:Forward() * dist + angles:Right() * 12 * recul
    local tr = util.TraceHull({ start = origine, endpos = cible, filter = ply, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6), mask = MASK_SOLID_BRUSHONLY })
    return { origin = tr.HitPos, angles = angles, fov = fov, drawviewer = true }
end)

