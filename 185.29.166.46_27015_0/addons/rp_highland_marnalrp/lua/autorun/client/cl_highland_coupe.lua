-- oink.industries
-- lua source: addons/rp_highland_marnalrp/lua/autorun/client/cl_highland_coupe.lua
-- 24/12/2026, 3 h 32 : repris à la demande de Mickael (« utilise quand même ce système sur Highland pour le loin »), sans brouillard et sans voir moins loin.
-- Highland (24/12/2026) : à l'oeil nu, la vraie carte s'arrête à 10 500 unités (200 m, choix de Mickael du 24/12 à 11 h 40, 8 000 avant) et la miniature de la skybox prend la suite, comme sur
-- rp_asheville. Rien ne doit manquer au jeu :
--  * dès qu'on zoome (visée, lunette, jumelles), la coupure recule d'autant ; elle disparaît sous un champ de 48 degrés environ ;
--  * les vues de véhicule, de troisième personne, de spectateur et les lunettes TFA, qui font leur propre caméra, gardent la vue entière ;
--  * les joueurs, véhicules et objets placés au-delà sont dessinés par ce script, à leur place, dans la passe du ciel ;
--  * un tir, une explosion, un missile, un fumigène ou un incendie au-delà, devant le joueur, rend la vue entière tant qu'il dure.
-- marnal_highland_coupe 0 arrête tout.
local CARTE = game.GetMap()
if not string.find(CARTE, "^rp_highland_marnalrp_v[3-9]$") and not string.StartWith(CARTE, "rp_highland_marnalrp_ecl") then return end
local cv = CreateClientConVar("marnal_highland_coupe", "10500", false, false, "Highland : distance de la vraie carte à l'oeil nu, 0 = entière")
-- joueurs déjà connectés quand le fichier change : ils gardent sinon l'ancienne distance jusqu'à leur prochaine connexion
if cv:GetFloat() == 8000 then RunConsoleCommand("marnal_highland_coupe", "10500") end
local PORTEE, CHAMP, PIXELS = 13700, math.tan(math.rad(75) * .5), 540 / (.75 * math.tan(math.rad(75) * .5))
local C = MARNAL_HIGHLAND_COUPE or { plein = false, loin = {}, dessines = 0, bannis = {} }; MARNAL_HIGHLAND_COUPE = C      -- même table après un rechargement du fichier
local tan, rad, max, abs, find = math.tan, math.rad, math.max, math.abs, string.find

function C.Portee(fov)
    local c = cv:GetFloat()
    if c <= 0 or C.plein or not MARNAL_HIGHLAND_MINI then return end
    local d = c * max(1, CHAMP / tan(rad(math.Clamp(fov or 75, 5, 160)) * .5))
    if d < PORTEE then return d end
end
local function pose()
    local G = gmod.GetGamemode()
    if not G or not G.CalcView or G.CalcView == G.MarnalCoupe then return end
    local avant = G.CalcView
    G.MarnalCoupe = function(self, ply, o, a, fov, zn, zf)
        local v = avant(self, ply, o, a, fov, zn, zf)
        if istable(v) and not ply:InVehicle() and ply:GetViewEntity() == ply then
            local d = C.Portee(v.fov or fov)
            if d and d < (v.zfar or zf or 1e9) then v.zfar = d end
        end
        return v
    end
    G.CalcView = G.MarnalCoupe
end
-- pas de crochet InitPostEntity : un autre addon qui y rend une valeur empêche les suivants (vu en jeu le 24/12). On vérifie chaque seconde.
pose(); timer.Create("Marnal.Highland.Coupe", 1, 0, pose)

-- Ce qui se passe au loin : effets de tir, d'explosion, de feu et de fumée, obus et missiles en vol.
local OUI, NON = { "explos", "tracer", "muzzle", "fire", "smoke", "trail", "flame", "missile", "bomb" }, { "exhaust", "carengine_smoke", "wheelsmoke", "backfire" }
local PROJ = { "missile", "rocket", "bomb", "grenade", "smoke", "fumi", "flare", "fire", "shell", "projectile" }
local function contient(s, L) for i = 1, #L do if find(s, L[i], 1, true) then return true end end return false end
local FAITS, nomme = {}, {}
local function note(p) if #FAITS < 64 and p:DistToSqr(EyePos()) > (cv:GetFloat() - 800) ^ 2 then FAITS[#FAITS + 1] = { p, CurTime() + 3 } end end
if not effects.MarnalCoupe then
    local creer = effects.Create; effects.MarnalCoupe = true
    effects.Create = function(nom, t)
        local e = creer(nom, t)
        if e and e.Init and cv:GetFloat() > 0 then
            local n = string.lower(nom); if nomme[n] == nil then nomme[n] = contient(n, OUI) and not contient(n, NON) end
            if nomme[n] then local I = e.Init; e.Init = function(s, d) note(d:GetOrigin()); if find(n, "tracer", 1, true) then note(d:GetStart()) end; return I(s, d) end end
        end
        return e
    end
