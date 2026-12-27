-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/fix_animations_commun.lua
-- =====================================================================
--  Sunset EasyRP — Animations des joueurs : GM:CalcMainActivity d'un seul tenant
--
--  SUNSET PERF 21/12/2026 : captures du 21/12 a 21h32 (114 joueurs). L'activite de
--  chaque joueur (debout, marche, saute, nage, accroupi...) est recalculee a chaque
--  tick sur le serveur et a chaque image chez les joueurs (46 joueurs par image) :
--  0,52 ms par image chez un joueur (11 us par joueur), 0,3 ms par tick sur le serveur.
--  Le base passe par 7 fonctions qui redemandent chacune les memes choses au moteur
--  (IsOnGround 5 fois, GetMoveType 4 fois, InVehicle...), puis wOS l'enveloppe :
--  ~20 appels au moteur par joueur.
--
--  Ici : les memes calculs dans le meme ordre, chaque question posee une seule fois au
--  moteur et seulement si sa reponse peut changer quelque chose (~9 appels pour un
--  joueur a pied). Memes activites et sequences rendues, memes gestes lances, memes
--  champs laisses sur le joueur. Banc LuaJIT contre le code d'origine de GMod et de wOS :
--  _outils/perf_animations/banc_calcul.py.
--
--  Pose par fix_animations_client.lua (joueurs) et fix_animations_caches.lua (serveur),
--  et seulement si le code du base ET de wOS est exactement celui etudie (empreintes) :
--  une mise a jour de GMod ou de wOS, ou un addon qui remplace une de ces fonctions, et
--  c'est le code d'origine qui reste en place.
--  Nouveau fichier : actif au prochain redemarrage. Lua refresh possible.
-- =====================================================================

AddCSLuaFile()

SunsetAnimCommun = SunsetAnimCommun or {}
local C = SunsetAnimCommun

-- Fonctions du base reprises (gamemodes/base/gamemode/animations.lua)
local EMPREINTES = {
    HandlePlayerLanding    = "206:1209672143",
    HandlePlayerNoClipping = "463:2075292690",
    HandlePlayerVaulting   = "218:3289306732",
    HandlePlayerJumping    = "967:2379769639",
    HandlePlayerSwimming   = "245:4006279171",
    HandlePlayerDucking    = "276:2914091570",
}
local EMPREINTE_BASE = "802:1193294836" -- GM:CalcMainActivity du base
local EMPREINTE_WOS = "656:528402116"   -- GM:CalcMainActivity de wOS, autour de celle du base

local function lire(sChemin)
    local sLua = sChemin:match("^lua/(.+)$") or sChemin:match("/lua/(.+)$")
    return (sLua and file.Read(sLua, "LUA")) or file.Read(sChemin, "LUA") or file.Read(sChemin, "GAME")
end

