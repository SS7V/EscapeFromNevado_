# Combat: видимые объекты в `code/modules/**`

Партия охватывает предметы, машины, интерактивные конструкции и декор из `code/modules/`, найденные на семи уровнях Combat. В перевод вошли подписи, которые видит игрок. Исходные и итоговые строки приведены в [общем реестре](combat-objects.tsv).

## Примеры перевода

| Исходник | Контекст | Английский текст → русский текст | Статус |
|---|---|---|---|
| `code/modules/projectiles/ammunition/_ammunition.dm` | Обычная и отстрелянная гильза, 11 и 136 размещений | `bullet casing` → `гильза`; динамический суффикс ` This one is spent.` → ` Эта гильза отстреляна.` | Переведено; условие `loaded_projectile` сохранено |
| `code/modules/paperwork/paper.dm`, `paperbin.dm` | Бумага (11), лотки (31) | `paper` → `бумага`; `paper bin` → `лоток для бумаги` | Переведено |
| `code/modules/library/lib_items.dm`, `random_books.dm` | Случайные книжные шкафы (21), включая категории | `bookcase` → `книжный шкаф`; `A great place for storing knowledge.` → `Отличное место для хранения знаний.`; подписи категорий шкафов переведены | Переведено |
| `code/modules/reagents/reagent_containers/glass.dm` | Химические стаканы, включая большой (4 и 7) | `beaker` → `химический стакан`; описание вместимости до 50 единиц переведено; `large beaker` → `большой химический стакан` | Переведено |
| `code/modules/projectiles/guns/ballistic/toy.dm` | Игрушечный дробовик (9) | `foam force shotgun` → `дробовик Foam Force` | Переведено; бренд сохранён, описание уже было русским |
| `code/modules/food_and_drinks/drinks/drinks.dm` | Кофейный напиток (3) | Описание о высокой температуре напитка переведено | Переведено; имя бренда Robust сохранено |
| `code/modules/hydroponics/hydroitemdefines.dm` | Бутылка питательного раствора (7) | `bottle of nutrient` → `бутылка питательного раствора` | Переведено |
| `code/modules/mining/equipment/survival_pod.dm` | Видимый маленький вентилятор (57) | `tiny fan` → `маленький вентилятор` | Переведено; тип видимый, не относится к `/invisible` |

## Оставшиеся строки

Для оставшихся английских `name` и `desc` используй статус `candidate` и префикс `code/modules/` в реестре. У динамических имён, названий моделей и строк, используемых как ключи, сначала проверь место вывода и потребителей.

Проверка: `git diff --check -- code/modules`.

## Дополнительно переведено в следующем проходе

| Исходник | Контекст | Английский текст → русский текст | Статус |
|---|---|---|---|
| `code/modules/projectiles/boxes_magazines/_box_magazine.dm` | Описания коробок и магазинов (много размещений) | `A box of ammo.` → `Коробка с боеприпасами.` | Общий desc, наследуемый кандидатами |
| `code/modules/reagents/reagent_dispenser.dm` | Бак воды, топливный бак, бак для перцового баллончика, кулер и пивная бочка | Названия и описания баков/дозаторов переведены; ирония сохранена | Переведено |
| `code/modules/reagents/reagent_containers/syringes.dm` | Контрабандные шприцы (много размещений) | `unlabeled syringe` → `безымянный шприц`; `A syringe containing some sort of unknown chemical cocktail.` → `Шприц с неизвестным коктейлем химикатов.` | Общие наследуемые поля |
| `code/modules/food_and_drinks/food/condiment.dm` | Солонка, перечница, соус барбекю, майонез и качественное масло | Названия и описания предметов приправ переведены | Переведено |
| `code/modules/food_and_drinks/drinks/drinks/bottle.dm` | Пиво, алкогольные бутылки, бренды Uncle Git, Tunguska, Badminka, Rabid Bear, Doublebeard и Eau d' Dandy | Общие названия/описания переведены; названия продуктов и бренды сохранены | Переведено |
| `code/modules/food_and_drinks/drinks/drinks.dm` | Кофе Robust, чай Duke Purple, шейкер, чашка, бутылка-реликвия | Переведены подписи; бренды сохранены, динамическое имя реагента в описании реликвии оставлено | Переведено |
| `code/modules/photography/photos/frame.dm`, `album.dm` | Доска почёта и фотоальбомы | `distinguished crew display` → `доска почёта экипажа`; переведены описания и базовое имя фотоальбома; Syndicate → Синдикат | Переведено |
| `code/modules/research/stock_parts.dm`, `power/cell.dm` | Сканирующий модуль, микроманипулятор, микролазер, контейнер материи, энергоячейки | Названия и описания деталей переведены | Переведено; имена не используются как ключи |
| `code/modules/vehicles/mecha/mech_bay.dm`, `reagents/chemistry/machinery/chem_dispenser.dm`, `chem_heater.dm`, `security_levels/keycard_authentication.dm` | Зарядный порт меха, консоли и химическое оборудование | Названия и описания машин переведены | Переведено; действия и идентификаторы не менялись |
| `code/modules/paperwork/ticketmachine.dm` | Аппарат талонов | Название и описание переведены | Переведено |
| `code/modules/hydroponics/grown/banana.dm`, `flowers.dm` | Банан, миман, колокольчик, подсолнух | Имена и описания переведены | Переведено |
| `code/modules/art/paintings.dm`, `recycling/conveyor2.dm` | Холст, мольберт, конвейер и односторонний переключатель | Подписи переведены; формат размера холста сохранён | Переведено |
| `code/modules/power/cable.dm`, `wiremod/core/integrated_circuit.dm` | Катушка кабеля и интегральная схема | Имена/описания переведены | Переведено; идентификаторы компонентов не менялись |
| `code/modules/research/anomaly/explosive_compressor.dm`, `ruins/objects_and_mobs/sin_ruins.dm`, `shuttle/special.dm`, `holodeck/items.dm` | Компрессор имплозии, объекты руин, серп и молот, баскетбольное кольцо | Имена/описания переведены | Переведено |
| `code/modules/reagents/reagent_containers/pill.dm` | Таблетка цианида | `cyanide pill` → `таблетка цианида`; `Don't swallow this.` → `Не глотать.` | Переведено |

