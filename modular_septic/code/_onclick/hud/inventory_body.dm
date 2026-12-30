/// The portrait and its hit regions share the same south-facing pose and transform.
/datum/hud/proc/show_inventory_body(mob/living/carbon/human/user)
	var/atom/movable/screen/inventory_portrait/portrait = new
	portrait.icon = user.icon
	portrait.icon_state = user.icon_state
	portrait.overlays = user.overlays.Copy()
	portrait.transform = matrix().Scale(3)
	var/list/elements = list(portrait)
	var/static/list/target_zones = list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_HEAD)
	for(var/zone in target_zones)
		var/obj/item/bodypart/limb = user.get_bodypart(zone)
		if(!limb)
			continue
		var/list/limb_images = limb.get_limb_icon()
		var/image/limb_image = LAZYACCESS(limb_images, 1)
		if(!limb_image?.icon)
			continue
		var/atom/movable/screen/inventory_portrait/region/region = new
		region.hud = src
		region.body_zone = zone
		region.name = parse_zone(zone)
		region.icon = limb_image.icon
		region.icon_state = limb_image.icon_state
		region.transform = portrait.transform
		elements += region
	return elements

/atom/movable/screen/inventory_portrait
	screen_loc = "CENTER,CENTER"
	dir = SOUTH
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = PIXEL_SCALE
	layer = 2

/atom/movable/screen/inventory_portrait/region
	mouse_opacity = MOUSE_OPACITY_ICON
	alpha = 1
	color = "#82ff70"
	layer = 3
	var/body_zone

/atom/movable/screen/inventory_portrait/region/proc/is_owner(mob/user)
	return user && user == hud?.mymob && user.client && (src in user.client.screen)

/atom/movable/screen/inventory_portrait/region/MouseEntered(location, control, params)
	. = ..()
	if(is_owner(usr))
		alpha = 175

/atom/movable/screen/inventory_portrait/region/MouseExited(location, control, params)
	. = ..()
	alpha = initial(alpha)

/atom/movable/screen/inventory_portrait/region/Click(location, control, params)
	if(is_owner(usr))
		apply_to_body(usr, params)

// Screen objects have no world location. The regular drop path checks adjacency
// before dispatching MouseDropReceive, so only expose this region to its owner.
/atom/movable/screen/inventory_portrait/region/Adjacent(atom/neighbor, atom/target, atom/movable/mover)
	return ismob(neighbor) && is_owner(neighbor)

/atom/movable/screen/inventory_portrait/region/MouseDropReceive(atom/dropping, mob/living/carbon/human/user, params)
	if(!is_owner(user) || !isitem(dropping) || user.incapacitated() || !user.is_holding(dropping))
		return
	if(user.get_active_held_item() != dropping)
		user.swap_hand(user.get_held_index_of_item(dropping))
	if(user.get_active_held_item() == dropping)
		apply_to_body(user, params)

/atom/movable/screen/inventory_portrait/region/proc/apply_to_body(mob/living/carbon/human/user, params)
	if(!user.get_bodypart(body_zone) || user.incapacitated())
		return
	var/atom/movable/screen/zone_sel/selector = hud.zone_select
	if(selector?.set_selected_zone(body_zone, user))
		user.ClickOn(user, params)
