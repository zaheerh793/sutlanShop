import { Controller } from "@hotwired/stimulus"

// Subtle "magnetic" pull toward the cursor for premium CTA buttons. Disabled
// on touch devices (no hover) and for reduced-motion users.
export default class extends Controller {
  static values = { strength: { type: Number, default: 0.25 } }

  connect() {
    this.enabled = window.matchMedia("(hover: hover)").matches &&
      !window.matchMedia("(prefers-reduced-motion: reduce)").matches
  }

  move(event) {
    if (!this.enabled) return
    const rect = this.element.getBoundingClientRect()
    const relX = event.clientX - (rect.left + rect.width / 2)
    const relY = event.clientY - (rect.top + rect.height / 2)
    this.element.style.transform = `translate(${relX * this.strengthValue}px, ${relY * this.strengthValue}px)`
  }

  reset() {
    this.element.style.transform = ""
  }
}
