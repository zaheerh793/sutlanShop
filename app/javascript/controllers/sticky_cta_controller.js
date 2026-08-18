import { Controller } from "@hotwired/stimulus"

// Shows a fixed mobile add-to-cart bar once the primary CTA scrolls out of view.
export default class extends Controller {
  static targets = ["sentinel", "bar"]

  connect() {
    this.observer = new IntersectionObserver(
      ([entry]) => this.barTarget.classList.toggle("translate-y-full", entry.isIntersecting)
    )
    this.observer.observe(this.sentinelTarget)
  }

  disconnect() {
    this.observer?.disconnect()
  }
}
