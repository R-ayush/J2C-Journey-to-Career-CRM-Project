import { LightningElement, track, wire } from 'lwc';
import getActiveJobs from '@salesforce/apex/PublicApplicationService.getActiveJobs';
import submitApplication from '@salesforce/apex/PublicApplicationService.submitApplication';
import { subscribe, MessageContext, APPLICATION_SCOPE } from 'lightning/messageService';
import JOB_APPLICATION_MC from '@salesforce/messageChannel/JobApplication__c';

export default class PublicCandidateForm extends LightningElement {
    @track jobOptions = [];
    @track isSuccess = false;
    @track isLoading = false;
    @track errorMsg = '';

    @track formData = {
        jobId: '',
        fullName: '',
        email: '',
        phone: '',
        experience: null,
        skills: '',
        resumeUrl: ''
    };

    @wire(getActiveJobs)
    wiredJobs({ error, data }) {
        if (data) {
            this.jobOptions = data.map(job => {
                const employerName = job.Employer__r ? job.Employer__r.Name : 'Internal';
                return {
                    label: `${job.Name} (${employerName})`,
                    value: job.Id
                };
            });
            this.errorMsg = '';
        } else if (error) {
            console.error('Error loading jobs:', error);
            this.errorMsg = 'Failed to load open positions. Please try again later.';
        }
    }

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscribeToMessageChannel();
    }

    subscribeToMessageChannel() {
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                JOB_APPLICATION_MC,
                (message) => this.handleMessage(message),
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    handleMessage(message) {
        if (message.jobId) {
            this.formData.jobId = message.jobId;

            const formContainer = this.template.querySelector('.form-container');
            if (formContainer) {
                formContainer.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }
    }

    handleChange(event) {
        const field = event.target.name;
        this.formData[field] = event.target.value;
    }

    handleSubmit() {
        
        const allValid = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea')]
            .reduce((validSoFar, inputCmp) => {
                inputCmp.reportValidity();
                return validSoFar && inputCmp.checkValidity();
            }, true);

        if (!allValid) {
            this.errorMsg = 'Please fill out all required fields correctly before submitting.';
            return;
        }

        this.isLoading = true;
        this.errorMsg = '';

        submitApplication({
            fullName: this.formData.fullName,
            email: this.formData.email,
            phone: this.formData.phone,
            skills: this.formData.skills,
            experience: parseFloat(this.formData.experience),
            resumeUrl: this.formData.resumeUrl,
            jobId: this.formData.jobId
        })
            .then(result => {
                this.isSuccess = true;
                this.isLoading = false;
            })
            .catch(error => {
                this.isLoading = false;
                console.error('Submission Error:', error);
                this.errorMsg = error.body ? error.body.message : 'An error occurred while submitting your application.';
            });
    }

    resetForm() {
        this.isSuccess = false;
        this.errorMsg = '';
        this.formData = {
            jobId: '',
            fullName: '',
            email: '',
            phone: '',
            experience: null,
            skills: '',
            resumeUrl: ''
        };
    }
}
