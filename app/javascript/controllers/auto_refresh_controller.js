import { Controller } from "@hotwired/stimulus"

// Reloads the page periodically while a migration is still in progress.
export default class extends Controller {
  static values = {
    interval: { type: Number, default: 2000 },
    active: { type: Boolean, default: false }
  }

  connect() {
    if (!this.activeValue) return

    this.timer = setInterval(() => {
      window.location.reload()
    }, this.intervalValue)
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }
}
