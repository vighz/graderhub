import { Controller } from "@hotwired/stimulus"

// Counts a number up from zero when it appears. The element already contains the final value,
// so the number is correct without JavaScript and when reduced motion is requested.
export default class extends Controller {
  static values = { to: Number, duration: { type: Number, default: 900 } }

  connect() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const start = performance.now()
    const tick = (now) => {
      const progress = Math.min((now - start) / this.durationValue, 1)
      const eased = 1 - Math.pow(1 - progress, 3)
      this.element.textContent = Math.round(this.toValue * eased).toLocaleString()
      if (progress < 1) this.frame = requestAnimationFrame(tick)
    }
    this.frame = requestAnimationFrame(tick)
  }

  disconnect() {
    cancelAnimationFrame(this.frame)
  }
}
