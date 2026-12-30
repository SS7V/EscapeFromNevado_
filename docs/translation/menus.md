# Меню игрока: извлечение и статус

Партия охватывает лобби, вход в раунд, наблюдение и верхний уровень настроек. Активный поздний вход переопределён в `modular_septic/code/modules/mob/dead/new_player/new_player.dm`. Кнопки HUD — графические иконки без текстовых подписей. В меню персонажа активны `MainPage`, `SpeciesPage`, `QuirksPage`, `AugmentsPage`, `BackgroundPage`; `JobsPage` закомментирован.

| Исходная строка / кандидат | Контекст показа | Источник | Статус |
|---|---|---|---|
| `Are you sure you wish to observe? You will not be able to play this round!`; `Observer freelook is currently disabled.` | подтверждение перехода в наблюдатели | `code/modules/mob/dead/new_player/new_player.dm` | переведено; alert-кнопки и сравнение ответа используют `Да` / `Нет` |
| `Choose Profession`; статус запрета входа; `Round Duration`; эвакуационные сообщения; `No positions open.` | активный поздний вход | `modular_septic/code/modules/mob/dead/new_player/new_player.dm` | переведены, заголовок — «Выбор роли» |
| `Gakster Scavenger`, `Denominator`, `Denominator Shotgunner`, `Inborn`; `Gaksters`, `Denominators`, `Creaturas` | подписи особых ролей и фракций в позднем входе | там же, display helpers | локализованы. `SelectedJob` по-прежнему получает исходный `job_datum.title`; обычные роли остаются как в исходнике |
| `[jobtitle] is available/unavailable`, banned, playtime, age, capacity, quirk/species/language errors | объяснение недоступности роли | `code/modules/mob/dead/new_player/new_player.dm`, `get_job_unavailable_error_message()` | переведены; динамический ключ роли сохранён |
| `You are next in line...`, `There are [n] players...`, `You have been added to the queue...` | очередь на поздний вход | `code/_onclick/hud/new_player.dm` | переведены; позиция очереди сохранена |
| `Character Preferences`, `General`, `Augments`, `Background`, `New Character` | окно настройки персонажа и пустой слот | `tgui/packages/tgui/interfaces/PreferencesMenu/CharacterPreferenceWindow.tsx` | переведены |
| `Game Preferences`, `Settings`, `Keybindings` | окно настроек игры | `tgui/packages/tgui/interfaces/PreferencesMenu/GamePreferenceWindow.tsx` | переведены |
| `Rotate Left/Right`, `Current Augments`, customization points, quirks validation/loading | прямые подписи открываемых страниц персонажа | `PreferencesMenu/MainPage.tsx`, `AugmentsPage.tsx`, `BackgroundPage.tsx`, `QuirksPage.tsx` | переведены |
| подписи sound, UI/video effects, OOC и Runechat | частые настройки звука, экрана и чата | `tgui/.../PreferencesMenu/preferences/features/game_preferences/` | переведена часть подписей и категорий; feature ids и значения выбора не менялись |
| `Ready`, `Join Game`, `Observe`, `Settings`, crew manifest, changelog | графические кнопки HUD | `code/_onclick/hud/new_player.dm`, `icons/hud/lobby/*.dmi` | видимых текстовых строк в DM нет; изображения не менялись |
| `JobsPage`: `Off`, `Low`, `Medium`, `High`, job names, jobless-role options | приоритеты ролей | `tgui/.../PreferencesMenu/JobsPage.tsx` | остаток: экран выключен в активном окне; файл не менялся |
| остальные preference feature names/descriptions/options, включая настройки персонажа и виды | настройки игрока/персонажа | `tgui/.../PreferencesMenu/preferences/features/**`, `MainPage.tsx`, `SpeciesPage.tsx` и дочерние страницы | остаток: нужен полный обход динамически генерируемых подписей |
| Keybinding names and command help | настройки управления и справка команд | `PreferencesMenu/KeybindingsPage.tsx`, client verb definitions | вне перевода по правилам: команды и справка команд сохраняются |
| Admin preferences and admin UI | административные настройки | `preferences/features/game_preferences/admin.tsx` и admin-only источники | намеренно не переводились |

## Проверки

- `git diff --check` и сборка TGUI прошли.
- ESLint показал два прежних замечания в `MainPage.tsx` для `handleRotate` и `handleOpenSpecies`. Оба воспроизводятся на версии из `HEAD`.
- Визуальная проверка в клиенте остаётся отдельным шагом.
