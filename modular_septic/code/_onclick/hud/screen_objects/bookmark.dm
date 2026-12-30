/atom/movable/screen/bookmark
	name = "Инвентарь"
	icon = 'modular_septic/icons/hud/quake/screen_quake.dmi'
	icon_state = "toggle"
	base_icon_state = "toggle"
	screen_loc = ui_bookmark_off

/atom/movable/screen/bookmark/update_name(updates)
	. = ..()
	name = "Инвентарь"

/atom/movable/screen/bookmark/Click()
	if(ishuman(usr))
		var/datum/hud/human/owner_hud = hud
		if(istype(owner_hud))
			owner_hud.toggle_inventory_panel(usr)
		return
	var/mob/targetmob = usr

	if(isobserver(targetmob))
		if(ishuman(targetmob.client.eye) && (targetmob.client.eye != targetmob))
			targetmob = targetmob.client.eye

	usr.hud_used?.inventory_shown = TRUE
	if(targetmob.hud_used && usr.hud_used?.upper_inventory_shown)
		usr.hud_used?.upper_inventory_shown = FALSE
		usr.client.screen -= targetmob.hud_used.upper_inventory
		screen_loc = ui_bookmark_off
	else
		usr.hud_used?.upper_inventory_shown = TRUE
		usr.client.screen += targetmob.hud_used.upper_inventory
		screen_loc = ui_bookmark_on

	targetmob.hud_used.hidden_inventory_update(usr)
