-- oink.industries
-- lua source: addons/ark_inventaire/lua/ark_inventaire/cl_inv_reseau.lua
-- ═══════════════════════════════════════════════════════════════
--  ARK_INV — l'envoi cadence
-- ═══════════════════════════════════════════════════════════════
--
-- LE PIEGE NUMERO UN D'UN ECRAN INSTANTANE, ET IL EST DEJA ARME ICI.
--
-- Le serveur limite chaque geste : deplacer 0,3 s, detruire 1 s, jeter 0,5 s,
-- consommer 0,3 s, separer 1 s. Passe la cadence, il REFUSE EN SILENCE — pas de
-- message, pas d'instantane de correction, rien. Un ecran qui affiche le
-- resultat d'avance et envoie a chaque clic fabriquerait donc lui-meme des
-- refus muets : le joueur verrait ses objets bouger puis revenir a l'echeance,
-- sans que rien n'explique pourquoi.
--
-- On cadence donc COTE CLIENT, sur les memes valeurs, avec une file qui
-- accumule et n'ecoule qu'un message par periode. C'est exactement le mecanisme
-- de l'ecran des arbres, et c'est ce qui rend l'affichage optimiste tenable.
--
-- Le quota par minute (120 deplacements) est en plus du delai : un refus de
-- cadence le consomme quand meme, cote serveur. Raison de plus pour ne jamais
-- lui envoyer un message qu'il va jeter.

if not CLIENT then return end

ARK_INV = ARK_INV or {}
local M = {}
ARK_INV.Reseau = M

local ETAT = ARK_INV.Etat

-- Les memes valeurs que le serveur, a 10 % pres pour absorber la derive
-- d'horloge : mieux vaut attendre 0,33 s que se faire refuser a 0,29 s.
local CADENCE = {
    move    = 0.33,
    destroy = 1.1,
    drop    = 0.55,
    consume = 0.33,
    split   = 1.1,
    body    = 2.1,
}

local file, dernier = {}, {}
local corpsEnvois = {}

-- Le personnage courant : une file qui traverse un changement de personnage
-- appliquerait des gestes sur un inventaire qui n'est plus le bon.
local function CharId()
    local lp = LocalPlayer()
    return IsValid(lp) and lp:GetNWInt("CharacterId", 0) or 0
end

function M.Vider()
    file = {}
end

