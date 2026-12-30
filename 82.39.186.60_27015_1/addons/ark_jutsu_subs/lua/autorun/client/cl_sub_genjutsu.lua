-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sub_genjutsu.lua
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

if not CLIENT then return end

-- ============================================================================
--  GENJUTSU (sub_genjutsu), CHEZ LA CIBLE ET CHEZ LE LANCEUR. 17/12/2026 : une vision par clan du lanceur.
-- ----------------------------------------------------------------------------
--  Les deux seuls recoivent l'annonce, chacun avec l'autre pour `source` : le joueur local est toujours `cible`. Ce
--  fichier tient l'illusion en cours et la range ; le dessin est dans subjutsu/cl_genjutsu_rendu.lua, les animaux et les
--  sons a cote.
--
--  HORS ILLUSION, RIEN NE TOURNE et rien n'est charge : les crochets sont poses a l'ouverture, retires a la fin. Seul
--  « Ark_Genjutsu_HideOthers » reste : cl_ark_dessin_joueur.lua le reprend et ne l'appelle que si Ark_InGenjutsu.
--
--  Rien ne touche aux deplacements, aux touches, a la camera ni aux reglages du joueur : la ranger suffit a tout rendre.
-- ============================================================================

include("subjutsu/sh_genjutsu_visions.lua")
local G = ARK_GENJUTSU
if G.Quitter then G.Quitter() end       -- fichier recharge pendant une illusion

include("subjutsu/cl_genjutsu_sons.lua")
include("subjutsu/cl_genjutsu_faune.lua")
include("subjutsu/cl_genjutsu_rendu.lua")

local IsValid, CurTime, LocalPlayer = IsValid, CurTime, LocalPlayer
local R = G.Rendu
local s                     -- l'illusion en cours, nil sinon
local MARGE = 5             -- secondes : fin annoncee par le serveur perdue en route, on sort quand meme
local FPS_MINI, FENETRE = 40, 1.5

-- ── Les autres joueurs quittent l'illusion ──────────────────────────────────────────────────────────────────────────

local caches = {}           -- [joueur] = {tete, poil, arme} : ce que CE fichier a eteint

local function Masquer(p)
    local c = caches[p]
    if not c then c = {} caches[p] = c end
    local tete = p.ARKHead
    if IsValid(tete) then
        if not tete:GetNoDraw() then tete:SetNoDraw(true) c.tete = tete end
        local poil = tete.ArkCheveux
        if IsValid(poil) and not poil:GetNoDraw() then poil:SetNoDraw(true) c.poil = poil end
    end
    local w = p:GetActiveWeapon()
    if IsValid(w) and not w:GetNoDraw() then w:SetNoDraw(true) c.arme = w end
end

local function Rendre(p)
    local c = caches[p]
    caches[p] = nil
    if not c or not IsValid(p) then return end
    if IsValid(c.arme) and p:GetActiveWeapon() == c.arme then c.arme:SetNoDraw(false) end
    if p:GetNoDraw() or not p:Alive() or p:GetNWBool("Ark_HideHead", false) then return end
    if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(p) then return end
    if IsValid(c.tete) then c.tete:SetNoDraw(false) end
    if IsValid(c.poil) then c.poil:SetNoDraw(false) end
end

--- L'ecran montre-t-il l'illusion ? Pas quand une autre camera a la main.
local function Affichee(lp)
    return s ~= nil and lp:GetViewEntity() == lp
end

local function Trier(lp, t)
    local montre = Affichee(lp)
    for _, p in player.Iterator() do
        if p ~= lp and p ~= s.source then
            if montre and not p:IsDormant() and R.Recouvert(s, t, p:GetPos()) then Masquer(p)
            elseif caches[p] then Rendre(p) end
        end
    end
end

hook.Add("PrePlayerDraw", "Ark_Genjutsu_HideOthers", function(ply)
    if caches[ply] then return true end
end)