-- Empreinte du code d'une fonction (ses lignes relues dans son fichier, sans les espaces)
local function empreinte(fn)
    if not isfunction(fn) then return end
    local info = debug.getinfo(fn, "S")
    if info.what ~= "Lua" or info.source:sub(1, 1) ~= "@" then return end
    local sTexte = lire(info.source:sub(2))
    if not sTexte then return end
    local t, i = {}, 0
    for sLigne in (sTexte .. "\n"):gmatch("(.-)\n") do
        i = i + 1
        if i > info.lastlinedefined then break end
        if i >= info.linedefined then t[#t + 1] = sLigne end
    end
    local s, h = table.concat(t):gsub("%s", ""), 0
    for k = 1, #s do h = (h * 31 + s:byte(k)) % 4294967296 end
    return #s .. ":" .. h
end

local function upvalue(fn, sName)
    for i = 1, 100 do
        local n, v = debug.getupvalue(fn, i)
        if n == nil then return end
        if n == sName then return v end
    end
end

-- La fonction rapide. bWos : ajouter ce que fait wOS apres le base (prises d'armes wOS,
-- cycle remis a zero quand l'activite change).
local function fabriquer(bWos)
    local ENTITY, PLAYER, WEAPON, VECTOR = FindMetaTable("Entity"), FindMetaTable("Player"), FindMetaTable("Weapon"), FindMetaTable("Vector")
    local GetTable, GetMoveType, WaterLevel, IsFlagSet = ENTITY.GetTable, ENTITY.GetMoveType, ENTITY.WaterLevel, ENTITY.IsFlagSet
    local EIsValid = ENTITY.IsValid
    -- PLAYER d'abord, comme ply:Methode()
    local IsOnGround = PLAYER.IsOnGround or ENTITY.IsOnGround
    local InVehicle, GetActiveWeapon = PLAYER.InVehicle, PLAYER.GetActiveWeapon
    local GetHoldType = WEAPON.GetHoldType
    local Length2DSqr, LengthSqr = VECTOR.Length2DSqr, VECTOR.LengthSqr
    local CurTime, CLIENT = CurTime, CLIENT

    local NOCLIP = MOVETYPE_NOCLIP
    local DEBOUT, MARCHE, COURSE = ACT_MP_STAND_IDLE, ACT_MP_WALK, ACT_MP_RUN
    local ACCROUPI, ACCROUPI_MARCHE = ACT_MP_CROUCH_IDLE, ACT_MP_CROUCHWALK
    local SAUT, NAGE = ACT_MP_JUMP, ACT_MP_SWIM
    local FL_ACCROUPI = FL_ANIMDUCKING
    local AE = bWos and wOS.AnimExtension

    return function(self, ply, velocity)
        local t = GetTable(ply)
        local bNoclip = GetMoveType(ply) == NOCLIP
        local bSol = IsOnGround(ply)
        local act, seq = DEBOUT, -1
        t.CalcIdeal = DEBOUT
        t.CalcSeqOverride = -1

        -- HandlePlayerLanding
        if bSol and not bNoclip and not t.m_bWasOnGround then
            ply:AnimRestartGesture(GESTURE_SLOT_JUMP, ACT_LAND, true)
        end

        local bVehicule = InVehicle(ply)
        local bFini = false

        -- HandlePlayerNoClipping, puis HandlePlayerDriving (ne fait rien hors vehicule)
        if bNoclip and not bVehicule then
            if not t.m_bWasNoclipping then
                ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_GMOD_NOCLIP_LAYER, false)
                if CLIENT then ply:SetIK(false) end
            end
            bFini = true
        else
            if t.m_bWasNoclipping then
                t.m_bWasNoclipping = nil
                ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
                if CLIENT then ply:SetIK(true) end
            end
            if bVehicule and self:HandlePlayerDriving(ply, t) then
                bFini = true
                act, seq = t.CalcIdeal, t.CalcSeqOverride
            end
        end

        if not bFini then
            local fPlat = Length2DSqr(velocity)
            local iEau

            if not bSol and not (LengthSqr(velocity) < 1000000) then -- HandlePlayerVaulting
                act = NAGE
            else
                local bSaute = false

                if bNoclip then -- HandlePlayerJumping
                    t.m_bJumping = false
                else
                    if not bSol and not t.m_bJumping then
                        iEau = WaterLevel(ply)
                        if iEau <= 0 then
                            if not t.m_fGroundTime then
                                t.m_fGroundTime = CurTime()
                            elseif CurTime() - t.m_fGroundTime > 0 and fPlat < 0.25 then
                                t.m_bJumping = true
                                t.m_bFirstJumpFrame = false
                                t.m_flJumpStartTime = 0
                            end
                        end
                    end

                    if t.m_bJumping then
                        if t.m_bFirstJumpFrame then
                            t.m_bFirstJumpFrame = false
                            ply:AnimRestartMainSequence()
                        end

                        iEau = iEau or WaterLevel(ply)
                        if iEau >= 2 or (CurTime() - t.m_flJumpStartTime > 0.2 and bSol) then
                            t.m_bJumping = false
                            t.m_fGroundTime = nil
                            ply:AnimRestartMainSequence()
                        else
                            bSaute = true
                            act = SAUT
                        end
                    end
                end

                if not bSaute then
                    if not bSol and (iEau or WaterLevel(ply)) >= 2 then -- HandlePlayerSwimming
                        t.m_bInSwim = true
                        act = NAGE
                    else
                        t.m_bInSwim = false
                        if IsFlagSet(ply, FL_ACCROUPI) then -- HandlePlayerDucking
                            act = fPlat > 0.25 and ACCROUPI_MARCHE or ACCROUPI
                        elseif fPlat > 22500 then
                            act = COURSE
                        elseif fPlat > 0.25 then
                            act = MARCHE
                        end
                    end
                end
            end

            t.CalcIdeal = act
        end

        t.m_bWasOnGround = bSol
        t.m_bWasNoclipping = bNoclip and not bVehicule

        if bWos then
            local wep = GetActiveWeapon(ply)
            if wep and EIsValid(wep) then
                local tPrise = AE.TranslateHoldType[GetHoldType(wep)]
                if tPrise then
                    local tData = tPrise:GetActData(act)
                    if act == COURSE and ply:KeyDown(IN_SPEED) then
                        tData = tPrise:GetActData(ACT_MP_SPRINT) or tData
                    end
                    if tData then seq = ply:LookupSequence(tData.Sequence) end
                end
            end

            if act ~= t.LastAct then ply:SetCycle(0) end
            t.LastAct = act
        end

        return act, seq
    end
end

-- Version rapide de fn (la GM:CalcMainActivity en place), ou nil si le code n'est pas celui
-- etudie. 2e valeur : pourquoi, pour l'etat affiche dans la console.
function C.CalculRapide(GM, fn)
    local fBase, bWos = fn, false
    if empreinte(fn) == EMPREINTE_WOS then
        if prone then return nil, "module prone present" end
        if not (wOS and wOS.AnimExtension and istable(wOS.AnimExtension.TranslateHoldType)) then return nil, "wOS introuvable" end
        fBase, bWos = upvalue(fn, "_CalcMainActivity"), true
    end
    if empreinte(fBase) ~= EMPREINTE_BASE then return nil, "GM:CalcMainActivity different" end
    for sNom, sEmpreinte in pairs(EMPREINTES) do
        if empreinte(GM[sNom]) ~= sEmpreinte then return nil, "GM:" .. sNom .. " different" end
    end
    return fabriquer(bWos)
end

