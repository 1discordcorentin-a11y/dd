-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_view.lua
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

-- Vues et souris : bascule vue assise / vue plateau, sélection d'une pièce à la souris.
-- Les crochets (CalcView, CreateMove, touches, clics) n'existent que pendant la session (assis à une table).
--
-- Visée : on calcule soi-même le rayon sous le curseur (même projection que le moteur, validée au banc
-- par l'auto-test « 64 cases ») et on teste d'abord les PIÈCES (boîtes), puis le plan du plateau :
-- on clique ce qu'on voit, même sur une grande pièce vue de côté.
--
-- Le client n'envoie qu'une intention (de, vers, promotion). Le serveur juge.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config
local ST = ArkChess.STATE
local NET = ArkChess.NET

local V = K.View or {}
K.View = V

V.target = "seat"       -- "seat" (assis) ou "board" (plateau)
V.k = 0                 -- 0 = vue assise, 1 = vue plateau (avancée progressive)
V.enter = 0             -- fondu depuis la vue du jeu au début de la session
V.lookYaw, V.lookPitch = 0, 0
V.view = { origin = Vector(), angles = Angle(), fov = 75, drawviewer = false }
V.active = false
V.lastToggle = 0

local ID = "ArkChess_"

-- ---------------------------------------------------------------------------
-- Mon corps en 1re personne : le personnage est dessiné (on voit ses bras, ses mains, ses jambes) mais sa tête et son cou sont repliés
-- à l'échelle zéro (la caméra est dans la tête) ; la tête posée par le système de personnages suit l'os replié. Remis dès qu'on quitte la vue.
-- ---------------------------------------------------------------------------
-- facteur d'échelle de la tête : 1 = visible, ~0 = repliée ; changé en douceur (pas de tête qui disparaît d'un coup)
local function hideHead(ply, f)
    if not IsValid(ply) then return end
    f = (f == true) and 0 or ((f == false or f == nil) and 1 or f)
    f = math.Clamp(f, 0.001, 1)
    if V.headScale and math.abs(V.headScale - f) < 0.002 then return end
    V.headScale = f
    V.headHidden = f < 0.5
    -- Tete repliee : les accessoires du visage (masques, chapeaux, bandeaux) suivent la
    -- POSITION de l'os, pas son echelle ; ils flottaient devant la camera. Le drapeau
    -- d'ark_accessories les retire le temps de la vue, et sa valeur d'avant est rendue.
    if V.headHidden and V.dndAvant == nil then
        V.dndAvant = ply.DO_NOT_DRAW_HEAD or false
        ply.DO_NOT_DRAW_HEAD = true
    elseif not V.headHidden and V.dndAvant ~= nil then
        ply.DO_NOT_DRAW_HEAD = V.dndAvant or nil
        V.dndAvant = nil
    end
    for _, n in ipairs({ "Head1", "Neck1" }) do
        local b = ArkChess.Pose and ArkChess.Pose.Bone(ply, n)
        if b then
            if f >= 0.999 then ArkChess.Pose.Give(ply, b) else ArkChess.Pose.Scale(ply, b, Vector(f, f, f)) end
        end
    end
end
V.HideHead = hideHead

-- La caméra est-elle dans (ou tout contre) ma tête ? Seulement alors la tête est cachée : aucune tête qui disparaît en plein champ quand
-- une caméra passe d'une vue extérieure à mes yeux.
function V.CameraInHead(ply, origin)
    if not origin then return 1 end
    local b = ArkChess.Pose and ArkChess.Pose.Bone(ply, "Head1")
    local hp = b and ply:GetBonePosition(b)
    if not hp then return 0 end
    local H = C.View.HeadHideDist
    return math.Clamp((origin:Distance(hp) - H[1]) / (H[2] - H[1]), 0, 1)       -- 0 : caméra dans la tête, 1 : assez loin
end

