-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/cl_combat_slots.lua
-- Une seule ecriture en vol. Les deplacements restent immediats a l'ecran.
if SERVER then return end
ARK_COMBAT.SlotEdits = {}
local S = ARK_COMBAT.SlotEdits
local wanted, sent, confirmed, owner, ready, deadline
local nextSend = 0
-- 12 slots de combat + les 2 slots medicaux (sh_combat_slots_medicaux.lua)
local MED = ARK_SLOTS_MEDICAUX
local MAX = MED.MAX
-- Seconde barre (7-12) coupee par defaut : ark_barre2 (sh_combat_barre2.lua).
local BARRE2 = ARK_BARRE2
local function Copy(t)
    local c = {}
    for i = 1, MAX do if t and t[i] then c[i] = t[i] end end
    return c
end
local function Same(a, b)
    for i = 1, MAX do if (a or {})[i] ~= (b or {})[i] then return false end end
    return true
end
local function Context()
    local p = LocalPlayer()
    return IsValid(p) and p:GetNWInt("CharacterId", 0) or 0
end
function S.Reset()
    owner, wanted, sent, confirmed, ready, deadline = Context(), nil, nil, {}, false, nil
    ARK_COMBAT.EquippedJutsus = {}
end
function S.Ready() return ready and owner == Context() and owner > 0 end
function S.Pending() return wanted ~= nil or sent ~= nil end
function S.Receive(slots)
    if owner ~= Context() then S.Reset() end
    confirmed, ready = Copy(slots), Context() > 0
    if sent then
        -- Une reponse refusee ne doit pas provoquer une boucle de renvoi.
        if not Same(sent, slots) then wanted = nil end
        sent, deadline = nil, nil
    end
    if wanted and Same(wanted, confirmed) then wanted = nil end
    ARK_COMBAT.EquippedJutsus = Copy(wanted or confirmed)
end
function S.Put(slot, key, from)
    if not S.Ready() or slot < 1 or slot > MAX or slot ~= math.floor(slot) then return false end
    -- Seconde barre coupee : le serveur refuserait toute la barre.
    if BARRE2.Coupe(slot) or (from and BARRE2.Coupe(from)) then return false end
    local learned = ARK_COMBAT.MenuData.Learned()
    if key and (not isstring(key) or not key:match("^[%w_]+$") or #key > 64
        or (tonumber(learned[key]) or 0) <= 0) then return false end
    local t = Copy(ARK_COMBAT.EquippedJutsus)
    if from and (from < 1 or from > MAX or t[from] ~= key) then return false end
    if from == slot then return false end
    if from then t[from] = t[slot] end
    if key then
        for i = 1, MAX do if i ~= slot and i ~= from and t[i] == key then t[i] = nil end end
    end
    t[slot] = key
    -- Le serveur refuserait toute la barre : technique de combat dans un slot
    -- medical, ou l'inverse (y compris par l'echange de deux slots).
    if not MED.Accepte(slot, t[slot]) or (from and not MED.Accepte(from, t[from])) then return false end
    if Same(t, ARK_COMBAT.EquippedJutsus) then return false end
    wanted = t
    ARK_COMBAT.EquippedJutsus = Copy(t)
    return true
end
function S.Tick()
    if owner ~= Context() then S.Reset() return end
    if sent and RealTime() > deadline then
        sent, wanted, deadline = nil, nil, nil
        ARK_COMBAT.EquippedJutsus = Copy(confirmed)
        ready = false
        net.Start("ArkCombat_RequestSlots") net.SendToServer()
        hook.Run("ArkCombat_SaveFailed")
        return
    end
    if not wanted or sent or not S.Ready() or RealTime() < nextSend then return end
    -- 40 messages/minute et 0,5 s d'ecart cote serveur : 1,6 s garde la marge.
    -- Le premier changement apres un temps calme part tout de suite. La
    -- selection et le lancer joignent de toute facon la technique vue dans le
    -- slot : ce delai ne decide plus de la technique qui part.
    nextSend = RealTime() + 1.6
    sent, wanted = Copy(wanted), nil
    -- Seconde barre coupee entre-temps : ses slots ne partent pas (refus de toute la barre sinon).
    for i = BARRE2.PREMIER, BARRE2.DERNIER do
        if BARRE2.Coupe(i) then sent[i] = nil end
    end
    deadline = RealTime() + 10
    net.Start("ArkCombat_UpdateSlots") net.WriteTable(sent) net.SendToServer()
end
S.Reset()
hook.Add("Think", "ArkCombat_EnregistrerBarre", S.Tick)

