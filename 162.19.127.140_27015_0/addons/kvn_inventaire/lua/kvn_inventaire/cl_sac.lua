-- oink.industries
-- lua source: addons/kvn_inventaire/lua/kvn_inventaire/cl_sac.lua






local I = KvnInv
local cfg = I.Config
local OP, ACT, MSG = I.OP, I.ACT, I.MSG
local BITS = I.BITS_CASE

I.Etat = I.Etat or { cap = cfg.Cases, n = cfg.Cases, cases = {}, pleines = 0, version = 0 }
local E = I.Etat


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons[I.CLASSE_SAC] = { "Inventaire", "SAC", "util" }



local function C(r, g, b, a) return Color(r, g, b, a or 255) end
I.Couleurs = {
    craie = C(244, 247, 243), craie70 = C(244, 247, 243, 179), craie50 = C(244, 247, 243, 128),
    craie42 = C(244, 247, 243, 107), craie30 = C(244, 247, 243, 77),
    encre = C(15, 42, 51), lagon = C(34, 201, 190), lagonClair = C(127, 232, 220),
    or_ = C(255, 209, 102), corail = C(240, 106, 90), corailClair = C(248, 144, 127),
    pastille = C(15, 42, 51, 225), pastilleBord = C(127, 232, 220, 87),
}
local COL = I.Couleurs

I.k = 1
local function S(v) return math.floor(v * I.k + 0.5) end
I.S = S

local policesFaites
function I.Polices()
    local k = math.min(ScrW() / 1920, ScrH() / 1080)
    if policesFaites == k then return end
    policesFaites, I.k = k, k

    local function f(nom, police, px)
        surface.CreateFont(nom, { font = police, size = math.max(10, math.floor(px * k + 0.5)), weight = 400,
            antialias = true, extended = true })
    end
    f("KvnInv_T22", "Kaven Titre", 22)
    f("KvnInv_T17", "Kaven Titre", 17)
    f("KvnInv_T14", "Kaven Titre", 14)
    f("KvnInv_T12", "Kaven Titre", 12)
    f("KvnInv_T26", "Kaven Titre", 26)
    f("KvnInv_G20", "Kaven Texte Gras", 20)
    f("KvnInv_G16", "Kaven Texte Gras", 16)
    f("KvnInv_G15", "Kaven Texte Gras", 15)
    f("KvnInv_G14", "Kaven Texte Gras", 14)
    f("KvnInv_G13", "Kaven Texte Gras", 13)
    f("KvnInv_M13", "Kaven Texte Moyen", 13)
    f("KvnInv_M12", "Kaven Texte Moyen", 12)
end
hook.Add("OnScreenSizeChanged", "KvnInv_Polices", function()
    policesFaites = nil
    I.Polices()
    if I.Relayout then I.Relayout() end
end)



local function lireCase()
    local g = net.ReadUInt(3)
    if g == 0 then return nil end
    local c = { t = I.Genres[g] or "objet", n = net.ReadString(), m = net.ReadString(), s = net.ReadUInt(8),
        q = net.ReadUInt(8) }
    c.qte = "×" .. c.q
    return c
end
I.LireCase = lireCase

local function apresChangement()
    local p = 0
    for i = 1, E.n do if E.cases[i] then p = p + 1 end end
    E.pleines = p
    E.compte = tostring(p)
    E.total = " / " .. E.cap
    E.ratio = p .. " / " .. E.cap
    E.version = E.version + 1
    if I.Rafraichir then I.Rafraichir() end
end
apresChangement()