local function outCubic(t) local u = 1 - t return 1 - u * u * u end
local function smooth(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end      -- départ et arrivée doux : un demi-tour de la vue au début d'un changement ne fait plus de saut

-- ---------------------------------------------------------------------------
-- Poses de caméra (repère de la table -> monde)
-- ---------------------------------------------------------------------------
local function boardCenterLocal()
    local B = C.Board
    return Vector(B.Center[1], B.Center[2], B.Center[3] + B.Thickness)
end

function V.PoseSeat(ent, seat, eyeHeight, eyeForward, fov)
    local sd = C.Seats[seat]
    local toward = (seat == 2) and -1 or 1          -- le plateau est vers +X pour le siège 1, vers -X pour le siège 2
    local o = ent:LocalToWorld(Vector(sd.pos[1] + toward * (eyeForward or C.Seats.EyeForward or 0), sd.pos[2],
        sd.pos[3] + (eyeHeight or C.Seats.EyeHeight)))
    local sl = C.View.SeatLook
    local look = sl and ent:LocalToWorld(Vector(toward * sl.x, 0, sl.z)) or ent:LocalToWorld(boardCenterLocal())
    local a = (look - o):Angle()
    a.p = a.p + V.lookPitch
    a.y = a.y + V.lookYaw
    return o, a, fov or C.View.SeatFov
end

function V.PoseBoard(ent, seat, distance, pitchDeg, fov, lookOffset)
    local c = boardCenterLocal()
    local dist, pitch = distance or C.View.BoardDistance, math.rad(pitchDeg or C.View.BoardPitch)
    local side = (seat == 2) and 1 or -1       -- le joueur du siège 1 est du côté -X
    local lo = Vector(c.x + side * dist * math.cos(pitch), c.y, c.z + dist * math.sin(pitch))
    local o = ent:LocalToWorld(lo)
    local off = lookOffset or C.View.BoardLookOffset or 0
    local look = ent:LocalToWorld(Vector(c.x - side * off, c.y, c.z))
    local a = (look - o):Angle()
    return o, a, fov or C.View.BoardFov
end

-- ---------------------------------------------------------------------------
-- Projection : rayon sous un point de l'écran (fov défini pour un écran 4:3, comme le moteur)
-- ---------------------------------------------------------------------------
function V.ScreenRay(origin, angles, fov, mx, my)
    local W, H = ScrW(), ScrH()
    local tanV = math.tan(math.rad(fov) * 0.5) / (4 / 3)
    local tanH = tanV * (W / H)
    local xn = (mx / W) * 2 - 1
    local yn = 1 - (my / H) * 2
    local dir = angles:Forward() + angles:Right() * (xn * tanH) + angles:Up() * (yn * tanV)
    dir:Normalize()
    return dir
end

function V.MousePos()
    if K.MouseOverride then return K.MouseOverride() end
    return gui.MousePos()
end

-- Case du plateau sous (mx, my) (plan de jeu seulement, sans tenir compte des pièces), ou nil
function V.PickPlane(mx, my)
    local S = K.Session
    local ent = K.GetTable()
    if not S or not IsValid(ent) then return nil end
    local v = V.view
    local dir = V.ScreenRay(v.origin, v.angles, v.fov, mx, my)
    local B = C.Board
    local planePoint = ent:LocalToWorld(Vector(B.Center[1], B.Center[2], B.Center[3] + B.Thickness))
    local hit = util.IntersectRayWithPlane(v.origin, dir, planePoint, ent:GetUp())
    if not hit then return nil end
    local lp = ent:WorldToLocal(hit)
    local ws = S.whiteSeat > 0 and S.whiteSeat or 1
    return ArkChess.LocalToSquare(lp.x, lp.y, ws)
end

-- Une case est « interactive » si on peut y cliquer pour quelque chose : choisir une pièce qui peut jouer,
-- ou jouer le coup d'une pièce choisie.
local function interactive(S, sq)
    local legal = S.legal
    if not sq or not legal then return false end
    if S.selected and legal[S.selected] then
        for _, mv in ipairs(legal[S.selected]) do
            if mv[1] == sq then return true end
        end
    end
    return legal[sq] ~= nil
end

-- Case sous (mx, my) pour la vue courante : d'abord les pièces (on clique ce qu'on voit), puis le plateau.
-- Une pièce sans coup possible (ex. le roi au départ) laisse passer le clic vers la case qu'elle masque.
function V.PickAt(mx, my)
    local S = K.Session
    local ent = K.GetTable()
    if not S or not IsValid(ent) then return nil end
    local v = V.view
    local dir = V.ScreenRay(v.origin, v.angles, v.fov, mx, my)
    local piece = K.Board and K.Board.PickPiece(ent, v.origin, dir)
    local plane = V.PickPlane(mx, my)
    if piece and plane and piece ~= plane and not interactive(S, piece) and interactive(S, plane) then return plane end
    return piece or plane
