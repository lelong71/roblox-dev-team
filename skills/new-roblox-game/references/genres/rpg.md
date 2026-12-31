# Genre playbook: RPG (action / progression)

## Core systems
- **Stats and progression**: level, XP curve, base stats, derived stats, scaling formulas. Keep formulas in pure modules with unit tests.
- **Combat**: hit detection, abilities with cooldowns/costs, status effects, damage types, aggro/AI. Decide melee vs ranged vs ability-based early; it drives networking.
- **Items and inventory**: item definitions (data-driven), rarity, stacking, equipment slots, crafting, loot tables.
- **Quests and dialogue**: quest state machine, objectives, rewards, NPC dialogue trees.
- **World**: zones, spawners, enemies, bosses, dungeons/instances, respawn rules.
- **Social**: parties, trading, guilds (each adds exploit surface; scope carefully).

## Common patterns on Roblox
- Server owns all stats, health, inventory, and cooldowns. Client sends intent ("use ability 3 toward direction D"), server validates range, cost, cooldown, and line of sight, then applies results.
- Data-driven content: items, enemies, abilities, and quests in typed ModuleScripts/config tables so designers can add content without code changes.
- Use `CollectionService` tags for enemies/interactables and Attributes for replicated lightweight state.
- Client-side prediction for ability casts and movement with server reconciliation; keep hit resolution on the server (or server-validated with lag compensation window).
- Combat feel (hit-stop, camera shake, animation cancel windows) is client polish; keep outcomes server-side.

## Pitfalls and exploit risks
- Trusting client-reported hits, damage, or positions. Validate distance, cooldown, state, and rate.
- Duplication exploits: item trades, drops, and saves must be transactional and idempotent. Use session locking for player data.
- Economy inflation from uncapped drops or sinks that are too weak.
- Unbounded enemy/projectile counts hurting server performance; cap and pool.
- Data bloat: large inventories can exceed DataStore size limits. Design compact schemas and plan for pagination or splitting.
- Schema churn: RPG data changes constantly, so version the schema and write migrations from day one.

## Data and architecture implications
- Player profile: stats, inventory, equipment, quest progress, currencies, version. Migration plan required.
- Separate services: Combat, Stats, Inventory, Quests, Loot, Spawning, Persistence. Keep dependencies acyclic.
- Network contract needs per-ability rate limits and payload validation tables.

## Balance and pacing norms
- Early levels fast (first level-up within minutes), then slowing curve. Define time-to-level targets per band.
- Power curve: document damage/health formulas and expected time-to-kill per zone.
- Provide short-session value: meaningful progress in 5-10 minutes (mobile-friendly).

## Needs human playtest
Combat feel and responsiveness on touch, ability readability, enemy difficulty curve, UI clarity for inventory/skills on small screens, boss fights, camera behavior.

## Policy / moderation notes
Chat and player-named content must use Roblox text filtering. Review violence presentation against age guidelines. Check current rules before any paid random-reward (loot box style) mechanic.

## Reference games to study
Have `game-researcher` pull current top RPGs on Roblox and summarize loops, monetization, and session design rather than relying on this list.
