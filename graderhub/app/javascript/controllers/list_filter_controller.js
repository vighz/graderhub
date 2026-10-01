import { Controller } from "@hotwired/stimulus"

// Instant client side filter for short lists and tables.
export default class extends Controller {
  static targets = ["input", "item", "empty", "count"]

  filter() {
    const query = this.inputTarget.value.toLowerCase().trim()
    let visible = 0
    this.itemTargets.forEach((item) => {
      const show = query === "" || item.textContent.toLowerCase().includes(query)
      item.hidden = !show
      if (show) visible += 1
    })
    if (this.hasEmptyTarget) this.emptyTarget.hidden = visible > 0
    if (this.hasCountTarget) this.countTarget.textContent = visible
  }
}