end

-- ---------------------------------------------------------------------------
-- Caméra
-- ---------------------------------------------------------------------------
local function calcView(ply, origin, angles, fov)
    if ply ~= LocalPlayer() then return end
    local S = K.Session
    if not S then return end
    -- les scenes qui ont leur propre camera passent avant (meme liste que cl_ark_camera.lua)
    if IsValid(_G.ARK_CharacterSelectMenu) or IsValid(_G.ARK_AnimatorMenu) or _G.ARK_SurgeonInWorld
        or (ARK_GIZMO3D and ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen()) then return end
    local ent = K.GetTable()
    if not IsValid(ent) then return end
    if V.switchAt and CurTime() >= V.switchAt then
        -- le geste de l'adversaire n'est pas fini : on le regarde jusqu'au bout (au plus quelques secondes) avant de revenir au plateau
        if K.Hands and K.Hands.RemainingTime and K.Hands.RemainingTime() > 0.02 and CurTime() < (V.switchLimit or 0) then
            V.switchAt = CurTime() + 0.3
        else
            V.switchAt, V.switchLimit = nil, nil
            if V.target == "seat" and K.MyTurn() then V.target = "board" end
        end
    end
    local dt = K.Dt()
    local target = (V.target == "board") and 1 or 0
    local speed = dt / math.max(C.View.TransitionTime, 0.05)
    if V.k < target then V.k = math.min(target, V.k + speed) elseif V.k > target then V.k = math.max(target, V.k - speed) end
    if V.enter < 1 then V.enter = math.min(1, V.enter + speed) end
    local e = smooth(V.k)
    local o1, a1, f1 = V.PoseSeat(ent, S.seat)
    local o2, a2, f2 = V.PoseBoard(ent, S.seat)
    local o = LerpVector(e, o1, o2)
    local a = LerpAngle(e, a1, a2)
    local f = Lerp(e, f1, f2)
    if V.enter < 1 then
        local ee = outCubic(V.enter)
        o = LerpVector(ee, origin, o)
        a = LerpAngle(ee, angles, a)
        f = Lerp(ee, fov, f)
    end
    local v = V.view
    v.origin, v.angles, v.fov = o, a, f
    v.drawviewer = C.View.FirstPersonBody                         -- mon corps est dessiné : on voit ses mains jouer (tête cachée ci-dessous)
    -- curseur visible seulement en vue plateau
    local wantCursor = (V.target == "board")
    if V.cursorOn ~= wantCursor then
        V.cursorOn = wantCursor
        gui.EnableScreenClicker(wantCursor)
    end
    -- case survolée (vue plateau)
    if wantCursor and V.k > 0.8 then
        local mx, my = V.MousePos()
        local sq = V.PickAt(mx, my)
        S.hover = sq
    else
        S.hover = nil
    end
    -- point d'extension : une autre caméra (cinématique, banc de test) peut prendre la main
    if V.Override then
        local ov = V.Override(ply, origin, angles, fov)
        if ov then
            hideHead(ply, C.View.FirstPersonBody and V.CameraInHead(ply, ov.origin) or 1)    -- caméra extérieure : la tête se replie en douceur à l'approche
            return ov
        end
    end
    hideHead(ply, C.View.FirstPersonBody and 0 or 1)               -- vue de la session (yeux ou plateau) : ma tête est toujours repliée
    return v
end

