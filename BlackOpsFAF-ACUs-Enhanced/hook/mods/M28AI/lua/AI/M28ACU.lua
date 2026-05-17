-----------------------------------------------------------------
-- M28AI compatibility hook for BlackOpsFAF-ACUs-Enhanced
--
-- Problem: M28AI hardcodes upgrade paths like {'AdvancedEngineering', 'T3Engineering', ...}.
--   In the BlackOps ACU blueprints, AdvancedEngineering has Prerequisite = 'ImprovedEngineering'.
--   M28AI does not check blueprint prerequisites when building the upgrade path, so it tries to
--   apply AdvancedEngineering first — the game engine silently rejects this order because
--   ImprovedEngineering is not yet installed. The ACU never gets any upgrades.
--
-- Fix: Override GetUpgradePathForACU to detect BlackOps ACUs (all 4 factions share the same
--   enhancement naming scheme) and set the correct prerequisite-aware upgrade path.
--   Each faction gets its own Back/RCH chain in addition to the shared LCH engineering chain.
--
-- Upgrade paths chosen per faction:
--   LCH (all): ImprovedEngineering -> AdvancedEngineering -> ExperimentalEngineering
--   UEF  Back: ShieldBattery -> ImprovedShieldBattery -> AdvancedShieldBattery -> ExpandedShieldBubble
--   UEF  RCH:  TorpedoLauncher -> ImprovedReloader -> AdvancedWarheads
--   Cybran Back: ArmorPlating -> StructuralIntegrityFields -> CompositeMaterials
--   Cybran RCH:  TorpedoLauncher -> ImprovedReloader -> AdvancedWarheads
--   Aeon Back: ShieldBattery -> ImprovedShieldBattery -> AdvancedShieldBattery
--   Aeon RCH:  TorpedoLauncher -> ImprovedTorpLoader -> AdvancedWarheads
--   Seraphim Back: LambdaFieldEmitters -> EnhancedLambdaEmitters -> ControlledQuantumRuptures
--   Seraphim RCH:  TorpedoLauncher -> ImprovedReloader -> AdvancedWarheads
-----------------------------------------------------------------

-- Only hook if M28AI is actually loaded (GetUpgradePathForACU is a global in M28ACU.lua)
if GetUpgradePathForACU then

    local M28_Old_GetUpgradePathForACU = GetUpgradePathForACU

    function GetUpgradePathForACU(oACU, bWantToDoTeleSnipe)

        -- Detect BlackOps ACU: all 4 factions share the pattern where
        -- AdvancedEngineering has Prerequisite = 'ImprovedEngineering'.
        -- Standard FAF ACUs do not have ImprovedEngineering at all.
        local oBP = oACU:GetBlueprint()
        if not (oBP.Enhancements
            and oBP.Enhancements['AdvancedEngineering']
            and oBP.Enhancements['AdvancedEngineering'].Prerequisite == 'ImprovedEngineering')
        then
            -- Standard (non-BlackOps) ACU: fall through to M28AI's original logic
            M28_Old_GetUpgradePathForACU(oACU, bWantToDoTeleSnipe)
            return
        end

        -- BlackOps ACU detected (UEF / Cybran / Aeon / Seraphim).
        -- Helper: only add an upgrade name if it actually exists in this blueprint.
        -- M28AI clears the entire preferred list if it encounters an unknown upgrade name,
        -- so we must guard every insertion.
        local tPath = {}
        local tEnhancements = oBP.Enhancements
        local function AddIfPresent(sName)
            if tEnhancements[sName] then
                table.insert(tPath, sName)
            end
        end

        -- LCH slot: engineering chain (identical for all 4 factions)
        AddIfPresent('ImprovedEngineering')
        AddIfPresent('AdvancedEngineering')
        AddIfPresent('ExperimentalEngineering')

        -- Identify faction from blueprint categories, then add Back and RCH chains
        local tCategories = oBP.Categories or {}
        local sFacton = 'UEF'
        for _, sCat in tCategories do
            if sCat == 'SERAPHIM' then sFacton = 'SERAPHIM' break
            elseif sCat == 'AEON'     then sFacton = 'AEON'     break
            elseif sCat == 'CYBRAN'   then sFacton = 'CYBRAN'   break
            end
        end

        if sFacton == 'SERAPHIM' then
            -- Back slot: Lambda field emitters chain
            AddIfPresent('LambdaFieldEmitters')
            AddIfPresent('EnhancedLambdaEmitters')
            AddIfPresent('ControlledQuantumRuptures')
            -- RCH slot: Torpedo launcher chain
            AddIfPresent('TorpedoLauncher')
            AddIfPresent('ImprovedReloader')
            AddIfPresent('AdvancedWarheads')

        elseif sFacton == 'AEON' then
            -- Back slot: Shield battery chain
            AddIfPresent('ShieldBattery')
            AddIfPresent('ImprovedShieldBattery')
            AddIfPresent('AdvancedShieldBattery')
            -- RCH slot: Torpedo launcher chain (Aeon uses ImprovedTorpLoader, not ImprovedReloader)
            AddIfPresent('TorpedoLauncher')
            AddIfPresent('ImprovedTorpLoader')
            AddIfPresent('AdvancedWarheads')

        elseif sFacton == 'CYBRAN' then
            -- Back slot: Armor plating chain (Cybran has no personal shield)
            AddIfPresent('ArmorPlating')
            AddIfPresent('StructuralIntegrityFields')
            AddIfPresent('CompositeMaterials')
            -- RCH slot: Torpedo launcher chain
            AddIfPresent('TorpedoLauncher')
            AddIfPresent('ImprovedReloader')
            AddIfPresent('AdvancedWarheads')

        else -- UEF (default)
            -- Back slot: Shield battery chain
            AddIfPresent('ShieldBattery')
            AddIfPresent('ImprovedShieldBattery')
            AddIfPresent('AdvancedShieldBattery')
            AddIfPresent('ExpandedShieldBubble')
            -- RCH slot: Torpedo launcher chain
            AddIfPresent('TorpedoLauncher')
            AddIfPresent('ImprovedReloader')
            AddIfPresent('AdvancedWarheads')
        end

        oACU[reftPreferredUpgrades] = tPath

        -- Remove any upgrades the ACU already has (e.g. after a reload / recheck)
        RemovePreferredUpgradesThatWeAlreadyHave(oACU, oBP)
        return
    end

end
