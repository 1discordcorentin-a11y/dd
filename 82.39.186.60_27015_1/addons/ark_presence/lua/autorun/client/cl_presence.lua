-- oink.industries
-- lua source: addons/ark_presence/lua/autorun/client/cl_presence.lua
-- ============================================================================
--  RECOMPENSE DE PRESENCE — ce que le client en sait
--
--  IL NE DESSINE RIEN AUJOURD'HUI, et c'est voulu : Slayn n'a pas demande de
--  HUD. Ce fichier existe pour qu'on puisse en ajouter un sans rien toucher
--  ailleurs, le jour ou il le voudra.
--
--  ─────────────────────────────────────────────────────────────────────────
--  UN SEUL MESSAGE PAR CYCLE, ET RIEN D'AUTRE
--
--  Le serveur envoie la DUREE du cycle a son debut, pas le temps restant en
--  continu. Le client note l'heure a laquelle il l'a recue et deduit le reste
--  tout seul : une heure et demie d'affichage pour un message de six octets.
--
--  CE QU'IL EN FAIT N'A AUCUNE CONSEQUENCE. Le serveur ne lui demande jamais
--  ou il en est — il tient son propre compte, et c'est lui seul qui verse. Un
--  joueur qui trafiquerait ce fichier ne changerait que le nombre affiche sur
--  son ecran.
-- ============================================================================

if not CLIENT then return end

ARK_PRESENCE = ARK_PRESENCE or {}

--- Le cycle en cours, tel que le client le connait.
--- { debut = RealTime() a la reception, cycle = secondes, gemmes = nombre }
local cycle = nil

net.Receive("ARK_Presence_Cycle", function()
    local duree  = net.ReadUInt(32)
    local gemmes = net.ReadUInt(16)

    -- Une duree absurde ne doit pas donner un compte a rebours absurde. Entre
    -- une minute et vingt-quatre heures : au-dela, on prefere ne rien afficher
    -- plutot que d'afficher n'importe quoi.
    if duree < 60 or duree > 86400 then
        cycle = nil
        return
    end

    cycle = { debut = RealTime(), cycle = duree, gemmes = gemmes }
end)

--- Ou en est le cycle, vu du client.
---
--- @return table|nil { fait, reste, cycle, gemmes } en secondes
function ARK_PRESENCE.Etat()
    if not cycle then return nil end

    local fait = math.Clamp(RealTime() - cycle.debut, 0, cycle.cycle)
    return {
        fait   = fait,
        reste  = cycle.cycle - fait,
        cycle  = cycle.cycle,
        gemmes = cycle.gemmes,
    }
end

--- La part du cycle deja faite, de 0 a 1. De quoi remplir une barre.
function ARK_PRESENCE.Progression()
    local e = ARK_PRESENCE.Etat()
    if not e then return 0 end
    return e.fait / e.cycle
end

--- « 42 min », pret a etre affiche.
function ARK_PRESENCE.Restant()
    local e = ARK_PRESENCE.Etat()
    if not e then return nil end
    return ("%d min"):format(math.ceil(e.reste / 60))
end

-- Un coup d'oeil en console, pour verifier que le client recoit bien son cycle.
concommand.Add("ark_presence_restant", function()
    local e = ARK_PRESENCE.Etat()
    if not e then
        MsgC(Color(255, 196, 106), "[Presence] ", color_white,
            "aucun cycle connu pour l'instant.\n")
        return
    end
    MsgC(Color(255, 196, 106), "[Presence] ", color_white,
        ("prochaine recompense : %d gemmes dans %s (%d%% du cycle fait)\n")
            :format(e.gemmes, ARK_PRESENCE.Restant(),
                    math.floor(ARK_PRESENCE.Progression() * 100)))
end)

