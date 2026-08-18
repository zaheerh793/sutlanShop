import { Controller } from "@hotwired/stimulus"

// Renders variant swatch buttons pulled from a JSON payload and keeps the
// price/stock display and hidden form field in sync with the selection.
export default class extends Controller {
  static targets = ["sizeButton", "colorButton", "price", "stock", "variantId", "submit", "notifyForm"]
  static values = { variants: Array }

  connect() {
    this.selectedSize = null
    this.selectedColor = null
    this.selectFirstAvailable()
  }

  selectFirstAvailable() {
    const first = this.variantsValue.find((v) => v.stock_quantity > 0) || this.variantsValue[0]
    if (!first) return
    this.selectedSize = first.size
    this.selectedColor = first.color
    this.render()
  }

  chooseSize(event) {
    this.selectedSize = event.currentTarget.dataset.size
    this.render()
  }

  chooseColor(event) {
    this.selectedColor = event.currentTarget.dataset.color
    this.render()
  }

  render() {
    const variant = this.variantsValue.find(
      (v) => v.size === this.selectedSize && v.color === this.selectedColor
    )

    this.sizeButtonTargets.forEach((btn) => {
      btn.classList.toggle("border-primary", btn.dataset.size === this.selectedSize)
      btn.classList.toggle("border-border", btn.dataset.size !== this.selectedSize)
    })

    this.colorButtonTargets.forEach((btn) => {
      btn.classList.toggle("ring-2", btn.dataset.color === this.selectedColor)
      btn.classList.toggle("ring-primary", btn.dataset.color === this.selectedColor)
    })

    this.priceTargets.forEach((el) => {
      el.textContent = variant ? `Rs. ${Math.round(Number(variant.price)).toLocaleString("en-US")}` : "—"
    })

    if (this.hasStockTarget) {
      if (!variant) {
        this.stockTarget.textContent = "Select a size and color"
      } else if (variant.stock_quantity > 0) {
        this.stockTarget.textContent = variant.stock_quantity <= 5
          ? `Only ${variant.stock_quantity} left`
          : "In stock"
      } else {
        this.stockTarget.textContent = "Out of stock"
      }
    }

    this.variantIdTargets.forEach((field) => {
      field.value = variant ? variant.id : ""
    })

    const outOfStock = !variant || variant.stock_quantity <= 0

    this.submitTargets.forEach((submit) => {
      submit.disabled = outOfStock
      submit.classList.toggle("opacity-50", outOfStock)
      submit.classList.toggle("cursor-not-allowed", outOfStock)
      submit.value = outOfStock ? "Out of Stock" : "Add to Cart"
    })

    if (this.hasNotifyFormTarget) {
      this.notifyFormTarget.hidden = !outOfStock
    }
  }
}
