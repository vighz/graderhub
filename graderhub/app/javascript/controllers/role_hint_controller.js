import { Controller } from "@hotwired/stimulus"

// Explains whether the chosen signup role is approved immediately or needs an admin.
export default class extends Controller {
  static targets = ["hint"]

  update(event) {
    const role = event.target.value
    if (role === "student") {
      this.hintTarget.textContent = "Student accounts are approved right away."
      this.hintTarget.dataset.tone = "ok"
    } else {
      const title = role.charAt(0).toUpperCase() + role.slice(1)
      this.hintTarget.textContent = `${title} accounts need an admin to approve them before you can log in.`
      this.hintTarget.dataset.tone = "warn"
    }
  }
}