## Непереведённые случаи и исключения

- `/obj/item/toy/beach_ball/holoball` в `code/modules/holodeck/items.dm`: имя `basketball` переведено, описание `Here's your chance, do your dance at the Space Jam.` оставлено. Это строка из песни; перевод не добавлялся.
- `/obj/item/reagent_containers/pill/maintenance` в `code/modules/reagents/reagent_containers/pill.dm`: кандидатный статический текст перекрывается при `Initialize()` случайным выбором из `names` и `descs`. Эти динамические варианты не были изменены, чтобы не расширять задачу за строки TSV и не затрагивать случайную выдачу.
- `/obj/effect/mob_spawn/**` в `code/modules/awaymissions/corpse.dm`: кандидатные имена `Mob Spawner`, `Clown`, `Assistant`, `Cargo Tech` относятся к техническим точкам создания мобов, а не к размещённым видимым предметам/машинам; пропущены.
- Потребитель `/obj/item/integrated_circuit.name`: имя схемы и описание используются как пользовательский текст; `display_name` и имена портов/компонентов не менялись.
- Общее исключение: надписи брендов и имена производителей оставлены в исходном написании; строки `name`, для которых найден потребитель в логике, не переводились.

Проверка этой партии: `git diff --check -- code/modules docs/translation/combat-objects-modules.md`. TSV не изменялся.

## Короткая финальная пачка

| Исходник | Контекст | Английский текст → русский текст | Статус |
|---|---|---|---|
| `code/modules/recycling/disposal/bin.dm` | Установка утилизации (6 размещений) | `disposal unit` → `установка утилизации` | Переведено; `name` используется как подпись объекта |
| `code/modules/mining/abandoned_crates.dm` | Запертый заброшенный ящик (5) | `abandoned crate` → `заброшенный ящик` | Переведено |
| `code/modules/paperwork/photocopier.dm` | Копировальный аппарат (2) | `photocopier` → `копировальный аппарат`; описание назначения переведено | Переведено |
| `code/modules/projectiles/boxes_magazines/ammo_boxes.dm` | Скорозарядник (.357) (2) | `speed loader (.357)` → `скорозарядник (.357)`; описание быстрой перезарядки переведено | Переведено; калибр сохранён |
| `code/modules/photography/photos/photo.dm` | Переносимый снимок (5) | `photo` → `фотография` | Переведено |
| `code/modules/vending/cigarette.dm` | Пляжный автомат (1) | `Now with extra premium products!` → `Теперь с ещё более премиальными товарами!` | Переведено; имена ShadyCigs Deluxe/Ultra сохранены как торговые марки |

В свежем TSV отдельно оставлены без изменения маркировки `ShadyCigs Deluxe` и `ShadyCigs Ultra` (бренды), имена Mob Spawner и Clown у технических `/obj/effect/mob_spawn/**`. Имя `APC Copy` в `code/modules/power/apc.dm` не тронуто: его использует `findtext(occupier.name, "APC Copy")`.

Обновление: статические и случайные подписи maintenance pill переведены; динамический случай больше не является остатком. Логику, вероятность 30%, тип реагента, награду и TGUI не менял.
