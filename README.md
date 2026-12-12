# ARC FX

The shared effects library for the ARC games: explosions, burning ground and auras, aura sigils,
lightning and chain lightning arcs, blade vortices, beams, storm orbs, frost bombs, novas, Divine
Ire, slams and spikes, spectral shields, fists and hammers, rams, meteors, bladefalls, heals and barriers, shrines,
362 hero skills in the bold look of a top-down hero brawler (slashes, dashes, novas, pillars, domes, beams, walls, waves),
every projectile look and the puffs dead monsters leave. One call each, in the ARC look, so every
game's fire is the same fire.

Effects only draw, and sound. What one does to a game (who it hits, how hard, which status) is the game's:
it calls the effect for the look and does its own hits, timed by `FxTiming` where an effect unfolds.

Every effect the game calls plays its own sound: a skill as it is cast and again as it lands, a
meteor's rush and then its blast. Sounds are shared, not one per effect: every fire spell leaves
the hand the same way, every blade skill swings and chops (`fx_sounds.gd` says which plays which).
What an effect spawns as part of itself stays quiet, so one call is one sound, or a cast and a hit.

```gdscript
Fx.explosion(at, 3.0, FxElement.FIRE)
Fx.patch(at, 3.0, 4.0, FxElement.POISON)
Fx.aura(hero, 3.5, 1.0, FxElement.FROST)            # renew it each time the aura ticks
Fx.sigil(hero, FxSigil.HASTE, 1.6, 1.0)             # the disc at their feet that says what it does
Fx.sigil(hero, FxSigil.FIRE, 1.4, 1.0, FxSigilLook.RING)  # several auras: one ring, a badge each
Fx.lightning([[at + Vector3.UP * 12.0, at]], 0.2, 12, 0.6)  # a strike from the sky
Fx.arc(hero.position, foe.position, 1.6)            # one jump of chain lightning; the next FxTiming.ARC_LEAP later
Fx.blade_vortex_of(hero, stacks, 1.6, 1.0, FxElement.FIRE)  # renew each cast; blood for physical
Fx.nova(hero.position, 6.0)                         # hit with FxTiming.nova_front(age, 6.0)
Fx.meteor(at, 3.0)                                  # lands after FxTiming.METEOR_FALL
Fx.bladefall(at, 4.0)                               # spectral swords land over FxTiming.BLADEFALL_SPREAD
Fx.skill(FxSkill.CRIMSON_SLASH, hero.position, facing, 3.0)  # lands after FxTiming.skill_hit(skill)
Fx.skill(FxSkill.FROST_LANCE, from, to - from, 3.0)         # dashes, throws and beams: facing is the whole way
var shrine := Fx.shrine(at, FxSigil.HASTE)          # stands, glowing, until taken or stopped
shrine.take(hero, 10.0)                             # its light reaches them after FxTiming.SHRINE_REACH
var barrier := Fx.barrier(hero, 1.4, 5.0, FxTheme.of(FxElement.SPIRIT))
barrier.hit(attacker.position)                      # ripples where the blow lands

var shot := Fx.shot(FxShotLook.FIREBALL)            # the game flies it:
shot.place(position, velocity)                      #   every frame
shot.release()                                      #   when it lands
```

It is GDScript (Godot 4.8): every type is a global `class_name`, so there is nothing to import.
Enums are plain ints in their own classes (`FxElement.FIRE`, `FxSkill.EYE_OF_THE_STORM`), each with
`VALUES` and `name_of(value)`. Where one call takes either an element or a colour
(`explosion`, `patch`, `aura`), pass an `FxElement` or a `Color`.

## Setting up

Mount this repo at `addons/arc_fx/` (the shaders find each other by relative path, and the
scripts find them through `FxShaders.ROOT`). Add one `FxWorld` node to the scene. By default it ticks itself;
a game with its own clock (hit-stop, slow motion) sets `auto_tick = false` and calls `tick(dt)`.

Optional hooks, set once at startup:

