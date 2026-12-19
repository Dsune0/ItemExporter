-- Run from the repository root with Lua 5.1.
local function loadExporter(interface)
    function GetBuildInfo() return nil, nil, nil, interface end
    local addon = {}
    for _, file in ipairs({"SeasonData.lua", "ItemParser.lua"}) do
        assert(loadfile(file))("ItemExporter", addon)
    end
    function addon:GetMainFrame(text)
        self.output = text
        return {Show = function() end}
    end
    function addon:DisableEJ() end
    function addon:ReEnableEJ() end
    function addon:GetCurrentClass() return 1 end
    return addon
end

local function expect(addon, line)
    assert(("\n" .. addon.output .. "\n"):find("\n# " .. line .. "\n", 1, true),
        "Expected " .. line .. " in\n" .. addon.output)
end

local function selectRank(addon, track, rank)
    addon.selectedUpgradeTrack = track
    addon.selectedUpgradeLevel = rank
    addon.selectedUpgradeBonusID = addon.UpgradeTracks[track].levels[rank].bonusID
end

local addon = loadExporter(120200)
assert(addon:CanUseWorldcoreMyth() and addon.selectedUpgradeBonusID == 12902)
assert(#addon.UpgradeTrackOrder == 5)
local expected = {
    Adventurer = {12865, 12866, 12867, 12868, 12869, 12870},
    Veteran = {12873, 12874, 12875, 12876, 12877, 12878},
    Champion = {12881, 12882, 12883, 12884, 12885, 12886},
    Hero = {12889, 12890, 12891, 12892, 12893, 12894},
    Myth = {12897, 12898, 12899, 12900, 12901, 12902},
}
local levels = {311,315,318,321,324,328,331,334,337,341,344,347,350,354,357,360,363,367,370,373,376,380}
for i, track in ipairs(addon.UpgradeTrackOrder) do
    local ranks = addon.UpgradeTracks[track].levels
    assert(#ranks == 6)
    for j, rank in ipairs(ranks) do
        assert(rank.level == j and rank.max == 6 and rank.bonusID == expected[track][j])
        assert(rank.itemLevel == levels[4 * (i - 1) + j])
    end
end

-- Simulate a mixed journal export, including deferred item loads and empty tier slots.
RAIDS, DUNGEONS = "Raids", "Dungeons"
local loot = {
    [1329] = {284351}, [2902] = {282500}, [2908] = {282440, 282516},
    [2909] = {282497, 282446}, [2910] = {282505},
}
local slots = {
    [284351] = "FINGER", [282500] = "NECK", [282440] = "FEET",
    [282516] = "TRINKET", [282497] = "FINGER", [282446] = "HEAD",
    [282505] = "TRINKET", [281757] = "HEAD",
}
local selected, difficulty, slotFilter, class, spec = nil, nil, 0, 6, 250
function EJ_GetLootFilter() return class, spec end
function EJ_SetLootFilter(c, s) class, spec = c, s end
function EJ_SelectInstance(id) selected = id end
function EJ_IsValidInstanceDifficulty(id) return id == 14 end
function EJ_SetDifficulty(id) difficulty = id end
function EJ_SelectEncounter(id) selected = id end
function EJ_GetNumLoot()
    assert(slotFilter == -1 and class == 1 and spec == 71)
    assert(difficulty == (selected == 1329 and 23 or 14))
    return #loot[selected]
end
C_EncounterJournal = {
    GetSlotFilter = function() return slotFilter end,
    ResetSlotFilter = function() slotFilter = -1 end,
    SetSlotFilter = function(value) slotFilter = value end,
    GetLootInfoByIndex = function(i) return {itemID = loot[selected][i]} end,
}
C_TransmogSets = {GetSourcesForSlot = function(_, slot)
    if slot == 1 then return {{itemID = 281757}} end
end}
C_Item = {
    GetItemInfo = function(id)
        return tostring(id), nil, nil, nil, nil, nil, nil, nil, "INVTYPE_" .. slots[id]
    end,
    IsCosmeticItem = function() return false end,
    IsEquippableItem = function() return true end,
}
local pending = {}
Item = {CreateFromItemID = function(_, id)
    return {ContinueOnItemLoad = function(_, callback)
        if id == 282497 then table.insert(pending, callback) else callback() end
    end}
end}

local bosses = {}
for i, id in ipairs({2902, 2908, 2909, 2910}) do
    bosses[i] = {instanceID = id == 2910 and 1328 or 1327, encounterID = id,
        raidName = id == 2910 and "The Gearhold" or "The Worldcore",
        bossName = tostring(id), sourceOrder = id == 2910 and 2 or 1, order = i}
end
local function export(a)
    a.output = nil
    a.GetItemsForSelectedInstances({{instanceID = 1329, name = "Thraegar's Stand"}}, bosses,
        {classID = 1, specID = 71}, {[0]=true, [1]=true, [9]=true, [12]=true, [13]=true},
        {{setID = 1, name = "Tier"}})
    assert(slotFilter == 0 and class == 6 and spec == 250)
    assert(not a.output and #pending == 1)
    table.remove(pending)()
end

for _, mode in ipairs(addon.ExportGroupingOrder) do
    addon.selectedExportGrouping = mode
    export(addon)
    expect(addon, "ring1=,id=284351,bonus_id=4786/13668/12902")
    expect(addon, "neck=,id=282500,bonus_id=4786/13668/12902")
    expect(addon, "feet=,id=282440,bonus_id=13955/13974")
    expect(addon, "trinket1=,id=282516,bonus_id=4786/13955")
    expect(addon, "ring1=,id=282497,bonus_id=4786/13668/13955")
    expect(addon, "head=,id=282446,bonus_id=13955/13974")
    expect(addon, "trinket1=,id=282505,bonus_id=4786/12902")
    expect(addon, "head=,id=281757,bonus_id=12902/13974")
end

addon.useWorldcoreMyth = false
export(addon)
expect(addon, "head=,id=282446,bonus_id=12902/13974")
addon.useWorldcoreMyth = true
selectRank(addon, "Hero", 6)
export(addon)
expect(addon, "head=,id=282446,bonus_id=12894/13974")
selectRank(addon, "Adventurer", 1)
export(addon)
expect(addon, "ring1=,id=282497,bonus_id=13668/12865")
selectRank(addon, "Myth", 5)
export(addon)
expect(addon, "feet=,id=282440,bonus_id=12901/13974")
selectRank(addon, "Myth", 6)
addon.itemLevelOverrideEnabled, addon.itemLevelOverride = true, 375
assert(not addon:CanUseWorldcoreMyth())
export(addon)
expect(addon, "feet=,id=282440,bonus_id=13974,ilevel=375")
expect(addon, "ring1=,id=282497,bonus_id=4786/13668,ilevel=375")

local live = loadExporter(120107)
assert(not live:CanUseWorldcoreMyth() and live.UpgradeTracks.Myth.levels[6].itemLevel == 334)
export(live)
expect(live, "head=,id=282446,bonus_id=12854/13662")
expect(live, "ring1=,id=282497,bonus_id=4786/13750/12854")
print("ItemExporter export tests passed")
