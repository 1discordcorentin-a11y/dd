-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/lbdh_reanimation/sh_synchro.lua
-- ============================================================
-- LBDH Réanimation - Synchronisation de secours (23/12)
--
-- L'état à terre voyage en NW2 : chaque valeur est envoyée UNE fois, quand elle
-- change. Or GMod perd ou mélange parfois ces envois chez un client (Facepunch,
-- garrysmod-issues n° 5455), et rien ne les renvoie : ce client garde un blessé
-- accroupi sans arme (touche accroupi forcée) pendant que le serveur le tient
-- allongé. Mesuré sur le banc : en visant la tête ou le torse du corps accroupi
-- qu'il voit, 7 et 11 % des balles touchent le vrai corps ; 100 % quand les deux
-- sont d'accord.
--
-- Le serveur renvoie donc l'état complet, par message fiable, à chaque
-- changement puis deux fois par seconde tant qu'il y a quelqu'un à terre ou en
-- soin. Le client recale ses propres variables NW2 : tous ceux qui les lisent
-- (animations, HUD, escouades, Soldbuch) sont réparés d'un coup.
-- ============================================================

local A = LBDH_REA.Anims

local PERIODE = 0.5   -- s entre deux rappels
local RAPPELS_FIN = 6 -- rappels envoyés après le retour au calme (relevés, morts)

-- anims échangées par numéro (0 = aucune)
local NOMS = { A.tomber, A.relever, A.reanimer }
local NUMERO = {}
for i, nom in ipairs(NOMS) do NUMERO[nom] = i end

local MOTIF_TOMBE, MOTIF_RELEVE, MOTIF_ANIM = 1, 2, 3

