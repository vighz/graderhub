import { Controller } from "@hotwired/stimulus"

// Keeps the dashboard KPIs in sync as section steppers change, and filters the staffing list.
export default class extends Controller {
  static targets = ["row", "filter", "empty", "open", "needing", "percent", "bar"]

  connect() {
    this.current = "all"
    this.recalculate = this.recalculate.bind(this)
    this.element.addEventListener("stepper:changed", this.recalculate)
  }

  disconnect() {
    this.element.removeEventListener("stepper:changed", this.recalculate)
  }

  filter(event) {
    this.current = event.currentTarget.dataset.filter
    this.filterTargets.forEach((button) => {
      const active = button === event.currentTarget
      button.classList.toggle("is-active", active)
      button.setAttribute("aria-pressed", String(active))
    })
    this.applyFilter()
  }

  applyFilter() {
    let visible = 0
    this.rowTargets.forEach((row) => {
      const show = this.current === "all" || row.dataset.state === this.current
      row.hidden = !show
      if (show) visible += 1
    })
    if (this.hasEmptyTarget) this.emptyTarget.classList.toggle("d-none", visible > 0)
  }

  recalculate() {
    let required = 0
    let assigned = 0
    let needing = 0
    this.rowTargets.forEach((row) => {
      const stepper = this.application.getControllerForElementAndIdentifier(row, "stepper")
      if (!stepper) return
      required += stepper.requiredValue
      assigned += Math.min(stepper.assignedValue, stepper.requiredValue)
      if (stepper.requiredValue > stepper.assignedValue) needing += 1
    })
    const percent = required === 0 ? 100 : Math.round((assigned * 100) / required)

    if (this.hasOpenTarget) this.openTarget.textContent = required - assigned
    if (this.hasNeedingTarget) this.needingTarget.textContent = needing
    if (this.hasPercentTarget) this.percentTarget.textContent = percent
    if (this.hasBarTarget) this.barTarget.style.setProperty("--value", `${percent}%`)
    this.applyFilter()
  }
}
