import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog", "image"]

  open() {
    this.dialogTarget.showModal()
  }

  zoom(event) {
    if (this.hasImageTarget) this.imageTarget.src = event.currentTarget.dataset.fullSrc
    this.open()
  }

  close() {
    this.dialogTarget.close()
  }

  closeOnBackdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