net.Receive("kvn_inv", function()
    local op = net.ReadUInt(2)
    E.cap = net.ReadUInt(BITS)
    if op == OP.TOUT then
        E.recu = true
        E.n = net.ReadUInt(BITS)
        local cases = {}
        for i = 1, E.n do cases[i] = lireCase() end
        E.cases = cases
        apresChangement()
    elseif op == OP.CASES then
        E.n = net.ReadUInt(BITS)
        local a = net.ReadUInt(BITS)
        E.cases[a] = lireCase()
        local b = net.ReadUInt(BITS)
        if b > 0 then E.cases[b] = lireCase() end
        for i = E.n + 1, 64 do E.cases[i] = nil end
        apresChangement()
    elseif op == OP.MESSAGE then
        local genre = net.ReadUInt(2)
        I.Afficher(net.ReadString(), genre)
    elseif op == OP.OUVRIR then
        if I.Ouvrir then I.Ouvrir() end
    end
end)

function I.Demander(act, i, extra)
    net.Start("kvn_inv")
    net.WriteUInt(act, 4)
    net.WriteUInt(i or 0, BITS)
    if act == ACT.DEPLACER then
        net.WriteUInt(extra or 0, BITS)
    elseif act == ACT.DONNER then
        net.WriteEntity(IsValid(extra) and extra or NULL)
    elseif act == ACT.RANGER then
        net.WriteString(extra or "")
    end
    net.SendToServer()
end




local prochaineSynchro = 0
function I.DemanderSynchro()
    if E.recu or RealTime() < prochaineSynchro then return end
    prochaineSynchro = RealTime() + 5
    net.Start("kvn_inv")
    net.WriteUInt(0, 4)
    net.SendToServer()
end
hook.Add("InitPostEntity", "KvnInv_Synchro", function() I.DemanderSynchro() end)



local function sacEnMain()
    local ply = LocalPlayer()
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == I.CLASSE_SAC
end
I.SacEnMain = sacEnMain

local message

local function dessinerMessageSeul()
    if not message or RealTime() > message.fin or sacEnMain() then
        hook.Remove("HUDPaint", "KvnInv_Message")
        return
    end
    I.DessinerMessage(ScrW() / 2, ScrH() / 2 + S(44))
end



function I.Afficher(texte, genre)
    if genre == MSG.ERREUR then surface.PlaySound("common/wpn_denyselect.wav") end
    if I.MessagePanneau and I.MessagePanneau(texte, genre) then return end
    message = { texte = texte, genre = genre, fin = RealTime() + (genre == MSG.ERREUR and 2.6 or 2) }
    if not sacEnMain() then hook.Add("HUDPaint", "KvnInv_Message", dessinerMessageSeul) end
end

function I.DessinerMessage(cx, y)
    if not message then return false end
    local t = RealTime()
    if t > message.fin then message = nil return false end
    I.Polices()
    local a = math.Clamp((message.fin - t) / 0.3, 0, 1)
    surface.SetAlphaMultiplier(a)
    if not message.tw then
        surface.SetFont("KvnInv_G16")
        message.tw = surface.GetTextSize(message.texte)
    end
    local tw = message.tw
    local pastille = S(10)
    local w, h = S(16) + pastille + S(10) + tw + S(18), S(44)
    local x = math.floor(cx - w / 2)
    draw.RoundedBox(S(16), x, y, w, h, COL.pastilleBord)
    draw.RoundedBox(S(14), x + S(2), y + S(2), w - S(4), h - S(4), COL.pastille)
    local couleur = message.genre == MSG.ERREUR and COL.corail or COL.lagon
    draw.RoundedBox(pastille / 2, x + S(16), y + (h - pastille) / 2, pastille, pastille, couleur)
    draw.SimpleText(message.texte, "KvnInv_G16", x + S(16) + pastille + S(10), y + h / 2, COL.craie, 0, 1)
    surface.SetAlphaMultiplier(1)
    return true
end




