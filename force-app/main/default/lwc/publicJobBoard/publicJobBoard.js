import { LightningElement, track, wire } from 'lwc';
import getActiveJobs from '@salesforce/apex/PublicApplicationService.getActiveJobs';
import { publish, MessageContext } from 'lightning/messageService';
import JOB_APPLICATION_MC from '@salesforce/messageChannel/JobApplication__c';

export default class PublicJobBoard extends LightningElement {
    @track jobs = [];
    @track isLoading = true;
    @track errorMsg = '';

    @wire(getActiveJobs)
    wiredJobs({ error, data }) {
        this.isLoading = true;

        if (data) {
            this.jobs = data.map(job => {
                return {
                    Id: job.Id,
                    Name: job.Name,
                    employerName: job.Employer__r ? job.Employer__r.Name : 'J2C Network',
                    salary: job.Salary_Range__c ? `₹ ${job.Salary_Range__c} LPA` : 'Competitive',
                    skills: job.Skills_Required__c || 'Any relevant experience',
                    openings: job.Open_Positions__c || 1
                };
            });
            this.errorMsg = '';
            this.isLoading = false;
        } else if (error) {
            console.error('Error fetching jobs:', error);
            this.errorMsg = 'Failed to load job board data. Please try again.';
            this.isLoading = false;
        }
    }

    @wire(MessageContext)
    messageContext;

    get hasJobs() {
        return this.jobs.length > 0;
    }

    handleApplyClick(event) {
        const selectedJobId = event.target.dataset.id;

        const payload = { jobId: selectedJobId };
        publish(this.messageContext, JOB_APPLICATION_MC, payload);

        window.scrollTo({
            top: document.body.scrollHeight,
            behavior: 'smooth'
        });
    }
}