-- ── L'ECOULEMENT ──────────────────────────────────────────────────────────
--
-- Un message par famille et par periode, dans l'ordre ou les gestes ont ete
-- faits. Une file qui deborde n'est pas normale : au-dela de trente entrees on
-- lache les plus anciennes plutot que de laisser le joueur devant un ecran qui
-- rattrape son retard pendant une minute.
local function Ecouler()
    if #file == 0 then return end
    if #file > 30 then
        for _ = 1, #file - 30 do table.remove(file, 1) end
    end

    local maintenant = CurTime()
    while corpsEnvois[1] and maintenant - corpsEnvois[1] >= 60 do table.remove(corpsEnvois, 1) end
    local cid = CharId()

    for i = 1, #file do
        local e = file[i]
        if e.cid ~= cid then
            table.remove(file, i)
            return
        end
        local d = dernier[e.famille] or 0
        if maintenant - d >= (CADENCE[e.famille] or 0.33) and (e.famille ~= "body" or #corpsEnvois < 10) then
            table.remove(file, i)
            dernier[e.famille] = maintenant
            if e.famille == "body" then corpsEnvois[#corpsEnvois + 1] = maintenant end
            e.Envoyer()
            -- L'INTENTION EST POSEE AU CLIC — c'est ce qui rend l'ecran
            -- instantane — mais son ECHEANCE part d'ici, a l'envoi reel. Une
            -- intention retenue en file expirerait sinon avant que le serveur
            -- ait seulement entendu la question.
            if e.cle and ETAT and ETAT.Repousser then ETAT.Repousser(e.cle) end
            if e.attente and ETAT and ETAT.PoserAttente then ETAT.PoserAttente(e.attente) end
            return
        end
    end
end

timer.Create("ArkInv_Ecoulement", 0.05, 0, Ecouler)

local function Empiler(famille, Envoyer, cle, attente)
    if famille == "body" then
        for i = #file, 1, -1 do if file[i].famille == "body" then table.remove(file, i) end end
    end
    file[#file + 1] = {
        famille = famille, Envoyer = Envoyer, cid = CharId(),
        cle = cle, attente = attente,
    }
end

-- ── LES GESTES ────────────────────────────────────────────────────────────

local function EcrireSlot(t, s)
    if t == "equip" then net.WriteString(tostring(s or "")) else net.WriteUInt(tonumber(s) or 0, 16) end
end

local function Deplacer(deType, deSlot, versType, versSlot, id, qty)
    net.Start("ArkInventory_MoveItem")
        net.WriteString(deType)
        EcrireSlot(deType, deSlot)
        net.WriteString(versType)
        EcrireSlot(versType, versSlot)
        net.WriteString(id or "")
        net.WriteUInt(qty or 1, 16)
    net.SendToServer()
end

-- Deplacement dans la grille. Joue d'avance : le refus renvoie l'inventaire
-- complet, donc l'erreur se corrige toute seule.
function M.Deplacer(de, vers, id, qty)
    Empiler("move", function() Deplacer("bag", de, "bag", vers, id, qty) end,
        "sac:" .. de .. ">" .. vers)
    if ETAT then ETAT.PoserDeplacement(de, vers, id, qty) end
end

-- Equiper. Le tier est verifiable ICI : autant ne pas poser au serveur une
-- question dont on connait deja la reponse, il refuserait et renverrait tout
-- l'inventaire pour rien.
function M.Equiper(deSlot, id, qty, slot, typeDest)
    Empiler("move", function()
        Deplacer("bag", deSlot, typeDest, (typeDest == "main") and 0 or slot, id, qty)
        if typeDest == "equip" and slot == "vetement" and ArkInventory and ArkInventory.ApplyClothing then
            Empiler("body", function() ArkInventory.ApplyClothing(id) end)
        end
    end, "equip:" .. slot)
    if ETAT then ETAT.PoserEquipement(deSlot, id, qty, slot, typeDest) end
end

function M.Desequiper(slot, typeDest, id, versSlot)
    Empiler("move", function()
        Deplacer(typeDest, (typeDest == "main") and 0 or slot, "bag", versSlot or 0, id, 1)
        if typeDest == "equip" and slot == "vetement" and ArkInventory and ArkInventory.ApplyDefaultBody then
            Empiler("body", function() ArkInventory.ApplyDefaultBody() end)
        end
    end, "equip:" .. slot)
    if ETAT then ETAT.PoserDesequipement(slot, typeDest, id, versSlot) end
end

-- EN COMBAT, UNE PIECE PORTEE NE BOUGE PAS : le geste part TEL QUEL, sans
-- intention posee. Le serveur le refuse et dit pourquoi, avec le temps de combat
-- restant, qu'il est seul a connaitre (le minuteur ne vit que chez lui). Rien n'a
-- bouge a l'ecran, il n'y a donc rien a corriger au retour.
function M.DemanderSansAvance(deType, deSlot, versType, versSlot, id, qty)
    Empiler("move", function()
        Deplacer(deType, (deType == "main") and 0 or deSlot, versType,
            (versType == "main") and 0 or versSlot, id, qty or 1)
    end)
end

-- ── CE QUI NE SE JOUE PAS D'AVANCE ────────────────────────────────────────
--
-- Ces quatre-la ne posent PAS d'intention : leur refus est frequent, et parfois
-- muet cote serveur. Ils marquent la case en attente, ce qui se voit tout de
-- suite, et laissent la verite trancher.

-- LA TRAME EST CELLE DU SERVEUR, PAS CELLE QU'ON IMAGINE.
--
-- Ces quatre messages ne portent PAS l'identifiant de l'objet : le serveur le
-- relit lui-meme dans la case, ce qui est plus sur que de croire le client.
-- Ecrire une chaine en trop, c'est la faire lire comme un entier — le serveur
-- recevait une quantite absurde et jetait ou detruisait de travers.
function M.Jeter(slot, qty)
    Empiler("drop", function()
        net.Start("ArkInventory_DropItem")
            net.WriteUInt(slot, 16)
            net.WriteUInt(qty or 1, 16)
        net.SendToServer()
    end, nil, "sac:" .. slot)
end

-- Detruire ne porte QUE la case : le serveur detruit la pile entiere.
function M.Detruire(slot, attendu)
    Empiler("destroy", function()
        local pile = ArkInventory and ArkInventory.ClientData and ArkInventory.ClientData.bag and ArkInventory.ClientData.bag[slot]
        if attendu and (not pile or pile.item ~= attendu) then return end
        net.Start("ArkInventory_DestroyItem")
            net.WriteUInt(slot, 16)
        net.SendToServer()
    end, nil, "sac:" .. slot)
end

function M.Consommer(slot)
    Empiler("consume", function()
        net.Start("ArkInventory_ConsumeItem")
            net.WriteUInt(slot, 16)
        net.SendToServer()
    end, nil, "sac:" .. slot)
end

function M.Separer(slot, qty, attendu)
    Empiler("split", function()
        local pile = ArkInventory and ArkInventory.ClientData and ArkInventory.ClientData.bag and ArkInventory.ClientData.bag[slot]
        if attendu and (not pile or pile.item ~= attendu or qty >= (pile.qty or 1)) then return end
        net.Start("ArkInventory_SplitItem")
            net.WriteUInt(slot, 16)
            net.WriteUInt(qty or 1, 16)
        net.SendToServer()
    end, nil, "sac:" .. slot)
end

-- ── LA VERITE QUI REVIENT ─────────────────────────────────────────────────
--
-- On ne reclame pas ces messages : ArkInventory les tient deja, et deux
-- net.Receive sur un meme nom s'ecrasent en silence. On observe le resultat.
local dernierEtat
timer.Create("ArkInv_Observation", 0.1, 0, function()
    -- RIEN A OBSERVER QUAND L'ECRAN EST FERME ET QUE RIEN N'EST PARTI.
    -- Ce minuteur comptait le sac et l'equipement dix fois par seconde, pour
    -- toujours, y compris pendant que le joueur se bat.
    if not ((ARK_INV.Ouvert and ARK_INV.Ouvert()) or (ETAT and ETAT.Occupe and ETAT.Occupe())) then
        return
    end
    local d = ArkInventory and ArkInventory.ClientData
    if not istable(d) then return end
    -- Une signature courte suffit a reperer un instantane : on ne cherche pas a
    -- savoir CE qui a change, seulement QUE quelque chose a change.
    local sig = tostring(d.main) .. "|" .. tostring(table.Count(d.bag or {}))
        .. "|" .. tostring(table.Count(d.equipment or {}))
    if sig ~= dernierEtat then
        dernierEtat = sig
        hook.Run("ArkInventaire_Synchro")
    end
end)

-- Un changement de personnage vide tout : la file, les intentions, les attentes.
hook.Add("ARK_OnCharacterSelected", "ArkInv_Reseau_Reset", function()
    M.Vider()
    if ETAT then ETAT.Oublier() end
end)