local function souris(x, y, w, h, droit, alpha)
    local r = math.floor(w / 2)
    local hb = math.floor(h * 0.45)
    draw.RoundedBox(r, x, y, w, h, COL.craie)
    if droit then
        draw.RoundedBoxEx(r, x + r, y, w - r, hb, COL.lagon, false, true, false, false)
    else
        draw.RoundedBoxEx(r, x, y, r, hb, COL.lagon, true, false, false, false)
    end
    surface.SetDrawColor(15, 42, 51, alpha or 255)
    surface.DrawRect(x + r - 1, y, 2, hb)
    surface.DrawRect(x, y + hb - 1, w, 2)
end
I.Souris = souris



I.PlatsFastFood = { rfs_burger = "Burger", rfs_friesbag = "Frites", rfs_sodacup = "Soda" }

local function visable(ent)
    if ent:IsPlayer() or ent:IsNPC() or ent:IsVehicle() or ent:IsRagdoll() then return false end
    if ent:IsWeapon() then return not IsValid(ent:GetOwner()) end
    local classe = ent:GetClass()
    if classe == "spawned_weapon" then return true end


    if classe == "rfs_burger" then return not IsValid(ent:GetParent()) end
    if classe == "rfs_friesbag" then return ent:GetBodygroup(1) == 1 end
    if classe == "rfs_sodacup" then
        return RFS ~= nil and isfunction(RFS.GetNWVariables) and RFS.GetNWVariables("rfs_soda_color", ent) ~= nil
    end
    return I.ClasseAutorisee(classe)
end

local function nomVise(ent)
    local classe = ent:GetClass()
    if classe == "spawned_weapon" and ent.GetWeaponClass then return I.NomArme(ent:GetWeaponClass()) end
    if ent:IsWeapon() then return I.NomArme(classe) end
    if classe == "spawned_ammo" then return "Munitions" end
    if classe == "spawned_food" then return ent.FoodName or "Nourriture" end
    if I.PlatsFastFood[classe] then return I.PlatsFastFood[classe] end
    return I.NomEntite(ent)
end

local vise, viseNom, viseLigne, viseVersion, prochainScan = nil, nil, nil, -1, 0

function I.DessinerViseur()
    if I.PanneauOuvert and I.PanneauOuvert() then return end
    if not E.recu then I.DemanderSynchro() end
    I.Polices()
    local W, H = ScrW(), ScrH()
    local t = RealTime()


    if t >= prochainScan then
        prochainScan = t + 0.1
        local tr = LocalPlayer():GetEyeTrace()
        local ent = tr.Entity
        if IsValid(ent) and not ent:IsWorld() and tr.StartPos:DistToSqr(tr.HitPos) <= cfg.DistanceRamasser ^ 2
            and visable(ent) then
            if ent ~= vise then vise, viseNom, viseVersion = ent, nomVise(ent), -1 end
        else
            vise = nil
        end
    end
    if vise and not IsValid(vise) then vise = nil end
    if vise and viseVersion ~= E.version then
        viseVersion = E.version
        viseLigne = viseNom .. " · " .. E.ratio
    end





    local y = H / 2 + S(44)
    if I.DessinerMessage(W / 2, y) then return end

    if vise then
        surface.SetFont("KvnInv_G16")
        local w1 = surface.GetTextSize("Ramasser")
        surface.SetFont("KvnInv_M13")
        local w2 = surface.GetTextSize(viseLigne)
        local w = S(12) + S(18) + S(12) + math.max(w1, w2) + S(18)
        local h = S(54)
        local x = math.floor(W / 2 - w / 2)
        draw.RoundedBox(S(18), x, y, w, h, COL.pastilleBord)
        draw.RoundedBox(S(16), x + S(2), y + S(2), w - S(4), h - S(4), COL.pastille)
        souris(x + S(12), y + (h - S(26)) / 2, S(18), S(26), false)
        local tx = x + S(12) + S(18) + S(12)
        draw.SimpleText("Ramasser", "KvnInv_G16", tx, y + S(9), COL.craie)
        draw.SimpleText(viseLigne, "KvnInv_M13", tx, y + S(29), COL.or_)
    end


end

