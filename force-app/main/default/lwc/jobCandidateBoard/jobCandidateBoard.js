import { LightningElement, wire, track } from 'lwc';
import getJobsWithCandidates from '@salesforce/apex/DashboardService.getJobsWithCandidates';

export default class JobCandidateBoard extends LightningElement {
    @track jobs;
    @track error;

    @wire(getJobsWithCandidates)
    wiredJobs({ error, data }) {
        if (data) {
            this.jobs = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.jobs = undefined;
        }
    }
}
