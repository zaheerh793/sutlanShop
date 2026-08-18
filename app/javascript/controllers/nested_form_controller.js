import { Controller } from "@hotwired/stimulus"

// Generic Rails nested-attributes add/remove rows controller.
// Usage: wrap the fields collection with data-controller="nested-form",
// give the "add" button data-action="nested-form#add", each row
// data-nested-form-target="item", and the template container
// data-nested-form-target="template".
export default class extends Controller {
  static targets = ["item", "template"]

  add(event) {
    event.preventDefault()
    const index = new Date().getTime()
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, index)
    this.templateTarget.insertAdjacentHTML("beforebegin", html)
  }

  remove(event) {
    event.preventDefault()
    const item = event.target.closest("[data-nested-form-target='item']")
    const destroyField = item.querySelector("input[name*='_destroy']")

    if (destroyField) {
      destroyField.value = "1"
      item.style.display = "none"
    } else {
      item.remove()
    }
  }
}
