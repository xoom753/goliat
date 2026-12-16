import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
    connect() {
        const hostLabel = window.location.host

        if (hostLabel.indexOf('zrok.io') > -1) {
            this.element.innerText = hostLabel.split('.')[0].replace('https://', '')
        } else if (hostLabel.indexOf('localhost') > -1) {
            this.element.innerText = 'local'
        } else {
            this.element.innerText = hostLabel
        }
    }
}
