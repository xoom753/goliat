import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
    connect() {
        const hostLabel = window.location.host

        if (hostLabel.indexOf('zrok.io') > 0) {
            this.element.innerText = hostLabel.split('.')[0].replace('https://', '')
        } else {
            this.element.innerText = hostLabel
        }
    }
}
