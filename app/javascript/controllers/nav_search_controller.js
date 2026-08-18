import { Controller } from "@hotwired/stimulus"

const DEBOUNCE_MS = 250

export default class extends Controller {
  static targets = ["panel", "input", "results"]

  connect() {
    this.onKeydown = this.onKeydown.bind(this)
  }

  disconnect() {
    document.removeEventListener("keydown", this.onKeydown)
    clearTimeout(this.debounceTimer)
  }

  open() {
    this.element.classList.add("is-open")
    document.addEventListener("keydown", this.onKeydown)
    requestAnimationFrame(() => this.inputTarget.focus())
    if (this.hasResultsTarget && !this.resultsTarget.innerHTML.trim()) this.fetchSuggestions()
  }

  close() {
    this.element.classList.remove("is-open")
    document.removeEventListener("keydown", this.onKeydown)
  }

  toggle() {
    this.element.classList.contains("is-open") ? this.close() : this.open()
  }

  query() {
    clearTimeout(this.debounceTimer)
    this.debounceTimer = setTimeout(() => this.fetchSuggestions(), DEBOUNCE_MS)
  }

  async fetchSuggestions() {
    if (!this.hasResultsTarget) return

    const q = this.inputTarget.value
    const requestId = (this.currentRequestId = Symbol())

    const response = await fetch(`/search/suggestions?q=${encodeURIComponent(q)}`, {
      headers: { Accept: "text/html" }
    })
    if (!response.ok || requestId !== this.currentRequestId) return

    this.resultsTarget.innerHTML = await response.text()
  }

  onKeydown(event) {
    if (event.key === "Escape") this.close()
  }
}
