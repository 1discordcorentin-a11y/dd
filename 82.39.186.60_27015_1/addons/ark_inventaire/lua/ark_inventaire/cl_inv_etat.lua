-- oink.industries
-- lua source: addons/ark_inventaire/lua/ark_inventaire/cl_inv_etat.lua
-- ═══════════════════════════════════════════════════════════════
--  ARK_INV — l'etat affiche : la verite du serveur, plus ce qui est en vol
-- ═══════════════════════════════════════════════════════════════
--
-- L'ecran ne doit JAMAIS attendre le serveur pour se redessiner. Il montre la
-- verite connue, recouverte d'un CALQUE des gestes partis mais pas encore
-- confirmes. Le serveur suit derriere.
--
-- ON N'ECRIT JAMAIS DANS LA TABLE DE VERITE. ArkInventory.ClientData est
-- remplacee en bloc a chaque instantane serveur, et dix-neuf addons en poussent.
-- Un calque separe survit a ces remplacements ; une ecriture dedans serait
-- ecrasee sans prevenir, ou pire, survivrait a un refus.
--
-- LA DIFFERENCE AVEC LES ARBRES DE COMPETENCES, ET ELLE EST DE FOND. Un niveau
-- d'arbre ne redescend jamais : « servi des que le serveur a rattrape » y suffit.
-- Un sac, lui, n'est pas monotone — un instantane qui montre encore l'objet a sa
-- place d'origine est AMBIGU : il peut avoir ete emis avant notre geste, ou dire
-- que le geste a ete refuse. On ne peut donc pas retirer une intention sur la
-- seule vue de la verite. D'ou deux regles, et pas une :
--   - on retire des que la verite EGALE ce qu'on avait predit ;
--   - sinon on retire a l'echeance, et la verite reprend la main.
-- Le pire cas est un affichage en retard de quelques secondes. Jamais un objet
-- en double, jamais un objet perdu.

if not CLIENT then return end

ARK_INV = ARK_INV or {}
local M = {}
ARK_INV.Etat = M

-- Six secondes : la meme echeance que l'ecran des arbres. Assez pour couvrir un
-- aller-retour sur un serveur charge, assez court pour qu'une intention perdue
-- ne colle pas a l'ecran.
local ECHEANCE = 6

-- Les intentions en vol. Chacune porte ce qu'elle a predit, pour qu'on puisse
-- reconnaitre la verite quand elle arrive.
local enVol = {}

local function Verite()
    local d = ArkInventory and ArkInventory.ClientData
    if not istable(d) then return nil end
    return d
end

-- Copie de travail du sac : on ne rend jamais la table du jeu, un appelant
-- distrait la modifierait.
local function CopieSac(src)
    local out = {}
    for i, s in pairs(src or {}) do
        if istable(s) and s.item then out[i] = { item = s.item, qty = s.qty or 1 } end
    end
    return out
end

local function CopieEquip(src)
    local out = {}
    for k, v in pairs(src or {}) do out[k] = v end
    return out
end

-- ── LE BALAYAGE ───────────────────────────────────────────────────────────
--
-- Une intention est SERVIE quand la verite montre ce qu'elle avait predit, et
-- PERIMEE passe son echeance. On balaye a chaque lecture : la table ne porte
-- jamais plus que quelques entrees, et un balayage a heure fixe serait un
-- minuteur de plus pour rien.
local function Balayer()
    local d = Verite()
    if not d then return end
    local maintenant = CurTime()
    for cle, v in pairs(enVol) do
        if maintenant > v.echeance then
            enVol[cle] = nil
        elseif v.Servie and v.Servie(d) then
            enVol[cle] = nil
        end
    end
end

function M.Oublier()
    enVol = {}
end

-- Y a-t-il un geste en vol sur cette case ? L'ecran s'en sert pour estomper.
function M.EnVol(cle)
    return enVol[cle] ~= nil
end

