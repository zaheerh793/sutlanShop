import { Controller } from "@hotwired/stimulus"

// Swaps a main preview image when a thumbnail is clicked. Deliberately
// simple (no lightbox/zoom) — used inside the Quick View dialog, where
// nesting another <dialog> for zooming would be awkward.
export default class extends Controller {
  static targets = ["main", "thumb"]

  show(event) {
    this.mainTarget.src = event.currentTarget.dataset.fullSrc
    this.thumbTargets.forEach((thumb) => thumb.classList.toggle("ring-2", thumb === event.currentTarget))
    this.thumbTargets.forEach((thumb) => thumb.classList.toggle("ring-accent", thumb === event.currentTarget))
  }
}
