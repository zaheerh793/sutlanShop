import { Controller } from "@hotwired/stimulus"

// One shared dialog + turbo-frame lives in the layout; product cards just
// point it at their product's quick-view URL rather than each rendering
// their own dialog (avoids dozens of <dialog> elements on a listing page).
export default class extends Controller {
  static targets = ["dialog", "frame"]

  show(event) {
    // The button sits inside the product card's wrapping <a>. Turbo's own
    // document-level click listener doesn't check event.defaultPrevented —
    // it just walks composedPath() for the nearest link and follows it — so
    // preventDefault() alone doesn't stop it. stopPropagation() keeps the
    // click from ever reaching that listener, which is what actually
    // prevents Turbo from navigating away right after the dialog opens.
    event.preventDefault()
    event.stopPropagation()
    this.frameTarget.src = event.params.url
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
    this.frameTarget.src = ""
  }

  closeOnBackdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
