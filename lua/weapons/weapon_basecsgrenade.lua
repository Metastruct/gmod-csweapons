AddCSLuaFile()
DEFINE_BASECLASS( "weapon_csbase" )

SWEP.IconFont = "CSGrenadeIcon"

function SWEP:Initialize()
	BaseClass.Initialize( self )
	self:SetHoldType( "slam" )	-- see SWEP:TranslateActivity
	self:SetRedraw( false )
	self:SetPinPulled( false )
	self:SetThrowTime( 0 )
end

-- hold the grenade normally, only raise it from pulling the pin until the throw is finished
-- this is called for everyone's weapons on every client, unlike the prediction hooks
function SWEP:TranslateActivity( act )
	local bRaised = self:GetPinPulled() or self:GetThrowTime() > 0 or self:GetRedraw()
	local holdtype = bRaised and "grenade" or "slam"

	if self.CurrentHoldType ~= holdtype then
		self.CurrentHoldType = holdtype
		self:SetHoldType( holdtype )
	end

	return BaseClass.TranslateActivity( self , act )
end

-- the weapon's own SequenceDuration is 0 on the client while predicting, ask the viewmodel instead
function SWEP:PlayGrenadeAnim( act )
	self:SendWeaponAnim( act )

	local vm = self:GetOwner():GetViewModel()
	local seq = IsValid( vm ) and vm:SelectWeightedSequence( act ) or -1
	local duration = seq >= 0 and vm:SequenceDuration( seq ) or self:SequenceDuration()

	self:SetNextIdle( CurTime() + duration )
	self:SetNextPrimaryAttack( CurTime() + duration )
	self:SetNextSecondaryAttack( CurTime() + duration )
end

function SWEP:SetupDataTables()
	BaseClass.SetupDataTables( self )
	
	self:NetworkVar( "Bool" , 4 , "Redraw" )
	self:NetworkVar( "Bool" , 5 , "PinPulled" )
	self:NetworkVar( "Float" , 5 , "ThrowTime" )
	
end

function SWEP:Deploy()
	self:SetRedraw( false )
	self:SetPinPulled( false )
	self:SetThrowTime( 0 )
	if SERVER then
		if IsValid( self:GetOwner() ) then
			if self:GetOwner():GetAmmoCount( self:GetPrimaryAmmoType() ) <= 0 then
				self:GetOwner():StripWeapon( self.ClassName )
				SafeRemoveEntityDelayed( self ,0.1 )
				return false
			end
		end
	end

	BaseClass.Deploy( self )
	self:PlayGrenadeAnim( ACT_VM_DRAW )

	return true
end

function SWEP:Holster()
	self:SetRedraw( false )
	self:SetPinPulled( false )
	self:SetThrowTime( 0 )
	if SERVER then
		if IsValid( self:GetOwner() ) then
			if self:GetOwner():GetAmmoCount( self:GetPrimaryAmmoType() ) <= 0 then
				self:GetOwner():StripWeapon( self.ClassName )
				SafeRemoveEntityDelayed( self ,0.1 )
				return false
			end
		end
	end
	
	return BaseClass.Holster( self )
end

function SWEP:PrimaryAttack()
	if self:GetNextPrimaryAttack() > CurTime() or self:GetRedraw() or self:GetPinPulled() or self:GetThrowTime() > 0 then
		return
	end
	
	if self:GetOwner():GetAmmoCount( self:GetPrimaryAmmoType() ) <= 0 then
		return
	end
	
	self:PlayGrenadeAnim( ACT_VM_PULLPIN )
	self:SetPinPulled( true )
end

function SWEP:SecondaryAttack()
	if self:GetNextSecondaryAttack() > CurTime() or self:GetRedraw() then
		return
	end
	
	if self:GetOwner():Crouching() then
		self:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
	else
		self:SendWeaponAnim( ACT_VM_HAULBACK )
	end
	
	self:SetNextIdle( CurTime() + self:SequenceDuration() )
	self:SetNextSecondaryAttack( CurTime() + self:SequenceDuration() )
end

function SWEP:Reload()
	if self:GetRedraw() and self:GetNextPrimaryAttack() <= CurTime() and self:GetNextSecondaryAttack() <= CurTime() then
		self:PlayGrenadeAnim( ACT_VM_DRAW )
		self:SetRedraw( false )
	end
end

