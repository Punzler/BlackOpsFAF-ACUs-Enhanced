-- projectiles/OmniCharge01/OmniCharge01_script.lua
-- T2 Seraphim ACU upgraded overcharge (TacticalMisslePack).
-- 4x impact scale for the hit effect.

local SOmegaCannonOverCharge = import('/mods/BlackOpsFAF-ACUs-Enhanced/lua/ACUsProjectiles.lua').SOmegaCannonOverCharge
local OverchargeProjectile = import('/lua/sim/defaultprojectiles.lua').OverchargeProjectile

local OmegaTrail1 = '/mods/BlackOpsFAF-ACUs-Enhanced/effects/Emitters/omega_overcharge_projectile_fxtrail_01_emit.bp'
local OmegaTrail2 = '/mods/BlackOpsFAF-ACUs-Enhanced/effects/Emitters/omega_overcharge_projectile_fxtrail_02_emit.bp'
local OmegaTrail3 = '/mods/BlackOpsFAF-ACUs-Enhanced/effects/Emitters/omega_overcharge_projectile_fxtrail_03_emit.bp'

OmniCharge01 = ClassProjectile(SOmegaCannonOverCharge, OverchargeProjectile) {

    PolyTrails = { OmegaTrail1, OmegaTrail2, OmegaTrail3 },
    PolyTrailOffset = { 0, 0, 0 },

    FxLandHitScale   = 2,
    FxPropHitScale   = 2,
    FxUnitHitScale   = 2,
    FxNoneHitScale   = 2,
    FxShieldHitScale = 2,

    OnCreate = function(self)
        SOmegaCannonOverCharge.OnCreate(self)
        OverchargeProjectile.OnCreate(self)
    end,

    OnImpact = function(self, targetType, targetEntity)
        local launcher = self:GetLauncher()
        if launcher and launcher.OCEnergyMult and launcher.OCMaxDamage then
            local wep = launcher:GetWeaponByLabel('OverCharge')
            if wep then
                local ocBP = wep:GetBlueprint().Overcharge
                if ocBP then
                    local origMult = ocBP.energyMult
                    local origMax  = ocBP.maxDamage
                    ocBP.energyMult = launcher.OCEnergyMult
                    ocBP.maxDamage  = launcher.OCMaxDamage
                    OverchargeProjectile.OnImpact(self, targetType, targetEntity)
                    ocBP.energyMult = origMult
                    ocBP.maxDamage  = origMax
                    SOmegaCannonOverCharge.OnImpact(self, targetType, targetEntity)
                    return
                end
            end
        end
        OverchargeProjectile.OnImpact(self, targetType, targetEntity)
        SOmegaCannonOverCharge.OnImpact(self, targetType, targetEntity)
    end,
}

TypeClass = OmniCharge01
