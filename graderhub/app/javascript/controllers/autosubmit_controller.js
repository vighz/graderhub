import { Controller } from "@hotwired/stimulus"

// Submits a filter form as the user types (debounced) or changes a select.
// "/" focuses the search box from anywhere on the page and Escape clears it.
export default class extends Controller {
  static targets = ["search"]
  static values = { delay: { type: Number, default: 250 } }

  disconnect() {
    clearTimeout(this.timer)
  }

  debounced() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.submit(), this.delayValue)
  }

  submit() {
    clearTimeout(this.timer)
    this.element.requestSubmit()
  }

  clear() {
    if (!this.hasSearchTarget || this.searchTarget.value === "") return
    this.searchTarget.value = ""
    this.submit()
  }

  focusSearch(event) {
    if (event.key !== "/" || event.metaKey || event.ctrlKey || event.altKey || !this.hasSearchTarget) return
    const active = document.activeElement
    if (active && (["INPUT", "TEXTAREA", "SELECT"].includes(active.tagName) || active.isContentEditable)) return

    event.preventDefault()
    this.searchTarget.focus()
    this.searchTarget.select()
  }
}
