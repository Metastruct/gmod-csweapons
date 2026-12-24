CS_WEAPON_P228 =			1
CS_WEAPON_GLOCK =			2
CS_WEAPON_SCOUT =			3
CS_WEAPON_HEGRENADE =		4
CS_WEAPON_XM1014 =			5
CS_WEAPON_C4 =				6
CS_WEAPON_MAC10 =			7
CS_WEAPON_AUG =				8
CS_WEAPON_SMOKEGRENADE =	9
CS_WEAPON_ELITE =			10
CS_WEAPON_FIVESEVEN =		11
CS_WEAPON_UMP45 =			12
CS_WEAPON_SG550 =			13
CS_WEAPON_GALIL =			14
CS_WEAPON_FAMAS =			15
CS_WEAPON_USP =				16
CS_WEAPON_AWP =				17
CS_WEAPON_MP5NAVY =			18
CS_WEAPON_M249 =			19
CS_WEAPON_M3 =				20
CS_WEAPON_M4A1 =			21
CS_WEAPON_TMP =				22
CS_WEAPON_G3SG1 =			23
CS_WEAPON_FLASHBANG =		24
CS_WEAPON_DEAGLE =			25
CS_WEAPON_SG552 =			26
CS_WEAPON_AK47 =			27
CS_WEAPON_KNIFE =			28
CS_WEAPON_P90 =				29

CS_WEAPONTYPE_KNIFE = 			0
CS_WEAPONTYPE_PISTOL = 			1
CS_WEAPONTYPE_SUBMACHINEGUN = 	2
CS_WEAPONTYPE_RIFLE = 			3
CS_WEAPONTYPE_SHOTGUN = 		4
CS_WEAPONTYPE_SNIPER_RIFLE = 	5
CS_WEAPONTYPE_MACHINEGUN = 		6
CS_WEAPONTYPE_C4 = 				7
CS_WEAPONTYPE_GRENADE = 		8
CS_WEAPONTYPE_UNKNOWN = 		9

CS_50AE = 		"BULLET_PLAYER_50AE"
CS_762MM = 		"BULLET_PLAYER_762MM"
CS_556MM = 		"BULLET_PLAYER_556MM"
CS_556MM_BOX = 	"BULLET_PLAYER_556MM_BOX"
CS_338MAG = 	"BULLET_PLAYER_338MAG"
CS_9MM = 		"BULLET_PLAYER_9MM"
CS_BUCKSHOT = 	"BULLET_PLAYER_BUCKSHOT"
CS_45ACP = 		"BULLET_PLAYER_45ACP"
CS_357SIG = 	"BULLET_PLAYER_357SIG"
CS_57MM = 		"BULLET_PLAYER_57MM"

CS_MAX_50AE = 		35
CS_MAX_762MM = 		90
CS_MAX_556MM = 		90
CS_MAX_556M_BOX = 	200
CS_MAX_338MAG = 	30
CS_MAX_9MM = 		120
CS_MAX_BUCKSHOT = 	32
CS_MAX_45ACP = 		100
CS_MAX_356SIG = 	52
CS_MAX_57MM = 		100

CS_HEGRENADE = 		"AMMO_TYPE_HEGRENADE"
CS_FLASHBANG = 		"AMMO_TYPE_FLASHBANG"
CS_SMOKEGRENADE = 	"AMMO_TYPE_SMOKEGRENADE"

game.AddAmmoType {
	name = CS_50AE,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2400,
	minsplash = 10,
	maxsplash = 14
}

game.AddAmmoType {
	name = CS_762MM,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2400,
	minsplash = 10,
	maxsplash = 14
}

game.AddAmmoType {
	name = CS_556MM,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2400,
	minsplash = 10,
	maxsplash = 14
}

game.AddAmmoType {
	name = CS_556MM_BOX,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2400,
	minsplash = 10,
	maxsplash = 14
}

game.AddAmmoType {
	name = CS_338MAG,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2800,
	minsplash = 12,
	maxsplash = 16
}

game.AddAmmoType {
	name = CS_9MM,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2000,
	minsplash = 5,
	maxsplash = 10
}

game.AddAmmoType {
	name = CS_BUCKSHOT,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 600,
	minsplash = 3,
	maxsplash = 6
}

