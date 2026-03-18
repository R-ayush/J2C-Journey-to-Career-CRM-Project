import { LightningElement, track, wire } from 'lwc';
import getUpcomingInterviews from '@salesforce/apex/DashboardService.getUpcomingInterviews';

export default class UpcomingInterviewsPanel extends LightningElement {
    @track interviews = [];
    @track isLoading = true;
    @track errorMsg = '';

    @wire(getUpcomingInterviews)
    wiredInterviews({ error, data }) {
        this.isLoading = true;

        if (data) {
            const today = new Date();
            today.setHours(0, 0, 0, 0);

            this.interviews = data.map(record => {
                const schedDate = record.Interview_Date__c ? new Date(record.Interview_Date__c) : null;
                const isPast = schedDate && schedDate < today;
                const isToday = schedDate && schedDate.getTime() === today.getTime();

                let dClass = 'slds-timeline__date ';
                let iClass = 'slds-icon_container slds-icon-standard-event slds-timeline__icon ';

                if (isPast) {
                    dClass += 'slds-text-color_error';
                    iClass += 'icon-past';
                } else if (isToday) {
                    dClass += 'slds-text-color_success slds-text-title_bold';
                    iClass += 'icon-today';
                } else {
                    iClass += 'icon-future';
                }

                return {
                    Id: record.Id,
                    recordUrl: `/${record.Id}`,
                    CandidateName: record.Candidate__r ? record.Candidate__r.Name : 'Unknown Candidate',
                    JobName: (record.Candidate__r && record.Candidate__r.Job__r) ? record.Candidate__r.Job__r.Name : 'General Application',
                    EmployerName: (record.Candidate__r && record.Candidate__r.Job__r && record.Candidate__r.Job__r.Employer__r) ? record.Candidate__r.Job__r.Employer__r.Name : 'Internal',
                    Interviewer: record.Status__c || 'TBD',
                    formattedDate: schedDate ? schedDate.toLocaleDateString() + ' ' + schedDate.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : 'Unscheduled',
                    dateClass: dClass,
                    iconClass: iClass
                };
            });
            this.errorMsg = '';
            this.isLoading = false;
        } else if (error) {
            console.error('Error fetching interviews:', error);
            this.errorMsg = 'Could not load upcoming interviews.';
            this.isLoading = false;
        }
    }

    get hasInterviews() {
        return this.interviews.length > 0;
    }
}