--- 21/12 (Toshi : « on voit encore les points d'interrogation au-dessus de leur tête ») : ce client a-t-il sorti `p` de
--- l'illusion ? Lu par la plaque des noms (ark_knowlist), le texte d'action au-dessus des tetes et les menus.
function ARK_GenjutsuCache(p)
    return caches[p] ~= nil
end

-- ── Vie de l'illusion ───────────────────────────────────────────────────────────────────────────────────────────────

--- Trop lent pour la vision entiere : le reste de la partie se joue avec la version legere.
local function Mesurer(now)
    if s.leger or now < s.mesure then return end
    if not system.HasFocus() then       -- fenetre en arriere-plan : le jeu ralentit tout seul
        s.mesure, s.images = now, 0
        return
    end
    s.images = s.images + 1
    local passe = now - s.mesure
    if passe < FENETRE then return end
    if s.images / passe < FPS_MINI then
        G.PetitPC = true
        s.leger = true
    end
    s.mesure, s.images = now, 0
end

local function Vivre()
    local lp, now = LocalPlayer(), CurTime()
    local t = now - s.debut
    if t >= s.duree or not IsValid(lp) or not lp:Alive() or lp:InVehicle()
        or not IsValid(s.source) or not s.source:Alive() then
        G.Quitter()
        return
    end
    if not s.levee and t > s.limite then G.Lever() end
    G.Sons.Mixer()
    Mesurer(RealTime())
    if now >= s.tri then
        s.tri = now + 0.05
        Trier(lp, t)
    end
end

local function Poser()
    hook.Add("Think", "Ark_Genjutsu_Vie", Vivre)
    hook.Add("NeedsDepthPass", "Ark_Genjutsu", function()
        if R.LitLaProfondeur(s, CurTime() - s.debut) then return true end
    end)
    hook.Add("PostDrawTranslucentRenderables", "Ark_Genjutsu_MasterRender", function(profondeur, ciel, ciel3d)
        if profondeur or ciel or ciel3d then return end
        local lp, t = LocalPlayer(), CurTime() - s.debut
        if t < 0 or t >= s.duree or not IsValid(s.source) or not Affichee(lp) then return end
        local ok, err = R.Dessiner(s, t)
        if not ok then
            ErrorNoHalt("[Genjutsu] " .. tostring(err) .. "\n")
            G.Quitter()
        end
    end)
    hook.Add("PreDrawViewModels", "Ark_Genjutsu", function() R.Reposer(s) end)
    -- Les vues exterieures ne passent pas toujours par les mains.
    hook.Add("PostDrawEffects", "Ark_Genjutsu", function()
        if LocalPlayer():ShouldDrawLocalPlayer() then R.Reposer(s) end
    end)
    hook.Add("PostCleanupMap", "Ark_Genjutsu", G.Quitter)
end

local function Retirer()
    hook.Remove("Think", "Ark_Genjutsu_Vie")
    hook.Remove("NeedsDepthPass", "Ark_Genjutsu")
    hook.Remove("PostDrawTranslucentRenderables", "Ark_Genjutsu_MasterRender")
    hook.Remove("PreDrawViewModels", "Ark_Genjutsu")
    hook.Remove("PostDrawEffects", "Ark_Genjutsu")
    hook.Remove("PostCleanupMap", "Ark_Genjutsu")
end

--- Tout rendre, tout de suite.
function G.Quitter()
    local fini = s
    s = nil
    Retirer()
    if G.Sons then G.Sons.Fermer() end
    if G.Faune then G.Faune.Ranger(fini) end
    for p in pairs(caches) do Rendre(p) end
    local lp = LocalPlayer()
    if IsValid(lp) then lp.Ark_InGenjutsu = false end
    if ARK_MI and ARK_MI.Retirer then ARK_MI.Retirer("genjutsu") end
end

--- Le monde reel revient en douceur.
function G.Lever()
    if not s or s.levee then return end
    s.levee = math.max(0, CurTime() - s.debut)
    s.duree = s.levee + G.RETRAIT
    G.Sons.Lever()
    if ARK_MI and ARK_MI.Retirer then ARK_MI.Retirer("genjutsu") end
end

function G.Ouvrir(source, nom, limite)
    G.Quitter()
    local lp = LocalPlayer()
    if not IsValid(lp) or not IsValid(source) or source == lp then return end
    local cap = Angle(0, (source:GetPos() - lp:GetPos()):Angle().y, 0)
    local origine = lp:GetPos()
    local ultra = GetConVar("ark_ultra_extreme")
    s = {
        source = source, cible = lp, nom = nom, debut = CurTime(), duree = math.huge, limite = limite + MARGE,
        avant = cap:Forward(), droite = cap:Right(), origine = origine, sol = origine + Vector(0, 0, 0.8),
        leger = G.PetitPC == true or (ultra ~= nil and ultra:GetBool()),
        -- La premiere seconde charge les textures et les sons : elle ne dit rien du PC.
        mesure = RealTime() + 1.2, images = 0, tri = 0,
    }
    lp.Ark_InGenjutsu = true
    Poser()
    G.Sons.Ouvrir(nom)
    -- 21/12 (3arbiBaiji : « le bruit de pas … plus fort et avec un echo genre comme dans une grotte, et genre sur
    -- l'eau ») : dans l'illusion, pas dans l'eau et echo du monde interieur (autorun/sh_ark_monde_interieur.lua)
    if ARK_MI and ARK_MI.Pousser then ARK_MI.Pousser("genjutsu") end
end

--- Part de l'illusion a l'ecran, 0 a 1 : les effets d'ecran du jeu qui lisent la vraie profondeur s'effacent d'autant.
function G.Voile()
    if not s then return 0 end
    local t = CurTime() - s.debut
    return math.Clamp((t - 0.3) / 2.7, 0, 1) * math.Clamp(R.Reste(s, t), 0, 1)
end

net.Receive(G.NET, function()
    if net.ReadBool() then
        local source, numero, limite = net.ReadEntity(), net.ReadUInt(4), net.ReadUInt(10)
        G.Ouvrir(source, G.VISIONS[numero] or G.NEUTRE, limite)
    elseif net.ReadBool() then
        G.Quitter()
    else
        G.Lever()
    end
end)

