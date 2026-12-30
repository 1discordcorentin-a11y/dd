-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_pvp.lua
-- ═══════════════════════════════════════════════════════════════
--  LE STYLE A DEUX LAMES DANS LE NOUVEAU COMBAT — cote client
-- ═══════════════════════════════════════════════════════════════
--
-- 21 novembre 2026. Toshi : « le nouveau systeme de combat ne fonctionne pas
-- sur le Kenjutsu Expert ». Le M1 a deux lames partait au retour du message
-- du lecteur (ArkCombo_State) : un aller-retour apres le clic, geste deja
-- avance d'autant, et le pas du serveur (bride, puis elan) corrige a chaque
-- coup. Dans le nouveau combat (X.PvPNouveau, sh_expert_style.lua) :
--  · PREDICTION : au clic (PrimaryAttack, premiere prediction de la
--    commande), le joueur local demarre lui-meme le coup que le serveur va
--    jouer (meme montage, meme heure de commande), avec son elan et sa
--    fenetre ; un clic pendant un coup est retenu comme chez le serveur
--    (ARK_COMBO.Next), et le coup retenu part dans la prediction au tick ou il
--    est du (X.AvancerPredit, appele par le SetupMove partage). Le message du
--    serveur confirme le coup sans le rejouer ; un autre coup que celui predit :
--    le serveur a raison. Sans confirmation dans l'aller-retour (+ la marge de
--    C.PREDICTION.attente), le coup est tenu pour refuse : geste, elan et
--    fenetre retires. C.PREDICTION.actif = 0 : on attend le serveur.
--  · ROTATION : les autres joueurs a deux lames recoivent la fenetre du coup a
--    l'arrivee de son message : leur corps suit leur camera a vitesse bornee
--    (cl_ark_toshi_poings.lua, PrePlayerDraw, meme loi que le serveur).
-- Ni variable reseau ni message de plus.

if not CLIENT then return end
local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert
-- le lecteur (ark_combo) lit ses points d'entree a la reception de ses messages
ARK_COMBO = ARK_COMBO or {}

-- coups predits pas encore confirmes, du plus ancien au plus recent :
-- { st = etat du lecteur, limite = heure du refus, depart = premier coup ? }
local attentes = {}
X.AttentesPvP = attentes

local function Toshi() return Ark_Toshi end

--- Toutes les sequences du montage repondent-elles sur ce modele ? (le
--- serveur refuse sinon : K.ClipsPresents, sv_classic.lua)
local function ClipsPresents(p, combo)
    for _, clip in ipairs(combo.clips) do
        local seq = (ARK_ANIM_SeqID and ARK_ANIM_SeqID(p, clip.seq)) or p:LookupSequence(clip.seq)
        if not seq or seq < 0 then return false end
    end
    return true
end

--- Ce que le joueur local voit des refus du serveur (K.Primary et la couche
--- commune) ; le reste (technique en cours, jutsu) attend la reponse.
local function PeutFrapper(p, now)
    local T = Toshi()
    local KT = T and T.Combat
    if not KT then return false end
    if KT.Garde(p) then return false end                    -- garde tenue : le clic ouvre la parade
    if K.Blocked(p) or T.Etourdi(p) or T.Projete(p) then return false end
    local E = T.Config and T.Config.ENDURANCE
    if E and T.Endurance and T.Endurance(p, now) < (tonumber(E.cout) or 0) then return false end
    return true
end

local function Predit(p, st, depart)
    X.DebutCoupPvP(p, st)
    local T = Toshi()
    local P = T.Config.PREDICTION
    local ping = (p.Ping and p:Ping() or 0) / 1000
    attentes[#attentes + 1] = { st = st, depart = depart,
        limite = CurTime() + 2 * ping + (tonumber(P and P.attente) or .15) }
end

