import { Controller } from "@hotwired/stimulus"

// Material-style click ripple. Element needs class="ripple-surface" for the
// containing overflow:hidden/position:relative (see application.css).
export default class extends Controller {
  spawn(event) {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const rect = this.element.getBoundingClientRect()
    const size = Math.max(rect.width, rect.height)
    const x = (event.clientX ?? rect.left + rect.width / 2) - rect.left - size / 2
    const y = (event.clientY ?? rect.top + rect.height / 2) - rect.top - size / 2

    const ripple = document.createElement("span")
    ripple.className = "ripple-effect"
    ripple.style.width = `${size}px`
    ripple.style.height = `${size}px`
    ripple.style.left = `${x}px`
    ripple.style.top = `${y}px`

    this.element.appendChild(ripple)
    ripple.addEventListener("animationend", () => ripple.remove())
  }
}
