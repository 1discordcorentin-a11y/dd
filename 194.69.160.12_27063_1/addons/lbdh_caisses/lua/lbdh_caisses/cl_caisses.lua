-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_caisses.lua
--[[
    LBDH - Intendance : etat du joueur cote client (solde, objets possedes).
]]

LBDH_Caisses.Moi = LBDH_Caisses.Moi or { points = 0, objets = {}, recu = false }

-- Registre (ecran Registre) : stats et dernieres lignes du journal, demandes a
-- l'ouverture de l'onglet ; perime des que l'etat change.
LBDH_Caisses.Registre = LBDH_Caisses.Registre or { recu = false, perime = true, lignes = {}, stats = {} }

-- Verrou des skins ARC9 cote client. Les armes des autres joueurs : le serveur a deja
-- tranche (il retire une finition non gagnee), on ne les elague pas ici. Tant que
-- l'etat n'est pas arrive, on ne retire rien non plus : sinon la sauvegarde auto
-- d'ARC9, chargee au spawn, perdrait ses skins avant le premier message.
function LBDH_Caisses.Possede(ply, id)
    if ply ~= LocalPlayer() then return true end
    local moi = LBDH_Caisses.Moi
    if not moi.recu then return true end
    return moi.objets[id] == true
end

function LBDH_Caisses.JePossede(id)
    return LBDH_Caisses.Moi.objets[id] == true
end

net.Receive("lbdh_caisses_etat", function()
    local etat = { points = net.ReadInt(32), objets = {}, gains = {}, recu = true }
    for _ = 1, net.ReadUInt(12) do etat.objets[net.ReadString()] = true end
    -- gains a reclamer, regroupes : { o (objet du lot), n }
    for i = 1, net.ReadUInt(8) do
        local id, lot, valeur, rarete, nom, n = net.ReadString(), net.ReadString(), net.ReadUInt(32),
            net.ReadString(), net.ReadString(), net.ReadUInt(16)
        local o = LBDH_Caisses.ObjetParId[id]
        -- valeur du jour du tirage : un lot dont la valeur a change depuis garde la sienne
        if not o or (o.valeur or 0) ~= valeur then o = LBDH_Caisses.ObjetDe("", rarete, nom, lot, valeur) o.id = id end
        etat.gains[i] = { o = o, n = n }
    end
    -- caisses offertes (02/10) : { [id de caisse] = nombre }
    etat.offertes = {}
    for _ = 1, net.ReadUInt(6) do
        local id = net.ReadString()
        etat.offertes[id] = net.ReadUInt(16)
    end

    -- Pendant la roulette, le nouvel etat attend la fin : il devoilerait le lot.
    if LBDH_Caisses.RouletteEnCours then
        LBDH_Caisses.EtatEnAttente = etat
        return
    end
    LBDH_Caisses.Moi = etat
    LBDH_Caisses.Registre.perime = true
    hook.Run("LBDH_Caisses_Etat")
end)

-- Temps de jeu (sv_temps.lua) : avance vers les prochains points, pour la ligne de points du TAB.
-- t : instant de reception ; entre deux minutes du serveur, ProchainsPoints prolonge l'avance.
LBDH_Caisses.TempsDeJeu = LBDH_Caisses.TempsDeJeu or { recu = false }

net.Receive("lbdh_caisses_temps", function()
    LBDH_Caisses.TempsDeJeu = { avance = net.ReadUInt(16), actif = net.ReadBool(), service = net.ReadBool(), afk = net.ReadBool(),
        taux = net.ReadUInt(8), t = CurTime(), recu = true }
end)

-- Minutes avant les prochains points (nil tant que rien n'est arrive), vitesse (points par heure du joueur / points :
-- staff selon son grade, job AFK), actif, job AFK, points par heure.
function LBDH_Caisses.ProchainsPoints()
    local T, R = LBDH_Caisses.TempsDeJeu, LBDH_Caisses.Config.TempsDeJeu
    if not T.recu or not R then return nil end
    local taux = (T.taux and T.taux > 0) and T.taux or (R.points or 10)
    local vitesse = taux / math.max(1, R.points or 10)
    local avance = T.avance + (T.actif and math.max(0, CurTime() - T.t) * vitesse or 0)
    local reste = math.max(0, (R.heure or 3600) - avance) / vitesse
    return math.max(1, math.ceil(reste / 60)), vitesse, T.actif, T.afk == true, taux
