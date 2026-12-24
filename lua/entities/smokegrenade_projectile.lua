AddCSLuaFile()

DEFINE_BASECLASS( "ent_basecsgrenade" )

ENT.PrintName = "Smoke Grenade"

local SMOKE_LIFETIME = 23	-- env_particlesmokegrenade fades out between 17 and 22 seconds
local SHELL_FADE_DELAY = 5
local SHELL_FADE_TIME = 4
local MAX_ROLL_TIME = 10	-- go off anyway if something keeps the grenade moving

function ENT:Initialize()
	if SERVER then
		self:SetModel( "models/weapons/w_eq_smokegrenade_thrown.mdl" )
	end
	BaseClass.Initialize( self )	--Jvs: garry's setmodel crap also sets the collision bounds, so I have to do this here last

	if SERVER then
		-- heavier and less slippery than the other grenades
		self:SetGrenadeGravity( 0.55 )
		self:SetFriction( 0.7 )
	end
end

-- keeps getting called until the shell is gone, returns when to do so next
function ENT:Detonate()
	if not self.SmokeTime then
		-- wait until we've come to rest
		if self:GetAbsVelocity():Length() > 0.1 and CurTime() < self:GetDetonateTime() + MAX_ROLL_TIME then
			return 0.2
		end

		self:CreateSmoke()
		self.SmokeTime = CurTime()
		return SHELL_FADE_DELAY
	end

	local alpha = 255 * ( 1 - ( CurTime() - self.SmokeTime - SHELL_FADE_DELAY ) / SHELL_FADE_TIME )
	if alpha <= 0 then
		self:Remove()
		return
	end

	self:SetRenderMode( RENDERMODE_TRANSCOLOR )
	self:SetColor( Color( 255 , 255 , 255 , math.min( alpha , 255 ) ) )
	return 0.05
end

function ENT:CreateSmoke()
	-- the same engine entity CS:S uses, it also fogs the screen of players inside of the smoke
	local smoke = ents.Create( "env_particlesmokegrenade" )
	if IsValid( smoke ) then
		smoke:SetPos( self:GetPos() )
		smoke:Spawn()
		smoke:SetSaveValue( "m_CurrentStage" , 1 )	-- fill the volume right away
		SafeRemoveEntityDelayed( smoke , SMOKE_LIFETIME )
	end

	self:EmitSound( "CSS_SmokeGrenade.Explode" )
end

function ENT:BounceSound()
	self:EmitSound( "CSS_SmokeGrenade.Bounce" )
end
