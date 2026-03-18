import { LightningElement, wire, track } from 'lwc';
import getDashboardMetrics from '@salesforce/apex/DashboardService.getDashboardMetrics';

export default class J2cDashboard extends LightningElement {
    @track metrics;
    @track error;

    @wire(getDashboardMetrics)
    wiredMetrics({ error, data }) {
        if (data) {
            this.metrics = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.metrics = undefined;
        }
    }
}
