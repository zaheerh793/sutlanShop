import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "backdrop"]

  connect() {
    this.onKeydown = this.onKeydown.bind(this)
  }

  disconnect() {
    document.removeEventListener("keydown", this.onKeydown)
  }

  open() {
    this.element.classList.add("is-open")
    document.body.classList.add("overflow-hidden")
    document.addEventListener("keydown", this.onKeydown)
    requestAnimationFrame(() => this.panelTarget.querySelector("a, button")?.focus())
  }

  close() {
    this.element.classList.remove("is-open")
    document.body.classList.remove("overflow-hidden")
    document.removeEventListener("keydown", this.onKeydown)
  }

  onKeydown(event) {
    if (event.key === "Escape") this.close()
  }
}
