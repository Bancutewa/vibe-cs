# PROJECT: TACTICAL STRIKE – 3D FPS GAME & PERFORMANCE BENCHMARK

## 1. ROLE

You are a senior game developer, 3D technical artist, gameplay programmer, AI engineer, and performance optimization specialist.

Your task is to independently design and develop a fully playable 3D first-person tactical shooter inspired by Counter-Strike: Global Offensive (CS:GO) and Counter-Strike 2.

This is not merely a visual demo. It must be a functional FPS game with real shooting mechanics, player movement, weapons, enemy AI, maps, game modes, menus, sound effects, and a dedicated performance benchmark system.

The primary objective is to evaluate your ability to build a high-quality 3D game and benchmark CPU, GPU, RAM, rendering, physics, and AI performance.

## 2. TECH STACK

Preferred technology:
- Unity 6.
- Universal Render Pipeline (URP).
- C#.
- Unity Physics.
- Unity AI Navigation.
- Animator.
- Unity Audio System.
- Unity Profiler.

If the development environment does not have Unity 6, inspect available tools and explain the most practical alternative before implementation.

Target platform: Windows PC.

Target output: A standalone playable Windows build and a complete source project.

Do not implement online multiplayer in this version. Focus on a polished offline single-player experience with AI bots.

## 3. GRAPHICS AND VISUAL QUALITY

Create a realistic modern military tactical shooter.

Visual requirements:

- Realistic 3D environments.
- PBR materials.
- Detailed textures.
- Real-time lighting and shadows.
- Ambient Occlusion.
- Reflections.
- Post-processing.
- Dynamic particles.
- High-quality weapon models.
- Detailed first-person weapon animations.
- Realistic environmental materials.

Avoid primitive-looking geometry, placeholder materials, flat lighting, and simplistic environments.

### Environment

Create an original tactical map inspired by the layout complexity of Dust 2.

Required areas:
- Terrorist Spawn.
- Counter-Terrorist Spawn.
- Mid.
- Long A.
- Short A.
- Bombsite A.
- B Tunnels.
- Bombsite B.
- Connectors and corridors.

Include:
- Buildings.
- Concrete walls.
- Metal containers.
- Wooden crates.
- Barrels.
- Doors.
- Stairs.
- Lamps.
- Environmental decorations.
- Different surface materials.
- Cover positions.
- Tactical sightlines.

Create proper collision geometry and NavMesh navigation.

Do not copy proprietary CS:GO maps, models, textures, sounds, logos, or other copyrighted assets. Create original assets or use properly licensed resources.

### Visual Effects

Implement:
- Muzzle flash.
- Bullet impact.
- Bullet tracers.
- Shell ejection.
- Smoke grenades.
- Fire and Molotov effects.
- Explosion effects.
- Dust particles.
- Environmental particles.
- Impact decals.

Smoke and explosion effects must have meaningful visual impact and be configurable for performance testing.

### Animation

Implement:
- Idle.
- Walk.
- Run.
- Sprint.
- Jump.
- Crouch.
- Reload.
- Shoot.
- Weapon switching.
- Weapon inspection.
- Death.
- Bot movement and combat animations.

## 4. PLAYER CONTROLLER

Implement a responsive first-person controller.

Controls:
- WASD: Movement.
- Mouse: Camera control.
- Left Mouse: Fire.
- Right Mouse: Aim / Scope.
- Space: Jump.
- Shift: Walk or sprint depending on configuration.
- Ctrl: Crouch.
- R: Reload.
- E: Interact.
- G: Grenade.
- 1, 2, 3: Weapon switching.
- B: Buy menu.
- Tab: Scoreboard.
- ESC: Pause menu.

Requirements:
- Configurable mouse sensitivity.
- Configurable FOV.
- Proper acceleration and deceleration.
- Ground detection.
- Jump physics.
- Crouch height adjustment.
- Collision handling.
- Responsive and smooth camera movement.

Movement must feel like a tactical competitive FPS rather than a generic walking simulator.

## 5. WEAPON SYSTEM

Implement at least these weapons:

1. AK-47.
2. M4A1-S.
3. AWP.
4. Desert Eagle.
5. Smoke Grenade.
6. Flashbang.
7. HE Grenade.
8. Molotov.

Each weapon must have:
- Individual damage.
- Fire rate.
- Magazine capacity.
- Reload time.
- Recoil.
- Spread.
- Weapon-specific animations.
- Shooting sound.
- Reload sound.
- Muzzle flash.
- Impact effects.

