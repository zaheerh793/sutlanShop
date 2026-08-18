import { Controller } from "@hotwired/stimulus"

// Loads the next page of results and appends them to the grid, either
// automatically as the "Load More" button scrolls into view, or via a
// direct click on that button — the click handler is the guaranteed-to-work
// fallback in case IntersectionObserver doesn't fire for some reason on a
// given browser/device, matching how most real ecommerce sites (Etsy,
// Zalando, Amazon category pages) actually build this: a visible button
// that's ALSO auto-triggered by scroll, never a purely invisible mechanism.
// The real Kaminari pagination nav stays visible and fully functional until
// this controller connects (proving JS is active), at which point it's
// hidden and replaced by the button.
export default class extends Controller {
  static targets = ["grid", "pagination", "loadMoreWrap", "spinner", "end"]
  static values = { url: String }

  connect() {
    this.loading = false

    if (this.hasPaginationTarget) this.paginationTarget.classList.add("hidden")

    if (this.hasLoadMoreWrapTarget && this.urlValue) {
      this.loadMoreWrapTarget.classList.remove("hidden")

      this.observer = new IntersectionObserver(this.check.bind(this), { rootMargin: "600px 0px" })
      this.observer.observe(this.loadMoreWrapTarget)
    }
  }

  disconnect() {
    this.observer?.disconnect()
  }

  check(entries) {
    if (entries.some((entry) => entry.isIntersecting)) this.loadMore()
  }

  loadMoreClick(event) {
    event.preventDefault()
    this.loadMore()
  }

  async loadMore() {
    if (this.loading || !this.urlValue) return
    this.loading = true
    this.showSpinner(true)

    try {
      const response = await fetch(this.urlValue, { headers: { "X-Requested-With": "XMLHttpRequest" } })
      if (!response.ok) throw new Error(`Request failed: ${response.status}`)

      const html = await response.text()
      const doc = new DOMParser().parseFromString(html, "text/html")
      const newGrid = doc.querySelector('[data-infinite-scroll-target="grid"]')
      const newPagination = doc.querySelector('[data-infinite-scroll-target="pagination"]')

      if (newGrid) this.gridTarget.insertAdjacentHTML("beforeend", newGrid.innerHTML)

      const nextLink = newPagination?.querySelector('a[rel="next"]')
      this.urlValue = nextLink ? nextLink.href : ""
    } catch {
      this.urlValue = ""
    } finally {
      this.showSpinner(false)
      this.loading = false
      if (!this.urlValue) {
        this.observer?.disconnect()
        if (this.hasLoadMoreWrapTarget) this.loadMoreWrapTarget.classList.add("hidden")
        if (this.hasEndTarget) this.endTarget.classList.remove("hidden")
      }
    }
  }

  showSpinner(visible) {
    if (this.hasLoadMoreWrapTarget) this.loadMoreWrapTarget.classList.toggle("hidden", visible)
    if (!this.hasSpinnerTarget) return
    this.spinnerTarget.classList.toggle("hidden", !visible)
    this.spinnerTarget.classList.toggle("flex", visible)
    this.spinnerTarget.classList.toggle("items-center", visible)
    this.spinnerTarget.classList.toggle("justify-center", visible)
  }
}
