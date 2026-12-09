# Sprite Asset Specification

This document defines the expected file structure, naming conventions, and formats for all sprite assets in the game. The `SpriteLoader` automatically loads these files with procedural fallbacks if missing.

---

## Directory Structure

```
assets/sprites/
├── player/
│   ├── idle.png / idle_atlas.png
│   ├── walk.png / walk_atlas.png
│   ├── dash.png / dash_atlas.png
│   ├── attack.png / attack_atlas.png
│   ├── hurt.png
│   └── death.png
├── enemies/
│   ├── basic/
│   │   ├── idle.png / idle_atlas.png
│   │   ├── walk.png / walk_atlas.png
│   │   ├── attack.png / attack_atlas.png
│   │   ├── hurt.png
│   │   └── death.png
│   ├── ranged/
│   ├── heavy/
│   └── boss/
├── weapons/
│   ├── sword.png / sword_atlas.png
│   ├── gun.png
│   ├── projectile.png / projectile_atlas.png
│   └── slash_effect.png
├── ui/
│   ├── health_full.png
│   ├── health_empty.png
│   ├── energy_full.png
│   ├── energy_empty.png
│   ├── dash_effect.png
│   ├── hit_effect.png
│   ├── menu_background.png
│   ├── button_normal.png
│   ├── button_hover.png
│   ├── button_pressed.png
│   ├── slider_track.png
│   ├── slider_handle.png
│   ├── checkbox_off.png
│   ├── checkbox_on.png
│   └── keybind_bg.png
├── backgrounds/
│   ├── layer_1.png
│   ├── layer_2.png
│   ├── layer_3.png
│   └── <area_name>_layer1.png (optional per-area backgrounds)
├── tiles/
│   ├── tileset.png
│   └── <tileset_name>.png
└── particles/
    ├── particle.png
    ├── spark.png
    ├── blood.png
    ├── energy.png
    └── dash_trail.png
```

---

## Format Specifications

### General Requirements
- **Format**: PNG (recommended) or any LÖVE-supported format
- **Color Space**: sRGB
- **Transparency**: Full alpha channel support
- **Filtering**: Nearest-neighbor (pixel art) - set automatically by loader
- **Naming**: lowercase_with_underscores

### Player Sprites (`assets/sprites/player/`)

#### Option 1: Directional Strips (Recommended)
Individual files per direction, horizontal frame strips:
```
idle_down.png     - 1 frame (16x24) or N frames horizontal
idle_up.png
idle_left.png
idle_right.png
walk_down.png     - 4-8 frames horizontal (16x24 each)
walk_up.png
walk_left.png
walk_right.png
dash_down.png     - 1-3 frames
attack_down.png   - 3-5 frames
```

#### Option 2: Atlas (Grid)
Single file per state, grid layout:
```
idle_atlas.png    - 4 rows × 1+ cols (rows: down, up, left, right)
walk_atlas.png    - 4 rows × 4-8 cols
dash_atlas.png    - 4 rows × 1-3 cols
attack_atlas.png  - 4 rows × 3-5 cols
```

#### Option 3: Single Strip (Fallback)
All directions concatenated horizontally:
```
idle.png          - 4 frames horizontal (down, up, left, right)
walk.png          - 16-32 frames (4 dirs × 4-8 frames)
```

**Frame Dimensions**: 16×24 pixels (width × height)
**Recommended Frames**:
- Idle: 1-4 frames (breathing animation)
- Walk: 4-8 frames per direction
- Dash: 1-3 frames (with motion blur)
- Attack: 3-5 frames (windup, active, recovery)
- Hurt: 1-2 frames
- Death: 4-8 frames

### Enemy Sprites (`assets/sprites/enemies/<type>/`)

Same format options as player. Each enemy type gets its own subdirectory.

**Enemy Types**:
- `basic` - Melee grunt
- `ranged` - Shooter
- `heavy` - Tank
- `boss` - Boss (may have more states)

**Frame Dimensions**: 16×24 or 24×24 (configurable per type)
**States**: idle, walk, attack, hurt, death, spawn (optional)

