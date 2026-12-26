-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/40_sounds.lua
--[[ Sons et notifications du menu. Tous les chemins sont dans les réglages et pointent vers des sons déjà montés
     (Military Stuff pour les radios des camps, Shared LBDH pour le reste). Aucun son au survol, et un volume dosé par
     geste : les transmissions radio sont enregistrées bien plus fort que les sons d'interface. ]]--

local F4 = LBDH.F4

local function play(path, volume)
    if not F4.Config.Sounds then return end
    if not isstring(path) or path == "" then return end

    -- EmitSound pour doser le volume sans toucher au réglage du joueur ; il lui faut une entité valide.
    local ply = LocalPlayer()
    if volume and volume < 1 and IsValid(ply) then
        ply:EmitSound(path, 75, 100, volume, CHAN_STATIC)
        return
    end

    surface.PlaySound(path)
end

F4.PlaySound = play

function F4.PlayClick() play(F4.Config.SoundSelect, 0.7) end
function F4.PlayDenied() play(F4.Config.SoundDenied) end
function F4.PlayOpen() play(F4.Config.SoundOpen, 0.8) end
function F4.PlayClose() play(F4.Config.SoundClose, 0.8) end
function F4.PlayConfirm() play(F4.Config.SoundConfirm) end

-- Clic sur un camp : sa transmission radio, coupée après SoundSideMaxTime si le réglage le demande.
function F4.PlaySide(sideID)
    local info = F4.GetSideInfo(sideID)
    local path = info and info.sound

    if not isstring(path) or path == "" then
        F4.PlayClick()
        return
    end

    play(path, tonumber(F4.Config.SoundSideVolume) or 0.3)

    local limit = tonumber(F4.Config.SoundSideMaxTime) or 0
    timer.Remove("LBDH.F4.StopSideSound")
    if limit > 0 then
        local ply = LocalPlayer()
        timer.Create("LBDH.F4.StopSideSound", limit, 1, function()
            if IsValid(ply) then ply:StopSound(path) end
        end)
    end
end

-- Clic sur un régiment : son propre au régiment s'il en a un, sinon le son commun.
function F4.PlayRegiment(regimentName)
    local info = F4.GetRegimentInfo(regimentName)
    local path = info and info.sound
    play((isstring(path) and path ~= "") and path or F4.Config.SoundRegiment, 0.6)
end

-- Le menu est plein écran : un message au tchat s'afficherait derrière. Les notifications de la lib passent devant.
function F4.Notify(text, isError)
    Limule.Notify(nil, text, isError and Limule.NOTIFY.ERROR or Limule.NOTIFY.INFO, 4)
end