end

function LBDH_Caisses.AppliquerEtatEnAttente()
    if LBDH_Caisses.EtatEnAttente then
        LBDH_Caisses.Moi = LBDH_Caisses.EtatEnAttente
        LBDH_Caisses.EtatEnAttente = nil
        hook.Run("LBDH_Caisses_Etat")
    end
end

-- Caisses offertes `id` encore a ouvrir (elles s'ouvrent sans points).
function LBDH_Caisses.Offertes(id)
    return (LBDH_Caisses.Moi.offertes or {})[id] or 0
end

-- Nombre de lots qui attendent d'etre reclames.
function LBDH_Caisses.NbGains()
    local n = 0
    for _, g in ipairs(LBDH_Caisses.Moi.gains or {}) do n = n + g.n end
    return n
end

-- objets : liste d'identifiants de lots (15 au plus) ; nil : tout reclamer.
function LBDH_Caisses.Reclamer(objets)
    net.Start("lbdh_caisses_reclamer")
    net.WriteUInt(objets and math.min(#objets, 15) or 0, 4)
    for i = 1, objets and math.min(#objets, 15) or 0 do net.WriteString(objets[i]) end
    net.SendToServer()
end

-- Objet du catalogue, ou objet de circonstance pour un lot de repli.
function LBDH_Caisses.ObjetDe(id, rarete, nom, lot, valeur)
    return LBDH_Caisses.ObjetParId[id] or {
        id = id, type = "lot", lot = lot, valeur = valeur, rarete = rarete,
        nom = nom, titre = "Collection complète", repetable = true,
    }
end

net.Receive("lbdh_caisses_resultat", function()
    local r = { caisse = net.ReadString(), rapide = net.ReadBool(), objets = {} }
    for i = 1, net.ReadUInt(3) do
        local id, rarete, nom, lot, valeur, repli = net.ReadString(), net.ReadString(), net.ReadString(),
            net.ReadString(), net.ReadUInt(32), net.ReadBool()
        r.objets[i] = { o = LBDH_Caisses.ObjetDe(id, rarete, nom, lot, valeur), repli = repli }
    end
    if LBDH_Caisses.SurResultat then LBDH_Caisses.SurResultat(r) end
end)

-- Fil « EN DIRECT » : Fil[i] = { nom, o } (plus recent en premier).
LBDH_Caisses.Fil = LBDH_Caisses.Fil or {}

net.Receive("lbdh_caisses_fil", function()
    local complet = net.ReadBool()
    local recus = {}
    -- t : instant d'arrivee, pour l'animation d'entree (liste complete : pas d'animation)
    local t = complet and 0 or CurTime()
    for _ = 1, net.ReadUInt(5) do
        local nom, id = net.ReadString(), net.ReadString()
        local o = LBDH_Caisses.ObjetParId[id]
        if o then recus[#recus + 1] = { nom = nom, o = o, t = t } end
    end
    if complet then
        LBDH_Caisses.Fil = recus
    else
        for i = #recus, 1, -1 do table.insert(LBDH_Caisses.Fil, 1, recus[i]) end
        while #LBDH_Caisses.Fil > LBDH_Caisses.Config.FilTaille do table.remove(LBDH_Caisses.Fil) end
    end
end)

net.Receive("lbdh_caisses_menu", function()
    if LBDH_Caisses.OuvrirMenu then LBDH_Caisses.OuvrirMenu() end
end)

-- Marche : annonces en vente (tous), les miennes (tous etats), mon historique.
-- Annonce = { id, sid, nom, objet, o, prix, t, etat, acheteur, t_fin }.
LBDH_Caisses.Marche = LBDH_Caisses.Marche or { annonces = {}, miennes = {}, historique = {}, recu = false }

local function LireAnnonce()
    local a = {
        id = net.ReadUInt(32), sid = net.ReadString(), nom = net.ReadString(), objet = net.ReadString(),
        prix = net.ReadUInt(32), t = net.ReadUInt(32), etat = net.ReadString(), acheteur = net.ReadString(),
        t_fin = net.ReadUInt(32),
    }
    a.o = LBDH_Caisses.ObjetParId[a.objet]
    return a
end

local function LireListe()
    local out = {}
    for _ = 1, net.ReadUInt(16) do
        local a = LireAnnonce()
        if a.o then out[#out + 1] = a end
    end
    return out
end

net.Receive("lbdh_caisses_marche", function()
    local m = LBDH_Caisses.Marche
    m.annonces = LireListe()
    m.miennes = LireListe()
    m.historique = LireListe()
    m.recu = true
    hook.Run("LBDH_Caisses_Marche")
end)

net.Receive("lbdh_caisses_marche_maj", function()
    local m = LBDH_Caisses.Marche
    if net.ReadBool() then
        local a = LireAnnonce()
        if a.o then
            table.insert(m.annonces, 1, a)
            -- ma propre annonce : elle apparait aussi dans « mes annonces »
            local moi = IsValid(LocalPlayer()) and LocalPlayer().SteamID64 and LocalPlayer():SteamID64()
            if moi and a.sid == moi then table.insert(m.miennes, 1, a) end
        end
    else
        local id = net.ReadUInt(32)
        for i = #m.annonces, 1, -1 do
            if m.annonces[i].id == id then table.remove(m.annonces, i) end
        end
        -- une des miennes fermee : le serveur renvoie le detail (etat, acheteur) avec
        -- le marche complet a la prochaine ouverture ; en attendant elle sort de la liste
        for i = #m.miennes, 1, -1 do
            if m.miennes[i].id == id and m.miennes[i].etat == "en_vente" then m.miennes[i].etat = "fermee" end
        end
    end
    hook.Run("LBDH_Caisses_Marche")
end)

function LBDH_Caisses.DemanderMarche()
    net.Start("lbdh_caisses_marche_demande")
    net.SendToServer()
end

net.Receive("lbdh_caisses_registre", function()
    local R = LBDH_Caisses.Registre
    local st = {
        ouvertures = net.ReadUInt(32), depense = net.ReadUInt(32), recupere = net.ReadUInt(32), achats = net.ReadUInt(32),
        meilleure = net.ReadString(), meilleureCaisse = net.ReadString(), repartition = {},
    }
    for _, r in ipairs(LBDH_Caisses.Config.Raretes) do st.repartition[r.id] = net.ReadUInt(32) end
    local lignes = {}
    for _ = 1, net.ReadUInt(8) do
        lignes[#lignes + 1] = { t = net.ReadUInt(32), action = net.ReadString(), detail = net.ReadString(), delta = net.ReadInt(32), qui = net.ReadString() }
    end
    R.stats, R.lignes, R.recu, R.perime = st, lignes, true, false
    hook.Run("LBDH_Caisses_Registre")
end)

function LBDH_Caisses.DemanderRegistre()
    net.Start("lbdh_caisses_registre_demande")
    net.SendToServer()
end

-- Reponse du serveur a une action (vente, annonce, retrait, achat, vendu).
net.Receive("lbdh_caisses_retour", function()
    local ok, code, msg = net.ReadBool(), net.ReadString(), net.ReadString()
    hook.Run("LBDH_Caisses_Retour", ok, code, msg)
end)

local function Pret()
    net.Start("lbdh_caisses_pret")
    net.SendToServer()
end

hook.Add("InitPostEntity", "lbdh_caisses_pret", function() timer.Simple(2, Pret) end)
-- Rechargement a chaud : le joueur est deja en jeu, InitPostEntity ne repassera pas.
if IsValid(LocalPlayer()) then timer.Simple(1, Pret) end

