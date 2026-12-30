/datum/hud/human
	var/inventory_panel_open = FALSE
	var/list/inventory_panel_slots
	var/list/inventory_panel_body
	var/list/inventory_panel_body_appearance
	var/list/inventory_panel_frame
	var/atom/movable/screen/close/equipment/inventory_panel_header
	var/inventory_panel_timer
	var/inventory_panel_column
	var/inventory_panel_row
	var/inventory_panel_offset_x = 0
	var/inventory_panel_offset_y = 0

/datum/hud/human/proc/toggle_inventory_panel(mob/living/carbon/human/user)
	if(user != mymob || !user.client || user.client.eye != user || !hud_shown)
		return
	if(inventory_panel_open)
		close_inventory_panel()
		return
	if(user.incapacitated() || ismecha(user.loc))
		return
	inventory_panel_open = TRUE
	var/static/list/slots = list(
		list(ITEM_SLOT_HEAD, list(1, 1)),
		list(ITEM_SLOT_MASK, list(1, 2)),
		list(ITEM_SLOT_OCLOTHING, list(1, 3)),
		list(ITEM_SLOT_ICLOTHING, list(1, 4)),
		list(ITEM_SLOT_GLOVES, list(1, 5)),
		list(ITEM_SLOT_FEET, list(1, 6)),
		list(ITEM_SLOT_EYES, list(5, 1, -8, 8)),
		list(ITEM_SLOT_LEAR, list(5, 1, 8, 8)),
		list(ITEM_SLOT_REAR, list(5, 1, -8, -8)),
		list(ITEM_SLOT_ID, list(5, 1, 8, -8)),
		list(ITEM_SLOT_NECK, list(6, 1, -8, 8)),
		list(ITEM_SLOT_BELT, list(5, 2)),
	)
	inventory_panel_slots = list()
	for(var/list/slot_entry as anything in slots)
		var/slot = slot_entry[1]
		var/atom/movable/screen/inventory/original = inv_slots[TOBITSHIFT(slot) + 1]
		if(!original)
			continue
		var/atom/movable/screen/inventory/panel_slot/element = new
		element.hud = src
		element.slot_id = slot
		element.name = original.name
		element.icon_state = original.icon_empty || original.icon_state
		element.window_position = slot_entry[2]
		if(length(element.window_position) == 4)
			element.transform = matrix().Scale(0.5)
		inventory_panel_slots += element
	inventory_panel_header = new
	inventory_panel_header.hud = src
	inventory_panel_frame = list()
	for(var/index in 1 to 5)
		var/atom/movable/screen/inventory_equipment_frame/piece = new
		inventory_panel_frame += piece
	user.client.screen += inventory_panel_frame + inventory_panel_slots + list(inventory_panel_header)
	var/list/size = getviewsize(user.client.view)
	if(!inventory_panel_column)
		inventory_panel_header.reset_window(user)
	else
		inventory_panel_header.position_window(user, clamp(inventory_panel_column, 1, size[1] - 6), clamp(inventory_panel_row, 7, size[2]), inventory_panel_offset_x, inventory_panel_offset_y)
	refresh_inventory_panel()

/datum/hud/human/proc/inventory_panel_position(column, row)
	var/x = (inventory_panel_column + column - 1) * world.icon_size + inventory_panel_offset_x
	var/y = (inventory_panel_row - row) * world.icon_size + inventory_panel_offset_y
	return "[FLOOR(x / world.icon_size, 1)]:[x % world.icon_size],[FLOOR(y / world.icon_size, 1)]:[y % world.icon_size]"

/datum/hud/human/proc/layout_inventory_panel()
	for(var/atom/movable/screen/inventory/panel_slot/slot as anything in inventory_panel_slots)
		var/list/position = slot.window_position
		slot.screen_loc = inventory_panel_position(position[1], position[2])
		slot.pixel_x = LAZYACCESS(position, 3) || 0
		slot.pixel_y = LAZYACCESS(position, 4) || 0
	for(var/atom/movable/screen/element as anything in inventory_panel_body)
		element.screen_loc = inventory_panel_position(3, 3)
	var/atom/movable/screen/background = inventory_panel_frame[1]
	var/atom/movable/screen/border_left = inventory_panel_frame[2]
	var/atom/movable/screen/border_right = inventory_panel_frame[3]
	var/atom/movable/screen/border_top = inventory_panel_frame[4]
	var/atom/movable/screen/border_bottom = inventory_panel_frame[5]
	inventory_panel_header.layout_inventory_frame(background, border_left, border_right, border_top, border_bottom, inventory_panel_position(0, 1), inventory_panel_position(6, 1), inventory_panel_position(0, 6), inventory_panel_position(6, 6))

