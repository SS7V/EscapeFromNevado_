/obj/item/ammo_casing/batteries
    name = "двойная батарейка"
    desc = "Наконец-то я смогу починить этот чёртов газоанализатор."
    icon = 'modular_septic/icons/obj/items/ammo/batteries.dmi'
    world_icon_state = 'modular_septic/icons/obj/items/ammo/batteries.dmi'
    icon_state = "BB"
    base_icon_state = "BB"
    world_icon_state = "BB"
    caliber = CALIBER_BATTERY
    projectile_type = /obj/projectile/bullet/p50
    bounce_sound = list('modular_septic/sound/weapons/guns/pistol/pistol_shell1.wav', 'modular_septic/sound/weapons/guns/pistol/pistol_shell2.wav', 'modular_septic/sound/weapons/guns/pistol/pistol_shell3.wav')
    bounce_volume = 35
    stack_type = /obj/item/ammo_box/magazine/ammo_stack/batteries
    w_class = WEIGHT_CLASS_TINY

/obj/item/ammo_casing/batteries/bigvolt
    name = "одинарная батарейка"
    desc = "Здоровенная батарейка."
    icon = 'modular_septic/icons/obj/items/ammo/batteries.dmi'
    world_icon_state = 'modular_septic/icons/obj/items/ammo/batteries.dmi'
    icon_state = "AA"
    base_icon_state = "AA"
    world_icon_state = "AA"
    caliber = CALIBER_BATTERY
    projectile_type = /obj/projectile/bullet/p50
    bounce_sound = list('modular_septic/sound/weapons/guns/pistol/pistol_shell1.wav', 'modular_septic/sound/weapons/guns/pistol/pistol_shell2.wav', 'modular_septic/sound/weapons/guns/pistol/pistol_shell3.wav')
    bounce_volume = 35
    stack_type = null
    w_class = WEIGHT_CLASS_TINY
