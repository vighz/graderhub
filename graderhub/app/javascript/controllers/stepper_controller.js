import { Controller } from "@hotwired/stimulus"

// Inline -/+ control for a section's graders required. Updates the row immediately, then saves
// to the server after a short pause so repeated clicks send a single request. On failure the
// last saved value is restored and an error toast is shown.
export default class extends Controller {
  static targets = ["value", "fill", "status", "assigned"]
  static values = { url: String, required: Number, assigned: Number, max: { type: Number, default: 20 } }

  connect() {
    this.saved = this.requiredValue
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  increment() {
    this.change(this.requiredValue + 1)
  }

  decrement() {
    this.change(this.requiredValue - 1)
  }

  change(next) {
    const value = Math.max(0, Math.min(this.maxValue, next))
    if (value === this.requiredValue) return
    this.requiredValue = value
    this.render()
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.save(), 450)
  }

  render() {
    const required = this.requiredValue
    const assigned = this.assignedValue
    const needed = Math.max(required - assigned, 0)
    const percent = required === 0 ? 100 : Math.min(Math.round((assigned * 100) / required), 100)

    this.valueTarget.textContent = required
    this.fillTarget.style.setProperty("--value", `${percent}%`)
    this.fillTarget.classList.toggle("is-done", needed === 0)
    this.statusTarget.innerHTML = needed > 0
      ? `<span class="badge bg-warning gh-status"><i class="bi bi-exclamation-circle" aria-hidden="true"></i> Needs ${needed}</span>`
      : `<span class="badge bg-success gh-status"><i class="bi bi-check-circle" aria-hidden="true"></i> Staffed</span>`
    this.element.dataset.state = needed > 0 ? "open" : "staffed"
    this.element.dataset.required = required
    this.dispatch("changed", { bubbles: true })
  }

  async save() {
    const value = this.requiredValue
    const token = document.querySelector("meta[name='csrf-token']")?.content
    this.element.classList.add("is-saving")

    try {
      const response = await fetch(this.urlValue, {
        method: "PATCH",
        headers: { "Content-Type": "application/json", "Accept": "application/json", "X-CSRF-Token": token },
        body: JSON.stringify({ graders_required: value })
      })
      const data = await response.json()
      if (!response.ok || !data.success) throw new Error((data.errors || ["Could not save"]).join(", "))
      this.saved = value
      this.element.classList.add("is-saved")
      setTimeout(() => this.element.classList.remove("is-saved"), 900)
    } catch (error) {
      this.requiredValue = this.saved
      this.render()
      this.toast(error.message || "Could not save the change")
    } finally {
      this.element.classList.remove("is-saving")
    }
  }

  toast(message) {
    const stack = document.getElementById("toasts")
    if (!stack) return
    const toast = document.createElement("div")
    toast.className = "gh-toast gh-toast-danger"
    toast.setAttribute("role", "status")
    toast.dataset.controller = "toast"
    toast.dataset.toastTimeoutValue = "7000"
    toast.innerHTML = `<i class="bi bi-exclamation-circle-fill" aria-hidden="true"></i><div class="gh-toast-body"></div>
      <button type="button" class="gh-toast-close" data-action="toast#dismiss" aria-label="Dismiss notification"><i class="bi bi-x-lg" aria-hidden="true"></i></button>`
    toast.querySelector(".gh-toast-body").textContent = message
    stack.appendChild(toast)
  }
}
