-- oink.industries
-- lua source: addons/guthscp-106/lua/weapons/guthscp_106.lua
local guthscp = _G.guthscp
if not guthscp then
	error( "guthscp106 - fatal error! https://github.com/Guthen/guthscpbase must be installed on the server!" )
	return
end

local guthscp106 = guthscp.modules.guthscp106
local config = guthscp.configs.guthscp106

AddCSLuaFile()

SWEP.PrintName				= "SCP-106"
SWEP.Author					= "Vyrkx A.K.A. Guthen"
SWEP.Instructions = "Clic gauche : capturer. Maj + clic gauche : traînée de corrosion (60 s). Maj + clic droit : téléportation longue portée. R puis bouton central : entrer en dimension ou revenir au point d’entrée."
SWEP.Category 				= "GuthSCP"

SWEP.Spawnable 				= true
SWEP.AdminOnly 				= false

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.Weight					= 1
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= false

SWEP.Slot			   	 	= 1
SWEP.SlotPos				= 1
SWEP.DrawAmmo				= false
SWEP.DrawCrosshair			= false

SWEP.HoldType 				= "passive"

SWEP.ViewModel				= "models/weapons/v_hands.mdl"
SWEP.WorldModel				= ""

SWEP.GuthSCPLVL 		   	= 	0

function SWEP:PrimaryAttack()
	if not SERVER then return end

	--  check target is a living entity
	local ply = self:GetOwner()
	if not IsValid(ply) or not ply:Alive() or guthscp106.is_sinking(ply) or guthscp106.is_containing(ply) then return end
	if config.auto_disable_abilities and guthscp106.is_in_containment_cell(ply) then return end
    if ply:KeyDown(IN_SPEED) then
        self:SetNextPrimaryFire(CurTime() + 0.5)
        guthscp106.cast_corrosion_trail(ply)
        return
    end
    if ply:GetNWFloat("LD106TrailCastUntil", 0) > CurTime() then return end
	local target = guthscp.world.player_trace_attack(
		ply,
		config.distance_unit,
		Vector(
			config.attack_hull_size,
			config.attack_hull_size,
			config.attack_hull_size
		)
	).Entity
	if not IsValid( target ) or not guthscp.world.is_living_entity( target ) then
		self:SetNextPrimaryFire( CurTime() + 0.1 )
		return
	end
	self:SetNextPrimaryFire( CurTime() + 1.0 )

	--  depending on config, avoid attacking SCPs Teams
	if not config.dimension_can_attack_scps and guthscp.is_scp( target ) then return end
	if guthscp106.is_sinking( target ) then return end

	if guthscp106.is_in_pocket_dimension( target ) then
		--  deal different damage in pocket dimension
		if config.attack_damage_in_dimension > 0.0 then
			target:TakeDamage( config.attack_damage_in_dimension, ply, self )
		end
	else
		--  damage
		if config.attack_damage > 0.0 then
			target:TakeDamage( config.attack_damage, ply, self )
			if target:Health() <= 0 then return end
		end

		--  teleport
		guthscp106.sink_to_dimension( target )
		guthscp106.play_corrosion_sound( self )
	end
end

function SWEP:SecondaryAttack()
	if not SERVER then return end

	-- Maj + clic droit franchit une paroi ; clic droit seul garde le son.
    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:KeyDown(IN_SPEED) then
        self:SetNextSecondaryFire(CurTime() + 0.3)
        guthscp106.corridor_jump(ply)
        return
    end
	guthscp.sound.play( ply, config.sound_laugh, config.sound_hear_distance, false, config.sound_laugh_volume )

	self:SetNextSecondaryFire( CurTime() + 2.0 )
end

function SWEP:Initialize()
	self:SetHoldType( "normal" )
end

function SWEP:Deploy()
	self.GuthSCPLVL = config.keycard_level
end

