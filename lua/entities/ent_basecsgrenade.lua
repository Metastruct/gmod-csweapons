AddCSLuaFile()
DEFINE_BASECLASS( "base_entity" )

ENT.DoNotDuplicate = true

-- CS:S runs at sv_gravity 800, gmod defaults to 600. Scale it so throws travel the same distance,
-- while servers that changed their gravity still see it affect grenades.
local CSS_GRAVITY = 800
local GMOD_GRAVITY = 600

local GRENADE_REST_SPEED = 30

function ENT:Initialize()
	if CLIENT then return end
	self:SetSolidFlags( FSOLID_NOT_STANDABLE )
	self:SetMoveType( MOVETYPE_FLYGRAVITY )
	self:SetMoveCollide( MOVECOLLIDE_FLY_CUSTOM )	-- see ENT:ResolveCustomFlyCollision
	self:SetSolid( SOLID_BBOX )
	self:SetCollisionBounds( Vector( -2 , -2 , -2 ) , Vector( 2 , 2 , 2 ) )
	self:AddFlags( FL_GRENADE )
	self:SetSpawnTime( CurTime() )
	self:SetGrenadeGravity( 0.4 )
	self:SetFriction( 0.2 )
	self:SetElasticity( 0.45 )
	self:SetShakeRadius( 0 )
	self:SetShakeAmplitude( 0 )

	-- anything that spawns the entity without going through a weapon still gets a working grenade
	self:SetDamage( 100 )
	self:SetDamageRadius( 350 )
	self:SetDetonateTimerLength( 1.5 )
end

function ENT:SetupDataTables()
	self:NetworkVar( "Entity" , 0 , "Thrower" )

	self:NetworkVar( "Float" , 0 , "Damage" )
	self:NetworkVar( "Float" , 1 , "DamageRadius" )
	self:NetworkVar( "Float" , 2 , "DetonateTime" )	--Jvs: this is not actually networked in the original code but I'm lazy,people could hook this to do some neat stuff so get off my back
	self:NetworkVar( "Float" , 3 , "SpawnTime" )
	self:NetworkVar( "Float" , 4 , "ShakeAmplitude" )
	self:NetworkVar( "Float" , 5 , "ShakeRadius" )

	self:NetworkVar( "Vector" , 0 , "InitialVelocity" )
end

function ENT:SetGrenadeGravity( scale )
	self:SetGravity( scale * CSS_GRAVITY / GMOD_GRAVITY )
end

function ENT:SetDetonateTimerLength( timer )
	self:SetDetonateTime( CurTime() + timer )
end

function ENT:Think()
	if SERVER then
		if not self:IsInWorld() then
			self:Remove()
			return
		end

		if CurTime() > self:GetDetonateTime() then
			-- detonating normally removes the grenade, the ones that stay around ( smoke ) tell us when to think next
			local nextthink = self:Detonate()
			if nextthink then
				self:NextThink( CurTime() + nextthink )
				return true
			end
			return
		end

		--danger sound

		if self:WaterLevel() ~= 0 then
			self:SetLocalVelocity( self:GetAbsVelocity() * 0.5 )
		end

	end
	self:NextThink( CurTime() + 0.2 )
	return true
end

function ENT:Detonate()
	local vecSpot = self:GetPos() + Vector( 0 , 0 , 8 )
	local tr = util.TraceLine { start = vecSpot , endpos = vecSpot + Vector( 0 , 0 , -32 ) , mask = MASK_SHOT_HULL , filter = self }
	if tr.StartSolid then
		-- Since we blindly moved the explosion origin vertically, we may have inadvertently moved the explosion into a solid,
		-- in which case nothing is going to be harmed by the grenade's explosion because all subsequent traces will startsolid.
		-- If this is the case, we do the downward trace again from the actual origin of the grenade. (sjb) 3/8/2007  (for ep2_outland_09)
		tr = util.TraceLine { start = self:GetPos() , endpos = self:GetPos() + Vector( 0 , 0 , -32 ) , mask = MASK_SHOT_HULL , filter = self }
	end

	if self:GetShakeAmplitude() ~= 0 then
		util.ScreenShake( self:GetPos(), self:GetShakeAmplitude() , 150, 1, self:GetShakeRadius() )
	end

	self:Explode( tr , DMG_BLAST )
end

function ENT:BounceSound()

end

local function IsStandable( ent )
	if bit.band( ent:GetSolidFlags() , FSOLID_NOT_STANDABLE ) ~= 0 then return false end

	local solid = ent:GetSolid()
	return solid == SOLID_BSP or solid == SOLID_VPHYSICS or solid == SOLID_BBOX
end

local breakables = {
	func_breakable = true,
	func_breakable_surf = true,
}

-- NOTE: SetAbsVelocity doesn't recalculate the local velocity so the engine throws it away, use SetLocalVelocity

