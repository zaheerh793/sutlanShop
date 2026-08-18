import { Controller } from "@hotwired/stimulus"

// Guards the real POST to /subscribers with a client-side validity check
// before Turbo submits it; the server's turbo_stream response swaps in the
// success or error state.
export default class extends Controller {
  static targets = ["input"]

  submit(event) {
    if (!this.inputTarget.checkValidity()) {
      event.preventDefault()
      this.inputTarget.reportValidity()
    }
  }
}
