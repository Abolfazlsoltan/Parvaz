extends SceneTree

const PerformanceMonitor = preload("res://scripts/performance_monitor.gd")


func _initialize() -> void:
 var monitor = PerformanceMonitor.new()
 monitor.enabled = true

 monitor.record_sample("enemy_update", 120)
 monitor.record_sample("enemy_update", 80)
 var report: String = monitor.build_report()
 assert(report.contains("enemy_update avg=100.0us max=120us samples=2"), "Averages and maximums must be reported correctly.")

 monitor.record_sample("", 500)
 monitor.record_sample("invalid_sample", -1)
 assert(monitor.build_report() == report, "Empty labels and negative durations must be ignored.")

 monitor.clear()
 assert(monitor.build_report().is_empty(), "Clearing the monitor must remove all samples.")

 monitor.enabled = false
 monitor.record_sample("disabled_sample", 250)
 assert(monitor.build_report().is_empty(), "Disabled monitoring must not collect samples.")

 print("Performance monitor smoke test passed.")
 quit()
