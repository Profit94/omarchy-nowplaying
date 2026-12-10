// All measurements are in device pixels. Matching the parity of the line
// height and both diameters keeps their edges on the grid around one center.
function grid(size) {
  var stroke = Math.max(1, Math.round(size / 10))
  var margin = Math.round(size / 12)
  var room = Math.max(0, Math.floor((size - 2 * margin - stroke) / 2))
  var dotRadius = Math.min(room, stroke)
  var rippleSteps = Math.min(room - dotRadius, Math.max(1, Math.round(size / 12)))
  var dot = stroke + 2 * dotRadius
  var ring = dot + 2 * rippleSteps
  var center = Math.floor((size - stroke) / 2) + stroke / 2
  var start = margin + ring / 2
  return { stroke: stroke, dot: dot, ring: ring, center: center, start: start,
           travel: size - 2 * start, margin: margin, track: size - 2 * margin }
}