-- Réticule de visée (vue plateau, à mon tour) : petit cercle discret à la pointe de la souris, contour sombre et cœur clair (lisible sur les
-- cases claires comme sur les sombres) ; plein quand il survole une case jouable. La case survolée est en plus surlignée sur le plateau.
local function drawReticle()
    local S = K.Session
    if not S or V.target ~= "board" or V.k < 0.8 or not K.MyTurn() then return end
    if K.Panels and K.Panels.AnyOpen() then return end
    local R = C.View.Reticle
    local mx, my = V.MousePos()
    local hot = S.hover ~= nil
    local r = hot and R.RadiusHot or R.Radius
    surface.SetDrawColor(0, 0, 0, 170)
    surface.DrawCircle(mx, my, r + 1.5, 0, 0, 0, 170)
    surface.DrawCircle(mx, my, r - 1.5, 0, 0, 0, 170)
    local col = hot and R.ColorHot or R.Color
    for d = -1, 1 do surface.DrawCircle(mx, my, r + d * 0.5, col.r, col.g, col.b, 240) end    -- anneau de 2 pixels
    surface.SetDrawColor(0, 0, 0, 170)
    surface.DrawRect(mx - 2, my - 2, 5, 5)
    surface.SetDrawColor(col.r, col.g, col.b, 245)
    surface.DrawRect(mx - 1, my - 1, 3, 3)
end

local function createMove(cmd)
    if not K.Session then return end
    if V.target == "seat" then
        V.lookYaw = math.Clamp(V.lookYaw - cmd:GetMouseX() * 0.04, -C.View.SeatLookLimit.yaw, C.View.SeatLookLimit.yaw)
        V.lookPitch = math.Clamp(V.lookPitch + cmd:GetMouseY() * 0.04, -C.View.SeatLookLimit.pitch, C.View.SeatLookLimit.pitch)
    end
    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_JUMP)
end

function V.Toggle()
    if CurTime() - V.lastToggle < 0.25 then return end
    V.lastToggle = CurTime()
    V.target = (V.target == "board") and "seat" or "board"
end

local function panelOpen() return K.Panels ~= nil and K.Panels.AnyOpen() end