end
local suite = 0
local function etat()
    local o, f, t, r = EyePos(), EyeAngles():Forward(), CurTime(), (cv:GetFloat() - 800) ^ 2
    local plein = false
    for i = #FAITS, 1, -1 do local q = FAITS[i]; if q[2] < t then table.remove(FAITS, i) elseif not plein and (q[1] - o):Dot(f) > 0 and not q[1]:IsZero() then plein = true end end
    if not plein and LVS and LVS._ActiveBullets then
        for _, b in pairs(LVS._ActiveBullets) do
            local p = b.GetPos and b:GetPos() or b.Pos
            if p and p:DistToSqr(o) > r and (p - o):Dot(f) > 0 then plein = true; break end
        end
    end
    if not plein then for e, p in pairs(C.loin) do if p == 2 and e:IsValid() and (e:GetPos() - o):Dot(f) > 0 then plein = true; break end end end
    if plein then suite = t + 1 end
    C.plein = plein or t < suite
end

-- Entités au-delà de la coupure : parcours étalé sur 0,4 seconde quelle que soit la vitesse du jeu. (Avant le 24/12, 6 h 20 : cent par image,
-- soit 0,14 ms de trop par image à 1 000 images par seconde, mesuré sur le MSI, même dans une pièce fermée.)
-- 26/12 : vitres et portes des bâtiments. Au-delà de la coupure, la miniature porte déjà le bâtiment entier : les redessiner une à une ne se voyait pas et coûtait cher (121 objets depuis les toits de Bastion).
local FIXES = { func_breakable = true, func_door = true, func_door_rotating = true, prop_door_rotating = true, func_button = true }
local T, k, N, reste = {}, 1, {}, 0
local function trie(e, o, c)
    if not e:IsValid() or e:IsDormant() or e:GetNoDraw() or e == LocalPlayer() then return end
    local m = e:GetModel(); if not m or m == "" then return end
    local r, d = e:BoundingRadius(), e:GetPos():Distance(o)
    if d + r < c * .75 or d - r > 16000 then return end
    local n = e:GetClass()
    if FIXES[n] then return end
    if contient(n, PROJ) then return 2 end
    if r * 2 * PIXELS / max(d, 1) < 5 or n == "viewmodel" or C.bannis[n] then return end
    if e:IsWeapon() then local p = e:GetOwner(); if IsValid(p) then return end end      -- l'arme en main suit son porteur
    return 1
end
hook.Add("Think", "Marnal.Highland.Coupe", function()
    local c = cv:GetFloat()
    if c <= 0 then C.plein = false; return end
    etat()
    reste = reste + #T * RealFrameTime() / .4
    local n = math.floor(reste)
    if n > 0 then
        reste = reste - n; n = math.min(n, 200)
        local o = EyePos()
        for i = k, math.min(k + n - 1, #T) do local e = T[i]; local v = trie(e, o, c); if v then N[e] = v end end
        k = k + n
    end
    if k > #T then C.loin, N, T, k, reste = N, {}, ents.GetAll(), 1, 0 end
end)
local function dessine(e)
    if e:IsPlayer() then e:DrawModel(); local w = e:GetActiveWeapon(); if w:IsValid() and not w:GetNoDraw() then w:DrawModel() end
    elseif e.Draw then e:Draw(STUDIO_RENDER) else e:DrawModel() end
end
-- Appelé par cl_highland_mini.lua juste après la miniature. Mêmes profondeurs que la skybox (échelle 16), donc le relief de la miniature les cache.
function C.Dessine(v)
    C.dessines = 0
    if not v or (v.zfar or 1e9) >= PORTEE or not next(C.loin) then return end
    local o, f, d, h, ouvert = v.origin, v.angles:Forward(), v.angles:Right(), v.angles:Up(), false
    local tl = tan(rad(math.Clamp(v.fov, 5, 165)) * .5); local ra = v.aspectratio; if not ra or ra <= 0 then ra = ScrW() / ScrH() end
    local th = tl / ra; local c = v.zfar / math.sqrt(1 + tl * tl + th * th) - 200
    for e, p in pairs(C.loin) do
        if e:IsValid() and not e:IsDormant() and not e:GetNoDraw() then
            local r, l = e:BoundingRadius(), e:WorldSpaceCenter() - o; local z = l:Dot(f)
            if z + r > c and abs(l:Dot(d)) <= z * tl + r * 1.5 and abs(l:Dot(h)) <= z * th + r * 1.5 then
                if not ouvert then cam.Start3D(o, v.angles, v.fov, v.x or 0, v.y or 0, v.width or ScrW(), v.height or ScrH(), 32, 56755 * 16); ouvert = true end
                local ok = pcall(dessine, e); C.dessines = C.dessines + 1
                if not ok then C.bannis[e:GetClass()] = true; C.loin[e] = nil end
            end
        end
    end
    if ouvert then cam.End3D() end
end

