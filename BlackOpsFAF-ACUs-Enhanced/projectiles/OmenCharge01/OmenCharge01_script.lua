-- projectiles/OmenCharge01/OmenCharge01_script.lua
-- T1 Seraphim ACU upgraded overcharge (ImprovedCombatSystems).
-- 2x impact scale for the hit.

local SOmegaCannonOverCharge = import('/mods/BlackOpsFAF-ACUs-Enhanced/lua/ACUsProjectiles.lua').SOmegaCannonOverCharge
local OverchargeProjectile = import('/lua/sim/defaultprojectiles.lua').OverchargeProjectile

local OmegaTrail1 = '/mods/BlackOpsFAF-ACUs-Enhanced/effects/Emitters/omega_overcharge_projectile_fxtrail_01_emit.bp'
local OmegaTrail2 = '/mods/BlackOpsFAF-ACUs-Enhanced/effects/Emitters/omega_overcharge_projectile_fxtrail_02_emit.bp'
local OmegaTrail3 = '/mods/BlackOpsFAF-ACUs-Enhanced/effects/Emitters/omega_overcharge_projectile_fxtrail_03_emit.bp'

OmenCharge01 = ClassProjectile(SOmegaCannonOverCharge, OverchargeProjectile) {

    PolyTrails = { OmegaTrail1, OmegaTrail2, OmegaTrail3 },
    PolyTrailOffset = { 0, 0, 0 },

    FxLandHitScale   = 1,
    FxPropHitScale   = 1,
    FxUnitHitScale   = 1,
    FxNoneHitScale   = 1,
    FxShieldHitScale = 1,

    OnCreate = function(self)
        SOmegaCannonOverCharge.OnCreate(self)
        OverchargeProjectile.OnCreate(self)
    end,

    -- Read per-unit OCEnergyMult/OCMaxDamage set by ESL0001_script.lua.
    -- Temporarily writes them into the shared blueprint table so FAF's
    -- OverchargeProjectile.OnImpact picks them up, then restores originals.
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

TypeClass = OmenCharge01
