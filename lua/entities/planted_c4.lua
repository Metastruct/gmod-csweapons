-- the bomb weapon_c4 leaves behind, beeps faster and faster until it blows up or somebody defuses it by holding use

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "C4"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.DamageAmount = 500
ENT.DamageRadius = 500 * 3.5
ENT.DefuseTime = 10
ENT.DefuseDistance = 80

local css_c4timer = CreateConVar( "css_c4timer" , "45" , { FCVAR_REPLICATED , FCVAR_NOTIFY } , "How many seconds a planted C4 takes to explode" , 10 , 90 )

local bombs = {}

-- a dormant bomb still has the defuser from when we last saw it
local function GetDefusedBomb( pPlayer )
	for bomb in pairs( bombs ) do
		if IsValid( bomb ) and not bomb:IsDormant() and bomb:GetDefuser() == pPlayer then
			return bomb
		end
	end
end

function ENT:SetupDataTables()
	self:NetworkVar( "Float" , 0 , "PlantTime" )
	self:NetworkVar( "Float" , 1 , "BlowTime" )
	self:NetworkVar( "Float" , 2 , "DefuseEnd" )
	self:NetworkVar( "Bool" , 0 , "Defused" )
	self:NetworkVar( "Entity" , 0 , "Thrower" )
	self:NetworkVar( "Entity" , 1 , "Defuser" )
end

function ENT:Initialize()
	bombs[self] = true

	if CLIENT then
		self:PrecacheExplosion()
		return
	end

	self:SetModel( "models/weapons/w_c4_planted.mdl" )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetSolid( SOLID_BBOX )
	self:SetCollisionBounds( Vector( -8 , -8 , 0 ) , Vector( 8 , 8 , 8 ) )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:SetUseType( SIMPLE_USE )

	self:SetPlantTime( CurTime() )
	self:SetBlowTime( CurTime() + css_c4timer:GetFloat() )
	self:NextThink( CurTime() )
end

function ENT:OnRemove()
	bombs[self] = nil
end

-- the defuser can't walk away, same as when planting
hook.Add( "SetupMove" , "CSS - Defusing" , function( ply , mv )
	if GetDefusedBomb( ply ) then
		mv:SetMaxClientSpeed( 1 )
	end
end )

if SERVER then

	util.AddNetworkString( "CSS_C4Explode" )

	function ENT:CanDefuse( pPlayer )
		if not IsValid( pPlayer ) or not pPlayer:Alive() or not pPlayer:OnGround() or not pPlayer:KeyDown( IN_USE ) then
			return false
		end

		local vecToBomb = self:WorldSpaceCenter() - pPlayer:GetShootPos()

		return vecToBomb:Length() <= self.DefuseDistance and pPlayer:GetAimVector():Dot( vecToBomb:GetNormalized() ) > 0.8
	end

	function ENT:Use( pPlayer )
		if self:GetDefused() or IsValid( self:GetDefuser() ) or not pPlayer:IsPlayer() or not self:CanDefuse( pPlayer ) then
			return
		end

		self:SetDefuser( pPlayer )
		self:SetDefuseEnd( CurTime() + self.DefuseTime )
		pPlayer:EmitSound( "c4.disarmstart" )	-- the beeps would cut it off on the bomb
	end

	function ENT:Think()
		bombs[self] = true

		if self:GetDefused() then return end

		-- the defuse wins when both would happen at once
		if self:GetDefuser() ~= NULL then
			if not self:CanDefuse( self:GetDefuser() ) then
				self:SetDefuser( NULL )
			elseif self:GetDefuseEnd() <= CurTime() then
				self:Defuse()
				return
			end
		end

		if self:GetBlowTime() <= CurTime() then
			self:Explode()
			return
		end

		self:NextThink( CurTime() )
		return true
	end

	-- the engine removes everything parented to a removed entity, drop to the ground instead
	function ENT:AttachTo( ent )
		self:SetParent( ent )

		ent:CallOnRemove( "CSS - C4 " .. self:EntIndex() , function()
			if IsValid( self ) and self:GetParent() == ent then
				self:SetParent( NULL )
				self:SetMoveType( MOVETYPE_FLYGRAVITY )
			end
		end )
	end

	function ENT:Defuse()
		self:SetDefused( true )
		self:SetDefuser( NULL )
		self:EmitSound( "c4.disarmfinish" )
		self:EmitSound( "CSS_Event.BombDefused" )
		SafeRemoveEntityDelayed( self , 10 )
	end

	function ENT:Explode()
		if self.Exploded then return end
		self.Exploded = true

		local vecSrc = self:WorldSpaceCenter()

		net.Start( "CSS_C4Explode" )
			net.WriteVector( self:GetPos() )
		net.SendPAS( vecSrc )

		util.Decal( "Scorch" , vecSrc , vecSrc - self:GetUp() * 32 , self )
		util.ScreenShake( vecSrc , 25 , 150 , 1 , 3000 )

		self:SetNotSolid( true )
		self:RadiusDamage( vecSrc )
		self:Remove()
	end

	-- unlike the other explosions, the bomb goes through walls and has a gaussian falloff
	function ENT:RadiusDamage( vecSrc )
		local pThrower = self:GetThrower()
		local pAttacker = IsValid( pThrower ) and pThrower or self
		local flSigma = self.DamageRadius / 3

		for _ , ent in ipairs( ents.FindInSphere( vecSrc , self.DamageRadius ) ) do
			-- an earlier victim might have taken this one with it
			if IsValid( ent ) and ent ~= self and not ( ent:IsWeapon() and IsValid( ent:GetOwner() ) ) then
				local vecDelta = ent:WorldSpaceCenter() - vecSrc
				local flDamage = self.DamageAmount * math.exp( -vecDelta:LengthSqr() / ( 2 * flSigma * flSigma ) )

				if flDamage >= 1 then
					local dmginfo = DamageInfo()
					dmginfo:SetDamage( flDamage )
					dmginfo:SetDamageType( DMG_BLAST )
					dmginfo:SetAttacker( pAttacker )
					dmginfo:SetInflictor( self )
					dmginfo:SetReportedPosition( vecSrc )
					dmginfo:SetDamagePosition( ent:WorldSpaceCenter() )
					dmginfo:SetDamageForce( vecDelta:GetNormalized() * flDamage * 75 * 4 )
					ent:TakeDamageInfo( dmginfo )
				end
			end
		end
	end

