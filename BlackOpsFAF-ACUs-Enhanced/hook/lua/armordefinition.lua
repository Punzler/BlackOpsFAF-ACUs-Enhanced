-- hook/lua/armordefinition.lua
--
-- Adds 'Spell' damage type multipliers for the Aeon BlackOps ACU Quantum Maelstrom
-- (EAL0001). The Maelstrom's DamageType was changed from 'Overcharge' to 'Spell'
-- because FAF intercepts 'Overcharge' hits and substitutes commandDamage=400
-- regardless of the actual value, killing ACUs in ~4 seconds at RateOfFire=10.
-- 'Spell' has no existing multiplier entries so it acts as 1.0x against all armour
-- by default. This table adds the intended per-armour reductions.

for _, armorEntry in armordefinition do
    if armorEntry[1] == 'Structure' then
        table.insert(armorEntry, 'Spell 0.50')
    elseif armorEntry[1] == 'ExperimentalStructure' then
        table.insert(armorEntry, 'Spell 0.50')
    elseif armorEntry[1] == 'Commander' then
        table.insert(armorEntry, 'Spell 1.0')
    end
end