if SERVER then
    util.AddNetworkString("LBDH_Rea_Synchro")
    util.AddNetworkString("LBDH_Rea_SynchroRapport")

    local rappels = 0

    local function Concerne(ply)
        return ply:Alive() and (ply:GetNW2Bool("LBDH_Rea_AuSol", false)
            or ply:GetNW2String("LBDH_Rea_Anim", "") ~= ""
            or IsValid(ply:GetNW2Entity("LBDH_Rea_Cible", NULL)))
    end

    -- Par numéro et non par WriteEntity : un client qui ne connaît pas encore cette
    -- entité doit pouvoir distinguer « personne » de « quelqu'un que je n'ai pas ».
    local function EcrireJoueur(ent)
        net.WriteUInt(IsValid(ent) and ent:EntIndex() or 0, 8)
    end

    local function Envoyer()
        local liste = {}

        for _, ply in player.Iterator() do
            if Concerne(ply) then liste[#liste + 1] = ply end
        end

        if #liste > 0 then
            rappels = RAPPELS_FIN
        elseif rappels > 0 then
            rappels = rappels - 1
        else
            return
        end

        net.Start("LBDH_Rea_Synchro")
        net.WriteUInt(#liste, 8)

        for _, ply in ipairs(liste) do
            EcrireJoueur(ply)
            net.WriteBool(ply:GetNW2Bool("LBDH_Rea_AuSol", false))
            net.WriteFloat(ply:GetNW2Float("LBDH_Rea_Fin", 0))
            net.WriteFloat(ply:GetNW2Float("LBDH_Rea_Debut", 0))
            EcrireJoueur(ply:GetNW2Entity("LBDH_Rea_Sauveteur", NULL))
            EcrireJoueur(ply:GetNW2Entity("LBDH_Rea_Cible", NULL))
            net.WriteUInt(NUMERO[ply:GetNW2String("LBDH_Rea_Anim", "")] or 0, 2)
            net.WriteFloat(ply:GetNW2Float("LBDH_Rea_AnimT", 0))
            net.WriteFloat(ply:GetNW2Float("LBDH_Rea_AnimDuree", 0))
        end

        net.Broadcast()
    end

    timer.Create("LBDH_Rea_Synchro", PERIODE, 0, Envoyer)

    -- Envoi à chaque changement, regroupé au tick suivant (une mise à terre en
    -- appelle plusieurs d'affilée).
    local prevu = false

    function LBDH_REA.Synchroniser()
        rappels = RAPPELS_FIN
        if prevu then return end
        prevu = true

        timer.Simple(0, function()
            prevu = false
            Envoyer()
        end)
    end

    -- Ce que les clients ont dû réparer (data/lbdh_rea_synchro.txt) : dit laquelle
    -- des causes joue vraiment sur le serveur. Données venues d'un client : on ne
    -- retient qu'un joueur existant et un motif connu, à débit et taille limités.
    local TAILLE_MAX = 256 * 1024
    local TEXTES = {
        [MOTIF_TOMBE] = "mise a terre jamais recue, recalee",
        [MOTIF_RELEVE] = "retour debout jamais recu, recale",
        [MOTIF_ANIM] = "animations a terre absentes chez ce client",
    }

    net.Receive("LBDH_Rea_SynchroRapport", function(_, ply)
        if (ply.LBDH_Rea_ProchainRapport or 0) > CurTime() then return end
        ply.LBDH_Rea_ProchainRapport = CurTime() + 5

        local cible, texte = Entity(net.ReadUInt(8)), TEXTES[net.ReadUInt(2)]
        if not texte or not IsValid(cible) or not cible:IsPlayer() then return end
        if (file.Size("lbdh_rea_synchro.txt", "DATA") or 0) > TAILLE_MAX then return end

        file.Append("lbdh_rea_synchro.txt", string.format("[%s] chez %s (ping %d) : %s (%s) %s\n",
            os.date("%d/%m %H:%M:%S"), ply:Nick(), ply:Ping(), cible:Nick(), cible:GetModel() or "?", texte))
    end)

    return
end

-- ------------------------------------------------------------
-- Client
-- ------------------------------------------------------------

-- Le message peut devancer la variable de quelques images : un écart n'est une
-- perte, à réparer et à signaler, que s'il dure encore au rappel suivant.
local DELAI_PERTE = 0.3

LBDH_REA.Recalages = LBDH_REA.Recalages or 0

local modelesSignales = {}

local function Rapporter(ply, motif)
    if (LBDH_REA.ProchainRapport or 0) > RealTime() then return false end
    LBDH_REA.ProchainRapport = RealTime() + 6

    net.Start("LBDH_Rea_SynchroRapport")
    net.WriteUInt(ply:EntIndex(), 8)
    net.WriteUInt(motif, 2)
    net.SendToServer()

    return true
end

-- L'état à terre lui-même. Hors de vue (dormant), le moteur n'envoie pas les
-- variables d'un joueur : l'écart y est normal, on recale sans rien compter.
local function RecalerAuSol(ply, auSol)
    if ply:GetNW2Bool("LBDH_Rea_AuSol", false) == auSol then
        ply.LBDH_Rea_Ecart = nil
        return
    end

    if not ply:IsDormant() then
        local ecart = ply.LBDH_Rea_Ecart

        if not ecart or ecart.vers ~= auSol then
            ply.LBDH_Rea_Ecart = { vers = auSol, t = RealTime() }
            return
        end

        if RealTime() - ecart.t < DELAI_PERTE then return end

        LBDH_REA.Recalages = LBDH_REA.Recalages + 1
        Rapporter(ply, auSol and MOTIF_TOMBE or MOTIF_RELEVE)
    end

    ply.LBDH_Rea_Ecart = nil
    ply:SetNW2Bool("LBDH_Rea_AuSol", auSol)
end

local function RecalerNombre(ply, cle, v)
    if math.abs(ply:GetNW2Float(cle, 0) - v) > 0.05 then ply:SetNW2Float(cle, v) end
end

local function RecalerJoueur(ply, cle, index)
    local voulu = index > 0 and Entity(index) or NULL
    if index > 0 and not IsValid(voulu) then return end -- pas encore connu ici : au prochain rappel

    if ply:GetNW2Entity(cle, NULL) ~= voulu then ply:SetNW2Entity(cle, voulu) end
end

-- Joueur absent du message : ni à terre, ni en soin, sans anim imposée.
local RIEN = { auSol = false, fin = 0, debut = 0, sauveteur = 0, cible = 0, anim = 0 }

local function Recaler(ply, e)
    RecalerAuSol(ply, e.auSol)

    RecalerNombre(ply, "LBDH_Rea_Fin", e.fin)
    RecalerNombre(ply, "LBDH_Rea_Debut", e.debut)
    RecalerJoueur(ply, "LBDH_Rea_Sauveteur", e.sauveteur)
    RecalerJoueur(ply, "LBDH_Rea_Cible", e.cible)

    -- les heures avant le nom : la séquence ne démarre pas sur un vieux cycle
    if e.animT then
        RecalerNombre(ply, "LBDH_Rea_AnimT", e.animT)
        RecalerNombre(ply, "LBDH_Rea_AnimDuree", e.animDuree)
    end

    local anim = NOMS[e.anim] or ""
    if ply:GetNW2String("LBDH_Rea_Anim", "") ~= anim then ply:SetNW2String("LBDH_Rea_Anim", anim) end

    -- L'autre façon de voir un blessé accroupi : ce client n'a pas les animations.
    -- Signalé une fois par modèle.
    if e.auSol and not ply:IsDormant() then
        local modele = ply:GetModel() or ""

        if not modelesSignales[modele] and not LBDH_REA.AnimsDisponibles(ply) then
            modelesSignales[modele] = Rapporter(ply, MOTIF_ANIM) or nil
        end
    end
end

net.Receive("LBDH_Rea_Synchro", function()
    local etats = {}

    for _ = 1, net.ReadUInt(8) do
        local index = net.ReadUInt(8)

        etats[index] = {
            auSol = net.ReadBool(),
            fin = net.ReadFloat(),
            debut = net.ReadFloat(),
            sauveteur = net.ReadUInt(8),
            cible = net.ReadUInt(8),
            anim = net.ReadUInt(2),
            animT = net.ReadFloat(),
            animDuree = net.ReadFloat(),
        }
    end

    for _, ply in player.Iterator() do
        Recaler(ply, etats[ply:EntIndex()] or RIEN)
    end
end)

