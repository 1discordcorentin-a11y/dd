-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/sh_ark_futon_yu.lua
-- ark_futon_yu (24/11/2026) : les 5 SORTS du Futon dans la DA validee (passe 6 du test de style, D:\ss_futon\DA_FUTON.md).
-- Base : style_suiton\addon\ark_futon_vs (rendu cl_rendu.lua copie tel quel, espace ARK_FUTON_YU). Banc local seulement.
-- Sorts : d (Balles du vide), c (Salve du vide), b (Filet de vent), a (Point de rupture), s (Ciel fendu).
-- ark_futon_yu_lancer <d|c|b|a|s> ; une entite generique ark_futon_yu_sort par lancer, logique par sort dans ark_futon_yu/sorts/*.lua.
--
-- RACCORDEMENT ARKAIA (natures V2, 04/12/2026). Ce fichier n'est plus dans autorun/ : le socle des natures V2
-- (autorun/!sh_ark_natures_v2.lua) le charge en modes 1 et 2 seulement. Retouches du kit, toutes marquees « Arkaia » :
--   · le kit n'a pas d'arme : le depart passe par la barre de combat (ark_nv2/raccords/sv_futon.lua) ;
--   · cibles (S.CibleValide dans S.Victimes, le seul filtre du kit), degats (S.Coup -> S.Toucher, le kit n'en
--     faisait aucun), paiement (S.Payer : verifie avant les signes, paye au vrai depart), valeurs du panel
--     (S.Valeur) : crochets que remplit le raccord ;
--   · prises (levitation C, javelot B, aspiration A, vide S, dome du Hiden) soumises a ARK_CC (S.Tenu, S.Lacher) :
--     tenacite et immunites s'appliquent, un refus ne tient pas la victime ; liberees a la mort, a la
--     reapparition, a la deconnexion, a l'unstuck et a la fin du sort ;
--   · le lanceur doit pouvoir faire des signes (ARK_MUDRAS_NV2.Bloque : mort, K.O., controle, vehicule) ;
--   · signes communs ARK_MUDRAS_NV2 (kit lua/ark_mudras/) ;
--   · sorts de film (p, ds, ot, ref, o, t, m) et prototypes (i, j, k) non livres ; chargement de
--     ark_futon_yu1.pcf retire (films seulement) ; cl_storm_rs.lua reduit au seul maillage affiche (noyau) ;
--   · commande de banc (lancer gratuit, sur le premier joueur) coupee (S.COMMANDES_BANC).
-- Le rendu (effets, sons, animations, proxy du Rasenshuriken) n'est pas touche.
AddCSLuaFile()
AddCSLuaFile("ark_futon_yu/cl_rendu.lua")
AddCSLuaFile("ark_futon_yu/cl_fx.lua")
AddCSLuaFile("ark_futon_yu/cl_yuno.lua")
AddCSLuaFile("ark_futon_yu/cl_yuno_fx.lua")
AddCSLuaFile("ark_futon_yu/cl_storm_rs.lua")
ARK_FUTON_YU = ARK_FUTON_YU or {}
local S = ARK_FUTON_YU
S.SORTS = S.SORTS or {}
S.SONS = "slayn/arkaia/arkaia_futon/yu/"
-- Arkaia : game.AddParticles("particles/ark_futon_yu1.pcf") et la precache de ses 3 systemes retires : seuls les sorts
-- de film o et t s'en servaient (inventaire futon.md 4.7), les techniques n'affichent aucune particule.
function S.SonBrut(e, chemin, niv, pitch, vol)
    if SERVER and IsValid(e) then
        e:EmitSound(chemin, niv or 85, pitch or 100, vol or 1, CHAN_AUTO)
        hook.Run("ArkErm_Son", e, chemin, "jouer", 0)
    end
end
-- Arkaia : les six techniques seulement. Les sorts de film (p, ds, ot, ref, o, t, m) ne sont pas livres : ref.lua
-- rechargeait sous les MEMES noms les particules Futon deja utilisees par le serveur (eventail, cyclone, V1).
S.LISTE = { "d", "c", "b", "a", "s", "x" }
-- 08/12 soir (FPS en guerre, a-coup a l'apparition des sorts) : les 14 sons du kit (wav de 55 a 415 Ko, joues par e:EmitSound des la
-- naissance du sort) n'etaient pas precaches, a la difference du Doton, du Katon Hiden et des mudras : le serveur les ajoutait a la
-- table de precache en pleine partie et chaque client chargeait le wav au moment de le jouer. Precaches au chargement des deux
-- cotes (le client les charge pendant la connexion). Memes sons, memes noms.
for _, f in ipairs({ "s_dash", "s_goheki", "s_hit_lourd", "s_impact", "s_kamaitachi", "s_kunai_hit", "s_rs_charge", "s_rs_lance",
    "s_senpu", "s_sol", "s_souffle_grave", "s_tornade", "s_tornade_grave", "s_whoosh" }) do
    util.PrecacheSound(S.SONS .. f .. ".wav")
end

-- 07/12 (FPS, a-coups du GC en combat) : points des rubans dans des tables RECYCLEES. Chaque point etait une table
-- neuve ({ x, y, z, w, a [, nx, ny, nz] }). Dechets par dessin d'un sort (harnais hors jeu, interprete, mediane) :
-- b 67 -> 45 Ko, c 88 -> 37 Ko, d 56 -> 38 Ko (pic 325 -> 76 Ko) ; moins de dechets = cycles du GC (et leurs a-coups)
-- plus espaces. Les consommateurs (Y.Ruban, Y.Filet, S.*) lisent les points tout de suite et ne les gardent pas : une
-- liste par site d'appel, videe a chaque usage, et une reserve de tables-points par liste. Memes valeurs aux memes
-- indices (6 a 8 remis a nil ; p[9], seul S.RubanCamera s'en sert et l'ecrit avant de le lire) : meme image.
local PTS_LISTES, PTS_RESERVES = {}, {}
function S.PtsListe(cle)
    local l = PTS_LISTES[cle]
    if not l then
        l = {}
        PTS_LISTES[cle], PTS_RESERVES[l] = l, {}
        return l
    end
    for k = #l, 1, -1 do l[k] = nil end
    return l
end
function S.Pt(l, a, b, c, d, e, f, g, h)
    local n = #l + 1
    local r = PTS_RESERVES[l]
    local p = r[n]
    if not p then p = {} r[n] = p end
    p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8] = a, b, c, d, e, f, g, h
    l[n] = p
end

if CLIENT then
    include("ark_futon_yu/cl_rendu.lua")
    include("ark_futon_yu/cl_fx.lua")
    include("ark_futon_yu/cl_yuno.lua")
    include("ark_futon_yu/cl_yuno_fx.lua")
    include("ark_futon_yu/cl_storm_rs.lua")
end
for _, n in ipairs(S.LISTE) do
    AddCSLuaFile("ark_futon_yu/sorts/" .. n .. ".lua")
    include("ark_futon_yu/sorts/" .. n .. ".lua")
end
if CLIENT then return end

-- ── Arkaia (natures V2) : crochets remplis par ark_nv2/raccords/sv_futon.lua ─────────────────────────────────
-- Sans raccord : aucun depart (S.Payer refuse), aucun degat, cibles et prises du kit d'origine.
S.COMMANDES_BANC = S.COMMANDES_BANC or false
function S.CibleValide(lanceur, b) return true end
function S.Payer(p, quoi, niveau, signes) return false, "raccord" end
function S.Valeur(e, cle, defaut) return defaut end
function S.Toucher(e, b, coup) end
function S.Controle(b, typ, source, duree, lanceur) return duree end

-- Arkaia : un captif garde d'un tick a l'autre (vide S, dome du Hiden) est-il encore une cible ? (lanceur present,
-- victime vivante, regles du serveur : un captif devenu allie, K.O. ou immunise n'est plus explose ni coupe.)
function S.Vise(e, b)
    local lan = IsValid(e) and e:GetLanceur()
    return IsValid(lan) and IsValid(b) and b:Alive() and S.CibleValide(lan, b) and true or false
end

-- Arkaia : un coup du sort (nom de coup = part des degats de la technique, voir le raccord). `unique` : une seule
-- fois par victime et par lancer (entrer, sortir et rentrer dans le dome ne refrappe pas).
function S.Coup(e, b, coup, unique)
    if not IsValid(e) or not IsValid(b) then return end
    if unique then
        e.ArkCoups = e.ArkCoups or {}
        local deja = e.ArkCoups[b] or {}
        if deja[coup] then return end
        deja[coup] = true
        e.ArkCoups[b] = deja
    end
    S.Toucher(e, b, coup)
end

-- Arkaia : prises du kit soumises a ARK_CC (S.Controle -> N.Controle). Une demande par lancer et par victime,
-- source « nv2_futon_<entite> » ; la duree ACCORDEE (tenacite) borne la prise ; un refus (immunite, mode staff,
-- formes) = la victime n'est ni soulevee, ni aspiree, ni figee, ni emportee (les degats restent).
-- e.ArkTenu[b] = { fin, typ, src, accorde } ; false = lachee pour de bon par ce lancer.
function S.Tenu(e, b, typ, duree)
    if not IsValid(e) or not IsValid(b) then return false end
    local tenus = e.ArkTenu
    if not tenus then tenus = {} e.ArkTenu = tenus end
    local d = tenus[b]
    if d == false then return false end
    if not d then
        if not typ then return false end
        local src = "nv2_futon_" .. e:EntIndex()
        local accordee = S.Controle(b, typ, src, math.max(tonumber(duree) or 0, 0.1), e:GetLanceur())
        d = { fin = accordee and CurTime() + accordee or 0, typ = typ, src = src, accorde = accordee ~= nil }
        tenus[b] = d
    end
    return CurTime() < d.fin
end

local function RetirerCC(b, d)
    if not (d and d.accorde and IsValid(b) and ARK_CC and ARK_CC.Remove) then return end
    if b._CC and b._CC[d.typ] and b._CC[d.typ][d.src] then ARK_CC.Remove(b, d.typ, d.src) end
end

-- Arkaia : fin de la prise d'une victime (sortie de zone, lacher, explosion) : son controle ARK_CC tombe tout de
-- suite. `definitif` : ce lancer ne la reprendra plus ; sinon une nouvelle entree redemande un controle.
function S.Lacher(e, b, definitif)
    if not IsValid(e) then return end
    local tenus = e.ArkTenu
    if not tenus then tenus = {} e.ArkTenu = tenus end
    local d = tenus[b]
    RetirerCC(b, d)
    if definitif then tenus[b] = false elseif d then tenus[b] = nil end
end

-- Arkaia : fin du sort (explosion, entite retiree) : toutes ses prises tombent.
function S.LacherTout(e)
    local tenus = IsValid(e) and e.ArkTenu
    if not tenus then return end
    for b, d in pairs(tenus) do
        RetirerCC(b, d)
        tenus[b] = false
    end
end

-- Arkaia : mort, reapparition, deconnexion, unstuck : la victime est lachee par tous les sorts en cours (S et le
-- Hiden gardaient leurs captifs ou qu'ils soient, le javelot les emportait meme reapparus), ses marques de
-- levitation et de vide tombent, et le lanceur du Hiden n'est plus souleve (le hook Move continuait apres sa mort).
local function Liberer(p)
    if not IsValid(p) or not p:IsPlayer() then return end
    for _, e in ipairs(ents.FindByClass("ark_futon_yu_sort")) do S.Lacher(e, p, true) end
    p:SetNWFloat("ArkFutonVide", 0)
    p:SetNWFloat("ArkFutonLeve", 0)
    p:SetNWFloat("ArkRS_T0", 0)
end
hook.Add("PlayerDeath", "ArkFutonYU_Liberer", Liberer)
hook.Add("PlayerSilentDeath", "ArkFutonYU_Liberer", Liberer)
hook.Add("PlayerSpawn", "ArkFutonYU_Liberer", Liberer)
hook.Add("PlayerDisconnected", "ArkFutonYU_Liberer", Liberer)
hook.Add("ARK_PlayerUnstuck", "ArkFutonYU_Liberer", Liberer)

-- pas de degats de chute pour ceux que le vent vient de porter ou de projeter
hook.Add("GetFallDamage", "ArkFutonYU", function(p)
    if p:GetNWFloat("ArkFutonLeve", 0) > CurTime() - 3 then return 0 end
end)

util.AddNetworkString("ArkFutonYU_Touche")
util.AddNetworkString("ArkFutonYU_Geste")
util.AddNetworkString("ArkFutonYU_Evt")

function S.Geste(p, act, duree)
    local MN = ARK_MUDRAS_NV2                                             -- 06/12 soir : sequence wOS sur le vrai modele (ark_mudras)
    if MN and MN.GesteAct and MN.GesteAct(p, act, duree) then return end
    net.Start("ArkFutonYU_Geste")
    net.WriteEntity(p)
    net.WriteUInt(act, 16)
    net.WriteFloat(duree)
    net.Broadcast()
end

-- 06/12 soir : reaction de la victime sur le vrai modele (sequence wOS de l'article 6, par ARK_MUDRAS_NV2.GesteWos) ;
-- sequence absente ou geste refuse (K.O.) : le flinch GMod d'avant
function S.Reaction(p, seq, duree)
    local MN = ARK_MUDRAS_NV2
    if MN and MN.GesteWos and MN.GesteWos(p, seq) then return true end
    if ACT_FLINCH_PHYSICS then S.Geste(p, ACT_FLINCH_PHYSICS, duree) end
    return false
end

-- 06/12 soir : victime projetee par une explosion de vent (dh = sens de la poussee, a plat ; vz = vitesse verticale donnee) :
-- sequence de l'Atelier (article 6), de face (rejetee en arriere) ou de dos (jetee en avant) selon son regard ; absente : le recul
-- d'avant. La sequence retombe debout a 1,5 s (fiche de l'Atelier) : lue plus lentement pour toucher le sol avec la victime
-- (vol = 2 vz / gravite, 2 a 2,5 s pour nos explosions), jamais sous 0,6.
local PROJ_SOL = 1.5
function S.VitesseProjete(vz)
    local cv = GetConVar and GetConVar("sv_gravity")
    local g = cv and cv:GetFloat() or 600
    if not vz or vz <= 0 or g <= 0 then return 1 end
    return math.Clamp(PROJ_SOL / (2 * vz / g), 0.6, 1)
end
function S.Projete(p, dh, duree, vz)
    local f = Angle(0, p:EyeAngles().y, 0):Forward()
    local dos = f.x * dh.x + f.y * dh.y > 0
    local MN = ARK_MUDRAS_NV2
    if MN and MN.GesteWos and MN.GesteWos(p, dos and "arkaia_atelier_nv2_futon_projete_dos" or "arkaia_atelier_nv2_futon_projete", S.VitesseProjete(vz)) then return true end
    return S.Reaction(p, "arkaia_m_beaten_stagger_belly", duree)
end

-- 06/12 soir : boucle wOS sur le vrai modele (sequence de l'Atelier, article 6). Rend le numero du geste, ou nil (sequence
-- absente du modele, ou geste refuse : K.O.). ARK_ANIM:Play diffuse meme une sequence absente : on la cherche avant.
function S.Boucle(p, seq)
    if not (IsValid(p) and p:IsPlayer() and ARK_ANIM and ARK_ANIM.Play) then return nil end
    local id = p:LookupSequence(seq)
    if not id or id < 0 then return nil end
    local avant = p.Ark_GesteNo
    ARK_ANIM:Play(p, seq, true, 1)
    if p.Ark_GesteNo == avant then return nil end
    return p.Ark_GesteNo
end

-- arrete la boucle `no` si elle est encore le dernier geste joue (une autre anim l'a remplacee : rien)
function S.FinBoucle(p, no)
    if no and IsValid(p) and ARK_ANIM and ARK_ANIM.StopSi then ARK_ANIM:StopSi(p, no) end
end

function S.Sol(p)
    local tr = util.TraceLine({ start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 900), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos.z or p.z
end

-- 08/12 (Toshi : « la technique s'active a la fin des mudras et prend la ou on regarde ») : point montre par le viseur au
-- moment ou le sort part (fin des signes), au sol, a `portee` au plus du lanceur (a plat). Viser le ciel ou trop loin : le
-- sol a `portee` dans la direction du regard. Rend la position au sol.
local TR_VISE = { mask = MASK_SOLID }
function S.PointVise(p, portee)              -- 08/12 : ne PAS appeler S.Vise (nom deja pris : captif encore cible)
    if ARK_PointVise then return ARK_PointVise(p, portee) end              -- Arkaia : ciel et vide au sol a portee
    local o, dir = p:EyePos(), p:GetAimVector()
    TR_VISE.start, TR_VISE.endpos, TR_VISE.filter = o, o + dir * (portee * 2), p
    local tr = util.TraceLine(TR_VISE)
    local pied = p:GetPos()
    local c = tr.Hit and tr.HitPos or (o + dir * portee)
    local plat = Vector(c.x - pied.x, c.y - pied.y, 0)
    if plat:LengthSqr() > portee * portee then
        plat:Normalize()
        c = pied + plat * portee
    end
    return Vector(c.x, c.y, S.Sol(Vector(c.x, c.y, math.max(c.z, pied.z))))
end

-- evenement vers les clients : nom, entite, indice, position, direction, valeur
function S.Evt(nom, e, i, pos, dir, val)
    net.Start("ArkFutonYU_Evt")
    net.WriteString(nom)
    net.WriteEntity(e)
    net.WriteUInt(i or 0, 12)
    net.WriteVector(pos or Vector())
    net.WriteVector(dir or Vector())
    net.WriteFloat(S.Sol(pos or Vector()))
    net.WriteFloat(val or 0)
    net.Broadcast()
end

function S.Son(e, nom, niv, pitch, vol)
    if IsValid(e) then
        e:EmitSound(S.SONS .. nom, niv or 85, pitch or 100, vol or 1, CHAN_AUTO)
        hook.Run("ArkErm_Son", e, S.SONS .. nom, "jouer", 0)       -- journal du banc (bande son du montage)
    end
end

-- victimes : tous les joueurs vivants sauf le lanceur
-- Arkaia : et que les regles du serveur laissent viser (allies, immunite, mode staff, mondes separes, K.O.) par
-- S.CibleValide. Un lanceur parti (deconnecte) n'a plus de victimes : le sort finit sans effet de jeu.
function S.Victimes(lanceur)
    local r = {}
    if not IsValid(lanceur) then return r end
    for _, b in player.Iterator() do                        -- 06/12 : sans la copie de player.GetAll() (dechets serveur)
        if b ~= lanceur and b:Alive() and S.CibleValide(lanceur, b) then r[#r + 1] = b end
    end
    return r
end

function S.Projeter(b, v)
    if not IsValid(b) then return end
    b:SetVelocity(v - b:GetVelocity())
end

-- 26/11 (Toshi : mudras avant chaque technique, Hiden compris) : rang de reference des sorts -> signes Futon de ce rang joues
-- d'abord par ark_mudras_local (D:\ss_mudras) ; x = Hiden (Rasenshuriken) = 7 signes (Futon_11). Sans cet addon (ou sort sans
-- rang : films p, ds, ot, ref, o, t, m) : lancement direct comme avant.
S.RANGS = { d = "D", c = "C", b = "B", a = "A", s = "S", x = "HIDEN" }
-- Arkaia : `niveau` = niveau du personnage dans la technique (barre de combat), garde sur l'entite (e.ArkNiveau) pour
-- les valeurs du panel. Chakra et recharge par S.Payer : verifies AVANT les signes, payes au vrai depart (des signes
-- coupes ne coutent rien) ; sans signes (ark_mudras 0) : payes tout de suite.
function S.Lancer(p, quoi, sans_mudras, niveau)
    if not IsValid(p) then return false, "joueur" end
    local D = S.SORTS[quoi or "d"]
    if not D then return false, "sort " .. tostring(quoi) end
    local rang = S.RANGS[quoi or "d"]
    if not rang then return false, "sort " .. tostring(quoi) end           -- Arkaia : les six techniques seulement
    local M = ARK_MUDRAS_NV2
    if not sans_mudras and M and M.Bloque then                              -- Arkaia : mort, K.O., controle, vehicule
        local motif = M.Bloque(p)
        if motif then return false, motif end
    end
    if not sans_mudras and M and M.Faire then
        local ok, motif = S.Payer(p, quoi, niveau, true)
        if not ok then return false, motif end
        return M.Faire(p, "futon", rang, function() return S.Lancer(p, quoi, true, niveau) end)
    end
    local ok, motif = S.Payer(p, quoi, niveau, false)
    if not ok then return false, motif end
    local y = Angle(0, p:EyeAngles().y, 0)
    local e = ents.Create("ark_futon_yu_sort")
    if not IsValid(e) then return false, "entite" end
    e:SetPos(p:GetPos())
    e:SetAngles(y)
    e:SetSort(quoi)
    e:SetLanceur(p)
    e:SetDepart(p:GetPos())
    e:SetCap(y)
    e:SetGraine(math.random(1, 9999))
    e:SetT0(CurTime() + (D.retard or 0.1))
    e.ArkNiveau = niveau                                                    -- Arkaia : valeurs du panel a ce niveau
    if D.Preparer then D.Preparer(e, p) end
    e:Spawn()
    hook.Run("ArkErm_Debug", "futon_yu lance " .. quoi .. " T0 " .. string.format("%.3f", e:GetT0()))
    return true
end

-- Arkaia : la commande de banc (lancer gratuit, sur le premier joueur connecte, films compris) n'est pas sur le serveur.
if not S.COMMANDES_BANC then return end
concommand.Add("ark_futon_yu_lancer", function(ply, _, args)
    if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
    local h = player.GetHumans()[1]
    local ok, r = S.Lancer(h, args[1] or "d")
    print("[ark_futon_yu] lancer", args[1], ok, r)
end)

