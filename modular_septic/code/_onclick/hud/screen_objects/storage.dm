/atom/movable/screen/close
	icon = 'modular_septic/icons/hud/quake/storage.dmi'
	icon_state = "close"
	var/locked = FALSE
	var/window_columns = 1
	var/window_rows = 1

/// Shared compact header for the equipment and container windows.
/atom/movable/screen/close/proc/layout_window_header(column, row, offset_x, offset_y, columns, rows, title, atom/art)
	window_columns = max(3, columns)
	window_rows = max(1, rows)
	cut_overlays()
	screen_loc = "[column]:[offset_x],[row]:[offset_y]"
	icon_state = "close_left"
	transform = matrix().Scale(1, 0.5).Translate(0, -8)
	for(var/offset in 1 to window_columns - 1)
		var/mutable_appearance/piece = mutable_appearance(icon, offset == window_columns - 1 ? "close_right" : "close_mid")
		piece.pixel_x = offset * world.icon_size
		add_overlay(piece)
	var/mutable_appearance/picture
	if(art?.icon && !ismob(art))
		picture = mutable_appearance(art.icon, art.icon_state)
	else
		picture = mutable_appearance('modular_septic/icons/hud/quake/screen_quake.dmi', "uniform")
	picture.transform = matrix().Scale(0.5, 1)
	picture.pixel_x = -6
	add_overlay(picture)
	name = title
	maptext_x = 20
	maptext_y = 5
	maptext_height = 22
	maptext_width = window_columns * world.icon_size - 23
	maptext = "<span style='font-size:14px;color:#d9e8c7'>[html_encode(title)]</span>"

/atom/movable/screen/close/proc/layout_window_background(atom/movable/screen/background, bottom_left, top_right)
	background.screen_loc = "[bottom_left] to [top_right]"

/atom/movable/screen/close/proc/layout_inventory_frame(atom/movable/screen/background, atom/movable/screen/border_left, atom/movable/screen/border_right, atom/movable/screen/border_top, atom/movable/screen/border_bottom, top_left, top_right, bottom_left, bottom_right)
	layout_window_background(background, bottom_left, top_right)
	background.icon_state = "background"
	background.color = "#54804d"
	background.alpha = 125
	border_left.icon_state = "left"
	border_left.screen_loc = "[bottom_left] to [top_left]"
	border_right.icon_state = "right"
	border_right.screen_loc = "[bottom_right] to [top_right]"
	border_top.icon_state = "up"
	border_top.screen_loc = "[top_left] to [top_right]"
	border_bottom.icon_state = "down"
	border_bottom.screen_loc = "[bottom_left] to [bottom_right]"

/atom/movable/screen/close/proc/can_move_window(mob/user)
	var/datum/component/storage/storage = master
	return istype(storage) && user && user.active_storage == storage && (src in user.client?.screen)

/atom/movable/screen/close/proc/position_window(mob/user, column, row, offset_x, offset_y)
	var/datum/component/storage/storage = master
	storage.screen_start_x = column
	storage.screen_start_y = row - 1
	storage.screen_pixel_x = offset_x
	storage.screen_pixel_y = offset_y
	storage.orient2hud()

/atom/movable/screen/close/proc/reset_window(mob/user)
	var/datum/component/storage/storage = master
	storage.screen_start_x = initial(storage.screen_start_x)
	storage.screen_start_y = initial(storage.screen_start_y)
	storage.screen_pixel_x = initial(storage.screen_pixel_x)
	storage.screen_pixel_y = initial(storage.screen_pixel_y)
	storage.orient2hud()

/atom/movable/screen/close/proc/dismiss_window(mob/user)
	var/datum/component/storage/storage = master
	storage.hide_from(user)

/atom/movable/screen/close/Click(location, control, params)
	if(!can_move_window(usr))
		return
	var/list/modifiers = params2list(params)
	if(modifiers[SHIFT_CLICK])
		reset_window(usr)
	else if(modifiers[CTRL_CLICK])
		locked = !locked
		to_chat(usr, span_notice("Storage window [locked ? "" : "un"]locked."))
	else
		dismiss_window(usr)

