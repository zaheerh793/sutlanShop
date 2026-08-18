import { Controller } from "@hotwired/stimulus"

// Animates a number from 0 to its real target value once scrolled into view.
// Usage: <span data-controller="count-up" data-count-up-target-value="1234"
//   data-count-up-decimals-value="0" data-count-up-suffix-value="+">0</span>
export default class extends Controller {
  static values = {
    target: Number,
    decimals: { type: Number, default: 0 },
    duration: { type: Number, default: 1400 },
    prefix: { type: String, default: "" },
    suffix: { type: String, default: "" }
  }

  connect() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      this.render(this.targetValue)
      return
    }

    this.observer = new IntersectionObserver(this.onIntersect.bind(this), { threshold: 0.4 })
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer?.disconnect()
  }

  onIntersect(entries) {
    entries.forEach((entry) => {
      if (!entry.isIntersecting) return
      this.observer.disconnect()
      this.animate()
    })
  }

  animate() {
    const start = performance.now()
    const from = 0
    const to = this.targetValue

    const step = (now) => {
      const progress = Math.min((now - start) / this.durationValue, 1)
      const eased = 1 - Math.pow(1 - progress, 3)
      this.render(from + (to - from) * eased)
      if (progress < 1) requestAnimationFrame(step)
    }

    requestAnimationFrame(step)
  }

  render(value) {
    const formatted = value.toLocaleString(undefined, {
      minimumFractionDigits: this.decimalsValue,
      maximumFractionDigits: this.decimalsValue
    })
    this.element.textContent = `${this.prefixValue}${formatted}${this.suffixValue}`
  }
}