else

	local matGlow = Material( "sprites/light_glow02_add" )
	local colGlow = Color( 255 , 0 , 0 )

	--[[
		CS:S has the explosion in its fire_01.pcf, but hl2 has a file with the same name and that's the one we'd get.
		Loading a copy of it as it is would also replace all the hl2 fires which are named the same,
		so rename everything in the copy besides the explosion itself, the particles inside refer to each other by index
	]]
	local function RenameParticles( data )
		local pos = data:find( "\0" , 1 , true ) + 1

		local function ReadShort()
			local a , b = data:byte( pos , pos + 1 )
			pos = pos + 2
			return a + b * 0x100
		end

		local function ReadString()
			local stop = data:find( "\0" , pos , true )
			local str = data:sub( pos , stop - 1 )
			pos = stop + 1
			return str
		end

		local strings = {}
		for i = 0 , ReadShort() - 1 do
			strings[i] = ReadString()
		end

		local parts , last = {} , 1
		local count = ReadShort() + ReadShort() * 0x10000

		for _ = 1 , count do
			local class , namepos , name = strings[ReadShort()] , pos , ReadString()
			pos = pos + 16	-- guid

			if class == "DmeParticleSystemDefinition" and name ~= "bomb_explosion_huge" then
				parts[#parts + 1] = data:sub( last , namepos - 1 ) .. "@"
				last = namepos + 1
			end
		end

		parts[#parts + 1] = data:sub( last )

		return table.concat( parts )
	end

	local strParticle

	local function LoadParticle()
		local data = file.Read( "particles/fire_01.pcf" , "cstrike" )

		if data and data:StartWith( "<!-- dmx encoding binary 2 " ) then
			local ok , renamed = pcall( RenameParticles , data )

			if ok then
				file.Write( "csweapons_c4.dat" , renamed )
				game.AddParticles( "data/csweapons_c4.dat" )
				return "bomb_explosion_huge"
			end
		end

		-- no CS:S, this is the closest hl2 has
		game.AddParticles( "particles/fire_01.pcf" )
		return "explosion_huge"
	end

	-- so that it doesn't hitch when it explodes
	function ENT:PrecacheExplosion()
		strParticle = strParticle or LoadParticle()
	end

	-- CS:S does both of these too, the usual explosion comes from the server and the particle from the client
	net.Receive( "CSS_C4Explode" , function()
		local vecSrc = net.ReadVector()

		local effect = EffectData()
		effect:SetOrigin( vecSrc + Vector( 0 , 0 , 8 ) )
		effect:SetScale( 50 )
		effect:SetMagnitude( 200 )
		effect:SetFlags( 4 )	-- no sound, we'd get the explosion of hl2 instead of the debris CS:S has here
		util.Effect( "Explosion" , effect )

		-- c4.explode, the bomb is already gone so it can't play it
		EmitSound( ")weapons/c4/c4_explode1.wav" , vecSrc , 0 , CHAN_STATIC , 1 , 140 )
		EmitSound( "weapons/debris" .. math.random( 2 ) .. ".wav" , vecSrc , 0 , CHAN_STATIC , 1 , 85 , 0 , math.random( 80 , 110 ) )

		strParticle = strParticle or LoadParticle()
		local particle = CreateParticleSystemNoEntity( strParticle , vecSrc )
		if not IsValid( particle ) then return end

		-- the fires would burn until the end of the round in CS:S, let them die out instead
		timer.Simple( 12 , function()
			if IsValid( particle ) then
				particle:StopEmission()
			end
		end )

		timer.Simple( 15 , function()
			if IsValid( particle ) then
				particle:StopEmissionAndDestroyImmediately()
			end
		end )
	end )

	function ENT:Think()
		-- Initialize isn't called again after a full update
		bombs[self] = true

		if self:GetDefused() or self:GetBlowTime() <= 0 then return end

		if ( self.NextBeep or 0 ) <= CurTime() then
			local flTotal = math.max( self:GetBlowTime() - self:GetPlantTime() , 1 )
			local flLeft = math.Clamp( ( self:GetBlowTime() - CurTime() ) / flTotal , 0 , 1 )

			self.NextBeep = CurTime() + math.max( 0.1 + 0.9 * flLeft , 0.15 )
			self.GlowEnd = CurTime() + 0.1
			self:EmitSound( "C4.PlantSound" )
		end
	end

	function ENT:Draw()
		self:DrawModel()
	end

	function ENT:DrawTranslucent()
		if self:GetDefused() or ( self.GlowEnd or 0 ) < CurTime() then return end

		render.SetMaterial( matGlow )
		render.DrawSprite( self:LocalToWorld( Vector( 0 , 0 , 9 ) ) , 16 , 16 , colGlow )
	end

	hook.Add( "HUDPaint" , "CSS - Defusing" , function()
		local bomb = GetDefusedBomb( LocalPlayer() )

		if bomb then
			CSDrawProgressBar( 1 - ( bomb:GetDefuseEnd() - CurTime() ) / bomb.DefuseTime )
		end
	end )

end