/datum/hud/human/proc/refresh_inventory_panel()
	inventory_panel_timer = null
	var/mob/living/carbon/human/user = mymob
	if(!inventory_panel_open || !user?.client || user.client.eye != user || !hud_shown)
		close_inventory_panel()
		return
	for(var/atom/movable/screen/inventory/panel_slot/element as anything in inventory_panel_slots)
		element.refresh_item(user)
	var/list/appearance_now = user.overlays
	if(!inventory_panel_body || !compare_list(appearance_now, inventory_panel_body_appearance))
		remove_inventory_panel_elements(inventory_panel_body)
		inventory_panel_body = show_inventory_body(user)
		inventory_panel_body_appearance = appearance_now.Copy()
		layout_inventory_panel()
		user.client.screen += inventory_panel_body
	inventory_panel_timer = addtimer(CALLBACK(src, PROC_REF(refresh_inventory_panel)), 0.2 SECONDS, TIMER_STOPPABLE)

/datum/hud/human/proc/remove_inventory_panel_elements(list/elements)
	if(!elements)
		return
	if(mymob?.client)
		mymob.client.screen -= elements
	QDEL_LIST(elements)

/datum/hud/human/proc/close_inventory_panel()
	inventory_panel_open = FALSE
	if(inventory_panel_timer)
		deltimer(inventory_panel_timer)
		inventory_panel_timer = null
	if(mymob?.client && inventory_panel_header)
		mymob.client.screen -= inventory_panel_header
	QDEL_NULL(inventory_panel_header)
	remove_inventory_panel_elements(inventory_panel_frame)
	remove_inventory_panel_elements(inventory_panel_slots)
	remove_inventory_panel_elements(inventory_panel_body)
	inventory_panel_frame = null
	inventory_panel_slots = null
	inventory_panel_body = null
	inventory_panel_body_appearance = null

/atom/movable/screen/close/equipment/can_move_window(mob/user)
	var/datum/hud/human/panel = hud
	return istype(panel) && panel.inventory_panel_open && user == panel.mymob && (src in user.client?.screen)

/atom/movable/screen/close/equipment/position_window(mob/user, column, row, offset_x, offset_y)
	var/datum/hud/human/panel = hud
	panel.inventory_panel_column = column
	panel.inventory_panel_row = row
	panel.inventory_panel_offset_x = offset_x
	panel.inventory_panel_offset_y = offset_y
	layout_window_header(column, row, offset_x, offset_y, 7, 6, "Экипировка", user)
	panel.layout_inventory_panel()

/atom/movable/screen/close/equipment/reset_window(mob/user)
	var/list/size = getviewsize(user.client.view)
	position_window(user, FLOOR((size[1] - 7) / 2, 1) + 1, min(size[2], FLOOR(size[2] / 2, 1) + 4), 0, 0)

/atom/movable/screen/close/equipment/dismiss_window(mob/user)
	var/datum/hud/human/panel = hud
	panel.close_inventory_panel()

/atom/movable/screen/inventory_equipment_frame
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = 'modular_septic/icons/hud/quake/storage.dmi'
	layer = 1

/atom/movable/screen/inventory/panel_slot
	alpha = 175
	layer = 5
	var/list/window_position
	var/obj/item/shown_item

/atom/movable/screen/inventory/panel_slot/proc/refresh_item(mob/living/carbon/human/user)
	var/obj/item/current = user.get_item_by_slot(slot_id)
	update_strip_progress(current)
	if(current == shown_item)
		return
	shown_item = current
	cut_overlays()
	if(current)
		var/mutable_appearance/item_icon = mutable_appearance(current.icon, current.icon_state)
		item_icon.alpha = 230
		add_overlay(item_icon)

/atom/movable/screen/inventory/panel_slot/Click(location, control, params)
	var/datum/hud/human/panel = hud
	var/mob/living/carbon/human/user = usr
	if(!istype(user) || !istype(panel) || user != panel.mymob || !panel.inventory_panel_open || !(src in user.client?.screen))
		return
	if(user.incapacitated() || ismecha(user.loc) || world.time <= user.next_move)
		return
	return ..()

/atom/movable/screen/inventory/panel_slot/MouseDropReceive(atom/dropped, mob/user, params)
	if(user != hud?.mymob || user.incapacitated() || !(src in user.client?.screen))
		return
	if(dropped == user.get_active_held_item())
		Click(loc, null, params)


/atom/movable/screen/inventory/panel_slot/Adjacent(atom/neighbor)
	return ismob(neighbor) && neighbor == hud?.mymob && (src in hud.mymob.client?.screen)

/atom/movable/screen/inventory/panel_slot/proc/update_strip_progress(obj/item/item)
	if(!item?.inventory_strip_until)
		maptext = null
		return
	var/duration = max(1, item.inventory_strip_until - item.inventory_strip_start)
	var/progress = clamp(round((world.time - item.inventory_strip_start) * 100 / duration), 0, 100)
	maptext_y = -5
	maptext_width = 32
	maptext = "<div align='center' style='font-size:8px;color:#d4ff99;background-color:#20281c'>[progress]%</div>"
