-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/combat/cl_degats_recap.lua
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

-- RECAP DU COMBO (22/12/2026, Slayn : « à chaque fin de combo […] en blanc […] ce qu'on lui a mis au total »).
--
-- Quand je cesse de toucher une cible, un gros chiffre blanc au-dessus de sa tete donne tout ce que je lui ai mis
-- pendant le combo. Les joueurs le demandaient pour les melees : le compteur en haut a droite additionne toutes les
-- cibles, on ne savait pas combien avait pris celle qu'on vise.
--
-- Aucun message reseau en plus : cl_damage.lua passe ici chaque chiffre de degats qu'il recoit deja
-- (ARK_ShowDamageNumber, envoye a l'attaquant seul). Seulement mes coups sur autrui : ni soins, ni esquives,
-- ni degats sur moi-meme. Un combo d'un seul coup n'a pas de recap : il redirait le chiffre normal.
-- ark_degats_recap 0 le coupe (menu Echap > Mode FPS).

if SERVER then return end

local FIN_COMBO  = 1.75   -- s sans toucher la cible : le combo est fini
local DUREE      = 1.5    -- s d'affichage du recap
local MIN_COUPS  = 2      -- messages de degats pour faire un recap
local MAX_COMBOS = 8      -- cibles suivies a la fois
local MAX_RECAPS = 4      -- recaps a l'ecran a la fois
local RAYON      = 96     -- unites autour du point d'impact pour retrouver la cible
local DIST_MAX   = 4000   -- au-dela, la cible est trop loin pour un recap

local cv = CreateClientConVar("ark_degats_recap", "1", true, false, "Recap des degats en fin de combo", 0, 1)

-- ── POLICE : celle des chiffres de degats (cl_damage.lua), en plus gros ──
local POLICE = "ARK_DegatsRecap"
local contour = {}      -- decalages du contour, calcules avec la police
local function Police()
    local k = ScrH() / 1080
    surface.CreateFont(POLICE, {
        font = "STREAKERFREAKERPERSONALUSEONLY",
        size = math.max(40, math.Round(86 * k)),
        weight = 700,
        antialias = true,
    })
    -- un contour noir epais en 12 passes (au lieu des (2r+1)^2 de draw.SimpleTextOutlined)
    local r = math.max(2, math.Round(4 * k))
    for i = 1, 12 do
        local a = (i - 1) * math.pi / 6
        contour[i] = { math.Round(math.cos(a) * r), math.Round(math.sin(a) * r) }
    end
end
Police()
hook.Add("OnScreenSizeChanged", "ARK_DegatsRecap_Police", function()
    Police()
end)

local combos = {}       -- { cible, x, y, z, total, coups, dernier }
local recaps = {}       -- { cible, x, y, z, label, lw, lh, debut }

-- La cible d'un chiffre : le joueur le plus proche du point d'impact, sinon une entite frappable (boss, mannequin).
local function Cible(pos)
    local moi = LocalPlayer()
    local mieux, d2 = nil, RAYON * RAYON
    for _, p in player.Iterator() do
        if p ~= moi then
            local d = p:WorldSpaceCenter():DistToSqr(pos)
            if d < d2 then mieux, d2 = p, d end
        end
    end
    if mieux then return mieux end
    for _, e in ipairs(ents.FindInSphere(pos, RAYON)) do
        if e ~= moi and (e:IsNPC() or e:IsNextBot() or e:GetMaxHealth() > 1) and not e:IsWeapon() then
            local d = e:WorldSpaceCenter():DistToSqr(pos)
            if d < d2 then mieux, d2 = e, d end
        end
    end
    return mieux
end

local function Finir(c)
    if c.coups < MIN_COUPS or c.total <= 0 then return end
    local moi = LocalPlayer()
    if IsValid(moi) and moi:EyePos():DistToSqr(Vector(c.x, c.y, c.z)) > DIST_MAX * DIST_MAX then return end
    if #recaps >= MAX_RECAPS then table.remove(recaps, 1) end
    local label = tostring(math.floor(c.total + 0.5))
    surface.SetFont(POLICE)
    local lw, lh = surface.GetTextSize(label)
    -- sans cible retrouvee, le point d'impact (centre du corps) remonte au-dessus de la tete
    local z = IsValid(c.cible) and c.z or c.z + 48
    recaps[#recaps + 1] = { cible = c.cible, x = c.x, y = c.y, z = z, label = label,
        x0 = -math.floor(lw * 0.5), y0 = -math.floor(lh * 0.5), debut = CurTime() }
end

-- Fin des combos : 10 fois par seconde, et seulement tant qu'il y en a un en cours.
local function Veille()
    local now = CurTime()
    for i = #combos, 1, -1 do
        local c = combos[i]
        local cible = c.cible
        -- le coup qui tue finit le combo tout de suite
        local mort = IsValid(cible) and cible:IsPlayer() and not cible:Alive()
        if mort or now - c.dernier >= FIN_COMBO then
            table.remove(combos, i)
            Finir(c)
        end
    end
    if #combos == 0 then timer.Remove("ARK_DegatsRecap") end
end

ARK_DEGATS_RECAP = ARK_DEGATS_RECAP or {}

--- Un chiffre de degats que J'AI mis a autrui (appele par cl_damage.lua). pos = centre de la cible au moment du coup.
function ARK_DEGATS_RECAP.Coup(dmg, pos)
    if not cv:GetBool() or not dmg or dmg <= 0 or not pos then return end
    local now = CurTime()
    local cible = Cible(pos)
    local c
    for i = 1, #combos do
        local o = combos[i]
        if cible and o.cible == cible
            or not cible and not o.cible and pos:DistToSqr(Vector(o.x, o.y, o.z)) < RAYON * RAYON then
            c = o
            break
        end
    end
    if not c then
        if #combos >= MAX_COMBOS then table.remove(combos, 1) end
        c = { cible = cible, total = 0, coups = 0 }
        combos[#combos + 1] = c
    end
    c.total, c.coups, c.dernier = c.total + dmg, c.coups + 1, now
    c.x, c.y, c.z = pos.x, pos.y, pos.z
    if not timer.Exists("ARK_DegatsRecap") then timer.Create("ARK_DegatsRecap", 0.1, 0, Veille) end
end

cvars.AddChangeCallback("ark_degats_recap", function(_, _, v)
    if v == "0" then
        combos, recaps = {}, {}
        timer.Remove("ARK_DegatsRecap")
    end
end, "ARK_DegatsRecap")

-- ── DESSIN ──
-- Rien a faire hors recap. Par recap et par image : une position (la tete de la cible si elle est encore la),
-- 13 DrawText, un alpha. La matrice et les vecteurs sont reutilises : aucune table creee hors ToScreen.
local BLANC, NOIR = Color(255, 255, 255), Color(0, 0, 0)
local POS, TRANS, ECH = Vector(), Vector(), Vector(1, 1, 1)
local MAT = Matrix()

local function Sortie(t)        -- 0 -> 1, freine a la fin
    return 1 - (1 - t) * (1 - t)
end

local function Pop(t)           -- 0.55 -> 1.08 -> 1 sur les 0,18 premieres secondes
    if t >= 1 then return 1 end
    if t < 0.6 then return 0.55 + 0.53 * Sortie(t / 0.6) end
    return 1.08 - 0.08 * ((t - 0.6) / 0.4)
end

hook.Add("HUDPaint", "ARK_DegatsRecap", function()
    local n = #recaps
    if n == 0 then return end

    local now = CurTime()
    local k = ScrH() / 1080
    surface.SetFont(POLICE)
    -- le texte est dessine autour de l'origine de la matrice : sans ceci, tout ce qui passe en x ou y negatif est coupe
    local clip = DisableClipping(true)

    for i = n, 1, -1 do
        local r = recaps[i]
        local age = now - r.debut
        if age >= DUREE then
            table.remove(recaps, i)
        else
            -- au-dessus de la tete tant que la cible existe, sinon la ou elle etait
            local cible = r.cible
            if IsValid(cible) then
                local p = cible:GetPos()
                r.x, r.y, r.z = p.x, p.y, p.z + cible:OBBMaxs().z + 14
            end
            POS:SetUnpacked(r.x, r.y, r.z)
            local scr = POS:ToScreen()
            if scr.visible then
                local t = age / DUREE
                local a = t < 0.6 and 255 or 255 * (1 - (t - 0.6) / 0.4)
                local s = Pop(age / 0.18)
                local y = scr.y - Sortie(t) * 38 * k

                BLANC.a, NOIR.a = a, a
                TRANS:SetUnpacked(math.Round(scr.x), math.Round(y), 0)
                ECH:SetUnpacked(s, s, 1)
                MAT:SetTranslation(TRANS)
                MAT:SetScale(ECH)
                local filtre = s ~= 1
                if filtre then
                    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
                    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
                end
                cam.PushModelMatrix(MAT)
                    local x0, y0 = r.x0, r.y0
                    surface.SetTextColor(NOIR)
                    for j = 1, #contour do
                        local o = contour[j]
                        surface.SetTextPos(x0 + o[1], y0 + o[2])
                        surface.DrawText(r.label)
                    end
                    surface.SetTextColor(BLANC)
                    surface.SetTextPos(x0, y0)
                    surface.DrawText(r.label)
                cam.PopModelMatrix()
                if filtre then
                    render.PopFilterMin()
                    render.PopFilterMag()
                end
            end
        end
    end
    DisableClipping(clip)
end)

