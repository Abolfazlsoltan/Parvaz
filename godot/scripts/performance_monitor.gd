extends RefCounted

const REPORT_INTERVAL_SECONDS := 5.0

var enabled: bool = OS.is_debug_build()
var _elapsed_seconds: float = 0.0
var _samples: Dictionary = {}


func record_sample(label: String, elapsed_usec: int) -> void:
 if not enabled or label.strip_edges().is_empty() or elapsed_usec < 0:
  return

 var bucket: Dictionary = _samples.get(label, {
  "total_usec": 0,
  "max_usec": 0,
  "count": 0
 })
 bucket["total_usec"] = int(bucket["total_usec"]) + elapsed_usec
 bucket["max_usec"] = maxi(int(bucket["max_usec"]), elapsed_usec)
 bucket["count"] = int(bucket["count"]) + 1
 _samples[label] = bucket


func tick(delta: float) -> void:
 if not enabled or not is_finite(delta) or delta <= 0.0:
  return

 _elapsed_seconds += delta
 if _elapsed_seconds < REPORT_INTERVAL_SECONDS:
  return

 var report := build_report()
 if not report.is_empty():
  print("[PARVAZ PERF] ", report)

 clear()
 _elapsed_seconds = fposmod(_elapsed_seconds, REPORT_INTERVAL_SECONDS)


func build_report() -> String:
 if _samples.is_empty():
  return ""

 var labels: Array = _samples.keys()
 labels.sort()
 var entries := PackedStringArray()

 for label in labels:
  var bucket: Dictionary = _samples[label]
  var count := int(bucket.get("count", 0))
  if count <= 0:
   continue

  var total_usec := int(bucket.get("total_usec", 0))
  var max_usec := int(bucket.get("max_usec", 0))
  var average_usec := float(total_usec) / float(count)
  entries.append("%s avg=%.1fus max=%dus samples=%d" % [
   str(label),
   average_usec,
   max_usec,
   count
  ])

 if entries.is_empty():
  return ""
 return "window=%.1fs | %s" % [_elapsed_seconds, " | ".join(entries)]


func clear() -> void:
 _samples.clear()
