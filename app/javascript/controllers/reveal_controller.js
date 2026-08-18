import { Controller } from "@hotwired/stimulus"

// Scroll-driven entrance animation. Usage: data-controller="reveal"
// data-reveal-effect-value="fade-up|fade-left|fade-right|scale|blur" (default fade-up)
// data-reveal-delay-value="150" (ms, for staggering a group of elements)
// data-reveal-immediate-value="true" for above-the-fold content that should
// animate in on load instead of waiting for a scroll intersection.
export default class extends Controller {
  static values = {
    effect: { type: String, default: "fade-up" },
    delay: { type: Number, default: 0 },
    immediate: { type: Boolean, default: false }
  }

  connect() {
    this.element.classList.add("reveal", `reveal-${this.effectValue}`)
    if (this.delayValue) this.element.style.transitionDelay = `${this.delayValue}ms`

    if (this.immediateValue) {
      requestAnimationFrame(() => requestAnimationFrame(() => this.element.classList.add("is-visible")))
      return
    }

    this.observer = new IntersectionObserver(this.onIntersect.bind(this), { threshold: 0.15 })
    this.observer.observe(this.element)
  }

  onIntersect(entries) {
    entries.forEach((entry) => {
      if (!entry.isIntersecting) return
      this.element.classList.add("is-visible")
      this.observer.disconnect()
    })
  }

  disconnect() {
    this.observer?.disconnect()
  }
}
