import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["radio", "form"]

  connect() {
    this.sync()
  }

  sync() {
    if (!this.hasRadioTarget) return

    const selected = this.radioTargets.find((r) => r.checked)?.value
    const showForm = !selected || selected === "new"
    this.formTarget.classList.toggle("hidden", !showForm)
  }
}
