import { Controller } from "@hotwired/stimulus"

// Ticks a live countdown to a fixed end time. Purely cosmetic — the flash
// sale actually ending is enforced server-side by FlashSale.current, so
// reaching zero here just swaps in an "ended" message until the next visit.
export default class extends Controller {
  static targets = ["days", "hours", "minutes", "seconds", "timer", "ended"]
  static values = { end: String }

  connect() {
    this.tick()
    this.interval = setInterval(() => this.tick(), 1000)
  }

  disconnect() {
    clearInterval(this.interval)
  }

  tick() {
    const remaining = new Date(this.endValue).getTime() - Date.now()

    if (remaining <= 0) {
      clearInterval(this.interval)
      if (this.hasTimerTarget) this.timerTarget.classList.add("hidden")
      if (this.hasEndedTarget) this.endedTarget.classList.remove("hidden")
      return
    }

    const seconds = Math.floor(remaining / 1000)
    this.set(this.daysTarget, Math.floor(seconds / 86400))
    this.set(this.hoursTarget, Math.floor((seconds % 86400) / 3600))
    this.set(this.minutesTarget, Math.floor((seconds % 3600) / 60))
    this.set(this.secondsTarget, seconds % 60)
  }

  set(target, value) {
    target.textContent = String(value).padStart(2, "0")
  }
}