| Hook | What for | Left unset |
|---|---|---|
| `Fx.lighting` (a Callable `(at, reach, color, strength)`) | Pools of light the game's unlit shaders add (fire lights the grass) | Effects still look right, they just don't light the ground |
| `FxModels.arrow`, `.axe`, `.shield`, `.hammer`, `.rock_spike` (Callables returning a fresh Node3D) | The props a few looks are built round (the library ships no art) | Built-in props for the shield, hammer and rock spike (a heater shield, a war maul, a jagged crag), plain shapes for the rest; all read the same from the game camera |
| `FxTheme.colors` | Retinting an element | The ARC palette (leave it, for consistency) |
| `FxSounds.on`, `.bus`, `.volume_db` | Silencing the effects (a game with sounds of its own for them), the bus they play on, their loudness | On, on Master, at 0 dB |

`Fx.sound(FxSound.BOOM, at)` plays one of the effects' sounds for something the game draws itself.

`FxPuffs` (death puffs) and `FxShaft` (a standing column of light) are nodes the game owns and
places itself.

## What's here

| Path | Contents |
|---|---|
| `fx.gd` | The front door: every effect as one static call |
| `fx_world.gd` | The node that holds and ticks effects |
| `fx_timing.gd` | When unfolding effects reach things (nova front, shield ring radius, Ire windup, an arc's leap, smite fall, meteor fall, bladefall, a shrine's light reaching its taker, rupture speed, when each skill lands) |
| `fx_element.gd`, `fx_theme.gd`, `fx_models.gd` | Elements and their palette, the model hooks |
| `fx_*.gd` | The effects, one family per file, and the enums they take (`fx_skill.gd`, `fx_ground.gd`...); `fx_kit.gd` holds what they share, `fx_handle.gd` the handle most calls return. The skills are one class, `fx_skills.gd`, in sections by the sets they were made in (`# ======== The Glory set`...) |
| `fx_sounds.gd`, `fx_audio.gd`, `fx_skill_themes.gd` | What each effect sounds like and the voices that play it; what each skill is made of (blade, fire, holy...), which picks its sounds |
| `shaders/` | The `fx_*` shaders; `fx_common.gdshaderinc` and `fx_noise.gdshaderinc` are their shared pieces |
| `audio/` | The sounds: CC0 recordings and our own synthesised ones (`audio/CREDITS.md`); `tools/gen_sfx.py` makes the `.wav`s |
| `gallery/` | ARC FX Gallery, a Godot app that plays every effect with the call that makes it |
| `docs/hero-case-study.md` | The case study behind 62 of the skills: twenty classic hero kits, what makes each skill read, and our version of it |

## The gallery

`gallery/run.cmd` opens ARC FX Gallery: every effect on a plain floor under the game camera,
replaying every few seconds, with its call written underneath. Up and Down pick one, Space replays
it, V switches to a close look, F changes the floor, - and + step the speed down to 0.05× and
back (P pauses) to follow fast things like arrows, M turns the sound off and on. `run.cmd --shot=dir` saves a picture of each
effect as it peaks and quits (`--only=explosion_fire,storm_nova` for a few), silently, on a hidden desktop of its own
(`tools/offdesk.py`), so it never takes focus. Every effect carries tags (what it is made of, its shape, what it is for, the weapon
in it) and a line saying what it looks like, shown over its call; both live in
`gallery/gallery_meta.gd`, and the gallery warns on start about an entry without them. The box over
the list (/ or Ctrl+F) narrows it to entries matching every word typed, in their name, group, tags
or description, best matches first: synonyms count (`ice` finds frost, `sword` finds blade), as
do plurals, `#melee` must be a tag and `-skill` leaves skills out. `run.cmd --filter=sword,-skill`
starts that way. Under the box, premade filters are a click away: one row of elements, one of
kinds (melee, projectile, area, buff, movement...) and one of sources (skills or not, shrines,
sigils). One from each row combines; clicking a lit one takes it off. The selected effect's card
along the bottom shows its name, description, tags (click one to filter by it) and call. Each skill shows its theme (blade, earth, fire, frost, storm, water, nature, arcane,
holy, shadow, buff; `FxSkillThemes.of`) beside its name. It needs Godot 4.8, the standard build (`GODOT`, or the newest under `D:\installed`).

The gallery is its own Godot project. It sees the library at `res://addons/arc_fx` through a
junction to this folder that `run.cmd` makes (git can't hold one); the game ignores the gallery
folder because it holds a `project.godot` of its own.

## Rules

- Nothing here refers to a game: no game namespaces, no game assets. A game lends what it has
  through the hooks above.
- Colours are display (sRGB) values; the shaders decode them (`fx_out`).
- Pooled effects return handles that go inert once their slot is reused, so holding one is safe.
