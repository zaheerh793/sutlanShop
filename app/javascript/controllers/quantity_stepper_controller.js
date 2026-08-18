import { Controller } from "@hotwired/stimulus"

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
    const next = Math.min(max, Math.max(min, Number(input.value) + delta))
    if (next === Number(input.value)) return
    input.value = next
    input.form.requestSubmit()
  }

  submit() {
    this.inputTarget.form.requestSubmit()
  }
}
