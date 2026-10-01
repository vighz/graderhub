import { Controller } from "@hotwired/stimulus"

// Ctrl/Cmd+K command palette: filter pages, actions and courses, move with the arrow keys,
// open with Enter. Rendered once per page in the layout.
export default class extends Controller {
  static targets = ["dialog", "input", "item", "group", "empty", "shortcut"]

  connect() {
    if (/Mac|iPhone|iPad/.test(navigator.platform)) {
      this.shortcutTargets.forEach((kbd) => { kbd.textContent = "\u2318K" })
    }
  }

  shortcut(event) {
    if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") {
      event.preventDefault()
      this.dialogTarget.open ? this.close() : this.open()
    }
  }

  open() {
    if (this.dialogTarget.open) return
    this.dialogTarget.showModal()
    this.inputTarget.value = ""
    this.filter()
    this.inputTarget.focus()
  }

  close() {
    if (this.dialogTarget.open) this.dialogTarget.close()
  }

  reset() {
    this.inputTarget.value = ""
  }

  backdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  filter() {
    const terms = this.inputTarget.value.toLowerCase().trim().split(/\s+/).filter(Boolean)
    let firstVisible = null

    this.itemTargets.forEach((item) => {
      const haystack = `${item.textContent} ${item.dataset.keywords || ""}`.toLowerCase()
      const match = terms.every((term) => haystack.includes(term))
      item.hidden = !match
      if (match && !firstVisible) firstVisible = item
    })
    this.groupTargets.forEach((group) => {
      group.hidden = !group.querySelector("[data-palette-target='item']:not([hidden])")
    })
    this.emptyTarget.hidden = Boolean(firstVisible)
    this.activate(firstVisible)
  }

  navigate(event) {
    const visible = this.itemTargets.filter((item) => !item.hidden)
    const index = visible.indexOf(this.active)

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault()
      if (visible.length === 0) return
      const step = event.key === "ArrowDown" ? 1 : -1
      this.activate(visible[(index + step + visible.length) % visible.length])
    } else if (event.key === "Enter" && this.active) {
      event.preventDefault()
      this.run(this.active)
    }
  }

  hover(event) {
    this.activate(event.currentTarget, { scroll: false })
  }

  choose(event) {
    event.preventDefault()
    this.run(event.currentTarget)
  }

  activate(item, { scroll = true } = {}) {
    this.active?.classList.remove("is-active")
    this.active = item
    if (!item) {
      this.inputTarget.removeAttribute("aria-activedescendant")
      return
    }
    item.classList.add("is-active")
    this.inputTarget.setAttribute("aria-activedescendant", item.id)
    if (scroll) item.scrollIntoView({ block: "nearest" })
  }

  run(item) {
    this.close()
    if (item.dataset.command === "theme") {
      document.querySelector("[data-controller~='theme']")?.click()
    } else if (item.getAttribute("href") && item.getAttribute("href") !== "#") {
      window.Turbo ? window.Turbo.visit(item.href) : (window.location.href = item.href)
    }
  }
}
