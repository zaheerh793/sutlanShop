import { Controller } from "@hotwired/stimulus"

// Lives on <body> so any add-to-cart form on any page can open it by
// pointing its turbo:submit-end action at this controller (see
// data-action="turbo:submit-end@document->cart-drawer#maybeOpen" on those forms).
//
// That action listens on the whole document (Stimulus's "@document" targets
// always do — there's no way to scope the listener itself to one form), so
// it fires for every form submission on the page, not just the one that
// declared it. Without the trigger-attribute check below, submitting any
// other form (wishlist save, coupon, newsletter, quantity stepper...) would
// also pop the cart drawer open.
export default class extends Controller {
  static targets = ["dialog"]

  maybeOpen(event) {
    if (event.detail.success && event.target.hasAttribute("data-cart-drawer-trigger")) this.open()
  }

  open() {
    // Add-to-cart can fire from inside another open dialog (quick view,
    // size guide, image zoom) — close it first so dialogs don't stack.
    document.querySelectorAll("dialog[open]").forEach((dialog) => {
      if (dialog !== this.dialogTarget) dialog.close()
    })
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  closeOnBackdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