### Weapon Sprites (`assets/sprites/weapons/`)

| Sprite | Dimensions | Description |
|--------|------------|-------------|
| `sword.png` | 24×8 | Static sword sprite (origin at hilt) |
| `sword_atlas.png` | 24×8 × N frames | Swing animation strip |
| `gun.png` | 20×10 | Static gun sprite (origin at grip) |
| `projectile.png` | 8×8 | Single frame or strip |
| `projectile_atlas.png` | 8×8 × N frames | Animated projectile |
| `slash_effect.png` | 32×32 | Slash arc effect |

**Origin Points**:
- Sword: Handle at (4, 4) from left
- Gun: Grip at (4, 5) from left
- Projectile: Center (4, 4)

### UI Sprites (`assets/sprites/ui/`)

| Sprite | Dimensions | Description |
|--------|------------|-------------|
| `health_full.png` | 8×8 | Full health segment |
| `health_empty.png` | 8×8 | Empty health segment |
| `energy_full.png` | 8×8 | Full energy segment |
| `energy_empty.png` | 8×8 | Empty energy segment |
| `dash_effect.png` | 32×32 | Dash activation burst |
| `hit_effect.png` | 16×16 | Hit flash/particle |
| `menu_background.png` | 1280×720 | Main menu backdrop |
| `button_normal.png` | 9-slice or 120×32 | Button base state |
| `button_hover.png` | 120×32 | Button hover state |
| `button_pressed.png` | 120×32 | Button pressed state |
| `slider_track.png` | 200×8 | Slider background |
| `slider_handle.png` | 16×16 | Slider knob |
| `checkbox_off.png` | 16×16 | Unchecked |
| `checkbox_on.png` | 16×16 | Checked |
| `keybind_bg.png` | 80×24 | Key binding display box |

**9-Slice Scaling**: For buttons/sliders, provide 9-slice compatible images (borders preserved, center stretches).

### Background Sprites (`assets/sprites/backgrounds/`)

Parallax layers, tileable horizontally:
- `layer_1.png` - Far background (stars, distant mountains) - 512×512+
- `layer_2.png` - Mid background (clouds, structures) - 512×512+
- `layer_3.png` - Near background (foreground details) - 512×512+

**Per-Area Backgrounds** (optional):
```
forest_layer1.png
forest_layer2.png
forest_layer3.png
cave_layer1.png
...
```

**Recommendations**:
- Power-of-2 dimensions for GPU efficiency
- Seamless horizontal tiling
- Darker/desaturated for layer 1, brighter for layer 3

### Tile Sprites (`assets/sprites/tiles/`)

Tileset grid: 16×16 tiles
```
tileset.png - 128×64 (8 cols × 4 rows = 32 tiles)
```

**Standard Tile Indices** (row-major order):
| Index | Type | Description |
|-------|------|-------------|
| 0-7 | Floor variants | Walkable ground |
| 8-15 | Wall variants | Solid walls |
| 16-23 | Wall top variants | Wall upper edge |
| 24-31 | Accent/Decal | Decorative |

Custom tilesets: `<name>.png` with same grid layout.

### Particle Sprites (`assets/sprites/particles/`)

Small, single-frame or small strips:
| Sprite | Dimensions | Use Case |
|--------|------------|----------|
| `particle.png` | 4×4 | Generic particle |
| `spark.png` | 6×6 | Hit sparks |
| `blood.png` | 8×8 | Blood droplets |
| `energy.png` | 8×8 | Energy pickup glint |
| `dash_trail.png` | 16×16 | Dash afterimage |

---

## Animation Configuration

The loader auto-detects frame count from image dimensions. Override via code if needed:

```lua
-- In asset_manager.lua or sprite_loader.lua
local customAnim = {
    frames = {...},      -- Array of Quads
    duration = 0.15,     -- Seconds per frame
    loop = true,         -- Loop animation
    frameWidth = 16,     -- Source frame width
    frameHeight = 24,    -- Source frame height
    image = img,         -- Source image
}
```