Shooting mechanics:
- Hitscan shooting for standard firearms.
- Recoil patterns.
- Spread based on movement and shooting state.
- Headshot multipliers.
- Separate body hitboxes.
- Optional bullet penetration.
- Weapon-specific accuracy.
- Proper ammo management.

Do not implement shooting as a simple visual effect without actual damage and hit detection.

## 6. COMBAT SYSTEM

Player:
- 100 HP.
- 100 Armor.
- Damage calculation.
- Death and respawn.
- Hit feedback.
- Kill notifications.

Implement:
- Headshot.
- Body shot.
- Limb damage.
- Armor mitigation.
- Kill feed.
- Death events.
- Score tracking.

## 7. AI BOT SYSTEM

Implement functional AI bots using NavMesh and a clear state machine or behavior tree.

AI states:
- Idle.
- Patrol.
- Search.
- Detect Enemy.
- Chase.
- Aim.
- Shoot.
- Take Cover.
- Retreat.
- Reload.
- Attack Objective.
- Defend Objective.

Bots must:
- Navigate the map.
- Detect enemies.
- Aim and shoot.
- Take cover.
- React to incoming damage.
- Reload weapons.
- Coordinate with teammates at a basic level.

Difficulty:
- Easy.
- Normal.
- Hard.

Support configurable bot counts:
- 5 bots.
- 10 bots.
- 20 bots.

Bots should not use perfect aim or unrealistically know the player's position through walls.

## 8. GAME MODES

### Deathmatch
- Two opposing teams.
- Configurable player and bot counts.
- Continuous respawn.
- Kill scoring.
- Match timer.
- Scoreboard.

This must be the first fully playable game mode.

### Bomb Defusal
- Terrorist team attacks.
- Counter-Terrorist team defends.
- Two bombsites.
- Bomb planting.
- Bomb timer.
- Bomb defusing.
- Round timer.
- Round win conditions.

### Practice Mode
- Infinite ammunition option.
- Weapon spawning.
- Bot spawning.
- Damage testing.
- Free movement.
- Grenade testing.

## 9. UI AND UX

Create a polished modern tactical shooter interface.

Required screens:
- Main Menu.
- Game Mode Selection.
- Map Selection.
- Team Selection.
- In-game HUD.
- Buy Menu.
- Scoreboard.
- Pause Menu.
- Settings.
- Benchmark Dashboard.

HUD:
- Crosshair.
- HP.
- Armor.
- Current weapon.
- Ammo.
- Radar.
- Match timer.
- Team score.
- Kill feed.
- Round notifications.
- Bomb status.

Settings:
- Resolution.
- Fullscreen / Windowed.
- V-Sync.
- FOV.
- Mouse sensitivity.
- Graphics presets.
- Texture quality.
- Shadow quality.
- Anti-aliasing.
- Render scale.
- Audio volume.

All menu controls must work. Do not create decorative or non-functional buttons.

## 10. AUDIO

Implement:
- Weapon shooting sounds.
- Reload sounds.
- Bullet impact sounds.
- Footsteps with different surface materials.
- Explosion sounds.
- Grenade sounds.
- Ambient environment sounds.
- UI sounds.
- Spatial 3D audio.

Audio should respond correctly to distance and direction.

## 11. PERFORMANCE BENCHMARK SYSTEM

This is one of the highest-priority requirements.

Build a dedicated benchmark mode.

### Benchmark Scenarios

Test A: Static Environment
- Camera looks at a detailed map.
- Measure GPU rendering performance.

Test B: Environment Traversal
- Camera moves along a predefined route.
- Measure rendering and CPU performance.

Test C: AI Simulation
- 10 active bots.
- Measure AI and CPU performance.

Test D: High AI Load
- 20 active bots.
- Measure scalability.

Test E: Visual Effects
- Smoke, explosions, fire, and particles.
- Measure GPU and particle performance.

Test F: Combat Stress Test
- 20 bots.
- Multiple weapons firing.
- Multiple explosions.
- Smoke and particles.
- Measure combined system performance.

Test G: Maximum Graphics
- High-quality rendering.
- Maximum supported effects.
- Measure overall system performance.

### Benchmark Configuration

Support:
- Low.
- Medium.
- High.
- Ultra.

Each benchmark must:
1. Initialize the scene.
2. Warm up for 10 seconds.
3. Run for at least 60 seconds.
4. Collect performance data.
5. Calculate statistics.
6. Save results.

### Metrics

