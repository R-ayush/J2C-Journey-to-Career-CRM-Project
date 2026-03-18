import { LightningElement, track, wire } from 'lwc';
import getPublicStats from '@salesforce/apex/PublicApplicationService.getPublicStats';

export default class PublicStatsBoard extends LightningElement {
    @track stats = {
        activeJobs: 0,
        hiringCompanies: 0
    };
    @track isLoading = true;
    @track errorMsg = '';

    @wire(getPublicStats)
    wiredStats({ error, data }) {
        if (data) {
            this.stats = {
                activeJobs: data.activeJobs || 0,
                hiringCompanies: data.hiringCompanies || 0
            };
            this.errorMsg = '';
            this.isLoading = false;
        } else if (error) {
            console.error('Error fetching public stats:', error);
            this.errorMsg = 'Live stats currently unavailable.';
            this.isLoading = false;
        }
    }
}
