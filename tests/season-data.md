# Midnight Season 3 export checks

Run `lua tests/export.lua` from the repository root with Lua 5.1. The test mocks the journal, item cache and output window. Use a SimC build with 12.2 data for the checks below.

## Upgrade tracks

The [Mimiron 12.2.0.71509 season table](https://mimiron.raidbots.com/static/data/12.2.0.71509/seasons.json) identifies Midnight Season 3 as season 40. Compare [upgrade groups 626 through 630](https://mimiron.raidbots.com/static/data/12.2.0.71509/bonus-upgrade-sets.json) with [Raidbots bonuses](https://www.raidbots.com/static/data/12.2.0.71509/bonuses.json) and the [SimC 12.2.0.71569 PTR dump](https://github.com/simulationcraft/simc/blob/75d9aed5cea43212684dc3a05ee7f008ae2c40b7/SpellDataDump/bonus_ids_ptr.txt).

| Track | Bonus IDs in rank order | Item levels |
|---|---|---|
| Adventurer | 12865–12870 | 311, 315, 318, 321, 324, 328 |
| Veteran | 12873–12878 | 324, 328, 331, 334, 337, 341 |
| Champion | 12881–12886 | 337, 341, 344, 347, 350, 354 |
| Hero | 12889–12894 | 350, 354, 357, 360, 363, 367 |
| Myth | 12897–12902 | 363, 367, 370, 373, 376, 380 |

Adventurer grants rare quality. Bonus 4786 grants epic quality. The [Season 3 Catalyst](https://mimiron.raidbots.com/static/data/12.2.0.71509/item-conversions.json) uses conversion 14, bonus 13974. Check its type 37 row in [SimC's raw item bonus table](https://github.com/simulationcraft/simc/blob/75d9aed5cea43212684dc3a05ee7f008ae2c40b7/engine/dbc/generated/item_bonus_ptr.inc). Ring and neck drops such as 282497 and 282500 have one socket via 13668 in [Mimiron's encounter items](https://mimiron.raidbots.com/static/data/12.2.0.71509/encounter-items.json).

## Worldcore Myth 9/6

In [ItemBonusListGroupEntry](https://wago.tools/db2/ItemBonusListGroupEntry?build=12.2.0.71569), group 630 sequence 9 maps to epic bonus 13955 at item level 389. Sequences 7, 8 and 9 have the [inaccessible for upgrades flag](https://github.com/wowdev/WoWDBDefs/blob/master/meta/flags/ItemBonusListGroupEntryFlags.dbdf). Bonus 14109 is a separate legendary at the same item level.

At Myth 6/6 the checked option uses 13955 for [Echo of Archaedas and Xal'atath](https://www.wowhead.com/news/myth-9-6-loot-returns-on-last-two-mythic-bosses-on-patch-12-2-ptr-384095) in The Worldcore. To recheck the scope after a PTR update, join [journal loot](https://wago.tools/db2/JournalEncounterItem?build=12.2.0.71569) to [ItemXBonusTree](https://wago.tools/db2/ItemXBonusTree?build=12.2.0.71569) by item ID. Follow [ItemBonusTreeNode](https://wago.tools/db2/ItemBonusTreeNode?build=12.2.0.71569) for Mythic context 6.

| Journal encounter | Equippable items | Tree path | Group 630 modifier set |
|---|---:|---|---:|
| 2908 and 2909 | 14 and 12 | 6159 → 6161 | 2970 |
| 2902–2907 and Gearhold 2910 | 67 | 6154 → 6145 | 4366 |

## SimC smoke test

Remove the comment prefix from the exported gear lines before running them as equipped items. With the December 19 nightly (`c8b6462`, PTR 12.2.0.71543), this input should report a 380 neck, 389 ring and 389 boots in the saved profile or debug log.

```ini
ptr=1
mage=ItemExporter
level=90
spec=fire
item_db_source=local
neck=,id=282500,bonus_id=4786/13668/12902
ring1=,id=282497,bonus_id=4786/13668/13955
feet=,id=282440,bonus_id=13955/13974
debug=1
save=check.simc
```

In game, open `/itemexport` and compare the same items with the Worldcore option cleared. All three should read 380. A manual item level should replace the upgrade bonus on all three while retaining sockets and Catalyst eligibility.
