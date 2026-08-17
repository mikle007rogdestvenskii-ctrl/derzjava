# Архитектура 0.7

## Core
- Game.gd — единое состояние партии.
- Data.gd — загрузка JSON.
- SaveManager.gd — persistence.

## Systems
Каждая система отвечает за одну область:
- EconomySystem
- CitySystem
- SmugglingSystem
- DiplomacySystem
- WarfareSystem
- EventSystem
- AISystem

## Data
Контент находится в JSON:
- technologies.json
- goods.json
- governments.json
- laws.json
- events.json

## Правило расширения

Если добавляется новая механика:
1. создать отдельный `*System.gd`;
2. добавить необходимые данные в `data/`;
3. подключить систему в `Game.gd`;
4. добавить отдельную UI-панель/вкладку;
5. добавить сохранение новых полей в `Game.state`;
6. проверить ход, загрузку и Android export.

Не смешивать расчёты экономики с UI.

## Roadmap после 0.7
- полноценная карта провинций;
- больше цивилизаций;
- фракции населения;
- полноценные законы и последствия;
- дипломатические договоры;
- осады;
- торговые маршруты;
- более глубокие события;
- улучшенный AI;
- release/AAB pipeline.