function SWEP:Think()
	local cmd = self:GetOwner():GetCurrentCommand()
	
	if self:GetPinPulled() and not cmd:KeyDown( IN_ATTACK )  then
		self:GetOwner():DoAttackEvent()
		self:SetThrowTime( CurTime() + 0.1 )
		self:SetPinPulled( false )
		self:PlayGrenadeAnim( ACT_VM_THROW )
	elseif self:GetThrowTime() > 0 and self:GetThrowTime() < CurTime() then
		self:GetOwner():RemoveAmmo( 1 , self:GetPrimaryAmmoType() )
		self:ThrowGrenade()
	elseif self:GetRedraw() then
		-- let the throw animation finish
		if self:GetNextIdle() > CurTime() then return end

		if self:GetOwner():GetAmmoCount( self:GetPrimaryAmmoType() ) <= 0 then
			if SERVER then
				self:GetOwner():StripWeapon( self.ClassName )
				SafeRemoveEntityDelayed( self ,0.1 )
			end
			return
		else
			--self:GetOwner():SwitchToNextBestweapon ????
		end
		self:Idle()
		--return
	elseif not self:GetRedraw() then
		BaseClass.Think( self )
	end
end

function SWEP:Idle()
	if self:GetNextIdle() < CurTime() and self:GetRedraw() then
		self:Reload()
	end
end

-- EmitSound isn't suppressed for the player predicting it, they'd hear both their own and the server's
function SWEP:EmitThrowSound()
	local pPlayer = self:GetOwner()

	if CLIENT then
		-- we run this again for every prediction until the server confirms the throw
		if IsFirstTimePredicted() then
			pPlayer:EmitSound( "Weapon_Grenade.Throw" )
		end
		return
	end

	local filter = RecipientFilter()
	filter:AddPAS( pPlayer:GetShootPos() )
	if not game.SinglePlayer() then
		filter:RemovePlayer( pPlayer )
	end
	pPlayer:EmitSound( "Weapon_Grenade.Throw" , 75 , 100 , 1 , CHAN_AUTO , 0 , 1 , filter )
end

function SWEP:ThrowGrenade()
	self:SetRedraw( true )
	self:SetThrowTime( 0 )
	
	self:EmitThrowSound()
	
	if SERVER then
		local angThrow = self:GetOwner():EyeAngles() + self:GetOwner():GetViewPunchAngles()
	
		--Jvs: what the fuck is this, their version of angle normalize?
		
		if angThrow.x < 90 then
			angThrow.x = -10 + angThrow.x * ( 100 / 90 )
		else
			angThrow.x = 360 - angThrow.x
			angThrow.x = -10 +  angThrow.x * - ( 80 / 90 )
		end
		
		local flVel = ( 90 - angThrow.x ) * 6
		
		if flVel > 750 then
			flVel = 750
		end
		
		local vForward	= angThrow:Forward()
		local vRight	= angThrow:Right()
		local vUp		= angThrow:Up()
		
		local vecSrc = self:GetOwner():GetShootPos()
		
		local trace =	util.TraceHull { 
			start = vecSrc, 
			endpos = vecSrc + vForward * 16 , 
			mins = Vector( -2,-2,-2 ) , 
			maxs = Vector( 2,2,2 ),
			mask = MASK_SOLID,
			filter = self:GetOwner()
		}
		vecSrc = trace.HitPos
		
		local vecThrow = vForward * flVel + self:GetOwner():GetAbsVelocity()
		self:EmitGrenade( vecSrc , angle_zero , vecThrow , Vector( 600 , math.random( -1200, 1200 ) , 0 ), self:GetOwner() )
	end
end

function SWEP:EmitGrenade( vecSrc , vecAngles , vecVel , angImpulse , pPlayer )
	local pGrenade = ents.Create( self.ProjectileClass )
	if not IsValid( pGrenade ) then return end

	pGrenade:SetPos( vecSrc )
	pGrenade:SetAngles( vecAngles )
	pGrenade:SetOwner( pPlayer )
	pGrenade:SetThrower( pPlayer )
	pGrenade:Spawn()

	pGrenade:SetLocalVelocity( vecVel )
	pGrenade:SetInitialVelocity( vecVel )
	-- the impulse is around the x , y and z axes, which are roll, pitch and yaw
	pGrenade:SetLocalAngularVelocity( Angle( angImpulse.y , angImpulse.z , angImpulse.x ) )

	pGrenade:SetDamage( 100 )
	pGrenade:SetDetonateTimerLength( 1.5 )

	return pGrenade
end
