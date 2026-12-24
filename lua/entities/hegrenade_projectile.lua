AddCSLuaFile()

DEFINE_BASECLASS( "ent_basecsgrenade" )

ENT.PrintName = "HE Grenade"

function ENT:Initialize()
	if SERVER then
		self:SetModel( "models/weapons/w_eq_fraggrenade_thrown.mdl" )
	end
	BaseClass.Initialize( self )	--Jvs: garry's setmodel crap also sets the collision bounds, so I have to do this here last
end

-- the blast radius follows the damage, like in CS:S
function ENT:Detonate()
	self:SetDamageRadius( self:GetDamage() * 3.5 )
	return BaseClass.Detonate( self )
end

function ENT:BounceSound()
	self:EmitSound( "CSS_HEGrenade.Bounce" )
end
