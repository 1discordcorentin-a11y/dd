-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_jugement_sable.lua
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

--[[ JUGEMENT DE SABLE (sub_jugement_sable, technique personnalisee rang S, commande boutique 5d9caf8c, 23/12/2026)
  1. SIGNES (6) : un controle subi les coupe, le lanceur est vulnerable, rien n'est encore paye.
  2. ASCENSION (T_MONTEE) : le sable porte le lanceur a HAUTEUR u (moins sous un plafond) ; INVULNERABLE des que ses pieds quittent le sol.
  3. ANNONCE (`js_annonce` s) : la mer de sable se ferme au-dessus de la zone, le bord de la zone s'allume au sol.
  4. IMPACT : les colonnes s'abattent, `js_impact` a tout adversaire sous la zone (`radius`).
  5. COMPRESSION (`js_compression` s) : le sable au sol se fissure et luit. Aucun controle : on peut sortir.
  6. EXPLOSION : `js_explosion` et projection dans `js_part_explosion` x `radius`. Un corps ne prend jamais plus de
     `js_plafond` pour tout le lancer.
  7. DESCENTE (T_DESCENTE) vers une place libre ; au sol, il redevient vulnerable.
Une entite sans corps (ent_ark_jugement_sable) porte les heures ; le vol se deduit de l'heure, au serveur et chez le lanceur
(crochet Move) : ni noclip ni gel, donc rien a rendre au joueur si la technique s'arrete en route.
Nombres : SUB_JUTSU_TREE (panel, cles js_*). Rendu : subjutsu/cl_jugement_sable.lua. ]]
ARK_JUGEMENT = ARK_JUGEMENT or {}
local J = ARK_JUGEMENT
local JID = "sub_jugement_sable"
J.JID = JID
J.CLASSE = "ent_ark_jugement_sable"
J.HAUTEUR = 1150        -- hauteur du lanceur au-dessus du sol, a ciel ouvert (u)
J.HAUTEUR_MIN = 440     -- sous un plafond, le vol s'arrete plus bas, jamais sous cette hauteur : la technique est alors refusee (u)
J.T_MONTEE = 1.4        -- (s)
J.T_DESCENTE = 1.1      -- (s)
J.T_RESTE = 2.6         -- la poussiere retombe apres la fin du vol, sans effet de jeu (s)
J.INVU_MAX = 7          -- plafond dur de l'invulnerabilite (s), quoi que dise le panel
J.vols = J.vols or {}   -- [joueur] = entite du vol en cours (serveur : tous ; client : ceux qu'il voit)

local function Num(v, d)
    v = tonumber(v)
    if v == nil or v ~= v then return d end
    return v
end
J.Num = Num

-- ── le deroule, deduit des heures portees par l'entite ──────────────────────────────────────────────────────────────

function J.HeureImpact(e) return e:GetDebut() + J.T_MONTEE + e:GetAnnonce() end
function J.HeureExplosion(e) return J.HeureImpact(e) + e:GetCompression() end
function J.HeureFin(e) return J.HeureExplosion(e) + J.T_DESCENTE end

local function Doux(x)
    if x <= 0 then return 0 elseif x >= 1 then return 1 end
    return x * x * (3 - 2 * x)
end

--- La hauteur de ce vol-ci.
function J.Haut(e)
    local h = e:GetHauteur()
    return h > 0 and h or J.HAUTEUR_MIN
end

--- Ou est le lanceur a l'heure t (les pieds). `v` est rempli et rendu.
function J.PlaceEnVol(e, t, v)
    local d, a, h = e:GetPos(), e:GetArrivee(), J.Haut(e)
    local k = t - e:GetDebut()
    local tExp = J.HeureExplosion(e) - e:GetDebut()
    if k <= tExp then
        v:SetUnpacked(d.x, d.y, d.z + h * Doux(k / J.T_MONTEE))
    else
        local s = Doux((k - tExp) / J.T_DESCENTE)
        v:SetUnpacked(d.x + (a.x - d.x) * s, d.y + (a.y - d.y) * s, d.z + h + (a.z - d.z - h) * s)
    end
    return v
end

--- L'entite du vol de ce joueur a l'heure t, ou nil.
function J.EnVol(ply, t)
    local e = J.vols[ply]
    if not e then return end
    if not IsValid(e) or e:GetCoupe() > 0 or e:GetLanceur() ~= ply then
        if not IsValid(e) then J.vols[ply] = nil end
        return
    end
    if t < e:GetDebut() or t >= J.HeureFin(e) then return end
    return e
end

local ICI, NUL = Vector(), Vector()
local function Deplacer(ply, mv)
    local t = CurTime()
    local e = J.EnVol(ply, t)
    if not e then return end
    if SERVER and not J.ResteEnVol(ply, e, mv:GetOrigin()) then return end
    mv:SetOrigin(J.PlaceEnVol(e, t, ICI))
    mv:SetVelocity(NUL)
    if SERVER then J.Retenir(e, ICI) end
    return true
end

-- Aucune autre action pendant le vol : le regard reste libre, les touches non.
local function Touches(ply, cmd)
    if not J.EnVol(ply, CurTime()) then return end
    cmd:ClearMovement()
    cmd:ClearButtons()
end
local function Refuser(ply)
    if J.EnVol(ply, CurTime()) then return true end
end

--- Les crochets ne vivent que tant qu'un vol existe.
function J.Accrocher()
    hook.Add("Move", "ArkJugement_Vol", Deplacer)
    hook.Add("StartCommand", "ArkJugement_Touches", Touches)
    hook.Add("Ark_DeplacementRefuse", "ArkJugement_Deplacement", Refuser)
    hook.Add("PlayerSwitchWeapon", "ArkJugement_Arme", Refuser)
end
function J.Decrocher()
    if next(J.vols) ~= nil then return end
    hook.Remove("Move", "ArkJugement_Vol")
    hook.Remove("StartCommand", "ArkJugement_Touches")
    hook.Remove("Ark_DeplacementRefuse", "ArkJugement_Deplacement")
    hook.Remove("PlayerSwitchWeapon", "ArkJugement_Arme")
end

if CLIENT then
    include("subjutsu/cl_jugement_sable.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_jugement_sable.lua")
-- la logique de jeu reste au serveur : jamais envoyee aux joueurs
include("ark_sv_blocs/autorun/sub_jugement_sable.lua")(J, JID, Num)

