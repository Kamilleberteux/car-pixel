// app/javascript/controllers/push_controller.js
// Gère l'enregistrement du Service Worker et des Push Notifications

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { carId: Number, vapidKey: String }

  connect() {
    this.registerServiceWorker()
  }

  async registerServiceWorker() {
    if (!("serviceWorker" in navigator) || !("PushManager" in window)) return

    try {
      const reg = await navigator.serviceWorker.register("/service-worker.js")
      console.log("[CarPixel] Service Worker enregistré")
      this.swRegistration = reg
    } catch (err) {
      console.warn("[CarPixel] SW echec:", err)
    }
  }

  async requestNotifications() {
    if (!this.swRegistration) return

    const permission = await Notification.requestPermission()
    if (permission !== "granted") {
      alert("Notifications refusées. Activez-les dans les paramètres.")
      return
    }

    try {
      const subscription = await this.swRegistration.pushManager.subscribe({
        userVisibleOnly: true,
        applicationServerKey: this.urlBase64ToUint8Array(this.vapidKeyValue)
      })

      // Envoyer la souscription au serveur Rails
      await fetch(`/cars/${this.carIdValue}/save_push_subscription`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": document.querySelector("meta[name=csrf-token]").content
        },
        body: JSON.stringify({ subscription })
      })

      this.element.textContent = "✓ NOTIFICATIONS ACTIVÉES"
      this.element.disabled = true
    } catch (err) {
      console.error("[CarPixel] Push subscription echec:", err)
    }
  }

  urlBase64ToUint8Array(base64String) {
    const padding = "=".repeat((4 - (base64String.length % 4)) % 4)
    const base64  = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/")
    const rawData = atob(base64)
    return Uint8Array.from([...rawData].map((c) => c.charCodeAt(0)))
  }
}