-- ── L'ETAT AFFICHE ────────────────────────────────────────────────────────
--
-- Rend { bag, main, equipment } : la verite serveur avec les intentions
-- appliquees par-dessus, dans l'ordre ou elles sont parties.
function M.Vue()
    Balayer()
    local d = Verite()
    if not d then return nil end

    local vue = {
        bag       = CopieSac(d.bag),
        main      = d.main,
        equipment = CopieEquip(d.equipment),
        maxWeight = d.maxWeight,
    }

    -- L'ordre compte : deux gestes sur la meme case doivent s'empiler comme le
    -- serveur les traitera.
    local ordre = {}
    for _, v in pairs(enVol) do ordre[#ordre + 1] = v end
    table.sort(ordre, function(a, b) return a.pose < b.pose end)
    for _, v in ipairs(ordre) do
        if v.Appliquer then v.Appliquer(vue) end
    end
    return vue
end

-- ── POSER UNE INTENTION ───────────────────────────────────────────────────
--
-- `Appliquer(vue)` peint le resultat attendu. `Servie(verite)` dit si le serveur
-- a rattrape. L'echeance part MAINTENANT, a l'envoi — pas au clic : une file
-- d'attente peut retenir le message plusieurs centaines de millisecondes, et une
-- echeance posee trop tot expirerait avant meme que le serveur ait entendu.
function M.Poser(cle, Appliquer, Servie)
    enVol[cle] = {
        pose      = SysTime(),
        echeance  = CurTime() + ECHEANCE,
        Appliquer = Appliquer,
        Servie    = Servie,
    }
end

function M.Retirer(cle)
    enVol[cle] = nil
end

-- L'echeance repart quand le message part VRAIMENT. L'intention, elle, est
-- posee des le clic : c'est ce qui rend l'ecran instantane.
function M.Repousser(cle)
    local v = enVol[cle]
    if v then v.echeance = CurTime() + ECHEANCE end
end

-- ── LES GESTES ────────────────────────────────────────────────────────────
--
-- Chacun sait peindre son resultat et reconnaitre son accomplissement. Ils ne
-- valident RIEN : la validation est au serveur, et lui seul. Ce qui est ici ne
-- sert qu'a montrer d'avance ce qu'il va tres probablement repondre.

-- Deplacer une pile d'une case du sac vers une autre.
function M.PoserDeplacement(de, vers, id, qty)
    M.Poser("sac:" .. de .. ">" .. vers,
        function(vue)
            local src = vue.bag[de]
            if not src or src.item ~= id then return end
            local dst = vue.bag[vers]
            vue.bag[de] = nil
            if dst and dst.item == id then
                dst.qty = (dst.qty or 1) + qty
            elseif dst then
                vue.bag[de]   = dst
                vue.bag[vers] = { item = id, qty = qty }
            else
                vue.bag[vers] = { item = id, qty = qty }
            end
        end,
        function(v)
            local d = v.bag and v.bag[vers]
            return d ~= nil and d.item == id
        end)
end

-- Equiper : la case du sac se vide, l'emplacement se remplit.
function M.PoserEquipement(deSlot, id, qty, slot, typeDest)
    M.Poser("equip:" .. slot,
        function(vue)
            local src = vue.bag[deSlot]
            if not src or src.item ~= id then return end
            -- Ce qui etait en place repart dans la case liberee : c'est ce que
            -- le serveur fait, et le montrer evite une case qui clignote.
            local avant = (typeDest == "main") and vue.main or vue.equipment[slot]
            local n = (slot == "kunai") and (src.qty or 1) or 1
            if (src.qty or 1) > n then
                src.qty = src.qty - n
            else
                vue.bag[deSlot] = avant and { item = avant, qty = 1 } or nil
                avant = nil
            end
            if avant then
                local i = 1
                while vue.bag[i] do i = i + 1 end
                vue.bag[i] = { item = avant, qty = 1 }
            end
            if typeDest == "main" then
                vue.main = id
            else
                vue.equipment[slot] = id
                if slot == "kunai" then vue.equipment.kunai_qty = n end
            end
        end,
        function(v)
            if typeDest == "main" then return v.main == id end
            return v.equipment and v.equipment[slot] == id
        end)
end

-- Desequiper : l'emplacement se vide, l'objet revient au sac.
function M.PoserDesequipement(slot, typeDest, id, versSlot)
    M.Poser("equip:" .. slot,
        function(vue)
            -- C'EST LA PILE ENTIERE QUI REVIENT, PAS UNE UNITE. Le kunai est le
            -- seul equipement qui se porte en pile (`kunai_qty`), et le serveur
            -- la rend d'un bloc. Ecrire 1 ici montrait « un kunai » a la place
            -- des quarante, le temps de l'aller-retour. Le compte se lit AVANT
            -- de vider l'emplacement : apres, il n'y a plus rien a lire.
            local n = 1
            if typeDest == "main" then
                if vue.main ~= id then return end
                vue.main = nil
            else
                if vue.equipment[slot] ~= id then return end
                if slot == "kunai" then
                    n = vue.equipment.kunai_qty or 1
                    vue.equipment.kunai_qty = nil
                end
                vue.equipment[slot] = nil
            end
            local cible = versSlot
            if not cible or vue.bag[cible] then
                cible = 1
                while vue.bag[cible] do cible = cible + 1 end
            end
            vue.bag[cible] = { item = id, qty = n }
        end,
        function(v)
            if typeDest == "main" then return v.main == nil or v.main == "" end
            return v.equipment == nil or v.equipment[slot] == nil
        end)
end

local attente = {}

-- ── CE QU'ON NE JOUE PAS D'AVANCE ─────────────────────────────────────────
--
-- Jeter, detruire, vendre et consommer ne recoivent PAS d'intention : leur refus
-- est frequent, et parfois muet cote serveur. Montrer l'objet disparaitre puis
-- revenir, c'est un joueur qui croit s'etre fait voler et qui ouvre un ticket.
-- L'ecran marque simplement la case en ATTENTE — estompee, non recliquable —
-- jusqu'a la reponse. C'est instantane a l'oeil sans mentir sur le resultat.
function M.PoserAttente(cle)
    attente[cle] = CurTime() + ECHEANCE
end

-- Y a-t-il quoi que ce soit a surveiller ? Lu par le minuteur d'observation,
-- pour qu'il ne compte pas les objets du sac dix fois par seconde alors que
-- l'ecran est ferme et que rien n'est parti.
function M.Occupe()
    if next(enVol) then return true end
    return next(attente) ~= nil
end

function M.EnAttente(cle)
    local t = attente[cle]
    if not t then return false end
    if CurTime() > t then attente[cle] = nil return false end
    return true
end

function M.LeverAttente(cle)
    attente[cle] = nil
end

-- Une resynchronisation complete rend toutes les attentes caduques : le serveur
-- vient de dire ou en est le sac, il n'y a plus rien a attendre.
hook.Add("ArkInventaire_Synchro", "ArkInv_Etat_Attentes", function()
    attente = {}
end)

