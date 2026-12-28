# Parvaz performance profiling

Parvaz includes a lightweight script profiler for diagnosing gameplay slowdowns without changing gameplay behavior.

## Where the measurements appear

Run a **debug build** from the Godot editor and open the **Output** panel. Every five seconds, the monitor prints a line beginning with `[PARVAZ PERF]`. The monitor is disabled automatically in non-debug builds.

Example:

```text
[PARVAZ PERF] window=5.0s | enemy_update avg=210.4us max=840us samples=286 | player_bullet_collision avg=74.2us max=310us samples=286
```

Values are per-frame averages and maximum observed durations for the reporting window. Durations use microseconds (`us`). The sample count shows how many frames contributed to each measurement.

## Measured gameplay sections

- `stage_director`: mission and wave scheduling.
- `player_projectile_update`: player projectile movement and homing.
- `enemy_update`: enemy movement, targeting, and firing logic.
- `enemy_projectile_update`: hostile projectile movement and hit checks.
- `player_bullet_collision`: player projectile versus enemy collision processing.
- `player_collision`: aircraft versus enemy collision processing.
- `entity_cleanup`: filtering expired or out-of-bounds gameplay objects.

These are deliberately coarse measurements. If one section is consistently expensive, use Godot's built-in **Debugger → Profiler** to identify the individual function or call responsible.

## Recommended workflow

1. Reproduce the slowdown in a debug build using the same stage, aircraft, and gameplay conditions.
2. Let the monitor collect several five-second windows; do not judge performance from a single frame.
3. Compare the average and maximum values. A high maximum with a low average often indicates an occasional spike; a consistently high average indicates sustained work.
4. Open Godot's built-in Profiler and inspect the expensive section more closely.
5. Change one thing at a time, repeat the same scenario, and compare the measurements again.

Do not use debug measurements as release-build benchmarks. Logging and debug instrumentation add overhead, and device performance varies by hardware and thermal state.

## Automated check

The behavior of the aggregation helper is covered by:

```bash
godot --headless --path godot --script res://tests/performance_monitor_smoke.gd
```
