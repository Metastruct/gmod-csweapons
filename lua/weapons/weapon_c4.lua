AddCSLuaFile()
DEFINE_BASECLASS( "weapon_csbase" )

SWEP.ProjectileClass = "planted_c4"
SWEP.IconCharacter = "I"

CSParseWeaponInfo( SWEP , [[WeaponData
{
	"MaxPlayerSpeed"		"250"
	"WeaponType"			"C4"
	"WeaponPrice"			"0"
	"WeaponArmorRatio"		"1.0"
	"CrosshairMinDistance"		"6"
	"CrosshairDeltaDistance"	"3"
	"Team"				"TERRORIST"
	"BuiltRightHanded" 		"0"
	"PlayerAnimationExtension"	"c4"
	"MuzzleFlashScale"		"1"
	
	"CanEquipWithShield"		"1"
	"AllowFlipping" 		"0"
	
	// Weapon characteristics:
	"Penetration"			"1"
	"Damage"			"50"
	"Range"				"4096"
	"RangeModifier"			"0.99"
	"Bullets"			"1"
		
	// Weapon data is loaded by both the Game and Client DLLs.
	"printname"			"#Cstrike_WPNHUD_C4"
	"viewmodel"			"models/weapons/v_c4.mdl"
	"playermodel"			"models/weapons/w_c4.mdl"
	"shieldviewmodel"		"models/weapons/v_c4.mdl"
	"anim_prefix"			"anim"
	"bucket"			"4"
	"bucket_position"		"0"

	"clip_size"			"30"
	
	"primary_ammo"			"None"
	"secondary_ammo"		"None"

	"weight"			"0"
	"item_flags"			"0"

	// Sounds for the weapon. There is a max of 16 sounds per category (i.e. max 16 "single_shot" sounds)
	SoundData
	{
	}

	// Weapon Sprite data is loaded by the Client DLL.
	TextureData
	{
		"weapon"
		{
				"font"		"CSweaponsSmall"
				"character"	"\"
		}
		"weapon_s"
		{	
				"font"		"CSweapons"
				"character"	"\"
		}
		"ammo"
		{
				"file"		"sprites/640hud1"
				"x"		"182"
				"y"		"24"
				"width"		"26"
				"height"		"24"
		}
		"crosshair"
		{
				"file"		"sprites/crosshairs"
				"x"			"0"
				"y"			"48"
				"width"		"24"
				"height"	"24"
		}
		"autoaim"
		{
				"file"		"sprites/crosshairs"
				"x"			"0"
				"y"			"48"
				"width"		"24"
				"height"	"24"
		}
	}
	ModelBounds
	{
		Viewmodel
		{
			Mins	"-4 -8 -17"
			Maxs	"20 13 1"
		}
		World
		{
			Mins	"-3 0 -4"
			Maxs	"7 12 4"
		}
	}
}]] )

-- the bomb itself is the only ammo there is
SWEP.Primary.ClipSize = -1
SWEP.Primary.Ammo = "none"
SWEP.DrawAmmo = false

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4

SWEP.ArmTime = 3

function SWEP:Initialize()
	BaseClass.Initialize( self )
	self:SetHoldType( "slam" )
	self:SetWeaponID( CS_WEAPON_C4 )
end

function SWEP:SetupDataTables()
	BaseClass.SetupDataTables( self )

	self:NetworkVar( "Bool" , 4 , "StartedArming" )
	self:NetworkVar( "Float" , 5 , "ArmedTime" )
end

function SWEP:Deploy()
	self:SetStartedArming( false )

	return BaseClass.Deploy( self )
end

function SWEP:Holster()
	self:SetStartedArming( false )

	return BaseClass.Holster( self )
end

-- there are no bombsites, any ground will do
function SWEP:FindPlantSpot()
	local pPlayer = self:GetOwner()
	if not pPlayer:OnGround() then return end

	local vecSrc = pPlayer:GetPos()
	local tr = util.TraceLine {
		start = vecSrc + Vector( 0 , 0 , 8 ),
		endpos = vecSrc - Vector( 0 , 0 , 32 ),
		mask = MASK_SOLID,
		filter = pPlayer
	}

	if not tr.Hit or tr.StartSolid or tr.Entity:IsPlayer() or tr.Entity:IsNPC() then return end

	return tr
end

function SWEP:PrimaryAttack()
	if self:GetStartedArming() or self:GetNextPrimaryAttack() > CurTime() or not self:FindPlantSpot() then
		return
	end

	if hook.Run( "CSSCanPlantC4" , self:GetOwner() , self ) == false then
		self:SetNextPrimaryAttack( CurTime() + 1 )
		return
	end

	self:SetStartedArming( true )
	self:SetArmedTime( CurTime() + self.ArmTime )
	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	self:SetNextIdle( CurTime() + self.ArmTime )
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:Think()
	if not self:GetStartedArming() then
		BaseClass.Think( self )
		return
	end

	local tr = self:FindPlantSpot()

	if not tr or not self:GetOwner():GetCurrentCommand():KeyDown( IN_ATTACK ) then
		self:SetStartedArming( false )
		self:SetNextPrimaryAttack( CurTime() + 1 )
		self:SendWeaponAnim( ACT_VM_DRAW )
		self:SetNextIdle( CurTime() + 1 )
	elseif self:GetArmedTime() <= CurTime() and SERVER then
		self:Plant( tr )
	end
end

-- planting roots the player in place
function SWEP:GetSpeedRatio()
	return self:GetStartedArming() and 0.005 or BaseClass.GetSpeedRatio( self )
end

if SERVER then

	function SWEP:Plant( tr )
		local pPlayer = self:GetOwner()

		self:SetStartedArming( false )

		local pBomb = ents.Create( self.ProjectileClass )
		if not IsValid( pBomb ) then return end

		-- lay it flat on slopes, facing away from the player
		local vecRight = Angle( 0 , pPlayer:EyeAngles().y , 0 ):Forward():Cross( tr.HitNormal )

		pBomb:SetPos( tr.HitPos )
		pBomb:SetAngles( tr.HitNormal:Cross( vecRight ):AngleEx( tr.HitNormal ) )
		pBomb:SetThrower( pPlayer )
		pBomb:Spawn()

		-- stay on the props and elevators it's planted on
		if IsValid( tr.Entity ) then
			pBomb:AttachTo( tr.Entity )
		end

		pPlayer:EmitSound( "c4.plant" )	-- the beeps would cut it off on the bomb

		pPlayer:StripWeapon( self:GetClass() )
	end

	function SWEP:OnDrop()
		BaseClass.OnDrop( self )
		self:SetStartedArming( false )
	end

else

	function SWEP:DrawHUD()
		if self:GetStartedArming() then
			CSDrawProgressBar( 1 - ( self:GetArmedTime() - CurTime() ) / self.ArmTime )
		end
	end

end
