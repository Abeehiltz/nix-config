---
name: home-assistant-conventions
description: Use whenever creating or editing Home Assistant automations, scripts or helpers for Elizabeth's home: naming, categories, labels, icons, areas, notifications, presence and Donetick conventions.
---

# Home Assistant conventions (Elizabeth's home)

Apply these on top of the Home Assistant best-practices skill (load that first via `ha_get_skill_guide`). Every new automation must leave this workflow fully organised: **name, category, labels, icon, area (when applicable)**. Do not report an automation as done until all of these are set.

## 1. Before writing anything

1. List existing categories (`ha_config_get_category` for `automation`, and `script` / `helpers` if relevant) and labels (`ha_config_get_label`). IDs below may drift; always confirm against the live list.
2. Search for existing automations touching the same entities (`ha_search`) so you extend rather than duplicate.
3. Check whether a helper, script or Donetick task already exists for the job.

## 2. Naming

- Format: `<Area or Subject> – <What> on/at/when <Trigger>`, Title Case, with an en dash ` – ` (not a hyphen).
  - Examples in use: `Bedroom – Lights on Presence`, `Living Room – Close Shutters at Sunset`, `Living Room – TV Ambiance (Apple TV)`, `Sleep Mode – Sync Adaptive Lighting`, `Princess – Clean When I Leave Home`.
- Prefix is the room for room-bound automations, or the device / mode name for whole-home ones (e.g. `Princess` for the robot vacuum, `Sleep Mode`).
- Always add a `description:` explaining intent, and `note:` on non-obvious triggers/conditions/actions.
- Scripts and helpers follow the same prefix (e.g. `Princess – daily clean`, `Princess next mode`).

## 3. Category = what TRIGGERS the automation (exactly one)

| Category | Icon | Use for | ID (verify) |
|---|---|---|---|
| Presence | mdi:walk | motion/occupancy sensors, person home/away, zone enter/leave | 01KP8D5CN9Y688H2P5CGTX4TXM |
| Sun | mdi:weather-sunset-up | sunrise/sunset/elevation | 01M81NGMGPV7SQQDD74YHZ1W7S |
| Mode change | mdi:toggle-switch-outline | sleep mode and other mode/input_boolean switches | 01M0TRTHQAPYCDMMAQ1MX0XGRB |
| Media | mdi:television-play | TV / media player state | 01M8WEXEJTSQV820BAM14V0M0Z |
| Schedule | mdi:clock-outline | fixed times, daily resets, time-of-day check-ins | 01M8YXH6TYJA8V2RAB7WD2TWVN |
| Device state | mdi:state-machine | reacting to an appliance/device or counter state, notification-action handlers | 01M8YXH7467VSVV5M9GN27ZHFA |

If none fits, create a new automation category (name + mdi icon) in the same spirit (a trigger type, not a device), tell the user, and add it to this table next time the skill is updated. Assign with `ha_set_entity(categories={"automation": "<id>"})`.

## 4. Labels = what the automation CONTROLS (+ Presence when presence-driven)

| Label (id) | Color | Meaning |
|---|---|---|
| Lights (`lights`) | orange | lights and automations controlling lights |
| Shutters (`shutters`) | amber | shutters/blinds and their automations |
| Media (`media`) | blue | TV/media players and automations reacting to them |
| Presence (`presence`) | light-green | presence sensors and presence-based automations |
| Vacuum (`vacuum`) | blue-grey | robot vacuum Princess and its automations/helpers |
| Plugs (`plugs`) | red | smart plugs |
| group (`group`) | purple | groups of appliances controlled together (devices/groups, not automations) |

Rules:
- Add one label per kind of device the automation acts on (e.g. TV ambiance = `lights` + `media`).
- Add `presence` too when the trigger is presence-based (e.g. `lights` + `presence`).
- Also put the device label on the scripts and helpers that belong to the workflow, and on the main device entity if it lacks it, so filtering by the label shows the whole workflow.
- New device type with no label → create one with name, colour, mdi icon and a description in the pattern "<Things>, and automations controlling them".

## 5. Icons and areas

- Give each automation a distinct mdi icon that hints at its job (`ha_set_entity(icon=...)`), e.g. mdi:ceiling-light-multiple, mdi:robot-vacuum-alert, mdi:water-alert, mdi:restore-clock.
- Set `area_id` to the room the automation acts in (bedroom, hallway, living_room, kitchen, bathroom). Whole-home automations (vacuum, sleep mode) get no area.

## 6. House facts to reuse

- Person: `person.elizabeth` (Wi-Fi tracker on the MikroTik network + companion app). For leaving home use `zone.left` on `zone.home` with a ~2 min dwell to absorb Wi-Fi blips; for arriving use `zone.entered` or a state trigger to `home`.
- Notifications: `notify.mobile_app_iphone_liz` (iPhone; iPad is `notify.mobile_app_ipadliz`). Always set a `tag` (`<subject>-<purpose>`), use `push: interruption-level: passive` for FYI messages, and prefix actionable-notification action IDs with the subject in caps (e.g. `PRINCESS_RUN_NOW`) so they never collide.
- Presence lights all come from one blueprint: extend via the blueprint inputs, don't take control unless asked.
- Robot vacuum: `vacuum.princess` (Ecovacs Deebot T30 Pro Omni). Work mode via `select.princess_work_mode`; room segments are mapped to HA areas, so use `vacuum.clean_area` with `cleaning_area_id`. `event.princess_last_job` does not fire reliably; detect runs from the vacuum state.
- Living room ceiling light follows sun elevation + lux, not fixed times.

## 7. Donetick link

- Chores live in self-hosted Donetick, connected to HA (`donetick.*` services) and to Claude (Donetick tools).
- When an automation should create a chore, prefer one dormant one-time chore that HA reactivates with `donetick.update_task` (`force_unarchive: true`, `due_date`) and completes with `donetick.complete_task`, instead of creating duplicates each time. Create it with the right room label and leave it archived until needed.
- Donetick labels in use: Kitchen, Bathroom, Bedroom, Whole apartment, Laundry, Robot vacuum, Maintenance, Trash. Weekday chores due in the evening; monthly chores and laundry on weekends.

## 8. Wrap-up checklist (every time)

- [ ] Name follows the pattern; description + notes present
- [ ] Exactly one category assigned
- [ ] Device label(s) (+ `presence` if presence-triggered) assigned
- [ ] Icon set; area set or deliberately left empty
- [ ] Related scripts/helpers/device labelled
- [ ] Helpers have no `initial:` when their value must survive restarts
- [ ] Automation shows state `on` (not `unavailable`) after saving
- [ ] Tell the user which category/labels were used and anything newly created
