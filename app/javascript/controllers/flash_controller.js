import { Controller } from "@hotwired/stimulus"

const DISMISS_MS = 4000

export default class extends Controller {
  static targets = ["banner", "progress"]

  connect() {
    requestAnimationFrame(() => {
      this.element.classList.remove("opacity-0", "-translate-y-2")
      if (this.hasProgressTarget) {
        this.progressTarget.style.transitionDuration = `${DISMISS_MS}ms`
        requestAnimationFrame(() => this.progressTarget.classList.replace("scale-x-100", "scale-x-0"))
      }
    })

    this.timeout = setTimeout(() => this.dismiss(), DISMISS_MS)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  dismiss() {
    clearTimeout(this.timeout)
    this.element.classList.add("opacity-0", "-translate-y-2")
    setTimeout(() => this.element.remove(), 300)
  }
}