**Default Durations** (seconds per frame):
| State | Duration | Loop |
|-------|----------|------|
| idle | 1.0 | yes |
| walk | 0.15 | yes |
| dash | 0.05 | no |
| attack | 0.08 | no |
| hurt | 0.1 | no |
| death | 0.15 | no |

---

## Integration Notes

### Loading Order
1. SpriteLoader checks for directional files first (`idle_down.png`)
2. Then base state file (`idle.png`)
3. Then atlas (`idle_atlas.png`)
4. Falls back to procedural generation

### Procedural Fallback Registration
In `asset_manager.lua`, register fallbacks after creating AssetManager:

```lua
local AssetManager = require 'src.asset_manager'
local SpriteLoader = require 'src.sprite_loader'

SpriteLoader:registerProceduralFallbacks({
    player = {
        idle = function() return AssetManager:createPlayerSprite() end,
        dash = function() return AssetManager:createPlayerDashSprite() end,
        idle_anim = function() return AssetManager:getAnimation('player_idle') end,
        walk_anim = function() return AssetManager:getAnimation('player_walk') end,
        -- ...
    },
    enemies = {
        basic_idle = function() return AssetManager:createBasicEnemySprite() end,
        -- ...
    },
    weapons = {
        sword = function() return AssetManager:createSwordSprite() end,
        gun = function() return AssetManager:createGunSprite() end,
        -- ...
    },
    ui = {
        health_full = function() return AssetManager:createHealthSprite(true) end,
        health_empty = function() return AssetManager:createHealthSprite(false) end,
        -- ...
    },
    backgrounds = {
        layer_1 = function() return AssetManager:createBackgroundLayer(1) end,
        layer_2 = function() return AssetManager:createBackgroundLayer(2) end,
        layer_3 = function() return AssetManager:createBackgroundLayer(3) end,
    },
    tiles = {
        tileset = function() return AssetManager:createTileSheet() end,
    },
    particles = {
        particle = function() return AssetManager:createParticle() end,
    },
})
```

### Checking Missing Sprites
```lua
-- After loading
local missing = SpriteLoader:getMissingReport()
for _, m in ipairs(missing) do
    print("Missing:", m.category, m.name, "->", m.path)
end
```

---

## Asset Creation Checklist

### Player
- [ ] idle_down/up/left/right (1-4 frames each)
- [ ] walk_down/up/left/right (4-8 frames each)
- [ ] dash_down/up/left/right (1-3 frames each)
- [ ] attack_down/up/left/right (3-5 frames each)
- [ ] hurt (1-2 frames)
- [ ] death (4-8 frames)

### Enemies (per type)
- [ ] idle (4 dirs)
- [ ] walk (4 dirs)
- [ ] attack (4 dirs)
- [ ] hurt
- [ ] death
- [ ] spawn (optional)

### Weapons
- [ ] sword (static + swing anim)
- [ ] gun (static)
- [ ] projectile (static or anim)
- [ ] slash effect

### UI
- [ ] Health/energy segments (full/empty)
- [ ] Effects (dash, hit)
- [ ] Menu background
- [ ] Buttons (3 states)
- [ ] Slider (track + handle)
- [ ] Checkboxes (2 states)
- [ ] Keybind box

### Backgrounds
- [ ] 3 parallax layers (tileable)
- [ ] Per-area variants (optional)

### Tiles
- [ ] Tileset (32+ tiles, 16×16 grid)

### Particles
- [ ] Generic particle
- [ ] Spark
- [ ] Blood
- [ ] Energy
- [ ] Dash trail

---

## Tips for Artists

1. **Keep consistent palette** - Use the game's color scheme (dark backgrounds, magenta/pink accents)
2. **Power-of-2 textures** - 16, 32, 64, 128, 256, 512, 1024
3. **Bleed edges** - Add 1px transparent border around frames to prevent bleeding
4. **Origin consistency** - Keep character feet at same Y across all frames
5. **Test in-game** - Use `SpriteLoader:reportMissing()` to verify loading
6. **Iterate quickly** - Drop PNGs in folders, reload game (no code changes needed)