import { LightningElement, wire, track } from 'lwc';
import getRevenueMetrics from '@salesforce/apex/DashboardService.getRevenueMetrics';

export default class RevenueSummaryPanel extends LightningElement {
    @track metrics;
    @track error;

    @wire(getRevenueMetrics)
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
