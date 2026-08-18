import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "trigger", "icon"]

  toggle() {
    const expanded = this.triggerTarget.getAttribute("aria-expanded") === "true"
    this.triggerTarget.setAttribute("aria-expanded", String(!expanded))
    this.panelTarget.classList.toggle("hidden", expanded)
    this.iconTargets.forEach((el) => el.classList.toggle("rotate-180", !expanded))
  }
}
