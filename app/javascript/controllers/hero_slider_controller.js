import { Controller } from "@hotwired/stimulus"

const INTERVAL_MS = 6000

export default class extends Controller {
  static targets = ["track", "slide", "dotFill"]

  connect() {
    this.index = 0
    this.reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    this.isVisible = true

    // Autoplay should never fight the user's scroll position — pause it
    // entirely while the hero has scrolled out of view, instead of relying
    // on scrolling tricks to keep it "harmless" while off-screen.
    this.observer = new IntersectionObserver((entries) => {
      this.isVisible = entries[0].isIntersecting
      if (this.isVisible) {
        this.start()
      } else {
        this.stop()
      }
    }, { threshold: 0.5 })
    this.observer.observe(this.element)

    this.animateProgress(0)
    this.start()
  }

  disconnect() {
    this.stop()
    this.observer.disconnect()
  }

  start() {
    if (this.reducedMotion || this.slideTargets.length < 2 || !this.isVisible) return
    clearInterval(this.timer)
    this.timer = setInterval(() => this.next(), INTERVAL_MS)
    this.fillAnimation?.play()
  }

  stop() {
    clearInterval(this.timer)
    this.fillAnimation?.pause()
  }

  next() {
    this.goTo((this.index + 1) % this.slideTargets.length)
  }

  previous() {
    const count = this.slideTargets.length
    this.goTo((this.index - 1 + count) % count)
  }

  goToDot(event) {
    this.goTo(Number(event.currentTarget.dataset.index))
  }

  // Scrolls only the carousel's own horizontal track, never the page — using
  // slide.scrollIntoView() here would also scroll the *page* vertically back
  // up to the hero any time this fires while the user has scrolled away.
  goTo(index) {
    this.index = index
    const slide = this.slideTargets[index]
    this.trackTarget.scrollTo({ left: slide.offsetLeft, behavior: this.reducedMotion ? "auto" : "smooth" })
    this.animateProgress(index)
  }

  // Story-style progress fill on the active slide's indicator segment —
  // uses the Web Animations API (not a CSS transition) so hover/focus pause
  // via stop()/start() can cleanly pause and resume the same animation
  // instead of it visually finishing early while autoplay is paused.
  animateProgress(activeIndex) {
    this.fillAnimation?.cancel()

    this.dotFillTargets.forEach((fill, i) => {
      fill.style.transform = i < activeIndex ? "scaleX(1)" : "scaleX(0)"
    })

    if (this.reducedMotion || !this.hasDotFillTarget) return

    const activeFill = this.dotFillTargets[activeIndex]
    this.fillAnimation = activeFill.animate(
      [{ transform: "scaleX(0)" }, { transform: "scaleX(1)" }],
      { duration: INTERVAL_MS, easing: "linear", fill: "forwards" }
    )
  }
}
