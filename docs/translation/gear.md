# Снаряжение Combat

Партия: фактическая стартовая выдача гакстера-мародёра, инборна, деноминатора и деноминатора с дробовиком. Выдача прослежена в `modular_septic/code/modules/job/gakster.dm`, `inborn.dm` и `denominator.dm`. В наборе гакстера учитываются обе сумки, 7 исходов выбора оружия (у седьмого три варианта), запасные патроны, чёрная смола, фонарь, три возможных уровня бронежилета, два уровня шлема и балаклава. Содержимое других ролей фиксировано.

## Извлечённые строки

В колонке «Контекст» указаны роль и предмет, где строка видна при экипировке или осмотре. Пути сокращены относительно корня репозитория. Марки и модели оставлены в исходном написании.

| Исходная строка | Контекст | Файл | Статус |
|---|---|---|---|
| `Abyss Armaments Due Diligence` | Гакстер, основной случайный ствол; к названию добавлено «Винтовка» | `modular_septic/code/modules/projectiles/guns/ballistic/rifle.dm` | Переведено |
| `Judgement semi-automatic designated marksman rifle` | Гакстер, основной случайный ствол | `modular_septic/code/modules/projectiles/guns/ballistic/rifle.dm` | Переведено; Judgement сохранено |
| `Dreaderson "Brass Rain" bolt-action rifle` | Гакстер, основной случайный ствол | `modular_septic/code/modules/projectiles/guns/ballistic/rifle.dm` | Переведено; марка и модель сохранены |
| `Bolsa R6 submachine gun` | Гакстер, основной случайный ствол | `modular_septic/code/modules/projectiles/guns/ballistic/smg.dm` | Переведено; Bolsa R6 сохранено |
| `Shottex CQB shotgun` | Гакстер, основной случайный ствол | `modular_septic/code/modules/projectiles/guns/ballistic/shotgun.dm` | Переведено; Shottex сохранено |
| `Cold 1911` | Гакстер, вариант оружия в седьмой ветке | `modular_septic/code/modules/projectiles/guns/ballistic/pistol.dm` | Переведено; Cold 1911 сохранено |
| `Gosma-17 9mm pistol` | Гакстер, вариант оружия в седьмой ветке | `modular_septic/code/modules/projectiles/guns/ballistic/pistol.dm` | Переведено; Gosma-17 сохранено |
| `.500 Poppy Revolver` | Гакстер, вариант оружия в седьмой ветке | `modular_septic/code/modules/projectiles/guns/ballistic/revolver.dm` | Переведено; Poppy сохранено |
| `Abyss-Platform universal magazine (5.45x39)` | Гакстер, четыре запасных магазина к Abyss | `modular_septic/code/modules/projectiles/boxes_magazines/external/rifle.dm` | Переведено; Abyss сохранено |
| `R6 Submachine Gun magazine (9mm)` | Гакстер, четыре запасных магазина к Bolsa | `modular_septic/code/modules/projectiles/boxes_magazines/external/smg.dm` | Переведено; R6 сохранено |
| `12 gauge buckshot` | Гакстер, шесть коробок патронов к дробовику Shottex | `modular_septic/code/modules/projectiles/boxes_magazines/ammo_stack_types.dm` | Переведено |
| `4 gauge buckshot` | Гакстер, шесть коробок патронов к дробовику ДС-4 | `modular_septic/code/modules/projectiles/boxes_magazines/ammo_stack_types.dm` | Переведено |
| `Lampiao marksman rifle magazine (7.62x54R)` | Гакстер, четыре магазина к Judgement | `modular_septic/code/modules/projectiles/boxes_magazines/external/rifle.dm` | Переведено; Lampiao сохранено |
| `276 Federson rounds` | Гакстер, шесть коробок патронов к Dreaderson | `modular_septic/code/modules/projectiles/boxes_magazines/ammo_stack_types.dm` | Переведено; Federson сохранено |
| `pistol magazine (.45)` | Гакстер, карманный магазин к Cold 1911 | `modular_septic/code/modules/projectiles/boxes_magazines/external/pistol.dm` | Переведено |
| `Gosma-17 magazine (9mm)` | Гакстер, карманный магазин к Gosma-17 | `modular_septic/code/modules/projectiles/boxes_magazines/external/pistol.dm` | Переведено; Gosma-17 сохранено |
| `500 magnum rounds` | Гакстер, боезапас к Poppy | `modular_septic/code/modules/projectiles/boxes_magazines/ammo_stack_types.dm` | Переведено |
| `Solitario-SD Inseguro R7 "Saber" submachine gun` | Деноминатор, оружие в разгрузке | `modular_septic/code/modules/projectiles/guns/ballistic/smg.dm` | Переведено; маркировка сохранена |
| `An integrally suppressed version of the Solitario, changed post-factory to be chambered in .380, however. This has made the drum mags incompatible.` | Осмотр оружия деноминатора | `modular_septic/code/modules/projectiles/guns/ballistic/smg.dm` | Переведено |
| `R8 Submachine Gun magazine (.380 ACP)` | Деноминатор, три магазина в сумке и один в кармане | `modular_septic/code/modules/projectiles/boxes_magazines/external/smg.dm` | Переведено; R8 сохранено |
| `Riot-S12 "Special"` | Деноминатор с дробовиком, оружие в разгрузке | `modular_septic/code/modules/projectiles/guns/ballistic/shotgun.dm` | Уже русское описание; имя модели сохранено |
| `Loucura type IV armored denominator suit` | Деноминатор, бронекостюм | `modular_septic/code/modules/clothing/suits/antagonist.dm` | Переведено; Loucura сохранено |
| `Loucura type IV armored shotgunner denominator suit` | Деноминатор с дробовиком, бронекостюм | `modular_septic/code/modules/clothing/suits/antagonist.dm` | Переведено; Loucura сохранено |
| `A type IV full body armored suit for protection against unknown forces, fire, and high-powered energy firearms.` | Осмотр бронекостюма деноминатора | `modular_septic/code/modules/clothing/suits/antagonist.dm` | Переведено |
| `A type IV full body armored suit for protection against unknown forces, fire, and high-powered energy firearms. This belongs to the shotgunner squad.` | Осмотр бронекостюма деноминатора с дробовиком | `modular_septic/code/modules/clothing/suits/antagonist.dm` | Переведено |
| `darkened denominator's armored face cover` | Деноминатор, маска-шлем | `modular_septic/code/modules/clothing/head/antagonist.dm` | Переведено |
| `A mask with some ceramic plating put underneath the metal surface; classified under type IV ballistic protection.` | Осмотр маски-шлема деноминатора | `modular_septic/code/modules/clothing/head/antagonist.dm` | Переведено |
| `darkened denominator shotgunner armored face cover` | Деноминатор с дробовиком, маска-шлем | `modular_septic/code/modules/clothing/head/antagonist.dm` | Переведено |
| `A mask with some ceramic plating put underneath the metal surface; classified under type IV ballistic protection, this one belongs to the shotgunner squad.` | Осмотр маски-шлема деноминатора с дробовиком | `modular_septic/code/modules/clothing/head/antagonist.dm` | Переведено |
| `sickly-purple jumpsuit` | Инборн, форма | `modular_septic/code/modules/clothing/under/antagonist.dm` | Переведено |
| `A jumpsuit in a dark color of purple with light ballistic protection used for and exclusively by the DEATH SEC Unit.` | Осмотр формы инборна и деноминатора | `modular_septic/code/modules/clothing/under/antagonist.dm` | Переведено; DEATH SEC сохранено |
| `denominators uniform` | Деноминатор, форма | `modular_septic/code/modules/clothing/under/antagonist.dm` | Переведено |
| `type II armor vest` | Гакстер, случайный бронежилет | `modular_septic/code/modules/clothing/suits/armor.dm` | Переведено |
| `"Escapador" type III+ armor vest` | Гакстер, случайный бронежилет | `modular_septic/code/modules/clothing/suits/armor.dm` | Переведено; Escapador сохранено |
| `"Defesa Total" type IV armor vest` | Гакстер, случайный плитоносец | `modular_septic/code/modules/clothing/suits/armor.dm` | Переведено; Defesa Total сохранено |
| `"Evacuador" type III+ ballistic helmet` | Гакстер, случайный шлем | `modular_septic/code/modules/clothing/head/helmet.dm` | Переведено; Evacuador сохранено |
| `"Touro-5" type IV heavy ballistic helmet` | Гакстер, случайный шлем | `modular_septic/code/modules/clothing/head/helmet.dm` | Переведено; Touro-5 сохранено |
| `darkened satchel` | Гакстер и деноминатор, сумка | `modular_septic/code/game/objects/items/storage/backpack.dm` | Переведено |
| `A satchel used exclusively for storing tactical equipment, grenades, medical equipment, and small firearms.` | Осмотр сумки | `modular_septic/code/game/objects/items/storage/backpack.dm` | Переведено |
| `Chestrig` | Гакстер, случайная сумка-разгрузка | `modular_septic/code/game/objects/items/storage/backpack.dm` | Переведено |
| `jackboots` | Все четыре роли, ботинки | `modular_septic/code/modules/clothing/shoes/boots.dm` | Переведено |
| `I got these new steel toed boots. I don't know how much i'm gonna wear them, but might just wear them so i don't stub my toes.` | Осмотр ботинок | `modular_septic/code/modules/clothing/shoes/boots.dm` | Переведено; сохранена бытовая интонация |
| `balaclava` | Гакстер, случайная маска | `modular_septic/code/modules/clothing/masks/_mask.dm` | Переведено |
| `black gloves` | Все четыре роли, перчатки | `code/modules/clothing/gloves/color.dm` | Переведено |
| `night vision goggles` | Деноминатор и деноминатор с дробовиком, очки | `code/modules/clothing/glasses/_glasses.dm` | Переведено |
| `You can totally see in the dark now!` | Осмотр очков ночного видения | `code/modules/clothing/glasses/_glasses.dm` | Переведено |
| `Captagon medipen` | Гакстер, случайный запасной стимулятор в сумке | `modular_septic/code/modules/reagents/reagent_containers/blacktar.dm` | Переведено; Captagon сохранено |
| `red keycard` | Деноминатор и деноминатор с дробовиком, ключ-карта в сумке | `modular_septic/code/modules/events/denominator.dm` | Переведено |
| `A highly valuable, sleek, red keycard.` | Осмотр красной ключ-карты | `modular_septic/code/modules/events/denominator.dm` | Переведено |
| `yellow keycard` | Инборн, карманная ключ-карта | `modular_septic/code/modules/events/denominator.dm` | Переведено |
| `Nevermind.` | Осмотр ключ-карты инборна | `modular_septic/code/modules/events/denominator.dm` | Переведено |

## Уже русские строки и остатки

У основного оружия гакстера уже были русские описания: Abyss (в том числе резьба на дульном тормозе), Bolsa, дробовик Shottex, ДС-4, Judgement, Dreaderson, Cold 1911 и Gosma-17. Уже переведены описания фонаря, чёрных перчаток, бронежилетов, шлемов, дробовика Riot-S12 и дубинки деноминатора. Их формулировки в исходниках сохранены.

Остаток: описание балаклавы задано строкой `TOXIN` в `modular_septic/code/modules/clothing/masks/_mask.dm`; оставлено без изменения как возможная маркировка. Имена `/datum/outfit` в ролевых файлах не менялись: это служебные подписи наборов, не имя предмета экипировки. Вне партии остальное снаряжение Combat, которое не входит в стартовую выдачу этих четырёх ролей.