local function buttonDown(ply, btn)
    if ply ~= LocalPlayer() or not K.Session then return end
    if not IsFirstTimePredicted() then return end                  -- crochet prédit : un même appui peut être rejoué (R s'ouvrirait et se refermerait)
    if btn == C.View.ToggleKey then
        if not panelOpen() then V.Toggle() end
    elseif btn == MOUSE_LEFT then
        -- en vue assise la souris ne vise pas : pendant mon tour, un clic bascule clairement sur la vue plateau pour viser
        if V.target == "seat" and K.MyTurn() and not panelOpen() then V.Toggle() end
    elseif btn == KEY_R then
        if K.Panels then K.Panels.ToggleRules() end
    elseif btn == KEY_T then
        if K.Panels then
            if IsValid(K.Panels.open.top) then K.Panels.Close("top") else K.Panels.RequestTop() end
        end
    elseif btn == KEY_N then
        if K.Panels and not panelOpen() then K.Panels.OfferDraw() end
    elseif btn == KEY_E then
        if K.Panels and not panelOpen() then K.Panels.ConfirmResign() end
    elseif btn == KEY_M then
        if K.DemanderMise and not panelOpen() then K.DemanderMise() end
    end
end

-- ---------------------------------------------------------------------------
-- Clics : choisir, jouer, annuler
-- ---------------------------------------------------------------------------
function V.ClickAt(mx, my, button)
    local S = K.Session
    if not S then return false end
    if panelOpen() then return false end                 -- un panneau est ouvert : les clics ne vont qu'à lui
    if button == MOUSE_RIGHT then
        S.selected = nil
        return true
    end
    if button ~= MOUSE_LEFT then return false end
    if not K.MyTurn() or V.target ~= "board" then return false end
    if S.sentAt and CurTime() - S.sentAt < 0.5 then return false end        -- coup déjà envoyé : on attend le serveur
    local sq = V.PickAt(mx, my)
    if not sq then
        S.selected = nil
        return true
    end
    local legal = S.legal or {}
    -- destination d'une pièce choisie : on envoie l'intention
    if S.selected and legal[S.selected] then
        local promo
        local found = false
        local codes = {}                                  -- pièces de promotion légales pour cette destination
        for _, mv in ipairs(legal[S.selected]) do
            if mv[1] == sq then
                found = true
                if mv[2] == 0 then promo = 0 break end
                codes[#codes + 1] = mv[2]
                if mv[2] == C.View.PromotionDefault then promo = mv[2] end
                promo = promo or mv[2]
            end
        end
        if found then
            -- promotion : le choix s'affiche à l'écran (la touche ne part qu'une fois la pièce choisie) ; sans panneau, la dame
            if promo ~= 0 and #codes > 1 and K.Panels and K.Panels.HasUI() then
                table.sort(codes)
                K.Panels.AskPromotion(S.selected, sq, codes)
                return true
            end
            K.SendMove(S.selected, sq, promo or 0)
            S.sentAt = CurTime()
            S.selected = nil
            return true
        end
    end
    -- sinon : choisir l'une de ses pièces qui peut jouer
    if legal[sq] then
        S.selected = sq
    else
        S.selected = nil
    end
    return true
end

local function guiMousePressed(code, aim)
    if not K.Session then return end
    local mx, my = V.MousePos()
    V.ClickAt(mx, my, code)
end

-- ---------------------------------------------------------------------------
-- Cycle de la session
-- ---------------------------------------------------------------------------
function V.Start()
    V.active = true
    V.target = "seat"
    V.k = 0
    V.enter = 0
    V.lookYaw, V.lookPitch = 0, 0
    V.cursorOn = nil
    hook.Add("CalcView", ID .. "CalcView", calcView)
    hook.Add("CreateMove", ID .. "CreateMove", createMove)
    hook.Add("PlayerButtonDown", ID .. "Keys", buttonDown)
    hook.Add("GUIMousePressed", ID .. "Click", guiMousePressed)
    hook.Add("HUDPaint", ID .. "Reticle", drawReticle)
    hook.Add("HUDShouldDraw", ID .. "HideHUD", function(name)
        if name == "CHudCrosshair" then return false end
    end)
end

function V.Stop()
    V.active = false
    hook.Remove("CalcView", ID .. "CalcView")
    hook.Remove("CreateMove", ID .. "CreateMove")
    hook.Remove("PlayerButtonDown", ID .. "Keys")
    hook.Remove("GUIMousePressed", ID .. "Click")
    hook.Remove("HUDShouldDraw", ID .. "HideHUD")
    hook.Remove("HUDPaint", ID .. "Reticle")
    hideHead(LocalPlayer(), 1)
    V.headHidden, V.headScale = nil, nil
    if V.cursorOn then gui.EnableScreenClicker(false) end
    V.cursorOn = nil
end

-- La partie commence : on passe à la vue de jeu (réglable)
function V.OnState(old, new)
    if new.state == ST.PLAYING and (not old or old.state ~= ST.PLAYING) then
        local v = C.View.StartView
        if v == "turn" then v = K.MyTurn() and "board" or "seat" end          -- « au trait : plateau pour viser, sinon : on regarde l'adversaire »
        V.target = (v == "seat") and "seat" or "board"
        V.switchAt, V.switchLimit = nil, nil
        return
    end
    if old and new.state == ST.PLAYING and old.state == ST.PLAYING and new.turn ~= old.turn then
        if old.turn == K.MySide() and C.View.ReturnToSeatAfterMove then
            V.target = "seat"                                                 -- j'ai joué : je regarde l'adversaire répondre
            V.switchAt = nil
        elseif new.turn == K.MySide() and C.View.BoardOnMyTurn then
            -- à moi de jouer : retour à la vue plateau quand le geste de l'adversaire est fini (voir calcView : le geste démarre après cet appel)
            V.switchAt = CurTime() + 0.7
            V.switchLimit = CurTime() + 5
        end
    end
end