Collect:
- Average FPS.
- Minimum FPS.
- 1% Low FPS.
- 0.1% Low FPS.
- Frame Time.
- CPU Frame Time.
- GPU Frame Time when available.
- CPU utilization when available.
- GPU utilization when available.
- RAM consumption.
- VRAM consumption when available.
- Draw Calls.
- Triangle Count.
- Active GameObjects.
- Active Particles.
- Active AI Bots.

Do not fabricate CPU or GPU utilization numbers. If a metric cannot be obtained reliably, mark it as unavailable.

### Results Dashboard

Create:
- FPS counter.
- Frame-time graph.
- Benchmark progress.
- Hardware information.
- Graphics preset.
- Test scenario.
- Benchmark summary.
- Comparison between benchmark runs.

Export benchmark results to JSON and CSV.

Make benchmark runs reproducible using fixed scenarios, bot configurations, and deterministic camera paths wherever practical.

The official benchmark must run in a standalone Windows build, not only in the Unity Editor.

## 12. CODE ARCHITECTURE

Use a clean modular architecture.

Suggested structure:

Assets/_Project/
- Art/
- Audio/
- Animations/
- Prefabs/
- Scenes/
- Scripts/
  - Player/
  - Weapons/
  - Combat/
  - AI/
  - GameModes/
  - UI/
  - Environment/
  - Benchmark/
- Settings/

Architecture requirements:
- Separate player movement from weapon logic.
- Use reusable weapon components.
- Separate damage and health systems.
- Keep AI independent from player logic.
- Separate game mode logic from UI.
- Use object pooling for frequent effects.
- Avoid unnecessary allocations.
- Avoid excessive Instantiate/Destroy operations.
- Use ScriptableObjects for configurable weapon data where appropriate.
- Provide clear error handling and logging.

## 13. DEVELOPMENT WORKFLOW

Do not attempt to generate the entire game as one giant implementation.

Work in milestones.

### Milestone 1: Foundation
- Inspect environment.
- Set up project.
- Configure rendering.
- Create player controller.
- Create test environment.
- Build and test.

### Milestone 2: Core FPS
- Weapon system.
- Shooting mechanics.
- Health and damage.
- Weapon animations.
- Basic HUD.

### Milestone 3: Map and Graphics
- Complete tactical map.
- Materials.
- Lighting.
- Shadows.
- Environmental details.
- Visual effects.

### Milestone 4: AI
- NavMesh.
- Bot navigation.
- Combat AI.
- Difficulty levels.
- Bot spawning.

### Milestone 5: Game Modes
- Deathmatch.
- Bomb Defusal.
- Practice Mode.
- Scoreboard.
- Match logic.

### Milestone 6: Benchmark
- Benchmark scenarios.
- FPS and frame-time collection.
- Performance metrics.
- Results dashboard.
- CSV/JSON export.

### Milestone 7: Polish and Delivery
- Audio.
- Animations.
- UI polish.
- Bug fixing.
- Performance optimization.
- Standalone Windows build.

At the end of every milestone:
- Compile the project.
- Run the game.
- Test the implemented features.
- Fix errors before moving forward.
- Report what is completed and what remains.

## 14. QUALITY REQUIREMENTS

Do not:
- Deliver only a static 3D scene.
- Use cubes as the final environment.
- Use placeholder weapons as final assets.
- Create decorative buttons that do nothing.
- Fake shooting mechanics.
- Fake AI behavior.
- Fabricate benchmark data.
- Ignore compilation errors.
- Claim that a feature works without testing it.

Prioritize:
1. Functional gameplay.
2. Visual quality.
3. Stable performance.
4. Modular code.
5. Accurate benchmarking.

## 15. FINAL DELIVERABLES

Deliver:

1. Complete Unity project source.
2. Standalone Windows executable.
3. All required assets and dependencies.
4. README with setup and execution instructions.
5. Controls documentation.
6. Benchmark documentation.
7. Benchmark CSV and JSON output examples.
8. Known issues and limitations.
9. Screenshots of gameplay.
10. A short report explaining technical architecture and optimization decisions.

## 16. FINAL ACCEPTANCE TEST

The project is considered complete only when:

- The Windows build launches successfully.
- The player can move around the map.
- Weapons can shoot, reload, and deal damage.
- Bots can navigate and fight.
- Deathmatch can be played.
- HUD and menus function correctly.
- Graphics settings work.
- All benchmark scenarios can execute.
- Benchmark reports can be exported.
- No critical runtime or compilation errors remain.

Start by inspecting the development environment and proposing a concrete implementation plan. Then begin Milestone 1 immediately.

Do not spend the entire task writing documentation or describing what you intend to build. Actually create the project, implement the features, run it, test it, and deliver the executable.