import { Controller } from "@hotwired/stimulus"
import { put } from "@rails/request.js"

export default class extends Controller {
    update(event) {
        const detalle = event.target.value;

        const targetUrl = this.element.action
        put(
            targetUrl, {
                body: { detalle }
            }
        )
    }
}
