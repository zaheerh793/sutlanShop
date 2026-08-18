import { Controller } from "@hotwired/stimulus"

// Generic hover layer for hand-built SVG charts: finds the nearest data point
// to the pointer (by x), and positions a crosshair/marker + floating tooltip.
export default class extends Controller {
  static targets = ["svg", "tooltip", "crosshair", "marker"]
  static values = { points: Array }

  connect() {
    this.onMove = this.onMove.bind(this)
    this.onLeave = this.onLeave.bind(this)
    this.svgTarget.addEventListener("pointermove", this.onMove)
    this.svgTarget.addEventListener("pointerleave", this.onLeave)
  }

  disconnect() {
    this.svgTarget.removeEventListener("pointermove", this.onMove)
    this.svgTarget.removeEventListener("pointerleave", this.onLeave)
  }

  onMove(event) {
    if (this.pointsValue.length === 0) return

    const pt = this.svgTarget.createSVGPoint()
    pt.x = event.clientX
    pt.y = event.clientY
    const loc = pt.matrixTransform(this.svgTarget.getScreenCTM().inverse())

    let nearest = this.pointsValue[0]
    let nearestDist = Infinity
    for (const p of this.pointsValue) {
      const dist = Math.abs(p.x - loc.x)
      if (dist < nearestDist) {
        nearestDist = dist
        nearest = p
      }
    }

    if (this.hasCrosshairTarget) {
      this.crosshairTarget.setAttribute("x1", nearest.x)
      this.crosshairTarget.setAttribute("x2", nearest.x)
      this.crosshairTarget.classList.remove("hidden")
    }
    if (this.hasMarkerTarget) {
      this.markerTarget.setAttribute("cx", nearest.x)
      this.markerTarget.setAttribute("cy", nearest.y)
      this.markerTarget.classList.remove("hidden")
    }
    if (this.hasTooltipTarget) {
      const svgRect = this.svgTarget.getBoundingClientRect()
      const viewBox = this.svgTarget.viewBox.baseVal
      const scaleX = svgRect.width / viewBox.width
      const left = Math.min(Math.max(nearest.x * scaleX, 4), svgRect.width - 4)

      this.tooltipTarget.textContent = `${nearest.label} — ${nearest.display}`
      this.tooltipTarget.classList.remove("hidden")
      this.tooltipTarget.style.left = `${left}px`
    }
  }

  onLeave() {
    if (this.hasCrosshairTarget) this.crosshairTarget.classList.add("hidden")
    if (this.hasMarkerTarget) this.markerTarget.classList.add("hidden")
    if (this.hasTooltipTarget) this.tooltipTarget.classList.add("hidden")
  }
}