-- called by the engine because of MOVECOLLIDE_FLY_CUSTOM, returning true skips its own handling
function ENT:ResolveCustomFlyCollision( trace )
	local vecVelocity = self:GetAbsVelocity()
	local pEntity = trace.Entity

	--Assume all surfaces have the same elasticity
	local flSurfaceElasticity = 1

	--Don't bounce off of players with perfect elasticity
	if IsValid( pEntity ) and pEntity:IsPlayer() then
		flSurfaceElasticity = 0.3
	end

	-- if its breakable glass and we kill it, don't bounce.
	-- give some damage to the glass, and if it breaks, pass
	-- through it.
	if IsValid( pEntity ) and breakables[pEntity:GetClass()] then
		local info = DamageInfo()
		info:SetAttacker( self )
		info:SetInflictor( self )
		info:SetDamageForce( vecVelocity )
		info:SetDamagePosition( trace.HitPos )
		info:SetDamageType( DMG_CLUB )
		info:SetDamage( 10 )
		pEntity:DispatchTraceAttack( info , trace , vecVelocity )

		if not IsValid( pEntity ) or pEntity:Health() <= 0 then
			-- slow our flight a little bit
			self:SetLocalVelocity( vecVelocity * 0.4 )
			return true
		end
	end

	local flTotalElasticity = math.Clamp( self:GetElasticity() * flSurfaceElasticity , 0 , 0.9 )

	-- NOTE: A backoff of 2.0f is a reflection
	local normal = trace.HitNormal
	local vecAbsVelocity = ( vecVelocity - normal * ( vecVelocity:Dot( normal ) * 2 ) ) * flTotalElasticity

	-- on walls: if we get *too* slow, we'll stick without ever coming to rest because
	-- we'll get pushed down by gravity faster than we can escape from the wall.
	local bResting = vecAbsVelocity:LengthSqr() < GRENADE_REST_SPEED * GRENADE_REST_SPEED

	if bResting then
		self:SetLocalVelocity( vector_origin )
		self:SetLocalAngularVelocity( angle_zero )
	else
		self:SetLocalVelocity( vecAbsVelocity )
	end

	-- Stop if on ground.
	local bOnGround = bResting and normal.z > 0.7
	if bOnGround and pEntity and ( pEntity:IsWorld() or IsValid( pEntity ) and IsStandable( pEntity ) ) then
		self:SetGroundEntity( pEntity )
	end

	-- we were already resting on something we can't stand on ( players, other grenades, slopes ), gravity gets us here every tick
	if vecVelocity:LengthSqr() < GRENADE_REST_SPEED * GRENADE_REST_SPEED then return true end

	if bOnGround then
		--align to the ground so we're not standing on end
		local angle = normal:Angle()

		-- rotate randomly in yaw
		angle.y = math.Rand( 0 , 360 )

		-- TODO: rotate around trace.plane.normal

		self:SetAngles( angle )
	end

	self:BounceSound()

	return true
end

function ENT:Explode( tr , dmgtype )
	if CLIENT then return end

	if self:IsEFlagSet( EFL_KILLME ) then return end

	self:SetSolid( SOLID_NONE )
	if tr.Fraction ~= 1 then
		self:SetPos( tr.HitPos + tr.HitNormal * 0.6 )
	end

	local vecAbsOrigin = self:GetPos()
	local pThrower = self:GetThrower()

	-- the effect takes care of being underwater by itself
	local te = EffectData()
	te:SetOrigin( vecAbsOrigin )
	te:SetNormal( tr.Fraction ~= 1 and tr.HitNormal or vector_up )
	te:SetMagnitude( self:GetDamage() )
	te:SetRadius( self:GetDamageRadius() )
	te:SetScale( self:GetDamageRadius() * 0.03 )
	te:SetFlags( 4 )	-- TE_EXPLFLAG_NOSOUND, we play our own
	util.Effect( "Explosion", te )

	if tr.Fraction ~= 1 and not tr.HitSky then
		util.Decal( "Scorch" , tr.HitPos + tr.HitNormal , tr.HitPos - tr.HitNormal , self )
	end

	self:EmitSound( "CSS_HEGrenade.Explode" )
	self:SetNoDraw( true )
	self:SetLocalVelocity( vector_origin )

	-- leaving the force and position empty makes the engine work them out for each victim
	local info = DamageInfo()
	info:SetAttacker( IsValid( pThrower ) and pThrower or self )
	info:SetInflictor( self )
	info:SetDamage( self:GetDamage() )
	info:SetDamageType( dmgtype )
	info:SetReportedPosition( IsValid( pThrower ) and pThrower:GetPos() or vecAbsOrigin )
	util.BlastDamageInfo( info , vecAbsOrigin , self:GetDamageRadius() )

	self:Remove()
end

if CLIENT then
	function ENT:Draw()
		self:DrawModel()
	end
end
