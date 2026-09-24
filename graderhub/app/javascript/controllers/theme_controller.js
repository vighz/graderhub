import { Controller } from "@hotwired/stimulus"

// Toggles between the light and dark themes and remembers the choice.
// The initial theme is applied by an inline script in the layout <head> before first paint.
export default class extends Controller {
  toggle() {
    const root = document.documentElement
    const next = root.getAttribute("data-bs-theme") === "dark" ? "light" : "dark"
    root.setAttribute("data-bs-theme", next)
    try {
      localStorage.setItem("gh-theme", next)
    } catch (error) {
      // Storage can be unavailable (private mode); the theme still applies for this page view
    }
  }
}
