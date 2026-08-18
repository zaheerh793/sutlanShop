import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "theme"

export default class extends Controller {
  static targets = ["sunIcon", "moonIcon"]

  connect() {
    this.sync(this.current)
  }

  toggle() {
    const next = this.current === "dark" ? "light" : "dark"
    localStorage.setItem(STORAGE_KEY, next)
    document.documentElement.setAttribute("data-theme", next)
    this.sync(next)
  }

  get current() {
    return document.documentElement.getAttribute("data-theme") ||
      localStorage.getItem(STORAGE_KEY) ||
      (window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light")
  }

  sync(theme) {
    this.sunIconTargets.forEach((el) => el.classList.toggle("hidden", theme === "dark"))
    this.moonIconTargets.forEach((el) => el.classList.toggle("hidden", theme !== "dark"))
  }
}
