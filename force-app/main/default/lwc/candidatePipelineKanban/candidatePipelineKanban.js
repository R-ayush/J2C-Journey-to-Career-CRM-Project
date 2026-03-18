import { LightningElement, track, wire } from 'lwc';
import getCandidatesForKanban from '@salesforce/apex/DashboardService.getCandidatesForKanban';
import updateCandidateStatus from '@salesforce/apex/DashboardService.updateCandidateStatus';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CandidatePipelineKanban extends LightningElement {
    @track columns = [
        { name: 'Applied', candidates: [] },
        { name: 'Screening', candidates: [] },
        { name: 'Interviewing', candidates: [] },
        { name: 'Selected', candidates: [] },
        { name: 'Rejected', candidates: [] }
    ];
    @track isLoading = true;

    // To keep track of what's being dragged
    draggedCandidateId;
    sourceStatus;

    connectedCallback() {
        this.fetchCandidates();
    }

    fetchCandidates() {
        this.isLoading = true;
        getCandidatesForKanban()
            .then(result => {
                this.distributeCandidates(result);
                this.isLoading = false;
            })
            .catch(error => {
                this.showToast('Error loading candidates', error.body.message, 'error');
                this.isLoading = false;
            });
    }

    distributeCandidates(candidates) {
        // Reset columns
        let tempCols = [
            { name: 'Applied', candidates: [] },
            { name: 'Screening', candidates: [] },
            { name: 'Interviewing', candidates: [] },
            { name: 'Selected', candidates: [] },
            { name: 'Rejected', candidates: [] }
        ];

        candidates.forEach(cand => {
            let mappedCand = {
                Id: cand.Id,
                Name: cand.Name,
                Email__c: cand.Email__c || 'N/A',
                Experience__c: cand.Experience__c || 0,
                Status__c: cand.Status__c,
                jobName: cand.Job__c ? cand.Job__r.Name : 'General Application'
            };

            // Find the right column
            let col = tempCols.find(c => c.name === mappedCand.Status__c);
            if (col) {
                col.candidates.push(mappedCand);
            }
        });

        this.columns = tempCols;
    }

    // --- Drag and Drop Handlers ---

    handleDragStart(event) {
        this.draggedCandidateId = event.target.dataset.id;
        // Find which column this originated from
        for (let col of this.columns) {
            if (col.candidates.some(c => c.Id === this.draggedCandidateId)) {
                this.sourceStatus = col.name;
                break;
            }
        }
        event.dataTransfer.effectAllowed = 'move';
    }

    handleDragEnter(event) {
        event.preventDefault();
        event.currentTarget.classList.add('drag-over');
    }

    handleDragOver(event) {
        event.preventDefault();
    }

    handleDragLeave(event) {
        event.preventDefault();
        event.currentTarget.classList.remove('drag-over');
    }

    handleDrop(event) {
        event.preventDefault();
        event.currentTarget.classList.remove('drag-over');

        const targetStatus = event.currentTarget.dataset.status;

        if (this.sourceStatus === targetStatus) {
            return; // Dropped in the same column
        }

        // Optimistically update UI
        let droppedItem;
        this.columns.forEach(col => {
            if (col.name === this.sourceStatus) {
                // Remove from old column
                const index = col.candidates.findIndex(c => c.Id === this.draggedCandidateId);
                if (index !== -1) {
                    droppedItem = col.candidates[index];
                    col.candidates.splice(index, 1);
                }
            }
        });

        if (droppedItem) {
            droppedItem.Status__c = targetStatus;
            this.columns.find(c => c.name === targetStatus).candidates.push(droppedItem);

            // Force reactivity
            this.columns = [...this.columns];

            // Update Backend
            this.saveStatusUpdate(this.draggedCandidateId, targetStatus, droppedItem.Name);
        }
    }

    saveStatusUpdate(candId, newStatus, candName) {
        updateCandidateStatus({ candidateId: candId, newStatus: newStatus })
            .then(() => {
                this.showToast('Success', `${candName} moved to ${newStatus}`, 'success');
            })
            .catch(error => {
                this.showToast('Update Failed', error.body ? error.body.message : 'Unknown error', 'error');
                this.fetchCandidates(); // Revert UI
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}
