-- hook/lua/system/Blueprints.lua

local OldModBlueprints = ModBlueprints

function ModBlueprints(all_blueprints)
    OldModBlueprints(all_blueprints)

    -- =========================================================
    -- AEON BLACKOPS ACU (EAL0001)
    -- Phason Beam weapon damage values per tier.
    -- Maelstrom DamageType changed from 'Overcharge' to 'Spell':
    --   FAF's Overcharge overhaul intercepts any hit with DamageType='Overcharge'
    --   and replaces the damage with commandDamage=400 regardless of actual value.
    --   At RateOfFire=10 this killed ACUs in ~4-6 seconds. 'Spell' bypasses this.
    --   Armordefinition multipliers (hook/lua/armordefinition.lua):
    --   Structure/ExperimentalStructure 0.5x, Commander 1.0x.
    -- Maelstrom base Damage: 7->2 (T1 = 20 DPS vs units at RoF=10).
    --   T2 (17->8) and T3 (32->20) are set in EAL0001_unit.bp Enhancements.
    -- =========================================================
    local eal = all_blueprints.Unit['eal0001']
    if eal and eal.Weapon then
        for _, wep in eal.Weapon do
            if wep.Label == 'PhasonBeam01' then wep.Damage = 20
            elseif wep.Label == 'PhasonBeam02' then wep.Damage = 80
            elseif wep.Label == 'PhasonBeam03' then wep.Damage = 230
            elseif wep.Label == 'QuantumMaelstrom' then
                wep.DamageType = 'Spell'
                wep.Damage = 2
            end
        end
    end

    -- =========================================================
    -- CYBRAN BLACKOPS ACU (ERL0001) - MAZER TRANSPORT BUG FIX
    -- After riding in a transport, the Mazer weapon would fail to fire or
    -- fire erratically because the turret bones were assigned to incorrect
    -- hardpoints. Reassigning them to Right_Turret/Torso fixes post-transport
    -- alignment for all three Mazer upgrade tiers (MLG01, MLG02, MLG03).
    -- Damage values: T1=20, T2=80, T3=325.
    -- =========================================================
    local erl = all_blueprints.Unit['erl0001']
    if erl and erl.Weapon then
        for _, wep in erl.Weapon do
            if wep.Label == 'MLG01' or wep.Label == 'MLG02' or wep.Label == 'MLG03' then
                wep.TurretBoneMuzzle = 'Turret_Muzzle_02'
                wep.TurretBonePitch  = 'Right_Turret'
                wep.TurretBoneYaw    = 'Torso'
                wep.TurretYawRange   = 180
                wep.TurretPitchRange = 90
                if wep.RackBones and wep.RackBones[1] then
                    wep.RackBones[1].RackBone = 'Right_Turret'
                    if wep.RackBones[1].MuzzleBones then
                        wep.RackBones[1].MuzzleBones[1] = 'Turret_Muzzle_02'
                    end
                end
                if wep.Label == 'MLG01' then wep.Damage = 20
                elseif wep.Label == 'MLG02' then wep.Damage = 80
                elseif wep.Label == 'MLG03' then wep.Damage = 325
                end
            end
        end
    end
end
