local _, ItemExporter = ...

-- Each track has consecutive bonus IDs, but there are gaps between tracks.
-- Leave special drops out of the list of purchasable upgrade ranks.
ItemExporter.UpgradeTrackOrder = {}
ItemExporter.UpgradeTracks = {}

local function AddTrack(name, firstBonusID, itemLevels)
    local levels = {}
    for rank, itemLevel in ipairs(itemLevels) do
        levels[rank] = {
            level = rank,
            max = #itemLevels,
            bonusID = firstBonusID + rank - 1,
            itemLevel = itemLevel,
        }
    end
    table.insert(ItemExporter.UpgradeTrackOrder, name)
    ItemExporter.UpgradeTracks[name] = {name = name, levels = levels}
end

local interface = select(4, GetBuildInfo())
if interface >= 120200 then
    -- Midnight Season 3, Raidbots groups 626-630. See tests/season-data.md.
    AddTrack("Adventurer", 12865, {311, 315, 318, 321, 324, 328})
    AddTrack("Veteran",    12873, {324, 328, 331, 334, 337, 341})
    AddTrack("Champion",   12881, {337, 341, 344, 347, 350, 354})
    AddTrack("Hero",       12889, {350, 354, 357, 360, 363, 367})
    AddTrack("Myth",       12897, {363, 367, 370, 373, 376, 380})

    ItemExporter.SeasonBonusIDs = {quality = 4786, catalyst = 13974, socket = 13668}
    ItemExporter.worldcoreMyth = {
        instanceID = 1327,
        encounters = {
            [2908] = true, -- Echo of Archaedas
            [2909] = true, -- Xal'atath
        },
        bonusID = 13955, -- Myth 9/6, item level 389
    }
    ItemExporter.useWorldcoreMyth = true
else
    -- Keep the previous exports on live 12.1 while 12.2 is on the PTR.
    AddTrack("Adventurer", 12817, {266, 269, 272, 276, 279, 282})
    AddTrack("Veteran",    12825, {279, 282, 285, 289, 292, 295})
    AddTrack("Champion",   12833, {292, 295, 298, 302, 305, 308})
    AddTrack("Hero",       12841, {305, 308, 311, 315, 318, 321})
    AddTrack("Myth",       12849, {318, 321, 324, 328, 331, 334})

    ItemExporter.SeasonBonusIDs = {quality = 4786, catalyst = 13662, socket = 13750}
end

local myth = ItemExporter.UpgradeTracks.Myth.levels
ItemExporter.selectedUpgradeTrack = "Myth"
ItemExporter.selectedUpgradeLevel = #myth
ItemExporter.selectedUpgradeBonusID = myth[#myth].bonusID
