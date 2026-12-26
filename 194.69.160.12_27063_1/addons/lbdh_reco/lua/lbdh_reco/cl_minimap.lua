-- oink.industries
-- lua source: addons/lbdh_reco/lua/lbdh_reco/cl_minimap.lua
--[[---------------------------------------------------------------------------
    Greffe des repères de reconnaissance sur la carte "M".

    La carte est celle de `mg_capture_the_flag` (config.MiniMapButton = KEY_M).
    On n'y touche pas : on enveloppe MG_CTF.OpenMiniMap pour ajouter notre
    passe de dessin après la sienne, en réutilisant son To2D et son cadrage.
-----------------------------------------------------------------------------]]

local C = LBDH_Reco.Config

--[[---------------------------------------------------------------------------
    Diagnostic

    Enregistré avant tout retour anticipé : si la commande est introuvable en
    jeu, c'est que ce fichier n'a pas été chargé du tout, ce qui est déjà une
    réponse. Les compteurs discriminent les étapes de la chaîne sans avoir à
    garder la carte ouverte pendant qu'on tape dans la console.
-----------------------------------------------------------------------------]]

LBDH_Reco.Diag = LBDH_Reco.Diag or { opens = 0, paints = 0 }

concommand.Add("lbdh_reco_diag", function()
    local d = LBDH_Reco.Diag

    MsgN("---- LBDH Reco : diagnostic carte M ----")
    MsgN("MinimapMarkers          : ", tostring(C.MinimapMarkers))
    MsgN("MG_CTF present          : ", tostring(istable(MG_CTF)))
    MsgN("MG_CTF.OpenMiniMap      : ", tostring(istable(MG_CTF) and isfunction(MG_CTF.OpenMiniMap)))
    MsgN("Greffe installee        : ", tostring(istable(MG_CTF) and MG_CTF.LBDH_RecoWrapped == true))
    MsgN("Ouvertures interceptees : ", d.opens)
    MsgN("Passes de dessin        : ", d.paints)
    MsgN("Marquages recus         : ", table.Count(LBDH_Reco.Marks or {}))
    MsgN("Marquages actifs        : ", #LBDH_Reco.ActiveMarks())
    MsgN("----------------------------------------")
end)

if not C.MinimapMarkers then return end

local color_shadow = Color(0, 0, 0, 230)

-- Exposée sur LBDH_Reco (et non en local) : l'enveloppe installée sur la
-- fenêtre la résout à l'appel. Un rechargement à chaud de ce fichier remplace
-- donc la fonction sans qu'on ait à réinstaller quoi que ce soit.
function LBDH_Reco.PaintMinimapMarks(pnl)
    LBDH_Reco.Diag.paints = LBDH_Reco.Diag.paints + 1

    local vd = pnl.viewdata
    if not vd then return end

    local campos = pnl:GetViewPos()
    local ang    = pnl:GetViewAng()
    local offset = pnl.OffsetVector or Vector(0, 0, 0)

    -- Même découpe que la carte : un repère hors du cadre ne doit pas déborder
    -- sur le cadre de la fenêtre.
    render.SetScissorRect(vd.x, vd.y, vd.x + vd.w, vd.y + vd.h, true)

    for _, m in ipairs(LBDH_Reco.ActiveMarks()) do
        local x, y = pnl:To2D(m.pos, campos + offset, ang)
        y = y + 10

        local alpha = LBDH_Reco.MarkAlpha(m)
        local col   = LBDH_Reco.KindData(m.kind).color

        LBDH_Reco.DrawIcon(m.kind, x, y, 6, alpha)

        draw.SimpleTextOutlined(m.label, "LBDH_Reco_Small", x, y - 15,
            Color(col.r, col.g, col.b, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_shadow)
        draw.SimpleTextOutlined(LBDH_Reco.Countdown(m), "LBDH_Reco_Small", x, y + 15,
            Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_shadow)
    end

    render.SetScissorRect(0, 0, 0, 0, false)
end

--[[
    Installation.

    Deux cas à couvrir, et c'est tout l'intérêt de la manœuvre :

      - démarrage normal : mg_ctf se charge après nous (ordre alphabétique des
        addons), MG_CTF n'existe pas encore -> on attend Initialize ;
      - rechargement à chaud d'un fichier (push incrémental) : Initialize est
        déjà passé depuis longtemps et ne repassera pas -> s'accrocher
        uniquement à ce hook revenait à ne jamais s'installer, silencieusement.

    D'où : on tente tout de suite, et on ne se rabat sur le hook qu'en cas
    d'échec.
]]
local function Install()
    if not istable(MG_CTF) or not isfunction(MG_CTF.OpenMiniMap) then return false end

    -- Déjà greffé (rechargement de ce fichier) : ré-envelopper empilerait une
    -- seconde passe de dessin par rechargement.
    if MG_CTF.LBDH_RecoWrapped then return true end

    local original = MG_CTF.OpenMiniMap

    MG_CTF.OpenMiniMap = function(...)
        local ret = original(...)

        LBDH_Reco.Diag.opens = LBDH_Reco.Diag.opens + 1

        -- La fenêtre est exposée dans la globale `minimap` par mg_ctf.
        local pnl = minimap
        if IsValid(pnl) and not pnl.LBDH_RecoHooked then
            pnl.LBDH_RecoHooked = true

            local oldPaint = pnl.Paint
            pnl.Paint = function(self, w, h)
                oldPaint(self, w, h)
                LBDH_Reco.PaintMinimapMarks(self)
            end
        end

        return ret
    end

    MG_CTF.LBDH_RecoWrapped = true

    return true
end

--[[
    Installation robuste.

    Le fallback historique s'accrochait au seul hook `Initialize`. Mais côté
    client, quand on rejoint un serveur déjà démarré, les fichiers arrivent par
    le réseau et `Initialize` peut être DEJA passé : le hook ne se déclenche
    alors jamais, et la greffe des repères ne s'installe pas. Selon l'ordre de
    réception des fichiers au reboot, tantôt les repères apparaissent sur la
    carte, tantôt non -- c'est la panne intermittente signalée.

    On réessaie donc activement, sur un Think auto-annulé, jusqu'à ce que
    MG_CTF.OpenMiniMap existe. Aucune dépendance à l'ordre de chargement.
]]
if not Install() then
    local deadline = SysTime() + 30

    hook.Add("Think", "LBDH_Reco_HookMinimap", function()
        if Install() or SysTime() > deadline then
            hook.Remove("Think", "LBDH_Reco_HookMinimap")
        end
    end)
end