game.AddAmmoType {
	name = CS_45ACP,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2100,
	minsplash = 6,
	maxsplash = 10
}

game.AddAmmoType {
	name = CS_357SIG,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2000,
	minsplash = 4,
	maxsplash = 8
}

game.AddAmmoType {
	name = CS_57MM,
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE,
	plydmg = 0,
	npcdmg = 0,
	force = 2000,
	minsplash = 4,
	maxsplash = 8
}

game.AddAmmoType {
	name = CS_HEGRENADE,
	dmgtype = DMG_BLAST,
	tracer = TRACER_NONE,
	plydmg = 0,
	npcdmg = 0,
	force = 0,
	minsplash = 0,
	maxsplash = 0
}

game.AddAmmoType {
	name = CS_FLASHBANG,
	dmgtype = DMG_BLAST,
	tracer = TRACER_NONE,
	plydmg = 0,
	npcdmg = 0,
	force = 0,
	minsplash = 0,
	maxsplash = 0
}

game.AddAmmoType {
	name = CS_SMOKEGRENADE,
	dmgtype = DMG_BLAST,
	tracer = TRACER_NONE,
	plydmg = 0,
	npcdmg = 0,
	force = 0,
	minsplash = 0,
	maxsplash = 0
}

-- The CS:S grenade sounds under our own names, other addons ( and garry's mod itself ) replace the original ones.
-- Values are from the CS:S scripts/game_sounds_weapons.txt
local function AddGrenadeSound( name , channel , level , pitch , snd )
	sound.Add {
		name = "CSS_" .. name,
		channel = channel,
		volume = 1,
		level = level,
		pitch = pitch,
		sound = snd
	}
end

AddGrenadeSound( "Flashbang.Explode" , CHAN_VOICE , 85 , { 70 , 130 } , { "^weapons/flashbang/flashbang_explode1.wav" , "^weapons/flashbang/flashbang_explode2.wav" } )
AddGrenadeSound( "Flashbang.Bounce" , CHAN_VOICE , 75 , 100 , "weapons/flashbang/grenade_hit1.wav" )
AddGrenadeSound( "HEGrenade.Explode" , CHAN_WEAPON , 100 , { 80 , 120 } , { "^weapons/hegrenade/explode3.wav" , "^weapons/hegrenade/explode4.wav" , "^weapons/hegrenade/explode5.wav" } )
AddGrenadeSound( "HEGrenade.Bounce" , CHAN_VOICE , 75 , 100 , "weapons/hegrenade/he_bounce-1.wav" )
AddGrenadeSound( "SmokeGrenade.Explode" , CHAN_STATIC , 85 , 100 , "^weapons/smokegrenade/sg_explode.wav" )
AddGrenadeSound( "SmokeGrenade.Bounce" , CHAN_VOICE , 75 , 100 , "weapons/smokegrenade/grenade_hit1.wav" )
AddGrenadeSound( "Event.BombDefused" , CHAN_STATIC , 140 , 100 , "radio/bombdef.wav" )

--[[
	load the keyvalues from a string and parses it

	NOTE:	this function should be called right after AddCSLuaFile() on the SWEP object
			see ak47
]]

local wepinfo_meta = {
	MaxPlayerSpeed = 1,
	WeaponPrice = -1,

	WeaponArmorRatio = 1,
	CrosshairMinDistance = 4,
	CrosshairDeltaDistance = 3,
	CanEquipWithShield = false,
	MuzzleFlashScale = 1,
	MuzzleFlashStyle = "CS_MUZZLEFLASH_NORM",

	Penetration = 1,
	Damage = 42,
	Range = 8192,
	RangeModifier = 0.98,
	Bullets = 1,
	CycleTime = 0.15,
	AccuracyQuadratic = 0,
	AccuracyDivisor = -1,
	AccuracyOffset = 0,
	MaxInaccuracy = 0,

	TimeToIdle = 2,
	IdleInterval = 20,

	TEAM = "ANY",

	shieldviewmodel = "",
	PlayerAnimationExtension = "m4",
	BotAudibleRange = 2000,
	WeaponType = 0
}

wepinfo_meta.__index = wepinfo_meta

if CLIENT then
	CS_KILLICON_FONT = "CSTypeDeath"

	surface.CreateFont( CS_KILLICON_FONT ,
	{
		font		= "csd",
		size		= ScreenScale( 14 ),
		antialias	= true,
		weight		= 300
	})

	-- the same icons for the weapon selection
	surface.CreateFont( "CSSelectionIcon" ,
	{
		font		= "csd",
		size		= ScreenScale( 45 ),
		antialias	= true,
		weight		= 300
	})

	-- for planting and defusing the bomb
	function CSDrawProgressBar( flFraction )
		local w , h = ScreenScale( 120 ) , ScreenScale( 6 )
		local x , y = ( ScrW() - w ) / 2 , ScrH() * 0.65

		surface.SetDrawColor( 0 , 0 , 0 , 150 )
		surface.DrawRect( x , y , w , h )
		surface.SetDrawColor( 255 , 210 , 0 , 255 )
		surface.DrawOutlinedRect( x , y , w , h )
		surface.DrawRect( x + 2 , y + 2 , ( w - 4 ) * math.Clamp( flFraction , 0 , 1 ) , h - 4 )
	end

end

-- how much spare ammo the guns come with, as much as you can carry in CS:S
local spareammo = {
	[CS_50AE] = CS_MAX_50AE,
	[CS_762MM] = CS_MAX_762MM,
	[CS_556MM] = CS_MAX_556MM,
	[CS_556MM_BOX] = CS_MAX_556M_BOX,
	[CS_338MAG] = CS_MAX_338MAG,
	[CS_9MM] = CS_MAX_9MM,
	[CS_BUCKSHOT] = CS_MAX_BUCKSHOT,
	[CS_45ACP] = CS_MAX_45ACP,
	[CS_357SIG] = CS_MAX_356SIG,
	[CS_57MM] = CS_MAX_57MM,
}

function CSParseWeaponInfo( self,  str )
	local class = self.Folder:Replace( ".lua" , "" )
	class = class:Replace( "weapons/" , "" )

	local wepinfotab = util.KeyValuesToTable( str, nil , true )

	--Jvs: should never happen, but you never know with garry's baseclass stuff

	if not wepinfotab then
		wepinfotab = {}
	end

	setmetatable( wepinfotab, wepinfo_meta )

	self._WeaponInfo = wepinfotab
	self.PrintName = self._WeaponInfo.printname

	self.DrawWeaponInfoBox = false
	self.BounceWeaponIcon = false

	self.Category = "Counter Strike: Source"

	self.CSMuzzleFlashes = true

	if self._WeaponInfo.MuzzleFlashStyle == "CS_MUZZLEFLASH_X" then
		self.CSMuzzleX = true
	end

	self.Primary.Automatic = tobool( tonumber( self._WeaponInfo.FullAuto ) )
	self.Primary.ClipSize = self._WeaponInfo.clip_size
	self.Primary.Ammo = self._WeaponInfo.primary_ammo
	if spareammo[self.Primary.Ammo] then
		self.Primary.DefaultClip = self.Primary.ClipSize + spareammo[self.Primary.Ammo]
	else
		-- grenades without ammo get stripped as soon as they're deployed
		self.Primary.DefaultClip = self._WeaponInfo.WeaponType == "Grenade" and self._WeaponInfo.default_clip or 0
	end

	self.Secondary.Automatic = false
	self.Secondary.ClipSize = -1
	self.Secondary.DefaultClip = 0
	self.Secondary.Ammo = -1


	--Jvs: if this viewmodel can't be converted into the corresponding c_ model, apply viewmodel flip as usual
	local convertedvm = self._WeaponInfo.viewmodel:Replace( "/v_" , "/cstrike/c_" )

	if file.Exists( convertedvm , "GAME" ) then
		self.ViewModel = convertedvm
	else
		self.ViewModelFlip = self._WeaponInfo.BuiltRightHanded == 0
	end

	-- what it takes to have it on the right, see SWEP:UpdateHandedness
	self.ViewModelFlipRight = self.ViewModelFlip or false

	self.WorldModel = self._WeaponInfo.playermodel
	self.ViewModelFOV = 60
	self.Weight = self._WeaponInfo.weight

	local weptype = self._WeaponInfo.WeaponType
	if weptype ~= "Grenade" and weptype ~= "C4" and weptype ~= "Knife" then
		list.Set( "NPCUsableWeapons" , class , { class = class , title = self.PrintName , category = self.Category } )
	end

	self.m_WeaponDeploySpeed = 1
	if CLIENT then
		if self._WeaponInfo.TextureData then
			-- the weapon character is for another font, it only matches ours in lowercase for some of the weapons
			local character = self.IconCharacter or self._WeaponInfo.TextureData.weapon.character:lower()
			local projectile = self.ProjectileClass

			local function AddKillIcon()
				-- the characters only take up the top of their line, without the scale they'd end up above the names
				killicon.AddFont( class , CS_KILLICON_FONT , character , Color( 255, 80, 0, 255 ) , 0.4 )
				if projectile then
					killicon.AddAlias( projectile , class )
				end
			end

			AddKillIcon()

			-- other addons with CS:S weapons like to use our class names for their icons
			hook.Add( "Initialize" , "CSS - Killicon " .. class , AddKillIcon )
		end
	end
end

hook.Add( "SetupMove" , "CSS - Speed Modify" , function( ply , mv , cmd )
	local weapon = ply:GetActiveWeapon()

	if IsValid( weapon ) and weapon.CSSWeapon then
		mv:SetMaxClientSpeed( mv:GetMaxClientSpeed() * weapon:GetSpeedRatio() )
	end
end)

if CLIENT then

	list.Set( "ContentCategoryIcons" , "Counter Strike: Source" , "games/16/cstrike.png" )

	local function f(t,u)
		language.Add('Cstrike_WPNHUD_'..t,u or t)
	end

	f("AK47","AK-47")
	f("Aug","AUG")
	f"AWP"
	f("DesertEagle","Desert Eagle")
	f"Elites"
	f("Famas","FAMAS")
	f"FiveSeven"
	f"Flashbang"
	f"G3SG1"
	f"Galil"
	f("Glock18","Glock 18")
	f("HE_Grenade","HE Grenade")
	f"Knife"
	f"M249"
	f("m3","M3")
	f"M4A1"
	f"MAC10"
	f"MP5"
	f"P228"
	f"P90"
	f"Scout"
	f"SG550"
	f"SG552"
	f("Smoke_Grenade","Smoke grenade")
	f("Tmp","TMP")
	f"UMP45"
	f"USP45"
	f("xm1014","XM1014")
	f"C4"

	-- Ammos
	for str,trans in next,{
	["50AE"] = "50 ae",
	["762MM"] = "762 mm",
	["556MM"] = "556 mm",
	["556MM_BOX"] ="556mm Box", 
	["338MAG"] = "338 Mag",
	["9MM"] = "9 mm",
	["BUCKSHOT"] = "Buckshot",
	["45ACP"] = "45 acp",
	["357SIG"] = "357 sig",
	["57MM"] = 	"57 mm",
	}
	do
		language.Add("BULLET_PLAYER_"..str..'_ammo',trans)
	end

	language.Add( CS_HEGRENADE .. "_ammo" , "HE Grenades" )
	language.Add( CS_FLASHBANG .. "_ammo" , "Flashbangs" )
	language.Add( CS_SMOKEGRENADE .. "_ammo" , "Smoke Grenades" )

	language.Add("Cstrike_TitlesTXT_Switch_To_BurstFire", "Switched to burst-fire mode")
	language.Add("Cstrike_TitlesTXT_Switch_To_FullAuto", "Switched to automatic")
	language.Add("Cstrike_TitlesTXT_Switch_To_SemiAuto", "Switched to semi-automatic")

	-- these used to have icons of their own, people still have them in their saved spawnlists
	spawnmenu.AddContentType( "cssweapon" , function( container , obj )
		return spawnmenu.CreateContentIcon( "weapon" , container , obj )
	end )

end

if SERVER then

	-- clients can't change the server's convars by themselves
	concommand.Add( "css_set_c4timer" , function( ply , _ , args )
		if IsValid( ply ) and not ply:IsAdmin() then return end

		local time = tonumber( args[1] )
		if not time then return end

		RunConsoleCommand( "css_c4timer" , tostring( math.Clamp( math.Round( time ) , 10 , 90 ) ) )
	end , nil , "Set how many seconds a planted C4 takes to explode, admins only" )

else

	local defaults = {
		cl_cs_righthand = "1",
		cl_cs_dynamiccrosshair = "1",
		cl_cs_scalecrosshair = "1",
		cl_cs_crosshairscale = "0",
		cl_cs_crosshaircolor = "0",
		cl_cs_crosshairusealpha = "0",
		cl_cs_crosshairalpha = "200",
	}

	local function ClientSettings( panel )
		panel:ToolPresets( "cssweapons" , defaults )

		panel:CheckBox( "Hold weapons in the right hand" , "cl_cs_righthand" )

		local color = panel:ComboBox( "Crosshair color" , "cl_cs_crosshaircolor" )
		color:SetSortItems( false )
		for i , name in ipairs { "Green" , "Red" , "Blue" , "Yellow" , "Cyan" } do
			color:AddChoice( name , i - 1 )
		end

		panel:CheckBox( "Crosshair reacts to moving, jumping and crouching" , "cl_cs_dynamiccrosshair" )
		panel:CheckBox( "Scale the crosshair with the resolution" , "cl_cs_scalecrosshair" )

		-- it's the screen height the crosshair is made for
		local size = panel:ComboBox( "Crosshair size" , "cl_cs_crosshairscale" )
		size:SetSortItems( false )
		size:AddChoice( "Automatic" , 0 )
		size:AddChoice( "Small" , 1200 )
		size:AddChoice( "Medium" , 768 )
		size:AddChoice( "Large" , 600 )
		panel:ControlHelp( "Only used when scaling with the resolution" )

		panel:CheckBox( "Custom crosshair opacity" , "cl_cs_crosshairusealpha" )
		panel:NumSlider( "Opacity" , "cl_cs_crosshairalpha" , 0 , 255 , 0 )

		local reset = panel:Button( "Reset to default" )
		function reset:DoClick()
			for name , value in pairs( defaults ) do
				RunConsoleCommand( name , value )
			end
		end
	end

	local function ServerSettings( panel )
		panel:Help( "Only admins can change these." )

		local css_c4timer = GetConVar( "css_c4timer" )
		if not css_c4timer then return end

		local slider = panel:NumSlider( "C4 timer (seconds)" , nil , 10 , 90 , 0 )
		local sendtime , synctime

		function slider:OnValueChanged()
			if self.Syncing then return end

			-- wait until they're done dragging, everyone gets told about the change
			sendtime = RealTime() + 0.5
		end

		function slider:Think()
			self:SetEnabled( LocalPlayer():IsAdmin() )

			if self:IsEditing() then return end

			if sendtime then
				if RealTime() < sendtime then return end

				RunConsoleCommand( "css_set_c4timer" , tostring( math.Round( self:GetValue() ) ) )
				sendtime = nil
				-- give the server some time to tell us about it
				synctime = RealTime() + 2
			end

			if synctime and RealTime() < synctime then return end

			if math.Round( self:GetValue() ) ~= css_c4timer:GetInt() then
				self.Syncing = true
				self:SetValue( css_c4timer:GetInt() )
				self.Syncing = false
			end
		end

		local reset = panel:Button( "Reset to default" )
		function reset:DoClick()
			slider:SetValue( tonumber( css_c4timer:GetDefault() ) )
		end

		function reset:Think()
			self:SetEnabled( LocalPlayer():IsAdmin() )
		end
	end

	hook.Add( "AddToolMenuCategories" , "CSS - Settings" , function()
		spawnmenu.AddToolCategory( "Utilities" , "CSS" , "CS:S Weapons" )
	end )

	hook.Add( "PopulateToolMenu" , "CSS - Settings" , function()
		spawnmenu.AddToolMenuOption( "Utilities" , "CSS" , "css_settings" , "Client settings" , "" , "" , ClientSettings )
		spawnmenu.AddToolMenuOption( "Utilities" , "CSS" , "css_server_settings" , "Server settings" , "" , "" , ServerSettings )
	end )

end
