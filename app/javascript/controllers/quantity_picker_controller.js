import { Controller } from "@hotwired/stimulus"

// Plain increment/decrement for a quantity field that's part of a larger
// "choose options then Add to Cart" form — unlike quantity_stepper_controller
// (used in the cart, where every change PATCHes immediately), this must NOT
// submit anything itself; Add to Cart is a separate explicit action.
export default class extends Controller {
  static targets = ["input"]

  increment() {
    this.step(1)
  }

  decrement() {
    this.step(-1)
  }

  step(delta) {
    const input = this.inputTarget
    const min = Number(input.min || 1)
    const max = Number(input.max || Infinity)
    input.value = Math.min(max, Math.max(min, Number(input.value || 1) + delta))
  }
}