local can_reload = true
function SWEP:Reload()
	if not CLIENT then
		--  fixes Reload not being called in singleplayer
		if game.SinglePlayer() then
			self:CallOnClient( "Reload" )
		end
		return
	end

	local ply = LocalPlayer()
	if guthscp106.is_sinking( ply ) then return end

	--  handle reload cooldown
	if not can_reload then return end
	can_reload = false
	timer.Simple( 0.5, function() can_reload = true end )

    -- Etat relu pendant l'affichage pour ne jamais garder une action obsolete.
    local function blocked_reason()
        if guthscp106.is_sinking(ply) then return "Traversée en cours" end
        if guthscp106.is_containing(ply) then return "Confinement en cours" end
        if config.auto_disable_abilities and guthscp106.is_in_containment_cell(ply) then return "Capacités neutralisées" end
    end

    -- Construit une carte d'ancrage et son etat dynamique (string, string -> table).
    local function anchor_option(name, slot)
        return {
            overline = "ANCRAGE " .. name,
            symbol = name,
            describe = function()
                local hole = guthscp106.get_sinkhole(ply, slot)
                local exists = IsValid(hole) and not hole:IsQueueRemoved()
                local inside = guthscp106.is_in_pocket_dimension(ply)
                local blocked = blocked_reason()
                return {
                    label = "Portail " .. name,
                    state = blocked or (exists and "Ancrage actif" or "Aucun ancrage"),
                    description = inside and (exists and "Ouvrir un passage vers\ncet ancrage." or "Placez cet ancrage avant\nd'entrer dans la dimension.")
                        or (exists and "Repositionner cet ancrage\nà votre emplacement actuel." or "Créer un passage de corrosion\nà votre emplacement actuel."),
                    action = inside and "Rejoindre le portail" or (exists and "Déplacer le portail" or "Placer le portail"),
                    enabled = not blocked and (not inside or exists),
                }
            end,
            action = function() guthscp106.use_ability(guthscp106.ABILITIES["SINKHOLE_" .. name]) end,
        }
    end

    local options = {
        anchor_option("A", guthscp106.SINKHOLE_SLOTS.A),
        {
            overline = "ESPACE DIMENSIONNEL",
            primary = true,
            describe = function()
                local inside = guthscp106.is_in_pocket_dimension(ply)
                local blocked = blocked_reason()
                return {
                    label = "Dimension de poche",
                    state = blocked or (inside and "Retour disponible" or "Accès disponible"),
                    description = inside and "Revenir au point d'entrée,\nou à une place libre à proximité."
                        or "Votre position d'entrée\nreste mémorisée.",
                    action = inside and "Revenir au point d'entrée" or "Entrer en dimension",
                    enabled = not blocked,
                }
            end,
            action = function() guthscp106.use_ability(guthscp106.ABILITIES.ENTER_DIMENSION) end,
        },
        anchor_option("B", guthscp106.SINKHOLE_SLOTS.B),
    }

	--  show menu
	guthscp106.open_custom_menu( "Capacités de SCP-106", options, IN_RELOAD )
end

--  add to spawnmenu
if CLIENT and guthscp then
	guthscp.spawnmenu.add_weapon( SWEP, "SCPs" )
end
-- Retrait de l'arme : annule une transition au lieu de laisser le joueur immobilise.
function SWEP:OnRemove()
    if SERVER and IsValid(self:GetOwner()) then guthscp106.cancel_transition(self:GetOwner(), true) end
end

if CLIENT then
    function SWEP:DrawHUD()
        local LDUI = _G.LDUI
        if not LDUI then return end
        local owner = self:GetOwner()
        if not IsValid(owner) then return end
        local remaining = math.max(0, owner:GetNWFloat("LD106CorridorReady", 0) - CurTime())
        local text = remaining > 0 and ("Téléportation disponible dans " .. math.ceil(remaining) .. " s") or "Maj + clic droit · Téléportation longue portée"
        if guthscp106.is_in_pocket_dimension(owner) then text = "R puis bouton central · Revenir au point d’entrée" end
        draw.SimpleText(text, "LD.Body", ScrW() / 2, ScrH() * 0.88, LDUI.C.text, TEXT_ALIGN_CENTER)
        local trailRemaining = math.max(0, owner:GetNWFloat("LD106TrailReady", 0) - CurTime())
        local trailText = "Maj + clic gauche · Traînée de corrosion"
        if trailRemaining > 0 then
            trailText = trailText .. " · " .. math.ceil(trailRemaining) .. " s"
        elseif guthscp106.is_in_pocket_dimension(owner) then
            trailText = trailText .. " · Indisponible en dimension"
        else
            trailText = trailText .. " · Prête"
        end
        draw.SimpleText(trailText, "LD.Body", ScrW() / 2, ScrH() * 0.88 + LDUI.S(24), LDUI.C.text, TEXT_ALIGN_CENTER)
    end
end

