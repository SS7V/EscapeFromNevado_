/obj/item/storage/backpack
	slot_flags = ITEM_SLOT_BACK | ITEM_SLOT_SUITSTORE
	slowdown = 0
	storage_flags = STORAGE_NO_WORN_ACCESS
	carry_weight = 3 KILOGRAMS
	pickup_sound = 'modular_septic/sound/armor/equip/backpack_pickup.wav'
	drop_sound = 'modular_septic/sound/armor/equip/backpack_drop.wav'
	equip_sound = 'modular_septic/sound/armor/equip/backpack_wear.wav'

/obj/item/storage/backpack/Initialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	if(STR)
		STR.rustle_sound = 'modular_septic/sound/armor/equip/backpack_use.wav'
		STR.max_items = INFINITY
		STR.screen_max_columns = 6
		STR.screen_max_rows = 6

/obj/item/storage/backpack/satchel
	slowdown = 0
	slot_flags = ITEM_SLOT_BACK|ITEM_SLOT_SUITSTORE
	storage_flags = NONE
	carry_weight = 1.5 KILOGRAMS

/obj/item/storage/backpack/satchel/Initialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	if(STR)
		STR.screen_max_columns = 4
		STR.screen_max_rows = 4
		STR.max_combined_w_class = 12

/obj/item/storage/backpack/satchel/chestrig
	name = "разгрузка"
	icon = 'modular_septic/icons/obj/clothing/back.dmi'
	icon_state = "chestrig"
	worn_icon = 'modular_septic/icons/mob/clothing/back.dmi'
	worn_icon_state = "chestrig"
	lefthand_file = 'modular_septic/icons/mob/inhands/clothing/clothing_lefthand.dmi'
	righthand_file = 'modular_septic/icons/mob/inhands/clothing/clothing_righthand.dmi'
	inhand_icon_state = "itobe_satchel"

/obj/item/storage/backpack/satchel/chestrig/Initialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	if(STR)
		STR.screen_max_columns = 4
		STR.screen_max_rows = 3
		STR.max_combined_w_class = 12


/obj/item/storage/backpack/duffelbag
	slowdown = 0
	storage_flags = STORAGE_NO_WORN_ACCESS|STORAGE_NO_EQUIPPED_ACCESS
	carry_weight = 3 KILOGRAMS

/obj/item/storage/backpack/duffelbag/Initialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 32
	STR.screen_max_columns = 8
	STR.screen_max_rows = 8
/obj/item/storage/backpack/satchel/flat/Initialize(mapload)
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 10

/obj/item/storage/backpack/holding/Initialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 38

/obj/item/storage/backpack/leather
	icon = 'modular_septic/icons/obj/clothing/back.dmi'
	icon_state = "leather_backpack"
	worn_icon = 'modular_septic/icons/mob/clothing/back.dmi'
	worn_icon_state = "leather_backpack"

/obj/item/storage/backpack/satchel/leather
	icon = 'modular_septic/icons/obj/clothing/back.dmi'
	icon_state = "leather_satchel"
	worn_icon = 'modular_septic/icons/mob/clothing/back.dmi'
	worn_icon_state = "leather_satchel"

/obj/item/storage/backpack/satchel/itobe
	name = "затемнённая сумка"
	desc = "Сумка для тактического снаряжения, гранат, медицинского оборудования и малогабаритного оружия."
	icon = 'modular_septic/icons/obj/clothing/back.dmi'
	icon_state = "itobe_satchel"
	worn_icon = 'modular_septic/icons/mob/clothing/back.dmi'
	worn_icon_state = "itobe_satchel"
	lefthand_file = 'modular_septic/icons/mob/inhands/clothing/clothing_lefthand.dmi'
	righthand_file = 'modular_septic/icons/mob/inhands/clothing/clothing_righthand.dmi'
	inhand_icon_state = "itobe_satchel"

/obj/item/storage/backpack/itobe
	name = "тёмный рюкзак"
	desc = "Чёрный рюкзак на четырёх лямках. Позволяет быстро двигаться с оружием среднего или крупного размера."
	icon = 'modular_septic/icons/obj/clothing/back.dmi'
	icon_state = "itobe_backpack"
	worn_icon = 'modular_septic/icons/mob/clothing/back.dmi'
	worn_icon_state = "itobe_backpack"
	lefthand_file = 'modular_septic/icons/mob/inhands/clothing/clothing_lefthand.dmi'
	righthand_file = 'modular_septic/icons/mob/inhands/clothing/clothing_righthand.dmi'
	inhand_icon_state = "itobe_backpack"