/atom/movable/screen/close/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	var/mob/user = usr
	if(!can_move_window(user) || locked)
		return
	var/list/modifiers = params2list(params)
	var/list/coordinates = splittext(modifiers[SCREEN_LOC] || "", ",")
	if(length(coordinates) != 2)
		return
	var/list/x = splittext(coordinates[1], ":")
	var/list/y = splittext(coordinates[2], ":")
	var/list/size = getviewsize(user.client.view)
	var/icon_size = world.icon_size
	var/pixel_left = clamp((text2num(x[1]) - 1) * icon_size + text2num(LAZYACCESS(x, 2)), 0, max(0, size[1] - window_columns) * icon_size)
	var/pixel_top = clamp((text2num(y[1]) - 1) * icon_size + text2num(LAZYACCESS(y, 2)), min(window_rows, size[2] - 1) * icon_size, (size[2] - 1) * icon_size)
	position_window(user, FLOOR(pixel_left / icon_size, 1) + 1, FLOOR(pixel_top / icon_size, 1) + 1, pixel_left % icon_size, pixel_top % icon_size)

/atom/movable/screen/storage
	icon = 'modular_septic/icons/hud/quake/storage.dmi'
	icon_state = "background"
	alpha = 128
	var/atom/movable/screen/storage_hover/hovering

/atom/movable/screen/storage/Initialize(mapload, new_master)
	. = ..()
	hovering = new()

/atom/movable/screen/storage/Destroy()
	. = ..()
	qdel(hovering)

/atom/movable/screen/storage/MouseEntered(location, control, params)
	. = ..()
	if(!usr.client)
		return
	MouseMove(location, control, params)

/atom/movable/screen/storage/MouseExited(location, control, params)
	. = ..()
	if(!usr.client)
		return
	usr.client.screen -= hovering

/atom/movable/screen/storage/MouseMove(location, control, params)
	. = ..()
	if(!usr.client)
		return
	usr.client.screen -= hovering
	var/datum/component/storage/storage_master = master
	if(!istype(storage_master) || !(usr in storage_master.is_using) || !isliving(usr) || usr.incapacitated())
		return
	var/obj/item/held_item = usr.get_active_held_item()
	if(!held_item)
		return
	storage_master = storage_master.master()
	if(!storage_master.tetris)
		return
	var/list/modifiers = params2list(params)
	var/screen_loc = LAZYACCESS(modifiers, SCREEN_LOC)
	var/coordinates = storage_master.screen_loc_to_tetris_coordinates(screen_loc)
	if(!coordinates)
		return
	// this looks shit and you can't create paradoxes
	if(held_item == storage_master.parent)
		return
	if(storage_master.can_be_inserted(held_item, stop_messages = TRUE, user = usr, worn_check = TRUE, params = params, storage_click = TRUE))
		hovering.color = COLOR_LIME
	else
		hovering.color = COLOR_RED_LIGHT
	hovering.transform = matrix()
	var/scale_x = held_item.tetris_width/world.icon_size
	var/scale_y = held_item.tetris_height/world.icon_size
	hovering.transform = hovering.transform.Scale(scale_x, scale_y)
	var/translate_x = (world.icon_size/2)*((held_item.tetris_width/world.icon_size)-1)
	var/translate_y = (world.icon_size/2)*((held_item.tetris_height/world.icon_size)-1)
	hovering.transform = hovering.transform.Translate(translate_x, translate_y)
	hovering.screen_loc = storage_master.tetris_coordinates_to_screen_loc(coordinates)

	usr.client.screen |= hovering

/atom/movable/screen/storage_hover
	icon = 'modular_septic/icons/hud/quake/storage.dmi'
	icon_state = "white"
	plane = ABOVE_HUD_PLANE
	layer = 10
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	alpha = 96

/atom/movable/screen/storage/Adjacent(atom/neighbor)
	var/datum/component/storage/storage = master
	return ismob(neighbor) && (neighbor in storage?.is_using)

/atom/movable/screen/storage/MouseDropReceive(atom/dropped, mob/user, params)
	var/datum/component/storage/storage = master
	if(!(user in storage?.is_using) || user.active_storage != storage || user.incapacitated() || ismecha(user.loc) || world.time <= user.next_move)
		return
	if(dropped != user.get_active_held_item() || !user.CanReach(storage.parent, view_only = TRUE))
		return
	if(storage.tetris && !params2list(params)[SCREEN_LOC])
		return
	storage.attackby(storage.parent, dropped, user, params, TRUE)
