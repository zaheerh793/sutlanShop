import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["radio", "submit", "note"]

  connect() {
    this.sync()
  }

  sync() {
    const selected = this.radioTargets.find((r) => r.checked)
    if (!selected) return

    if (this.hasSubmitTarget) {
      this.submitTarget.value = selected.dataset.paymentMethodLabel
    }
    if (this.hasNoteTarget) {
      this.noteTarget.textContent = selected.dataset.paymentMethodNote
    }
  }
}
