import { Controller } from "@hotwired/stimulus"

// Reorderable list of ranked choices. Rows can be dragged by their handle or moved with the
// arrow buttons (keyboard friendly). Hidden rank inputs and the visible numbers are kept in sync,
// and each move is announced to screen readers.
export default class extends Controller {
  static targets = ["item", "rank", "position", "status"]

  connect() {
    this.renumber()
  }

  dragstart(event) {
    this.dragged = event.target.closest("[data-rank-list-target='item']")
    if (!this.dragged) return
    event.dataTransfer.effectAllowed = "move"
    event.dataTransfer.setData("text/plain", "")
    event.dataTransfer.setDragImage(this.dragged, 24, 24)
    requestAnimationFrame(() => this.dragged?.classList.add("is-dragging"))
  }

  dragover(event) {
    if (!this.dragged) return
    event.preventDefault()
    const over = event.target.closest("[data-rank-list-target='item']")
    if (!over || over === this.dragged) return

    const box = over.getBoundingClientRect()
    const after = event.clientY > box.top + box.height / 2
    over.parentNode.insertBefore(this.dragged, after ? over.nextElementSibling : over)
  }

  drop(event) {
    event.preventDefault()
  }

  dragend() {
    if (!this.dragged) return
    this.dragged.classList.remove("is-dragging")
    this.renumber()
    this.announce(this.dragged)
    this.dragged = null
  }

  moveUp(event) {
    const item = event.currentTarget.closest("[data-rank-list-target='item']")
    const previous = item.previousElementSibling
    if (!previous) return
    item.parentNode.insertBefore(item, previous)
    this.afterMove(item, event.currentTarget)
  }

  moveDown(event) {
    const item = event.currentTarget.closest("[data-rank-list-target='item']")
    const next = item.nextElementSibling
    if (!next) return
    item.parentNode.insertBefore(next, item)
    this.afterMove(item, event.currentTarget)
  }

  refresh() {
    this.renumber()
  }

  afterMove(item, button) {
    this.renumber()
    this.announce(item)
    item.classList.remove("is-moved")
    void item.offsetWidth
    item.classList.add("is-moved")
    if (button.disabled) {
      item.querySelector("button:not([disabled])")?.focus()
    } else {
      button.focus()
    }
  }

  renumber() {
    const items = this.itemTargets
    items.forEach((item, index) => {
      const position = index + 1
      item.querySelector("[data-rank-list-target='position']").textContent = position
      item.querySelector("[data-rank-list-target='rank']").value = position
      item.querySelector("select[name$='[course_id]']")?.setAttribute("aria-label", `Course choice ${position}`)
      item.classList.toggle("is-empty", !item.querySelector("select[name$='[course_id]']")?.value)

      const [up, down] = item.querySelectorAll(".gh-rank-move button")
      if (up) up.disabled = index === 0
      if (down) down.disabled = index === items.length - 1
    })
  }

  announce(item) {
    if (!this.hasStatusTarget) return
    const select = item.querySelector("select[name$='[course_id]']")
    const label = select && select.selectedIndex > 0 ? select.options[select.selectedIndex].text.trim() : "Empty choice"
    this.statusTarget.textContent = `${label} moved to position ${this.itemTargets.indexOf(item) + 1}`
  }
}