--- Le clic gauche du joueur local (SWEP:PrimaryAttack, premiere prediction).
--- Aussi le M1 classique d'un objet de combat (gunbai, Fuma : X.M1Objet,
--- sh_expert_style.lua) : le meme chemin, sur le montage classique (K.Combo).
function X.PredireM1(p)
    local T = Toshi()
    local P = T and T.Config and T.Config.PREDICTION
    if not P or (tonumber(P.actif) or 0) < 1 then return end
    if not IsValid(p) or p ~= LocalPlayer() or not p:Alive() then return end
    if not ARK_COMBO then return end
    local objet = X.M1Objet(p, K.Combo)
    if not objet and not X.PvPNouveau(p) then return end
    local now = CurTime()
    if not PeutFrapper(p, now) then return end
    local st = p.ArkCombo
    if st and now < st.expires then
        -- un geste joue : une technique (le serveur decide), ou le M1 dont ce
        -- clic retient le coup suivant, comme ARK_COMBO.Next
        if not X.M1PvP(p, st.name) or st.mode ~= "chain" or not st.clip then return end
        if st.buffer or st.clip.finisher then return end
        local combo = ARK_COMBOS[st.name]
        if not combo or not ARK_COMBO.Track(combo, ARK_COMBO.LAYER_BODY)[st.index + 1] then return end
        if ARK_COMBO.Elapsed(st, now) < ARK_COMBO.CancelTime(st.clip) then
            st.buffer = now
            st.parCommande = true
        end
        return
    end
    -- nouveau depart : le montage que le serveur choisira (Voie du Fer allumee :
    -- le meme M1, plus rapide ; objet de combat : le M1 classique)
    local nom = objet and K.Combo or X.Combo
    local V = X.VoieFer
    if not objet and V and V.Vitesse and V.Vitesse[p] ~= nil and X.VitesseVoieFer and X.VitesseVoieFer() > 0
        and ARK_COMBOS[X.ComboVoieFer] then
        nom = X.ComboVoieFer
    end
    local combo = ARK_COMBOS[nom]
    if not combo or not ClipsPresents(p, combo) then return end
    if not ARK_COMBO.SetState(p, nom, "chain", 1) then return end
    p.ArkCombo.expert = not objet
    Predit(p, p.ArkCombo, true)
end

--- Le coup retenu arrive a son tick : il part dans la prediction (SetupMove
--- partage, sh_expert_style.lua), comme ARK_COMBO.Avancer chez le serveur.
function X.AvancerPredit(p, st)
    if p ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    local combo = ARK_COMBOS[st.name]
    if not combo or st.clip.finisher or not ARK_COMBO.Track(combo, ARK_COMBO.LAYER_BODY)[st.index + 1] then
        st.buffer = nil
        return
    end
    if not ARK_COMBO.SetState(p, st.name, "chain", st.index + 1) then return end
    p.ArkCombo.expert = st.expert
    Predit(p, p.ArkCombo, false)
end

-- Coup predit sans confirmation : refuse par le serveur. Geste coupe (s'il est
-- toujours le sien), elan et fenetre retires.
local function Refuser(p)
    for i = #attentes, 1, -1 do
        local a = attentes[i]
        attentes[i] = nil
        if IsValid(p) then
            if p.ArkCombo == a.st then ARK_COMBO.Stop(p) end
            if a.st.pvpElan and p.Ark_Toshi_Mv == a.st.pvpElan then p.Ark_Toshi_Mv = nil end
            if a.st.pvpFenetre and p.Ark_Toshi_CoupPoings == a.st.pvpFenetre then p.Ark_Toshi_CoupPoings = nil end
        end
    end
end
hook.Add("Think", "ArkaiaKenExpertPvPPrediction", function()
    local a = attentes[1]
    if a and CurTime() > a.limite then Refuser(LocalPlayer()) end
end)

--- Message d'etat du lecteur pour le joueur local (cl_ark_combo.lua) : vrai =
--- c'est un coup predit (ou un coup predit l'a deja suivi), il n'est pas
--- rejoue.
function ARK_COMBO.ConfirmerLocal(ply, name, chain, index)
    if ply ~= LocalPlayer() or not attentes[1] then return false end
    for i, a in ipairs(attentes) do
        if chain and a.st.name == name and a.st.index == index then
            for _ = 1, i do table.remove(attentes, 1) end
            local st = ply.ArkCombo
            return st ~= nil and st.parCommande == true and st.name == name and st.index >= index
        end
    end
    -- un autre coup que le predit : le serveur a raison
    for i = #attentes, 1, -1 do attentes[i] = nil end
    return false
end

--- Un arret arrive alors que le joueur local vient de predire un NOUVEL
--- enchainement : il visait l'ancien (sinon il arriverait apres l'etat qu'il
--- arrete, deja confirme). Un coup suivant predit, lui, suit l'arret.
function ARK_COMBO.ArretLocalIgnore(ply)
    if ply ~= LocalPlayer() then return false end
    local a = attentes[1]
    if a and a.depart then return true end
    for i = #attentes, 1, -1 do attentes[i] = nil end
    return false
end

--- Etat recu et joue (tout joueur) : un coup du M1 a deux lames du nouveau
--- combat. Les autres joueurs : la fenetre du coup (leur corps suit leur
--- camera). Le joueur local (coup non predit) : la meme chose, et le coup
--- suivant partira a sa commande.
function ARK_COMBO.EtatRecu(ply, name, chain, index)
    if not chain or not X.M1PvP(ply, name) then return end
    local st = ply.ArkCombo
    if not st or st.name ~= name or not st.clip then return end
    local T = Toshi()
    if ply == LocalPlayer() then st.parCommande = true end
    if T and T.DebutCoupPoings then st.pvpFenetre = T.DebutCoupPoings(ply, st.clip.dur, CurTime()) end
end

