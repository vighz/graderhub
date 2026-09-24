import { Controller } from "@hotwired/stimulus"

// Slides a flash toast in, dismisses it after a timeout, and pauses while hovered or focused.
export default class extends Controller {
  static values = { timeout: { type: Number, default: 4500 } }

  connect() {
    requestAnimationFrame(() => this.element.classList.add("is-visible"))
    this.start()
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  start() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.dismiss(), this.timeoutValue)
  }

  pause() {
    clearTimeout(this.timer)
  }

  resume() {
    this.start()
  }

  dismiss() {
    clearTimeout(this.timer)
    this.element.classList.remove("is-visible")
    setTimeout(() => this.element.remove(), 220)
  }
}
