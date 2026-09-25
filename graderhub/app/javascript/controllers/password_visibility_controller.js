import { Controller } from "@hotwired/stimulus"

// Show or hide the characters in a password field.
export default class extends Controller {
  static targets = ["input", "icon"]

  toggle(event) {
    const reveal = this.inputTarget.type === "password"
    this.inputTarget.type = reveal ? "text" : "password"
    this.iconTarget.className = reveal ? "bi bi-eye-slash" : "bi bi-eye"
    event.currentTarget.setAttribute("aria-pressed", String(reveal))
    event.currentTarget.setAttribute("aria-label", reveal ? "Hide password" : "Show password")
  }
}
